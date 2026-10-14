import 'package:flutter/services.dart';

/// Typed view of the `jiii.supervision.v1` snapshot.
class SupervisionSnapshot {
  const SupervisionSnapshot({
    required this.schemaVersion,
    required this.enabled,
    required this.rules,
    required this.events,
    required this.usageAccess,
    required this.notificationsAllowed,
    required this.serviceRunning,
    required this.lastObservedPackage,
    required this.lastObservedAtMs,
    this.error,
  });

  final int schemaVersion;
  final bool enabled;
  final List<SupervisionRule> rules;
  final List<SupervisionEvent> events;
  final bool usageAccess;
  final bool notificationsAllowed;
  final bool serviceRunning;
  final String? lastObservedPackage;
  final int? lastObservedAtMs;
  final String? error;

  factory SupervisionSnapshot.fromMap(Map<dynamic, dynamic> map) {
    return SupervisionSnapshot(
      schemaVersion: _int(map, 'schemaVersion'),
      enabled: _bool(map, 'enabled'),
      rules: _list(map, 'rules').map(SupervisionRule.fromMap).toList(),
      events: _list(map, 'events').map(SupervisionEvent.fromMap).toList(),
      usageAccess: _bool(map, 'usageAccess'),
      notificationsAllowed: _bool(map, 'notificationsAllowed'),
      serviceRunning: _bool(map, 'serviceRunning'),
      lastObservedPackage: map['lastObservedPackage'] as String?,
      lastObservedAtMs: map['lastObservedAtMs'] as int?,
      error: map['error'] as String?,
    );
  }
}

class SupervisionRule {
  const SupervisionRule({
    required this.id,
    required this.title,
    required this.kind,
    required this.packageName,
    required this.startsAtMs,
    required this.endsAtMs,
    required this.enabled,
    required this.cooldownMinutes,
  });

  final String id;
  final String title;
  final String kind;
  final String packageName;
  final int startsAtMs;
  final int endsAtMs;
  final bool enabled;
  final int cooldownMinutes;

  Map<String, Object> toMap() => {
        'id': id,
        'title': title.trim(),
        'kind': kind,
        'packageName': packageName,
        'startsAtMs': startsAtMs,
        'endsAtMs': endsAtMs,
        'enabled': enabled,
        'cooldownMinutes': cooldownMinutes,
      };

  factory SupervisionRule.fromMap(Map<dynamic, dynamic> map) =>
      SupervisionRule(
        id: map['id'] as String,
        title: map['title'] as String,
        kind: map['kind'] as String,
        packageName: map['packageName'] as String,
        startsAtMs: map['startsAtMs'] as int,
        endsAtMs: map['endsAtMs'] as int,
        enabled: map['enabled'] as bool,
        cooldownMinutes: map['cooldownMinutes'] as int,
      );
}

class SupervisionEvent {
  const SupervisionEvent({
    required this.id,
    required this.ruleId,
    required this.atMs,
    required this.title,
    required this.message,
    required this.packageName,
  });

  final String id;
  final String ruleId;
  final int atMs;
  final String title;
  final String message;
  final String packageName;

  factory SupervisionEvent.fromMap(Map<dynamic, dynamic> map) =>
      SupervisionEvent(
        id: map['id'] as String,
        ruleId: map['ruleId'] as String,
        atMs: map['atMs'] as int,
        title: map['title'] as String,
        message: map['message'] as String,
        packageName: map['packageName'] as String,
      );
}

/// Flutter client for the native supervision channel. No local persistence is used.
class SupervisionApi {
  SupervisionApi({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('jiii.supervision.v1');

  final MethodChannel _channel;

  Future<SupervisionSnapshot> getSnapshot() async =>
      SupervisionSnapshot.fromMap(
        await _channel.invokeMapMethod<dynamic, dynamic>('getSnapshot') ??
            (throw PlatformException(
              code: 'empty_snapshot',
              message: '原生监督服务未返回状态。',
            )),
      );

  Future<SupervisionSnapshot> saveRules(List<SupervisionRule> rules) async =>
      SupervisionSnapshot.fromMap(
        await _channel.invokeMapMethod<dynamic, dynamic>(
              'saveRules',
              {'rules': rules.map((rule) => rule.toMap()).toList()},
            ) ??
            (throw PlatformException(
              code: 'empty_snapshot',
              message: '规则保存后未返回最新状态。',
            )),
      );

  Future<SupervisionSnapshot> setEnabled(bool enabled) async =>
      SupervisionSnapshot.fromMap(
        await _channel.invokeMapMethod<dynamic, dynamic>(
              'setEnabled',
              {'enabled': enabled},
            ) ??
            (throw PlatformException(
              code: 'empty_snapshot',
              message: '监督状态更新后未返回最新状态。',
            )),
      );

  Future<void> openUsageAccess() => _channel.invokeMethod('openUsageAccess');

  Future<void> requestNotifications() =>
      _channel.invokeMethod('requestNotifications');

  static int _int(Map<dynamic, dynamic> map, String key) => map[key] as int;
  static bool _bool(Map<dynamic, dynamic> map, String key) => map[key] as bool;
  static List<Map<dynamic, dynamic>> _list(
    Map<dynamic, dynamic> map,
    String key,
  ) =>
      (map[key] as List).cast<Map<dynamic, dynamic>>();
}
