import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindful/features/supervision/supervision_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('rule map preserves every v1 field and trims the title', () {
    const rule = SupervisionRule(
      id: 'r1',
      title: '  Read  ',
      kind: 'task',
      packageName: '',
      startsAtMs: 100,
      endsAtMs: 200,
      enabled: true,
      cooldownMinutes: 10,
    );

    expect(rule.toMap(), {
      'id': 'r1',
      'title': 'Read',
      'kind': 'task',
      'packageName': '',
      'startsAtMs': 100,
      'endsAtMs': 200,
      'enabled': true,
      'cooldownMinutes': 10,
    });
  });

  test('snapshot decodes status, observations, rules, and events', () {
    final snapshot = SupervisionSnapshot.fromMap({
      'schemaVersion': 1,
      'enabled': true,
      'rules': [
        {
          'id': 'r1',
          'title': 'Read',
          'kind': 'task',
          'packageName': '',
          'startsAtMs': 100,
          'endsAtMs': 200,
          'enabled': true,
          'cooldownMinutes': 10,
        }
      ],
      'events': [
        {
          'id': 'e1',
          'ruleId': 'r1',
          'atMs': 150,
          'title': 'Read',
          'message': 'Time to read',
          'packageName': '',
        }
      ],
      'usageAccess': true,
      'notificationsAllowed': false,
      'serviceRunning': false,
      'lastObservedPackage': null,
      'lastObservedAtMs': null,
      'error': null,
    });

    expect(snapshot.schemaVersion, 1);
    expect(snapshot.enabled, isTrue);
    expect(snapshot.rules.single.id, 'r1');
    expect(snapshot.events.single.message, 'Time to read');
    expect(snapshot.usageAccess, isTrue);
    expect(snapshot.notificationsAllowed, isFalse);
    expect(snapshot.serviceRunning, isFalse);
    expect(snapshot.lastObservedPackage, isNull);
  });

  test('API invokes channel with the Map/List protocol', () async {
    const channel = MethodChannel('test.supervision');
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return {
        'schemaVersion': 1,
        'enabled': false,
        'rules': [],
        'events': [],
        'usageAccess': false,
        'notificationsAllowed': false,
        'serviceRunning': false,
        'lastObservedPackage': null,
        'lastObservedAtMs': null,
        'error': null,
      };
    });
    final api = SupervisionApi(channel: channel);
    const rule = SupervisionRule(
      id: 'r1',
      title: 'Do it',
      kind: 'task',
      packageName: '',
      startsAtMs: 1,
      endsAtMs: 2,
      enabled: true,
      cooldownMinutes: 10,
    );

    await api.saveRules([rule]);
    await api.setEnabled(true);

    expect(calls.map((call) => call.method), ['saveRules', 'setEnabled']);
    expect(calls.first.arguments, {
      'rules': [rule.toMap()]
    });
    expect(calls.last.arguments, {'enabled': true});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });
}
