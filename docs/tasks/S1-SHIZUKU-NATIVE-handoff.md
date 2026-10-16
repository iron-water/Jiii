# S1-SHIZUKU-NATIVE 交接

- status=completed（implementation_only / module_ready；编译与执行验证全部 notRun，不是产品验收）
- worktree=`C:/Users/mio/.codex/worktrees/shizuku-native/Jiii`，未写主树或旧 D4/N10 树。
- base=`e0c5ac4d84b943672610efdb152cf19db13eb57d`。
- 实现 HEAD=`5eb3f1982d47b10042ac27902eabf5cdfb7853bf`。本卡单独提交，卡提交后的完整最终 HEAD 通过主动回传提供，可由本路径的最新 git log 读取。
- 主控 threadId=`01a13916-2d49-7073-9078-6fd144498681`。
- stoppedWriting=true（本卡提交读回后只读核对与主动回传，不继续实现）。

## 交付与允许路径

实现提交仅新增 14 文件（1114 行）：

- `app/android/app/src/main/java/com/mindful/android/shizuku/**`：9 Kotlin 文件。桥接、快照/权限读取、固定能力策略、请求代次门禁、单次服务准入、UserService、连接生命周期、受限进程执行。
- `app/android/app/src/main/aidl/com/mindful/android/shizuku/**`：2 AIDL 文件。
- `app/android/app/src/test/java/com/mindful/android/shizuku/**`：3 纯逻辑测试源码文件，25 个 `@Test` 方法，**0 执行**。
- 本卡；ignored `artifacts/S1-SHIZUKU-NATIVE/**` 保存官方原始源码及实现说明，不进入 Git。

未改 Gradle/Manifest/MainActivity/Flutter/已有监督/依赖/共享文档/AGENTS。主控已回告共享接线与 backend>=13 契约补充由其负责。

## 原生行为

`com.mindful.android.shizuku.ShizukuBridge(Activity)` 实现 `MethodChannel.MethodCallHandler` 和 `close()`，通道 `jiii.shizuku.v1`，主控注册。

| 方法 | 参数与结果 |
| --- | --- |
| getSnapshot | null 或空 Map；返回冻结字段 snapshot |
| requestPermission | null 或空 Map；用户显式调用且 Activity LifecycleOwner 为 RESUMED 才允许请求；结果重查 snapshot |
| grantPermission | 精确 `{capability:String}`，仅四项；返回 `{capability,outcome,snapshot}` |

未知方法 notImplemented；非法参数 invalid_argument；固定安全错误 unavailable/permission_required/busy/timeout/operation_failed。无命令、原始输出或异常详情回显。

Snapshot 精确字段：schemaVersion/state/binderAlive/permissionGranted/managerInstalled/backendUid/backendVersion/permissions。权限四项每项仅 supported/granted；查询异常返回 granted=null。没有可见 manager 但有真实 Sui binder 时，仍按 binder/版本/授权决定 ready。保留 backendUid=0/2000 的区别。

- **SDK 支持**：notifications>=33、usageAccess>=21、overlay>=23、exactAlarms>=31；不支持时不生成命令。backend<13 为 unsupported，因为可信 Context 构造器自 v13 可用。
- **真实读回**：通知运行时权限并通知总开关、AppOps GET_USAGE_STATS（MODE_DEFAULT 检查本包静态权限；未知模式 null）、Settings.canDrawOverlays、AlarmManager.canScheduleExactAlarms。无使用记录不推测未授权。
- **结果语义**：原权限为 true → alreadyGranted；执行后实际读回 true 才 granted；退出 0 但 false/null → unconfirmed；其他失败且未读到授予 → failed；支持性/后端不可用分别返回 unsupported/unavailable。状态查询失败保留未知，不伪造成功。
- **无自动行为**：构造、getSnapshot、Binder 恢复均不请求授权或授予 Android 权限；不改监督规则/开关，不添加网络/AI/开机自动授权。

## 身份与执行边界

