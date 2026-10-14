# 本地构建与验证

项目代码：C:/Projects/Jiii/app。仅进程内配置工具路径，不修改全局环境。

- Flutter：C:/Projects/Jiii/.tools/flutter，3.47.7 / Dart 3.13.5。
- JDK 21：C:/Program Files/Android/openjdk/jdk-21.0.8。
- Android SDK：C:/Users/mio/AppData/Local/Android/Sdk。
- Kotlin：C:/Tool/Android/kotlinc/kotlinc（可运行纯规则验证）。

当前Flutter本地 DependencyVersionChecker 的最低要求为AGP 8.11.1与KGP 2.2.20；产品settings.gradle按最低要求调整，保留原Gradle 8.14.2。完整构建结果仍需实际执行。

V1b首次完整构建发生JVM native memory分配失败，崩溃日志保留于app/android/hs_err_pid596.log。为适应该机共享开发环境，本项目Gradle堆限制为1536MB、metaspace512MB、2个处理器/worker，禁用并行并让Kotlin使用进程内编译；不终止其他项目进程。verify.ps1将既有无凭据HTTP(S)代理传给本次Java进程，不改全局代理。Flutter自动添加builtInKotlin/newDsl两项关闭标记，保留以兼容已有Groovy项目。

V1c仍出现native malloc失败，hs_err_pid34468.log明确堆处于前4GB（Unscaled Compressed Oops）并建议提高HeapBaseMinAddress；读取当前系统仍有约8.6GB空闲物理内存。因此进一步将本项目JVM堆基址设为8GB、初始堆256MB，验证地址布局假设；尚不能声称此修正已通过构建。

从仓库根目录执行：

```powershell
pwsh -NoProfile -File scripts/verify.ps1 -Task Dependencies
pwsh -NoProfile -File scripts/verify.ps1 -Task Analyze
pwsh -NoProfile -File scripts/verify.ps1 -Task Test
pwsh -NoProfile -File scripts/verify.ps1 -Task NativeTest
pwsh -NoProfile -File scripts/verify.ps1 -Task Build
```

Dependencies 已实际解析成功；其余结果以 STATUS 和交接卡为准。第一次构建可能需要下载Flutter Android引擎、Gradle和NDK等公开依赖；下载失败不等于源码失败。

debug包后缀为 `.jiii.debug`，避免覆盖原Mindful正式版或普通debug版；使用Android本地debug签名，不读取外部release密钥环境变量。未设置任何产品云模型凭证。

模块分析/测试结果只证明对应范围；APK构建只证明可打包，实际权限、后台、通知和机型行为须另行验收。
