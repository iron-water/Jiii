# S1 Shizuku 原生直接接入

难度high，实现模型gpt-6.1-sol/high；验证另交免费devin/swe-2/high，不用贵模型跑测试lead。先读AGENTS/SHIZUKU-CONTRACT/PLAN/STATUS。完整实现而非可行性研究，官方API13.1.5与UserService，状态/权限显式调用/四个self-only受限操作按冻结协议。

允许仅新`app/android/app/src/main/java/com/mindful/android/shizuku/**`、`app/android/app/src/main/aidl/com/mindful/android/shizuku/**`、对应新test目录及自己的`docs/tasks/S1-SHIZUKU-NATIVE-handoff.md`和ignored证据。不能改Gradle/Manifest/MainActivity/现有监督/Flutter/依赖/共享文档；主控接线。可查官方GitHub API源码与demo，不复制OpenMinisGPL3实现。需要变更共享契约先回主控，不自行漂移。

主控将启aidl、增加官方依赖和provider、注册`ShizukuBridge(activity)`及close。交付时给AIDL生成类路径、必要R8保留片段和实际API依据。状态支持binder生命周期、拒绝/不再询问、权限queryunknown；异步单次回调、busy/timeout、binder代次失效、取消/关闭/服务解绑，不执行任意用户shell、无后台自主授予权限。Android权限读回才返回granted，结果不明留unconfirmed。

编写有价值的纯policy/白名单/身份/超时状态测试源码，不跑JUnit/Gradle/model测试/设备/手机权限或安装，本会话仅实现与静态diff。所有执行验证后派免费模型；可以用官方原始源码阅读确认API签名，标明编译尚未验证。终端脚本login:false，必要先读安全调用技能。

独立受管树/起点由派单补入。提交实现+原位交接卡，不删除重写，不stage他人文件。卡记录实际HEAD/允许改动/测试源码与实际notRun区别/副作用/接线/未验证/stoppedWriting=true；提交读回后只读核对，主动send_message_to_thread主控并确认成功。无论失败阻塞partial均交接，不默停。禁push/历史改写/清树/凭据/设备操作。

主控threadId=01a13916-2d49-7073-9078-6fd144498681。
授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
