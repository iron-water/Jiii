# S10 无界面 Shizuku 只读状态

难度 medium，开发/验证均显式免费 devin/swe-2/high。独立工作树 shizuku-direct-status，起点1c4bae9；主树未跟踪Momentum文档不接触。不新增APK或设备操作。

实现debug源码集内com.mindful.android.shizuku.DebugShizukuStatus，提供read(context:Context):Map<String,Any?>，复用现有ShizukuSnapshotReader和冻结snapshot字段。仅只读，不持有Activity、不弹授权、不bind UserService、不改权限/规则/存储；后台有界查询，超时/异常返回固定安全错误供主控接线。避免反复创建泄漏线程，避免UI主线程等待、超时后旧结果发布和无界任务积压。若调用在主线程，明确拒绝，不偷偷阻塞。

共享入口DebugControlProvider/协议/CLI与文档由主控单写，执行者不改；给精确接线片段及失败码。允许新增debug shizuku模块、对应test源码、自己的交接卡及ignored artifacts/S10-SHIZUKU-DIRECT-STATUS。测试以实际行为为准，普通无模型Gradle命令可用，验证lead仍显式免费。首失败保留证据，不改他人路径/工具链/依赖，禁止ADB/安装/用户数据/凭据/网络AI/前端。

成功失败partial均提交允许路径并写读交接卡，真实HEAD主动回传，stoppedWriting=true，之后停写。主控threadId=01a13916-2d49-7073-9078-6fd144498681。

授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