`ShizukuPermissionService(Context)` 仅使用官方 UserService(Context)，没有无参 fallback。身份由 `BuildConfig.APPLICATION_ID`、Context.packageName、Context.applicationInfo.packageName/uid 交叉确认。UID 必须为普通应用身份，userId 由安装 UID 提取；未知身份直接拒绝，不退回 user 0。

每次 grant 的独立非 daemon 服务 tag 包含安装 UID 与随机 session UUID，防止官方默认 tag 跨 user 共用；服务端校验 Binder.getCallingUid 必须精确等于该安装 UID，服务进程 UID 必须为 0 或 2000。相同 appId 但不同 user 的调用也拒绝。

服务不接受包名/user/uid/命令参数，仅 capability、规范 UUID 操作 ID、单调时钟截止时间与回调。服务端再次校验四项白名单，并自行构造固定数组：

```
/system/bin/pm grant --user <trusted user> <trusted self> android.permission.POST_NOTIFICATIONS
/system/bin/appops set --user <trusted user> <trusted self> GET_USAGE_STATS allow
/system/bin/appops set --user <trusted user> <trusted self> SYSTEM_ALERT_WINDOW allow
/system/bin/appops set --user <trusted user> <trusted self> SCHEDULE_EXACT_ALARM allow
```

使用 ProcessBuilder 数组，不使用 sh -c、newProcess、反射或 OpenMinis 代码。命令在专用工作线程；stdout/stderr 分别排空并丢弃，单流上限 64KiB，超限取消；单命令最多 6 秒（同时受请求剩余时间限制）。取消与创建进程共用锁；finally 销毁本次子进程、关闭管道、有限收尾，不调用无期限 waitFor。客户端回调 Binder 死亡也取消当前工作。

服务一次绑定最多准入一个操作，包含取消早于异步 grant 到达的情况；重复/过期/超远截止时间被拒绝。官方 destroy AIDL id=16777114（wire transaction=16777115），执行取消、executor shutdownNow 后仅退出该 UserService 进程。daemon(false) 保留官方非 daemon 生命周期。

## 异步/关闭

- 所有结果在主线程单次交付；query/API IPC 在有界工作线程，不同步等待 shell。
- snapshot 10 秒、requestPermission 45 秒、grantPermission 20 秒。请求忙时拒绝；终止后旧回调不能完成新请求。
- token 包含代次、序号、deadline；Binder death/received、close、超时使旧 token 失效。完成前再次核对实际 Binder 身份和存活状态。
- Shizuku request code 跨 Activity 实例递增；拒绝的结果重查、不循环弹窗。官方 rationale=true 按“不再询问”处理，不再次调用 requestPermission。
- close 注销三类 listener、取消 pending Result/任务/定时器，异步取消并通过官方 unbindUserService(remove=true) 销毁服务，再 remove=false 清连接回调；停止接收 executor 新工作。
- cleanup 进行中新的 grant 返回 busy，避免清理积压。旧连接 args 唯一，不销毁后来的操作服务。停止时释放捕获 Activity/Result 的闭包；后端已死时官方连接死亡清理与 best-effort unbind 接管，不反射访问 API 内部缓存。

## 主控接线（本任务未改共享文件）

1. 官方 `dev.rikka.shizuku:api:13.1.5` / `provider:13.1.5`，Gradle `buildFeatures { aidl true; buildConfig true }`。主控已回告准备。
2. 官方 provider：rikka.shizuku.ShizukuProvider，`${applicationId}.shizuku`，INTERACT_ACROSS_USERS_FULL 保护、无额外进程。为 managerInstalled 的包可见性，建议只加 `<queries><package android:name="moe.shizuku.privileged.api" /></queries>`，不申请全包查询。
3. MainActivity 创建 `ShizukuBridge(this)`，在 `jiii.shizuku.v1` 设置 handler；Activity/engine 释放时先 bridge.close()，再清 handler。实际 MainActivity 为 FlutterFragmentActivity，具备 LifecycleOwner；必须在 RESUMED 后触发显式授权。
4. 生成类全名（**尚未执行 AIDL 生成**）：`com.mindful.android.shizuku.IShizukuPermissionService` / `.Stub`；`com.mindful.android.shizuku.IShizukuGrantCallback` / `.Stub`。对应 AIDL 文件在允许目录；具体 generated 输出根由 Gradle variant 决定。
5. R8 必要保留片段，由主控加：

