# N4-R1 测试 Android JSON 编译兼容修复

- taskId: N4-R1
- status: completed（限定测试修复及轻量验证完成；完整 Gradle 复验由主控免费线程执行）
- worktree: `C:/Users/mio/.codex/worktrees/b042/Jiii`
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- 起点实采 HEAD: `cc67f7cdea4522fe19b4c2ce0b1257dee72bafe8`，工作树 clean
- implementationCommit: `f1c99b20b79ff675a211aa5f0841c2719c68ef65`
- 卡写入前真实 HEAD: `f1c99b20b79ff675a211aa5f0841c2719c68ef65`
- 最终 HEAD: 本卡独立提交后实采 SHA，在主动回传中提供；不以实现提交冒称含卡最终 HEAD
- stoppedWriting=true（本卡提交后停止写入）

## 证据与修复

只读主控 `docs/tasks/V4-handoff.md` 和 `artifacts/V4/native-test.log`。日志确认为 `:app:compileDebugUnitTestKotlin FAILED`，原 `SupervisionDraftTest.kt:195:39 Unresolved reference 'similar'`。这是测试用了真实 org.json jar 才提供、Android stub 不提供的 API。此前 N4 的真实 JSON 优先轻量编译未覆盖 AGP 的符号优先级，不能替代 Android 编译通过。

本次只修改 `SupervisionDraftTest.kt`：新增递归 `jsonStructure`，仅通过 Android 提供的 JSONObject.keys/get 与 JSONArray.length/get，把对象转 Map、数组转 List；用 assertEquals 比较结构。对象键顺序无关，数组顺序和各字段值仍须一致。保留预期 JSON round-trip，避免 Long/Integer 的序列化前后类型差异。不直接以 JSON toString 比较，不删除测试、不修改产品逻辑。

## 实际验证

普通无模型命令，无验证模型 API 请求：

```powershell
pwsh.exe -NoLogo -NoProfile -NonInteractive -File artifacts/N4-R1/verify-tests.ps1
```

- PASS：K2JVMCompiler 2.2.20/JDK21，编译本树全部6个监督测试类；compile classpath 刻意将 Android36 android.jar 放在真实 JSON jar 前，覆盖本次失败的符号边界。复用此前本树未改变的 main 编译产物；编译 exit 0，有3个既有 nullable String 类型警告，没有 unresolved similar。
- PASS：运行 classpath 将真实 org.json:20180813 放在 Android stub 前，JUnit4.13.2 **55 tests、0 failures，1.024s**。测试数量与原 N4 相同。
- PASS：git diff --check；修复提交仅一个允许的测试文件，8新增/1删除。
- 本树 ignored 证据：`artifacts/N4-R1/verify-tests.ps1`、`compile-tests-android-first.log`、`junit.log`、`test-classes/`。

## 未验证、接线与临时状态

- NOT RUN：完整 Gradle/AGP testDebugUnitTest、APK、设备、物理磁盘、真实AI。没有派新代理或启动高价测试 lead；完整 Gradle 由主控已有免费线程复验，不能以此次轻量编译宣称 AGP 已通过。
- 接线需求：主控集成 `f1c99b20b79ff675a211aa5f0841c2719c68ef65` 后复验原生测试；无产品入口或协议接线变更。
- tracked 变更仅原测试路径与本卡；临时脚本/产物仅本树 ignored artifacts/N4-R1。主控树只读；未改产品、Gradle、全局配置/权限/服务，未构建APK、未动设备/凭证、未付费/推送。无需要恢复的设备或权限状态。
- 修复与卡分别本地提交；卡提交后读回、采最终 HEAD、确认 clean，再主动回传主控并检查发送成功。
