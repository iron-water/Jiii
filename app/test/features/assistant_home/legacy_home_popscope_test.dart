import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindful/core/database/app_database.dart';
import 'package:mindful/core/services/drift_db_service.dart';
import 'package:mindful/l10n/generated/app_localizations.dart';
import 'package:mindful/ui/screens/home/home_screen.dart';

void main() {
  testWidgets('real HomeScreen — normal route pop does not exit app', (tester) async {
    // Seed a real in-memory Drift database so every lazy provider that reads
    // DriftDbService.instance.driftDb succeeds instead of throwing.
    DriftDbService.instance.driftDb = AppDatabase(NativeDatabase.memory());
    addTearDown(() async => DriftDbService.instance.driftDb.close());

    final pops = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemNavigator.pop') pops.add('pop');
      return null;
    });

    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(MaterialApp(
      navigatorKey: navKey,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ProviderScope(child: HomeScreen()),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    // Push a real route on top, then pop it. The PopScope on HomeScreen must
    // NOT call SystemNavigator.pop because a route below remains.
    navKey.currentState!.push(
        MaterialPageRoute(builder: (_) => const Scaffold(body: Text('SUB'))));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('SUB'), findsOneWidget);

    navKey.currentState!.pop();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('SUB'), findsNothing);
    expect(pops, isEmpty,
        reason: '8ee00c4: PopScope must not call SystemNavigator.pop when a route was actually popped');

    // Drain pending entrance timers then unmount for a clean teardown.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
