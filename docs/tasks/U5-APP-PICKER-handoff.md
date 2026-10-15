# U5-APP-PICKER 交接卡

- status=completed（限定为本任务实现及定向分析；独立测试与产品验收未完成）
- worktree=C:/Users/mio/.codex/worktrees/cbce/Jiii
- baseCommit=8c4c40e
- implementationCommit=ce004f3a258461a1b1eade90bec651a40ece8cc8
- HEAD（写卡时）=ce004f3a258461a1b1eade90bec651a40ece8cc8
- 最终 HEAD 语义：本卡单独提交后的提交。卡不能记录自身尚未产生的提交哈希；将以提交后实际 `git rev-parse HEAD` 主动回传主控，非 implementationCommit。
- 主控 threadId=01a13916-2d49-7073-9078-6fd144498681

## 改动

仅修改授权的 AI feature、对应测试与本卡。

- `app/lib/features/ai_policy/ai_policy_screen.dart`：保留 const 入口与手工输入，新增可注入 appLoader 和“从本机应用中选择”；明确展示允许包名。busy/initializing/选择器打开期间禁用入口，方法内再防重复进入；确认且页面仍存在才写回 `_packages` 并调用现有 `_inputChanged` → `controller.updateInput`。包名集合实际变化会沿用原有失效机制；同集合确认不额外清除草案。取消/返回/下滑关闭无输入更新。
- `app/lib/features/ai_policy/ai_policy_app_picker.dart`：弹层首次打开才读本机应用；默认复用 `MethodChannelService.fetchDeviceAppsInfo` 与 `AppInfo`。名称/包名不区分大小写检索，多选、取消、确认、加载提示、空/失败提示、手动重试。按包名字串去重（不依赖 AppInfo 的 hashCode）。已手填但未读取到的包名保留为已选 chip，只有明确取消勾选/删除 chip 才移除。滚动内容适应键盘占用空间。等待返回均检查 mounted。
- 元数据仅存在选择器局部状态；仅 `Set<String>` 所选包名传出。未修改请求构造、controller、配置存储；不会添加应用全量、label/icon 到发送或持久化路径。
- `app/test/features/ai_policy/ai_policy_app_picker_test.dart`：新增 7 项 widget 测试源码，复用原有 fake，不提供产品假 AI。

## 实际验证

以下均为普通无模型命令，没有启动任何模型测试 lead，也没有调用外部 AI：

1. 在本 worktree 的 app/ 下执行 `C:/Projects/Jiii/.tools/flutter/bin/flutter.bat pub get --offline`，退出 0。沿用缓存依赖，未修改 pubspec 或 lock；生成本树忽略的 .dart_tool 等工具文件。现有 l10n.yaml synthetic-package 弃用提示保留，未改越界文件。
2. 对两个产品 Dart 文件和新增测试执行 `dart format`，完成。
3. `C:/Projects/Jiii/.tools/flutter/bin/cache/dart-sdk/bin/dart.exe analyze lib/features/ai_policy test/features/ai_policy/ai_policy_app_picker_test.dart`：首轮退出 0 但有 2 条 info（if 花括号、冗余 import），均已修复；第二轮退出 0，`No issues found!`。
4. `git diff --check` 无输出，退出 0；实现提交前 status 仅授权的三个代码/测试文件，提交后干净。

## 已写但未运行的测试

依照派单，测试执行交主控的免费验证会话；本会话未运行 flutter test。七项覆盖：

1. 点击才加载、重复包去重、中文名称检索、无匹配、取消保留手填原文与输入。
2. 多选确认保留未安装手填包名、确认前草案不变/确认后失效、包名搜索、请求仅含选定包名且不含其他应用/label；选择动作不写配置。
3. 显式取消已选项；取消与同集合确认不清草案，实际删除后确认才使草案失效。
4. loading 禁用确认；取消后异步返回不影响输入、不抛销毁异常。
5. 权限异常显示固定错误、禁用确认且不泄漏异常正文；重试空列表诚实提示并保留输入。
6. initializing/busy 禁用入口、不读取应用列表；请求中离页后回调安全。
7. 整页销毁后应用列表才返回，不 setState。

建议免费验证会话先执行新增测试文件及原 `ai_policy_test.dart` 定向回归，再按结果做独立审查；不据此要求全仓/build/设备重跑。本卡没有测试通过结论。

## 边界与未完成

- 既有共享 `fetchDeviceAppsInfo` 会捕获异常并返回空列表，禁止改 shared service，因此默认 loader 无法精确区分真实空列表与读取失败。空结果明确显示“可能没有可用应用或读取失败”，不宣称读取成功；注入 loader 抛错时显示独立固定失败提示。两条路径均保留已有输入、允许取消和重试。
- UI 行为、七项 widget 运行、真实本机列表/键盘/设备视觉、原生通道与外部提供商均未验证。分析通过不等于运行通过。
- 未构建 APK，未做全套测试，未触碰设备、ADB、凭证/adbkey、原生、shared service、supervision、路由或依赖。
- 无源码未完成项，无已知实现阻塞；未集成主控树、未推送、未改历史、未删除工作树。
- 接线需求：现有路由使用 const AiPolicyScreen 继续兼容；默认 loader 已接入，不需要 shared wiring。主控审核后集成实现与本卡，再交免费会话独立验证。
- 临时权限/服务/设备状态：无操作，无需恢复；仅本工作树产生忽略的 Flutter/Dart 工具缓存。

stoppedWriting=true

本卡提交并读回后停止写入；随后仅执行只读 HEAD/status 核对及一次向主控的主动最终回传。
