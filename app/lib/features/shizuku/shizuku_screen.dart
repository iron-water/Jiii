import 'dart:async';
import 'package:flutter/material.dart';
import 'shizuku_api.dart';

class ShizukuScreen extends StatefulWidget {
  const ShizukuScreen({super.key, this.api, this.onOpenSystemSettings});
  final ShizukuApi? api;
  final FutureOr<void> Function()? onOpenSystemSettings;
  @override
  State<ShizukuScreen> createState() => _ShizukuScreenState();
}

class _ShizukuScreenState extends State<ShizukuScreen>
    with WidgetsBindingObserver {
  late ShizukuApi _api;
  ShizukuSnapshot? _snapshot;
  bool _busy = false;
  bool _refreshPending = false;
  int _generation = 0;
  String? _error;
  String? _notice;
  static const _names = {
    'notifications': '通知提醒',
    'usageAccess': '使用情况访问',
    'overlay': '悬浮窗',
    'exactAlarms': '精确闹钟'
  };
  static const _purposes = {
    'notifications': '显示任务和应用使用提醒。',
    'usageAccess': '识别当前使用的应用。',
    'overlay': '用于已有应用限制功能；本地监督提醒不强制要求。',
    'exactAlarms': '用于已有精确时间安排。'
  };
  static const _states = {
    'notInstalled': '未检测到 Shizuku',
    'notRunning': 'Shizuku 未运行',
    'permissionRequired': '等待你授权 Jiii',
    'ready': 'Shizuku 已连接并授权',
    'unsupported': '当前版本不支持',
    'error': '连接状态未确认'
  };

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? ShizukuApi();
    WidgetsBinding.instance.addObserver(this);
    _read();
  }

  @override
  void didUpdateWidget(ShizukuScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.api != widget.api) {
      _generation++;
      _api = widget.api ?? ShizukuApi();
      _snapshot = null;
      _busy = false;
      _refreshPending = false;
      _read();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_busy) {
        _refreshPending = true;
      } else {
        _read();
      }
    }
  }

  bool _current(int epoch) => mounted && epoch == _generation;
  Future<void> _read() => _run(() async {
        final epoch = _generation;
        final snapshot = await _api.getSnapshot();
        if (_current(epoch)) _snapshot = snapshot;
      });
  Future<void> _run(Future<void> Function() operation) async {
    if (_busy) return;
    final epoch = ++_generation;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await operation();
    } catch (_) {
      if (_current(epoch)) _error = '未能确认操作结果。请刷新核对，或使用系统权限设置。';
    } finally {
      if (_current(epoch)) {
        final refresh = _refreshPending;
        setState(() {
          _busy = false;
          _refreshPending = false;
        });
        if (refresh) _read();
      }
    }
  }

  Future<void> _authorize() => _run(() async {
        final epoch = _generation;
        final snapshot = await _api.requestPermission();
        if (_current(epoch)) {
          _snapshot = snapshot;
          _notice = snapshot.state == 'ready'
              ? '已确认 Shizuku 授权。'
              : '尚未获得可用授权，状态已重新读取。';
        }
      });
  Future<void> _grant(String key) => _run(() async {
        final epoch = _generation;
        final result = await _api.grantPermission(key);
        if (!_current(epoch)) return;
        _snapshot = result.snapshot;
        _notice = switch (result.outcome) {
          'granted' || 'alreadyGranted' => '${_names[key]}：已确认开启。',
          'unsupported' => '${_names[key]}：当前系统不支持。',
          'unavailable' => 'Shizuku 当前不可用，请刷新核对。',
          _ => '未确认${_names[key]}已开启，请使用系统设置核对。',
        };
      });
  @override
  void dispose() {
    _generation++;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    return Scaffold(
      appBar: AppBar(title: const Text('Shizuku 权限'), actions: [
        IconButton(
            tooltip: '刷新状态',
            onPressed: _busy ? null : _read,
            icon: const Icon(Icons.refresh))
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text(
            '可选功能：通过你已启动并授权的 Shizuku，为 Jiii 自身开启权限。每项操作都由你点击，不会自动开启监督或改变规则。'),
        const SizedBox(height: 12),
        const Text(
            'Shizuku 不等于 Root。通过无线调试启动的服务在重启后通常需要重新启动；不能保证绕过手机厂商的自启动和后台限制。'),
        if (_busy) const LinearProgressIndicator(),
        if (_error != null) Text(_error!, key: const Key('shizuku-error')),
        if (_notice != null) Text(_notice!, key: const Key('shizuku-notice')),
        const SizedBox(height: 16),
        Text(snapshot == null ? '连接状态尚未读取' : _states[snapshot.state]!),
        if (snapshot?.state == 'notInstalled' ||
            snapshot?.state == 'notRunning')
          const Text('请先在 Shizuku 应用中启动服务，再回到这里刷新；也可直接使用系统权限设置。'),
        if (_error != null && snapshot != null) const Text('下方为上次读取的信息，请刷新核对。'),
        if (snapshot?.backendUid != null)
          Text(switch (snapshot!.backendUid) {
            0 => '当前服务以 Root 身份运行',
            2000 => '当前服务以 ADB Shell 身份运行',
            _ => '当前服务身份未支持',
          }),
        FilledButton(
            onPressed: _busy ||
                    snapshot?.state != 'permissionRequired' ||
                    _error != null
                ? null
                : _authorize,
            child: const Text('授权 Jiii 使用 Shizuku')),
        for (final key in shizukuCapabilities)
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_names[key]!,
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(_purposes[key]!),
                        Text(snapshot == null
                            ? '尚未读取'
                            : snapshot.permissions[key]!.supported == false
                                ? '当前系统不支持'
                                : switch (snapshot.permissions[key]!.granted) {
                                    true => '已开启',
                                    false => '未开启',
                                    null => '状态未确认',
                                  }),
                        OutlinedButton(
                            onPressed: _busy ||
                                    _error != null ||
                                    snapshot?.state != 'ready' ||
                                    snapshot?.permissions[key]?.supported !=
                                        true ||
                                    snapshot?.permissions[key]?.granted != false
                                ? null
                                : () => _grant(key),
                            child: const Text('通过 Shizuku 开启')),
                      ]))),
        OutlinedButton(
            onPressed: _busy || widget.onOpenSystemSettings == null
                ? null
                : () => _run(() async {
                      await widget.onOpenSystemSettings!();
                    }),
            child: const Text('系统权限设置')),
      ]),
    );
  }
}
