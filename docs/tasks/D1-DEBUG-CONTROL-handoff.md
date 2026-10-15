# D1-DEBUG-CONTROL 交接

status=completed

此状态仅指限定原生实现包交付。独立审查、JUnit 运行、Gradle/APK 集成及隔离设备验收均待主控，不代表产品验收通过。

## 身份与提交

- 主控 threadId：`01a13916-2d49-7073-9078-6fd144498681`。
- 执行会话：`01a13f51-5606-7481-a427-a3def58420f4`。
- worktree：`C:/Users/mio/.codex/worktrees/daf7/Jiii`。
- 起点：`581fb4a80dfac58f4f80d79359875d70697a5bb0`，开工时 tracked/untracked 工作状态干净。
- implementationCommit（最终实现修订）：`33919530ee4fea2003a3a3f82b2869c1f0fcd33e`。
- implementationCommits：`61e7eac511a1d4811772764d5ab9b570bbbc7080`（完整实现）、`33919530ee4fea2003a3a3f82b2869c1f0fcd33e`（主控预审要求的 debug 入口白名单与关联字段边界）。两项都需收取。
- 首次卡提交 `4bf50d378fed8f868f6f8968b48eaa654038ecbf` 后，收到主控预审修订授权，已恢复限定写入并完成修订；本卡覆盖首次卡的提交身份和停写状态。
- HEADAtCardWrite：`33919530ee4fea2003a3a3f82b2869c1f0fcd33e`，是更新本卡前的真实 HEAD，不能冒称包含本卡更新的最终 HEAD。
- 本卡随后单独提交；最终交付 HEAD 为该交接提交，由 `git rev-parse HEAD` 实取并主动回传主控，避免本卡自引用提交哈希。
- 实现按派单模型 `gpt-6.1-sol/high` 完成。没有启动其他模型、验证 lead 或子代理；普通无模型 Kotlin 编译不产生模型 API 请求。

## 实现

只提交下列实现/测试允许路径，另加本交接卡：

- `app/android/app/src/debug/AndroidManifest.xml`：debug-only provider，authority `${applicationId}.debugcontrol`；exported，DUMP/readPermission/writePermission，禁止 URI grant。
- `app/android/app/src/debug/java/com/mindful/android/supervision/DebugControlProvider.kt`：onCreate/call 都校验 FLAG_DEBUGGABLE；call 显式 enforceCallingPermission(DUMP)，然后才解析请求。非 execute、extras、query/insert/update/delete/bulkInsert/applyBatch/openFile 均不提供数据操作。
- `app/android/app/src/debug/java/com/mindful/android/supervision/DebugControlProtocol.kt`：标准 base64、严格 UTF-8/JSON、重复键/未知顶层字段拒绝、类型保持、最大嵌套深度 32。requestId/command 均要求 1..80 个 UTF-16 字符、非全空白、无 ISO 控制字符；无效关联字段不反射到响应。解码后请求上限 65536 字节，编码输入上限 87384 字符；小数/指数数值不会转为整型交给现有解析器。
- `app/android/app/src/debug/java/com/mindful/android/supervision/DebugControlAiConfig.kt`：固定 files/ai_policy_config.json，只有 fullEndpointUrl/model；set 校验 HTTPS/host/无 userinfo/fragment/非空 model，AtomicFile + 显式 fd.sync + 读回比对，写前校验配置大小。get 拒绝未知字段/错误类型/不合法已配置端点，文件缺失或两字段均空时返回未配置状态。没有 API key 字段。
- `app/android/app/src/test/java/com/mindful/android/debugcontrol/DebugControlProtocolTest.kt`：六个针对性 JUnit 方法，源码编译通过，尚未运行。

支持 snapshot、apps、saveRules、feedback、commitDraft、setEnabled、aiConfig.get、aiConfig.set。saveRules 复用 SupervisionRules.parseRules/store；反馈与草案直接复用各自 parser/store，保留原有版本、幂等和 CAS。监督 prefs 未直接写入。snapshot 字段与现有 Bridge 一致，包括规则/事件/反馈/观察、权限、提醒频道与真实 serviceRunning；沿用现有 Store 的读取迁移/到期处理，不虚构观察。

setEnabled 仅检查权限，不授予权限。权限缺失执行停用并报固定错误；同步 startForegroundService/startService 被系统拒绝或返回空时停用、清观察、取消提醒并报 service_start_failed。启动调用被接受仅表示启动请求已发出，响应仍返回真实 serviceRunning；服务异步初始化失败沿用现有服务自己的停用/错误状态。

所有参数通过顶层及对应命令白名单/现有原生严格 parser 后才写入。feedback 在 debug 入口另外检查必填 operationId/ruleId/ruleVersion/action、可选 minutes 的完整字段集合；commitDraft 另外检查恰好 operationId/baseRules/rules，之后才调用共享 parser。未知字段（包括 apiKey）不能依靠共享 parser 的未来行为才被拒绝。异常不回传 payload、密钥、路径或异常 message。返回 result_b64，错误 code/message 仅固定白名单字符串；解析前无法取得合法 requestId 时回传 null。requestId 仅关联，不作为幂等键。

