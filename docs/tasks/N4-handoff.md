# N4 草案原子确认交接

- taskId: N4
- status: completed（允许路径内的实现与本地模块验证完成；独立代理复核、整合及设备验收未执行）
- worktree: `C:/Users/mio/.codex/worktrees/b042/Jiii`
- 执行会话: `01a13bae-732b-7571-8e6b-38e4f0e3af76`
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- 起点实采 HEAD: `2fbbbe99938472f88d9aa192021546d70fd5a1e2`，起点工作树 clean
- implementationCommit: `1f7c1ad32532767f43d3b15da3ed95053d28211d`
- 卡写入前真实 HEAD: `1f7c1ad32532767f43d3b15da3ed95053d28211d`
- 最终 HEAD: 本卡独立提交的 SHA，提交后用 `git rev-parse HEAD` 采集并在主动回传中给出；不以 implementationCommit 冒称含卡最终 HEAD
- stoppedWriting=true（本卡提交后不再写入）

## 实现

- `SupervisionDraft.kt` 严格解析完整参数：只允许 operationId/baseRules/rules；两组规则必须含全部八字段、无未知字段，沿用 M1 类型/标题 trim/时间/包名/冷却与 ID 唯一约束。operationId 与新增 ID 为完整 UUID，新增 1..10 条且 enabled=false；既有 baseRules 允许原 M1 非 UUID ID。
- `SupervisionStore.commitDraft` 重新验证并复制 typed 请求，在同一 PROCESS_LOCK 下先核独立 `draftOperations` 的完整规范化参数，再按 Rule data class 全字段与列表顺序做最终 CAS。成功重试先于 CAS，同 ID 异参 operation_conflict；基线不同 stale_draft；现有 ID 冲突/总数超过 50 invalid_argument。
- 一次同步 preferences editor/commit 写 `rules`、`state`、`draftOperations`，不调用 saveRules/readRulesLocked 导致先行写。草案日志独立于 feedbackOperations，最新在前，保留 100 个完整请求；保留窗口外不保证重试幂等。
- 既有规则版本、taskSent、lastAlert、completed、suppressedUntilMs 保持；旧无版本状态的迁移同属这一次事务。全局 enabled、events、feedback/feedbackOperations、observations 不被草案提交改动。新增规则分配新版本，completed/taskSent=false；不启动服务。
- Bridge 新增 commitDraft，成功返回既有完整 Snapshot；DraftException 显式映射 stale_draft/operation_conflict，存储异常 storage_error，参数异常 invalid_argument。不改 Flutter、入口、协议、Gradle 或主控树。
- 草案路径遇到无法解析的持久化 rules/state/draftOperations 报 storage_error，避免覆盖为默认空数据。

## 实际验证

普通无模型命令（未调用外部 AI/API、未使用昂贵测试 lead）：

```powershell
pwsh.exe -NoLogo -NoProfile -NonInteractive -File artifacts/N4/verify-native.ps1
```

- PASS：Kotlin 2.2.20 K2JVMCompiler + JDK21，编译全部 supervision 8 个源文件及本树 AppConstants；真实 Android36/core/Flutter 缓存符号。仅生成 notification drawable 的 R 编译 stub，位于 ignored artifacts/N4。已有三个 deprecated 警告，非本次新增 API。
- PASS：全部 6 个测试类编译，`-Xfriend-paths` 指向本树 main 编译产物。
- PASS：JUnit4.13.2，真实 org.json:20180813 在 android.jar 前、内存 SharedPreferences fake；**55 tests、0 failures，0.981s**，原有38 + N4新增17。
- PASS：git diff --check；实现提交仅4个允许 Kotlin/main/test 文件。
- 测试涵盖：完整/非法字段与类型、UUID/停用/数量/重复ID、每个 CAS 字段与顺序/删除/追加、状态与旧版本迁移单 commit 保持、重试先于 CAS、完整参数冲突、100条日志与窗口淘汰、无内存发布失败、发布后失败/异常后重试不假成功、重试保留期间反馈与 enabled 更新、损坏数据拒绝、不同请求并发 CAS 单赢家、同请求16调用只一次事务。
- 首轮/次轮各55 tests、1 failure（均同一日志内容断言）：首轮误比较 JSON 字符串字段顺序；次轮 JSONObject.similar 又受序列化前 Long 与解析后 Integer 的运行时类型影响。修复断言为预期也完成 JSON round-trip 后结构比较，第三轮通过。两轮失败日志保留，不标成产品代码故障或全部首跑通过。
- 实际证据（ignored）：`artifacts/N4/verify-native.ps1`、`R.java`、`compile-main.log`、`compile-main-first.log`、`junit-first.log`、`junit-second.log`、`junit.log`、classes/test-classes/rstub。无诊断崩溃或资源阻塞。

