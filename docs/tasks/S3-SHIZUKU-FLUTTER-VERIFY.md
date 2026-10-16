# S3 Shizuku Flutter 接入验证

状态：未派出，因用户最新“前端不用管理线程管，立即停”撤回本任务的UI/导航测试与前端范围。已有前端文件交副Agent线程01a144bf-607d-77e3-afba-af93a265bf02接管。下面原任务书仅保留历史，不得按它启动前端工作；后端能力协议/原生验证另立任务。

难度medium，显式免费devin/swe-2/high。原生S1在独立树实现，本任务不等Android交付，仅验证主控新Flutter模块与导航功能入口，不能把Flutter替身当Shizuku真机验收。起点main e466d46及随后仅文档。

主控产品路径`app/lib/features/shizuku/**`，默认channel jiii.shizuku.v1；严格schema见SHIZUKU-CONTRACT。允许仅新增`app/test/features/shizuku/**`与自己`docs/tasks/S3-SHIZUKU-FLUTTER-VERIFY-handoff.md`/ignored artifacts/S3-SHIZUKU-FLUTTER-VERIFY；禁止改产品/现有测试/Gradle/依赖/锁文件。失败立即保留首份原始日志、报告具体反例，不擅修/削弱断言。

编写必要实际反例：畸形snapshot不得ready/空成功（含ready无binder/授权/合法uid/backend>=13），grant granted但实际权限false不能显示成功；channel精确参数；无自动授权/权限写；忙时重复点击保护；API换源后迟到读/操作不覆盖新源；离页迟到回调；grant unconfirmed与前台恢复读回真实权限的文案边界。UI完整未配置可用无Shizuku时显示实际不可用与系统设置入口，不显示模拟ready。测试不要只复述源码细节。

实际运行新增测试后一次全app/test回归和定向analyze（features/shizuku、对应tests、app_routes.dart、supervision_screen.dart）。Flutter绝对路径C:/Projects/Jiii/.tools/flutter/bin/flutter.bat，必要offline pub get --enforce-lockfile，只忽略产物。普通测试不调用模型API。无Gradle/APK/设备/ADB/权限/AI云调用；HTML不当生产UI或已视觉验证。

提交新测试和原位交接卡，只stage允许路径，核cached名单；卡记录实际source/finalHEAD/模型/命令/精确计数/失败与成功日志/未执行边界/副作用/stoppedWriting=true，读回主动回传主控确认成功，无论failed/blocked/partial均交接。主控threadId01a13916-2d49-7073-9078-6fd144498681。

授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
