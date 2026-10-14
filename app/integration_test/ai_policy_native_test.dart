// R4-NATIVE: fake generation transport -> real native commitDraft through the
// MainActivity-registered jiii.supervision.v1 MethodChannel.
// No real network/key/provider: endpoint is example.invalid and the fake
// transport never performs HTTP. Fixture rules stay disabled and are kept.

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mindful/features/ai_policy/ai_policy_api.dart';
import 'package:mindful/features/ai_policy/ai_policy_config_store.dart';
import 'package:mindful/features/ai_policy/ai_policy_controller.dart';
import 'package:mindful/features/ai_policy/ai_policy_models.dart';
import 'package:mindful/features/ai_policy/ai_policy_transport.dart';
import 'package:mindful/features/supervision/supervision_api.dart';
import 'package:mindful/main.dart' as app;

const _config = AiPolicyConfig(
    fullEndpointUrl: 'https://example.invalid/v1/chat/completions',
    model: 'r4-fixture-model');
const _fixtureKey = 'r4-fixture-session-string';

class _MemoryConfigStore implements AiPolicyConfigStore {
  AiPolicyConfig value = _config;
  @override
  Future<AiPolicyConfig> load() async => value;
  @override
  Future<void> save(AiPolicyConfig config) async => value = config;
}

class _FakeTransport implements AiPolicyTransport {
  _FakeTransport(this.rules);
  final List<Map<String, Object>> rules;
  int calls = 0;
  @override
  Future<String> generate(
      {required AiPolicyConfig config,
      required String apiKey,
      required Map<String, Object> body,
      required AiPolicyCancellation cancellation}) async {
    calls++;
    return jsonEncode({
      'schemaVersion': 1,
      'summary': 'R4 fixture draft',
      'rules': rules,
    });
  }
}

Map<String, Object> _ruleMap(
        {required String kind,
        required String package,
        required int start,
        required int end}) =>
    {
      'title': 'R4Fixture',
      'kind': kind,
      'packageName': package,
      'startsAtMs': start,
      'endsAtMs': end,
      'cooldownMinutes': 10,
    };

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final api = SupervisionApi();
  final commitApi = AiPolicyApi();

  Future<AiPolicyController> makeController(
      List<Map<String, Object>> draftRules) async {
    final controller = AiPolicyController(
        supervisionApi: api,
        api: commitApi,
        transport: _FakeTransport(draftRules),
        configStore: _MemoryConfigStore());
    await controller.initialize();
    controller.updateConfig(_config, _fixtureKey);
    controller.updateInput('R4 fixture goal', <String>{'com.android.settings'});
    return controller;
  }

  testWidgets('preview and cancel never write rules', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    final before = await api.getSnapshot();
    final draftRule =
        _ruleMap(kind: 'task', package: '', start: 1792015000000, end: 1792018600000);
    final controller = await makeController([draftRule]);

    await controller.generate();
    expect(controller.error, isNull);
    expect(controller.draft, isNotNull);
    expect(controller.draft!.rules.single.enabled, isFalse);
    final draftId = controller.draft!.rules.single.id;

    final mid = await api.getSnapshot();
    expect(mid.rules.length, before.rules.length, reason: 'preview must not write');

    controller.cancelDraft();
    final after = await api.getSnapshot();
    expect(after.rules.length, before.rules.length, reason: 'cancel must not write');
    expect(after.rules.any((r) => r.id == draftId), isFalse);
    controller.dispose();
  });

  testWidgets('commit adds disabled rules, idempotent retry, stale CAS',
      (tester) async {
    app.main();
    await tester.pumpAndSettle();

    final before = await api.getSnapshot();
    expect(before.enabled, isFalse);
    expect(before.rules.length, lessThanOrEqualTo(48));

    final r1 =
        _ruleMap(kind: 'task', package: '', start: 1792020000000, end: 1792023600000);
    final r2 = _ruleMap(
        kind: 'avoidApp',
        package: 'com.android.settings',
        start: 1792020000000,
        end: 1792023600000);
    final controller = await makeController([r1, r2]);

    await controller.generate();
    expect(controller.error, isNull);
    final draft = controller.draft!;
    final draftIds = draft.rules.map((r) => r.id).toList();
    final operationId = createFeedbackOperationId();

    // First confirm through the real native commitDraft.
    final committed = await commitApi.commitDraft(
        operationId: operationId,
        baseRules: before.rules,
        rules: draft.rules);
    expect(committed.rules.length, before.rules.length + 2);
    for (var i = 0; i < before.rules.length; i++) {
      expect(committed.rules[i].toMap(), before.rules[i].toMap(),
          reason: 'existing rule $i must keep full fields and order');
    }
    final added = committed.rules.skip(before.rules.length).toList();
    expect(added.map((r) => r.id), containsAll(draftIds));
    expect(added.every((r) => !r.enabled), isTrue,
        reason: 'fixtures must stay disabled');
    expect(committed.enabled, isFalse);
    expect(committed.ruleStates.length, before.ruleStates.length + 2);
    expect(committed.feedback.length, before.feedback.length);
    controller.dispose();

    // Idempotent retry: same operationId + identical complete args must not
    // append a second time even though the current base now differs.
    final retried = await commitApi.commitDraft(
        operationId: operationId,
        baseRules: before.rules,
        rules: draft.rules);
    expect(retried.rules.length, before.rules.length + 2,
        reason: 'same-id retry must not duplicate');
    expect(retried.rules.where((r) => draftIds.contains(r.id)).length, 2);

    // Same id, different arguments -> operation_conflict.
    final otherRule =
        _ruleMap(kind: 'task', package: '', start: 1792030000000, end: 1792033600000);
    final otherParsed = AiPolicyDraft.parse(
        jsonEncode({'schemaVersion': 1, 'summary': 'x', 'rules': [otherRule]}),
        <String>{});
    expect(
        () => commitApi.commitDraft(
            operationId: operationId,
            baseRules: before.rules,
            rules: otherParsed.rules),
        throwsA(isA<PlatformException>()
            .having((e) => e.code, 'code', 'operation_conflict')));

    // Stale CAS: a mutated baseline must be rejected.
    final staleBase = List<SupervisionRule>.of(before.rules)
      ..add(SupervisionRule(
          id: createFeedbackOperationId(),
          title: 'phantom',
          kind: 'task',
          packageName: '',
          startsAtMs: 0,
          endsAtMs: 1,
          enabled: false,
          cooldownMinutes: 10));
    expect(
        () => commitApi.commitDraft(
            operationId: createFeedbackOperationId(),
            baseRules: staleBase,
            rules: otherParsed.rules),
        throwsA(isA<PlatformException>()
            .having((e) => e.code, 'code', 'stale_draft')));
  });
}
