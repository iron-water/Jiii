# U8-AI-REVIEW 交接

- status=completed
- deliveryBoundary=module_ready（实现、必要测试源码与定向静态分析完成；测试执行、共享接线及产品验收未完成）
- worktree=`C:/Users/mio/.codex/worktrees/ai-behavior-review/Jiii`
- branch=detached HEAD
- baseCommit=`1d6501b`（开工实际日志确认）
- implementationCommit=`6509793fc3205f6ffa1c585f107a63750e3889db`
- 写卡前实际 HEAD=`6509793fc3205f6ffa1c585f107a63750e3889db`。本卡单独提交后的真实 finalHEAD 在主动回传中给出，不在卡内自指或把 implementationCommit 冒充最终 HEAD。
- 主控 threadId=`01a13916-2d49-7073-9078-6fd144498681`
- 旧 `C:/Users/mio/.codex/worktrees/0514/Jiii` 全程保持停写；所有本地命令均显式使用本次新树 cwd。

## 实现与范围

仅新增以下八个文件；没有修改 ai_policy/local_context/supervision、共享入口/路由、原生、依赖或其他产品文件。

- `app/lib/features/ai_review/ai_review_models.dart`：严格 schemaVersion 整数1、summary/limitations/suggestions 字段与长度校验；拒绝未知/缺失字段、错类型、空白文本、超限与 markdown。允许零条建议。结果深拷贝，两个列表不可变，建议字段为不可变字符串。目标1..4000字符，最多20个唯一合法包名，拒绝而不是静默发送非法输入。
- `app/lib/features/ai_review/ai_review_request.dart`：单一 builder 生成完整 POST 与实际预览。不发送 key。依据主控本轮消息裁定，baseRules 只含全部 task 和本次明确允许包的 avoidApp；字段仅 title/kind/packageName/startsAtMs/endsAtMs/enabled/cooldownMinutes，去 id，其他应用规则整条省略。UI/system 都明确“任务及允许应用规则，含标题时段；其他应用规则未发送”，不冒称完整安排，不新增省略计数字段。勾选时调用现有 `buildAiPolicyContextFacts`，关闭时完全省略。请求外层/messages 不可变。
- `app/lib/features/ai_review/ai_review_controller.dart`：复用 HttpAiPolicyTransport/Cancellation、AiPolicyConfigStore、SupervisionApi。密钥只在页面会话内存，端点/模型可保存。初始化不发网络；请求前和响应后均要求成功读快照，采纳前也重读。完整规则只用于本地过时比较，未发送其 ID/未允许包。开启记录时按实际白名单投影比较，关闭时观察/服务计数变化不抹结果。快照集合复制冻结；generation、读取序号与操作身份保护旧读/旧请求/销毁/并发收尾，旧 finally 不会清掉新操作 busy。取消、输入/端点/模型/key/允许包/发送范围变化会清结果并取消旧请求。固定错误不回显 provider 正文、异常文本或密钥。
- `app/lib/features/ai_review/ai_review_screen.dart`：独立中文页面，目标与近期安排、允许包/应用选择、端点/模型/会话key、默认关闭的本地记录计数开关、完整实际请求预览、显式分析、取消、刷新、错误、结果与空建议说明。无轮询，仅初始化/页面恢复/显式操作读现有快照。解释约5秒/最多200条/未知与无记录不是未使用/不代表全天或精确时长；不接 debug-only screenUsage。忙碌、初始化与应用弹层期间禁用有关输入和重复分析；关闭页面 dispose owner，取消请求、清key、关闭opt-in。
- `app/test/features/ai_review/ai_review_fakes.dart`：纯测试替身和合成快照/输出；没有实际网络、设备或凭据读取。
- `app/test/features/ai_review/ai_review_models_test.dart`：5项测试源码，覆盖 schema 包含边界与空建议/非法字段类型长度、深拷贝不可变、请求规则子集/ID与隐私剔除/opt-in、包名/目标边界。
- `app/test/features/ai_review/ai_review_controller_test.dart`：16项测试源码，覆盖无自动请求/预览等于实际POST、key与配置边界、前后读取失败、off/实际投影变化、原始ID与时间无关变化、可变源集合、输入取消与新旧操作乱序、重复分析/取消、读取乱序/前后读取被替代、销毁、晚到配置、固定安全错误、采纳重读/回调一次/不可变允许包/无接线或失败回调/空建议。
- `app/test/features/ai_review/ai_review_screen_test.dart`：4项页面测试源码，覆盖默认off/动态范围/无poll/预览与POST、未接线按钮禁用、回调双击与离页、显式应用读取与仅包名发送、空建议/忙禁用。

