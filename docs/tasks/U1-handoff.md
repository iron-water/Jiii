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

## U1-R1 复核返工

- 源执行 threadId：`01a139a2-d6df-7a71-b933-4c74a4645014`
- 主控 threadId：`01a13916-2d49-7073-9078-6fd144498681`
- R1 实现与测试提交：`bee8db106bab0fca25fcffe9b755e991b5149e70`
- 修复读取竞态：读取请求使用递增序号和状态代次。新读取只接受最后启动的请求；保存规则、启停和权限操作使先前读取失效，迟到结果不能覆盖新快照。
- 修复全量规则编辑：保存编辑、删除和规则启停时从当前 `_snapshot` 组装完整规则列表。手动加载期间禁用写操作。
- 服务状态刷新：页面可见且应用处于 resumed 时每 5 秒查询 Snapshot；后台时取消 timer，离开页面或打开编辑/确认层时不发起轮询，dispose 时取消 timer。启用配置但原生服务暂未运行时继续展示真实状态并刷新。
- 冷却选项：下拉选项包含任意合法的当前 cooldown 值，现有的 2 分钟等值不会触发 Dropdown 单值校验错误。
- 新增两项异步乱序反例：较旧读取晚于较新读取返回；轮询读取晚于启停写入返回。两项均确认旧结果不会覆盖新状态。

### R1 实际验证

- SDK：Flutter 3.47.7 / Dart 3.13.5；依赖使用此前成功解析的本地 package config。
- `dart format lib/features/supervision test/features/supervision`：完成，无待格式化文件。
- `flutter analyze --no-pub lib/features/supervision test/features/supervision`：通过，`No issues found!`。
- `flutter test --no-pub test/features/supervision`：通过，6 个测试全部通过，含两项乱序反例。
- `git diff --check`：通过。
- R1 未运行完整 app 测试、Android 构建或设备验收；主控仍需接线导航和原生 channel。

R1 停写交接提交后，最终 HEAD 与 `stoppedWriting=true` 由回传主控的交接消息记录。

stoppedWriting=true
