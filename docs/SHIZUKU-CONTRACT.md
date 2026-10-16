# Shizuku 首版接入（主控冻结）

用户原始授权已核对副Agent线程01a144bf-607d-77e3-afba-af93a265bf02中的userMessage：直接对接Shizuku，不做可行性实验；维持Mindful骨架，重构先HTML讨论；参考OpenMinis先研究沙箱和权限。主控负责共享接线，最多两个执行者。

首版直接使用官方RikkaApps/Shizuku-API，固定`dev.rikka.shizuku:api:13.1.5`和`provider:13.1.5`（官方README最新变更节，GitHub latest release标签停在12，不能按标签误降版）。不拷OpenMinis实现，不引任意shell工具/后台AI/自动授予权限。用户显式按钮才请求Shizuku授权或修改本应用权限。既有监督规则/开关不自动改变。

## 通道

`jiii.shizuku.v1`，主控注册`ShizukuBridge(activity)`，实现MethodCallHandler与`close()`，清理listener/executor/连接与未完成result，所有result只回一次，主线程UI不得同步等待shell。

- `getSnapshot`：null或空Map。
- `requestPermission`：null或空Map。仅明确用户操作请求，拒绝/不再询问/超时返回真实状态，不循环弹窗。
- `grantPermission`：精确`{capability:String}`，仅允许`notifications`/`usageAccess`/`overlay`/`exactAlarms`；只作用本安装包，不接受包名/uid/命令/脚本/任意参数。
- 未知方法notImplemented，非法参数invalid_argument，其他安全固定错误`unavailable/permission_required/busy/timeout/operation_failed`，不回显命令输出或设备敏感信息。

snapshot精确字段：`schemaVersion:1, state:String, binderAlive:bool, permissionGranted:bool, managerInstalled:bool, backendUid:int?, backendVersion:int?, permissions:Map`。state=`notInstalled/notRunning/permissionRequired/ready/unsupported/error`；binder优先，不要求官方manager包存在才允许Sui等真实binder。Android权限Map四项，每项精确`{supported:bool,granted:bool?}`，未知必须null，不能假成功。ready必须存活、版本支持且Shizuku授权已给；Shell UID2000与root UID0分别展示，不承诺与root等价。

S1核官方源码后明确最低服务版本13，以使用可信Context构造UserService。低于13为unsupported，不以版本11以上就冒称本实现可执行。主控启用BuildConfig生成，安装包身份由BuildConfig与真实Context/UID交叉校验。

get/request返回snapshot。grant返回`{capability,outcome,snapshot}`，outcome=`alreadyGranted/granted/unconfirmed/unsupported/unavailable/failed`。执行后重新查询Android实际权限，不能以进程exit0冒称权限已生效；binder重连/死亡与延迟回调不得把旧结果发布成当前成功。

## 受限执行

官方UserService + 自有AIDL完成固定操作，不用已弃用newProcess反射。UserService非daemon；仅绑定期间存在，关闭销毁，官方destroy transaction按示例正确实现。服务端固定四项操作，再验证capability，不接受目标包参数；目标包由可信客户端package Context/构建身份确定，不能从请求提供。ProcessBuilder显式数组，不用sh -c。运行超时及stdout/stderr排空上限固定，禁止阻塞binder主线程/无限输出或留下子进程。

固定操作仅本包：notifications→Android33+ `pm grant <self> android.permission.POST_NOTIFICATIONS`；usageAccess/overlay/exactAlarms→`appops set <self> GET_USAGE_STATS|SYSTEM_ALERT_WINDOW|SCHEDULE_EXACT_ALARM allow`。用户范围按本安装包真实user处理，未知时拒绝操作，不作用其他user/应用。不同版本不支持则unsupported；OEM拒绝或未确认则失败/未确认，提供常规设置入口，绝不宣传解锁vivo厂商自启动管理。Shizuku重启后需用户重新启动（非root运行），已有BOOT_COMPLETED逻辑保留，不承诺Shizuku解决重启常驻。

## 接线所有权与展示

原生执行者仅新`shizuku/**` Kotlin、自有AIDL/test；主控单写Gradle依赖+aidl=true、Manifest官方provider（`${applicationId}.shizuku`、INTERACT_ACROSS_USERS_FULL保护、无额外进程）/MainActivity/Flutter新功能页/既有入口。R8保留UserService构造身份由原生执行者提供必要规则片段，主控加。

中文功能页说明权限用途、真实运行/授权/当前权限、可选授权及每项显式操作；不提供批量默认授权/任意命令。不重排Mindful导航，不先做终端Agent前端重构。HTML仅讨论原型，模拟数据显式标注，不混作实际状态。

真机用户数据不得因测试变更；本轮先只读，新增包安装/显式授权交互后另按受控任务执行。编译/回归用免费devin/swe-2，模块通过不等于真机Shizuku授权或权限授予通过。不得推送仓库或增加多份release。
