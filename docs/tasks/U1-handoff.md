# U1 Flutter 监督规则界面交接

## 工作区与提交

- Worktree：`C:\Users\mio\.codex\worktrees\687b\Jiii`
- 基线：`5f4d5c91c226e2968388ec03371af3c5bfbdc263`
- 实现提交：`c46e984488a421808d07bb5686665834b73b959b`
- 修正提交：`0e08838a2d78bce1321ab99658d1a0a569a396dd`
- 本卡提交后最终 HEAD 由主控交接消息报告。

## 改动

- 新增 `app/lib/features/supervision/supervision_api.dart`：通过 `jiii.supervision.v1` 使用原生 Map/List 协议，解析 Snapshot、Rule、Event，并实现 `getSnapshot`、`saveRules`、`setEnabled`、权限操作。
- 新增 `app/lib/features/supervision/supervision_screen.dart`：提供 const `SupervisionScreen`，显示全局开关、真实服务状态、使用访问与通知权限、最近观察、规则及通知历史；支持规则创建、编辑、删除、启停，选择本机应用包名，日期时段和 1..1440 分钟冷却。
- 页面仅在首次快照加载成功后开放规则写操作。操作期间禁用重复触发并检查 mounted。服务未运行与配置已启用分开显示。编辑保存失败显示错误并保留输入。
- 新增 API Map/List 协议测试和保存失败保留编辑内容的 Widget 测试。
- 仅使用本地规则模式；没有宣称 AI 能力，也没有伪造强制屏蔽。

## 实际验证

- Flutter SDK：`C:\Projects\Jiii\.tools\flutter\bin\flutter.bat`，Flutter 3.47.7 / Dart 3.13.5。
- `flutter pub get`：成功。离线模式因缓存缺少 `drift_dev` 未完成；在线解析成功。Flutter 自动改写的 `app/analysis_options.yaml` 与 `app/pubspec.lock` 已恢复为基线版本。
- `flutter analyze --no-pub lib/features/supervision test/features/supervision`：通过，`No issues found!`。
- `flutter test --no-pub test/features/supervision`：通过，4 个测试全部通过。
- `git diff --check`：通过。
- analyze/test 没有调用外部模型 API；测试使用 fake API 和本地 MethodChannel mock。

## 未验证与未完成

- 未验证 Android 原生桥接、foreground service、权限实际跳转与通知投递；需要 N1 原生实现和 M2 接线。
- 未运行完整 app 测试、Android 构建、设备或真机验收。
- Flutter 页面目前尚未接入导航；由主控在 M2 导入 `package:mindful/features/supervision/supervision_screen.dart` 并接入可达入口。

## 接线需求

- 主控维护 `MainActivity` 中 `jiii.supervision.v1` channel 和导航入口；N1 提供契约一致的 `SupervisionBridge`。
- 集成后确认 StandardMessageCodec Map/List 字段与 `docs/CONTRACT.md` 一致，并验证权限返回前台后状态刷新。

stoppedWriting=true
