# S4 Shizuku 原生整合验证

难度medium，显式免费devin/swe-2/high。依赖S1正式停写卡/回传/HEAD主控收取后才派；S3前端范围已撤回。本任务只原生验证与既有源码构建，不编写/修改前端、导航、原型或UI测试；用户未要求可行性实验，本次是实际实现后的编译验收。

先记录主树实际HEAD/已有差异，读AGENTS/SHIZUKU-CONTRACT/S1卡。只执行完整`:app:testDebugUnitTest`（旧144+新25为预期，以真实XML为准）并核debug/release mergedManifest官方ShizukuProvider authority/INTERACT_ACROSS_USERS_FULL/无另进程，AIDL/BuildConfig真实编译。新增官方API/provider13.1.5缓存缺失可从项目已配置官方Maven源正常下载，不改全局网络/仓库/版本，不自动升级依赖。

JDK21=C:/Program Files/Android/openjdk/jdk-21.0.8，SDK=C:/Users/mio/AppData/Local/Android/Sdk，Flutter=C:/Projects/Jiii/.tools/flutter；单Gradle worker，固定NDK属性使用与V28一致。普通构建不调用模型API。禁止设备/ADB/安装/权限/读取用户数据/模型trial/云AI/凭据/停止无关进程。首失败原始日志必须保留及时回传，不擅修产品/测试/依赖/前端；编译不过不继续APK。

允许仅ignored artifacts/S4-SHIZUKU-NATIVE-VERIFY/**和自己的docs/tasks/S4-SHIZUKU-NATIVE-VERIFY-handoff.md。不stage任何他人路径，原位写卡不删重写，提交前核cached名单。若主树前端正在变更/构建源无法冻结则立即报告，不覆盖或测试未归属的变更。主控会决定使用固定集成树。

成功/失败blockedpartial均卡写读提交，记录真实source/finalHEAD、命令、计数/XML、mergedManifest、实际依赖解析、未知/设备未验证、临时状态恢复/stoppedWriting=true，并主动回传主控确认工具成功。

主控threadId=01a13916-2d49-7073-9078-6fd144498681。
授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
