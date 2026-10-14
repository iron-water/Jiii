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
}