## 主控接线接口

```dart
const AiReviewScreen({
  Key? key,
  AiReviewController? controller,
  Future<List<AppInfo>> Function()? appLoader,
  AiReviewUseSuggestion? onUseSuggestion,
});
// AiReviewUseSuggestion = FutureOr<void> Function(
//   String nextGoal, Set<String> allowedPackages);
```

页面与注入 controller 均由页面持有并 dispose。onUseSuggestion 支持同步或异步回调，仅接收 nextGoal 和独立不可变的允许包 Set，无 key/config/原始记录。useSuggestion 会在成功重读当前快照后调用；忙时重复调用拒绝，同份结果成功调用后为一次性，重新分析才能再次采纳。回调失败显示固定错误允许重试；没有回调时 UI 按钮禁用并明确未接线，不显示假成功。

主控已消息说明在共享树准备 `/aiReview` 路由、监督页入口、回调导航到 `AiPolicyScreen(initialGoal, initialAllowedPackages)`；本树没有导入或验证这些共享改动。主控应按任务所有权集成，回调仅预填既有草案页，不传密钥，不自动生成/commit。规则草案页的记录 opt-in 仍由该页面独立默认关闭。主页入口由主控在品牌任务交付后接线。

## 实际执行与证据

- 已完整读取本树 AGENTS/PLAN/STATUS/CONTRACT/M3-CONTRACT/AI-CONTEXT-CONTRACT/AI-REVIEW-CONTRACT 及既有 AI 模块；规则子集歧义向主控核对后按主控明确裁定实现，没有修改共享契约。
- 本树 `app/` 执行 `C:/Projects/Jiii/.tools/flutter/bin/flutter.bat pub get --offline`：退出0，`Got dependencies!`。保留上游 synthetic-package 过期参数提示，未改该配置或 lock。
- `dart format lib/features/ai_review test/features/ai_review`：八文件格式化完成。未通过压缩输出重建任何文件。
- 首轮仅产品目录分析报4处括号风格 info；已修正。最终在本树 `app/` 执行：

```text
C:/Projects/Jiii/.tools/flutter/bin/dart.bat analyze lib/features/ai_review test/features/ai_review
Analyzing ai_review, ai_review...
No issues found!
```

最终分析退出0。此为静态分析结果，不是测试通过。实现提交前 `git diff --cached --check` 无输出；暂存差异只包含上述八个新增文件，1850行。实现提交后树干净，之后仅新增本卡。

## 未执行与未完成

- 25项新增测试源码全部 `notRun`，没有红/绿执行证据。按派单约束，本会话没有作为测试 lead 跑测试，也没有另派模型/调用真实AI。免费 `devin/swe-2` 独立验证由主控安排，建议在本树 `app/` 执行 `flutter.bat test --no-pub test/features/ai_review`，保留原始失败与修复证据。
- 共享入口/路由/建议预填接线和该接线测试未在本树执行；本包只是可集成模块。
- 未执行 build/Gradle/原生/AVD/设备/GUI/真实API。未取得真实提供商、手机/OEM、应用版本或产品验收结果，不宣称后台自治、自动监督或已完成全部产品闭环。

## 临时状态与收尾

- 只有本树 ignored 的 Dart/Flutter 环境缓存；未改全局配置、服务、权限、设备、安装包或数据。没有需恢复的临时权限/服务状态，没有驻留测试或构建进程。
- 没有读取 adbkey、机器凭证或其他项目配置；测试密钥为源码合成字符串。未推送、公开部署、重写历史、删除工作树或写旧0514树。
- 本卡单独提交后完整读回，核对真实 finalHEAD 与干净状态，再向授权主控主动回传一次并核工具成功。
- stoppedWriting=true（本卡提交后不再修改源码、测试或文档，仅只读核对与回传）。