响应 JSON UTF-8 上限 262144 字节（256 KiB），超过则完整替换为 response_too_large 错误，不截断 snapshot/apps。写操作先由现有 Store 落盘，随后生成快照；若此时快照超限或读取失败，不能据错误假定写操作未发生，应另查 snapshot 或沿用 feedback/draft operationId 重试。普通 saveRules/setEnabled 不增加幂等承诺。

apps 返回去重、按 packageName 排序的 launchable 列表，每项仅 `{packageName,name}`；没有图标或自动上传。AI 配置没有网络探测，页面已打开时需退出重进载入。

## 实际验证

1. 完整读取任务协议、CONTRACT/M3-CONTRACT、Bridge/Rules/Draft/Store，核对使用方式。读取本机 path_provider_android 2.2.17 的 PathProviderPlugin，application support 实际调用 PathUtils.getFilesDir(context)，与 filesDir 对齐。
2. 最终源码定向 Kotlin 编译通过（exit 0）：

   `pwsh.exe -NoLogo -NoProfile -NonInteractive -File app/build/d1-compile/compile.ps1`

   使用已有 Kotlin 2.2.20、Android 36 android.jar、AndroidX Core 1.16.0、Flutter engine flutter.jar、JUnit 4.13.2、真实 org.json 20180813 和本地 JDK 25，目标 JVM 17。编译输入为本树全部现有 supervision Kotlin、新增 debug Kotlin、新增测试源码；仅 aapt 生成的 `R.drawable.ic_mindful_notification` 使用编译符号替身。没有运行代码、测试或 aapt/Gradle，因此不是 APK/Manifest 合并/运行验证。

   编译有既有 Bridge/Service 和等价 debug 权限读取的 deprecated API 警告，以及 Kotlin 编译器在 JDK 25 上的 Unsafe 警告；无编译错误。
3. `git diff --cached --check` 通过；初次实现为 5 个允许文件、673 行新增，预审修订为其中 3 个文件、14 行新增。最终修订源码重新定向编译 exit 0；修订提交后工作状态干净。没有把编译通过写成测试运行通过。

本地 ignored 编译材料保留在 `C:/Users/mio/.codex/worktrees/daf7/Jiii/app/build/d1-compile/`：compile.ps1、ResourceSymbols.kt、compile.log、classes/ 和从缓存 AAR 提取的 androidx-core.jar。最终 compile.log 对应最终实现源码。它们未提交，不是宿主控制脚本，不改全局配置。不需要 offline pub/Gradle/local.properties 准备。

## 未验证与接线

- 六个 JUnit 方法全部 notRun：严格 JSON/UTF-8/字节限额/Unicode/整数精度、原生规则类型/未知字段、反馈 null minutes、草案 enabled、配置端点/密钥字段反例。由主控显式免费 devin/swe-2 运行。目标为 debug variant；普通 src/test 引用了 debug-only 类，不能宣称 release/profile 的测试源集可编译，不改 Gradle。若需要 variant 迁移由主控决定。
- Gradle testDebugUnitTest、Manifest merge、APK/debug/release 变体构建均 notRun；主控集成后执行。
- DUMP 对普通调用方拒绝、非 debuggable 拒绝、真实 content call/base64 响应、snapshot/Flutter 对齐、apps、反馈/草案持久化与 CAS、响应超限、缺权限/系统拒绝 FGS 回滚、进程重启、AI 文件原子落盘与 Flutter 重载均待隔离设备/存储反例验收。
- AtomicFile 同步失败/磁盘故障/进程崩溃未实测；不声称物理持久化或崩溃一致性已验收。与 Flutter 同时保存配置是各自原子 rename 后的最后写者生效，不提供跨运行时 CAS 或页面实时同步。
- 无 Activity/MainActivity/Flutter/Gradle/main/release/shared/宿主控制脚本改动。provider 由 debug Manifest 自动接入；主控需收取并对接 D2 主机脚本，再独立审查及免费验证。没有主树集成、推送或公开发布。

## 临时状态与副作用

- 未使用 adb，未操作或启动任何设备/AVD，未安装、卸载、清数据、授予权限、启动服务或修改应用文件/prefs。没有读取 adbkey 或其他凭证。
- 未联网调用 AI，未登录/付费/修改全局配置，未停止其他进程，未删除工作树或改写历史。
- 本树仅保留上述 ignored 编译输出；无需恢复权限、服务或设备状态。无已知实现阻塞；待独立验证。

stoppedWriting=true

交接卡提交后本会话停止工作树写入，读回本卡与最终真实 HEAD 后向主控主动回传一次；送达结果由工具返回确认。
