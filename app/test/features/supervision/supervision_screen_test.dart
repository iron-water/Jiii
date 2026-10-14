import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindful/features/supervision/supervision_api.dart';
import 'package:mindful/features/supervision/supervision_screen.dart';

class _FakeSupervisionApi extends SupervisionApi {
  @override
  Future<SupervisionSnapshot> getSnapshot() async => _emptySnapshot;

  @override
  Future<SupervisionSnapshot> saveRules(List<SupervisionRule> rules) async {
    throw PlatformException(code: 'save_failed', message: '保存失败');
  }
}

class _RaceSupervisionApi extends SupervisionApi {
  _RaceSupervisionApi(this.reads);

  final List<Future<SupervisionSnapshot> Function()> reads;
  int readCount = 0;

  @override
  Future<SupervisionSnapshot> getSnapshot() => reads[readCount++]();

  @override
  Future<SupervisionSnapshot> setEnabled(bool enabled) async =>
      _snapshot(enabled: enabled, observedPackage: 'write-result');
}

const _emptySnapshot = SupervisionSnapshot(
  schemaVersion: 1,
  enabled: false,
  rules: [],
  events: [],
  usageAccess: false,
  notificationsAllowed: false,
  serviceRunning: false,
  lastObservedPackage: null,
  lastObservedAtMs: null,
);

SupervisionSnapshot _snapshot({
  bool enabled = false,
  String? observedPackage,
}) =>
    SupervisionSnapshot(
      schemaVersion: 1,
      enabled: enabled,
      rules: const [],
      events: const [],
      usageAccess: true,
      notificationsAllowed: true,
      serviceRunning: false,
      lastObservedPackage: observedPackage,
      lastObservedAtMs: null,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('failed save leaves the editor and entered title intact',
      (tester) async {
    final api = _FakeSupervisionApi();
    await tester.pumpWidget(MaterialApp(home: SupervisionScreen(api: api)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('添加规则'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Keep this input');
    await tester.tap(find.text('保存'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('新建规则'), findsOneWidget);
    expect(find.text('Keep this input'), findsOneWidget);
    expect(find.text('保存失败'), findsOneWidget);
  });

  testWidgets('an older snapshot response cannot replace a newer read',
      (tester) async {
    final older = Completer<SupervisionSnapshot>();
    final newer = Completer<SupervisionSnapshot>();
    final api = _RaceSupervisionApi([
      () => older.future,
      () => newer.future,
    ]);
    await tester.pumpWidget(MaterialApp(home: SupervisionScreen(api: api)));
    await tester.pump();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(api.readCount, 2);

    newer.complete(_snapshot(observedPackage: 'newer-read'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('newer-read'), findsOneWidget);

    older.complete(_snapshot(observedPackage: 'older-read'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('newer-read'), findsOneWidget);
    expect(find.text('older-read'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a read started before a write cannot overwrite its result',
      (tester) async {
    final staleRead = Completer<SupervisionSnapshot>();
    final api = _RaceSupervisionApi([
      () async => _emptySnapshot,
      () => staleRead.future,
    ]);
    await tester.pumpWidget(MaterialApp(home: SupervisionScreen(api: api)));
    await tester.pumpAndSettle();

    await tester.pump(const Duration(seconds: 5));
    expect(api.readCount, 2);

    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pumpAndSettle();
    expect(find.text('已开启配置，服务当前未运行'), findsOneWidget);

    staleRead.complete(_snapshot(observedPackage: 'stale-read'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('已开启配置，服务当前未运行'), findsOneWidget);
    expect(find.text('stale-read'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