```proguard
# Official Shizuku reflects the public Context constructor and class name.
-keep class com.mindful.android.shizuku.ShizukuPermissionService { *; }
```

不需要新增 Android manifest service。不能让 R8 删除或重命名 UserService 的公共 Context 构造器。

## 官方 API 依据（已实际读取）

通过已认证 gh CLI 读取 `RikkaApps/Shizuku-API` 固定 commit `a27f6e4151ba7b39965ca47edb2bf0aeed7102e5`；官方原文缓存位于 artifacts/S1-SHIZUKU-NATIVE：

- [README](https://github.com/RikkaApps/Shizuku-API/blob/a27f6e4151ba7b39965ca47edb2bf0aeed7102e5/README.md)：13.1.5 版本、官方依赖/provider、Sui 自动初始化、拒绝不再询问、UID 0/2000。
- [Shizuku.java](https://github.com/RikkaApps/Shizuku-API/blob/a27f6e4151ba7b39965ca47edb2bf0aeed7102e5/api/src/main/java/rikka/shizuku/Shizuku.java)：listener Handler 重载、getBinder/getUid/getVersion、权限方法、UserServiceArgs/daemon/tag、bind/unbind。实际调用均来自这些公开签名，没有编造 API。
- [官方 UserService](https://github.com/RikkaApps/Shizuku-API/blob/a27f6e4151ba7b39965ca47edb2bf0aeed7102e5/demo/src/main/java/rikka/shizuku/demo/service/UserService.java) / [AIDL](https://github.com/RikkaApps/Shizuku-API/blob/a27f6e4151ba7b39965ca47edb2bf0aeed7102e5/demo/src/main/aidl/rikka/shizuku/demo/IUserService.aidl)：Context 构造器与 destroy transaction。
- [官方 bootstrap](https://github.com/RikkaApps/Shizuku-API/blob/a27f6e4151ba7b39965ca47edb2bf0aeed7102e5/server-shared/src/main/java/rikka/shizuku/server/UserService.java)：按安装 uid/user 创建 package Context，并通过 Context 构造器实例化服务。

## 实际检查与 notRun

实际仅源码阅读、官方签名阅读、人工静态审阅、路径/暂存差异检查；实现提交前 `git diff --cached --check` exit=0。不把这些当编译通过。

测试源码：ShizukuPolicyTest **14**、ShizukuOperationGateTest **6**、ShizukuServiceAdmissionTest **5**，共 **25 authored / 0 executed**。涵盖注入/额外字段拒绝、可信身份与跨 user 拒绝、固定命令、版本边界、Sui、查询未知、exit0 非成功、单次完成/busy/超时边界/重连/关闭、取消先于 grant 与重放拒绝。

**notRun**：Kotlin/AIDL 编译、JUnit、Gradle/Flutter build/回归、R8/minified build、任何模型验证试跑、ADB/设备/AVD、真实 Shizuku/Sui 启动/授权/实际权限修改/副作用/OEM/多用户与进程清理验证。后续由主控安排显式免费 devin/swe-2 验证；本实现会话没有调用额外模型 API。

## 副作用与遗留

本会话只有允许路径源码/卡/ignored 证据写入、只读 Git/官方网络源码读取与本地提交；终端 login:false。无设备、权限、服务、安装、凭据或用户数据改动，无恢复操作需求。没有推送、历史改写或删除工作树。

待验：API/AIDL/Android 版本实际编译兼容；服务构造身份在真实安装 user/debug applicationId 的读回；ROM 命令支持、有限输出/超时/死亡清理行为；拒绝/不再询问与重连；真实 R8 构造器保留。Android 系统已接受的权限变更不能靠客户端超时撤销；代码取消自身命令并拒绝旧结果，不承诺系统侧回滚。没有 vivo 自启动解锁或重启常驻承诺。
