# U4 AI 策略草案交接卡

- taskId: U4
- status: completed（限冻结协议的 Flutter 模块实现；不代表整合或产品验收）
- stoppedWriting: true（此独立交接卡提交后不再写入）
- 主控 threadId: 01a13916-2d49-7073-9078-6fd144498681
- worktree: C:/Users/mio/.codex/worktrees/3cad/Jiii
- 起点 HEAD: d55db7bd49f0e81b3f8a29e2617c5ff6c41ceaef（开工实际读取，干净）
- implementationCommit: c053d605be27eadae4ac2c4f3c74638477f21142
- 本卡生成时真实 HEAD: c053d605be27eadae4ac2c4f3c74638477f21142
- 最终 HEAD: 本卡独立提交本身；提交后实际读取完整 SHA 并通过消息主动回传，避免在卡中虚构自引用 SHA。

## 实现范围

仅新增 app/lib/features/ai_policy/ 六文件、app/test/features/ai_policy/ 两文件与本卡。未改 supervision、导航、共享协议、依赖、原生、Gradle、主控工作树。

- AiPolicyScreen 为 const 公共入口，可注入页面所有的 AiPolicyController。配置、目标、显式允许包名、发送范围展开、生成、逐条本地时间预览、确认新增停用规则、取消均已实现。没有模板伪 AI 或静默连通测试。
- AiPolicyConfig 不包含密钥字段；FileAiPolicyConfigStore 只写端点/模型 JSON，存取失败显示固定错误。apiKey 仅在页面 controller/TextEditingController 与请求头内存中；退出页面取消 HTTP、清 controller 密钥并 dispose 文本控件。不读取环境、机器或其他项目凭证，不记录密钥/原始异常/服务器错误正文。
- HttpAiPolicyTransport 使用 dart:io HttpClient，可注入 transport/client factory。仅 HTTPS 完整端点，无 userinfo/fragment；显式 POST Bearer JSON，stream=false、response_format=json_object，禁止重定向。默认总超时30秒、响应上限256KiB，读取实际字节也限额。非2xx/错误响应为固定安全错误，无自动重试；取消或超时 force-close 当前页面创建的 client。
- choices[0].message.content 严格 JSON 草案：拒绝 Markdown、错误 schema/type、未知/缺失字段、空或超过10条、重复规范化草案、过长标题/summary、错误时段/冷却、task 非空包名、avoidApp 未显式允许包名。客户端生成 UUID、enabled=false。额外拒绝超出 Dart DateTime 可预览范围的 epoch。
- 准确保存生成基线（Rule 全字段、规范化标题、保留顺序）与 generation。配置/密钥/输入/允许包名/规则变化使旧响应或草案失效。读请求序号保护迟到 snapshot；生成完成重新读取基线，确认前再次读取。页面5秒读取规则，恢复前台再读；不发送观察/事件/反馈。
- AiPolicyApi 独立使用 jiii.supervision.v1 的 commitDraft，不修改 SupervisionApi，不 fallback saveRules。首次确认基线变化立即拒绝；最后原子性由 native PROCESS_LOCK CAS 负责。确认 busy 禁重复、成功才清草案并显示新增数量。
- 已尝试但响应不明的确认保留 operationId 与完整参数；用户显式重试仍先读取 snapshot，再交给 native 幂等日志/CAS 判定同 ID 是否成功，避免生成新 ID 重复追加。重试期间暂停背景 refresh；原生 stale_draft 清旧草案，storage_error 保留可重试草案，缺 native 方法明确版本不支持。取消未确认草案不写；取消此前已尝试确认的草案明确提示结果未核实，要求刷新监督页。

## 实际验证

所有验证为无模型本地命令，无任何测试模型/API 请求；未派高价验证 lead。

工作目录：C:/Users/mio/.codex/worktrees/3cad/Jiii/app，login:false。

1. C:/Projects/Jiii/.tools/flutter/bin/flutter.bat pub get --offline：exit=0；仅本树 ignored 元数据。首次 analyze 未传 --no-pub，产生依赖版本提示；之后分析/测试均传 --no-pub。tracked 依赖/锁文件未改。
2. dart.bat format lib/features/ai_policy test/features/ai_policy：最终格式成功。
3. flutter.bat analyze --no-pub lib/features/ai_policy test/features/ai_policy：exit=0，No issues found（13.9秒）。
4. flutter.bat test --no-pub test/features/ai_policy test/features/supervision：exit=0，42 passed / 0 failed（最终测试输出00:09）。新增 U4 24 项、原监督18项。
5. git diff --cached --check：exit=0；暂存8个允许路径文件。实现提交完成后 status 干净。

U4 覆盖：严格 schema/字段/类型/数量/重复/允许包名；精确请求 scope 不含密钥；拒绝 HTTP 重定向且仅一次 POST；非2xx不回显正文；声明长度和流式超限；短时 fake 超时与 client关闭；取消；错误 envelope/截断；输入/配置/规则变化的旧响应；迟到读；确认前 stale 不写；相同 operationId/参数重试；确认busy；缺原生不 fallback；取消；页面关闭迟到响应；真实临时文件存储仅端点模型/失败；widget输入生成预览取消。

初次 formatter 发现屏幕括号错误，已修复；初次 analyze 的11条 braces info 已修复。widget测试曾因滚动未等待布局、懒加载目标及未指定主 Scrollable 失败；已修复测试定位，定向1项通过，最终42项全部通过。保留这些失败事实，不将首跑写成通过。

HTTP 为注入 client fake，功能生成/桥接为 fake/MethodChannel mock。仅配置测试使用真实 Windows 临时文件，结束递归移除该测试自行创建的 jiii-u4 临时目录。未写真实密钥；test-session-secret/transport-secret 为人工测试字符串。

## 未验证与接线需求

- 主控添加入口/路由；本模块不改变主页或监督页。
- 原生实现 commitDraft 的 PROCESS_LOCK 原子基线比较、严格参数/总数/ID验证、保留原规则版本/反馈、成功100项幂等日志与事务持久化。Flutter fake 重试证据不等于原生幂等/CAS成功。
- 集成后以免费 devin/swe-2 独立验证；本线程未调用新的模型 lead。
- 不含真实 AI 提供商、TLS/真实网络兼容、付费调用、APK构建、AVD、真机、OEM、真实物理存储失败/崩溃、原生CAS或导航入口验收。
- 请求形状核对官方 OpenAI Docs：https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create 。第三方兼容行为未验证。
- Dart String/HTTP header 在垃圾回收前可能仍留内存；实现保证不持久化/不日志，并非安全擦除内存承诺。

## 临时状态与收尾

未调整权限/服务/设备/全局配置，未运行ADB、AVD、APK或重型Gradle；没有需恢复的设备状态。仅本树ignored Flutter依赖/构建缓存保留。没有 push、历史改写、删除工作树或外部部署。

交接卡提交后停写；实际最终 SHA、implementationCommit、状态与未验证边界通过 send_message_to_thread 主动回传主控，并核对工具成功。若消息失败，本线程最终答复明确失败，不假称送达。