## SharedPreferences 失败与重试边界

- commit 返回 false 或抛异常一律 storage_error，不返回成功。Android 可能已把此次三个键发布到进程内存；不承诺失败即回滚，也不声称物理磁盘已持久化。
- 进程共享 WeakHashMap 按 prefs 实例保留 pending 标记。同参数重试若在内存看到该成功日志但仍 pending，重新同步 commit **当前** rules/state/日志，保留期间其他合法更新，成功后才清 pending；再次失败继续报错，不重复追加。内存未发布的失败可依原 CAS 完整重做。测试覆盖两种 fake 行为和 commit 发布后抛异常。
- pending 是进程内状态，不是跨进程 journal。真实 Android 同一 preferences 文件通常复用实例；异常自定义包装器隔离实例不在本次保证内。进程被杀/OS重启后以实际磁盘内容为准；规则和日志来自同一事务，但真实物理磁盘失败、崩溃一致性与进程重启没有执行验证。不得把新 Store 实例 over same fake prefs 称为真实进程重启。
- 成功返回 Snapshot 可能包含并发操作后当前状态（沿用既有 Bridge 查询），并不保证固定提交时刻快照。

## 独立验证调用失败与未完成项

- 实际尝试 `spawn_agent(model="devin/swe-2", reasoning_effort="high", fork_turns="none")`，子代理 `/root/n4_verify` 在执行前失败：`This subagent's task was sealed by the server that answered its lead (codex) ... devin/swe-2 can't`，类型 invalid_request_error。**仅证明这次 sealed spawn 路径失败，不表示 devin/swe-2 不可用。** 子代理未产生写入/测试结果。
- 已立刻主动通知主控，发送工具成功。主控随后要求不查/启 CLI、不改全局/v1、不新开子代理、不启昂贵验证 lead；独立复核交由已有免费线程。后续严格遵守。本轮**独立代理验证未执行**，以上结果为 N4 自身运行普通命令。
- NOT RUN：Gradle/AGP `testDebugUnitTest`、完整 APK、真实 MethodChannel 调用/Activity生命周期、Android真实 SharedPreferences 物理磁盘与进程/OS重启、Flutter整合、设备、服务、真实外部AI与密钥。
- 接线需求：主控集成实现后，原 U4 AiPolicyApi 已用相同 channel/method/完整 Rule map；需主控独立核对、接产品入口并由免费线程整合验证。不得以此次纯 JVM 测试宣称 AI 产品或 Android 运行验收完成。

## 临时状态与恢复

- 仅本树 ignored artifacts/N4 编译脚本、日志与产物；只读其他 worker 的 core classes.jar 和全局缓存，未写其他树。
- 无全局配置/权限变更，无设备/服务操作，无进程清理，无账号/凭证读取，无付费/真实AI/公开部署/推送；无需恢复设备或权限。
- 实现与本卡分别本地提交，卡提交后读回、采真实最终 HEAD、确认工作树 clean，并向主控主动回传一次收尾结果。
