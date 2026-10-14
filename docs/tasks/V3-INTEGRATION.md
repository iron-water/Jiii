# V3-INTEGRATION M2b整合验证

执行：原U3验证会话devin/swe-2免费，主控最新main为起点，先实际读取HEAD；N3/U3已合并，候选未验收。只写artifacts/V3/**、artifacts/releases/Jiii-M2b-debug.apk及docs/tasks/V3-handoff.md；不得改产品源码/持久Gradle/全局/页面文件配置，不自行提交或操作设备，不停止非归属进程。

先分析与Flutter18项、引导2项；读当前物理与虚拟余量及已有日志。仅一个重型构建任务运行。Gradle显式JDK21，用命令级单worker、512m左右堆、SerialGC、TieredStopAtLevel=1等低资源参数；可在ignored临时init脚本限制Test子JVM堆192-256m/单fork，不改仓库配置。先NativeTest38项及XML，成功再Build整包，不重复已通过步骤。若当前系统提交余量不足，记录实际资源并blocked交接，禁止强跑、无限等待或静默扩大系统配置。

失败时保留首个真实错误及hs_err，区分配置/资源/编译/断言，必要一项有明确依据的调整后最多重试一次，仍失败就交接。不要把轻量38通过当Gradle通过；不要移除失败测试。普通构建不另起模型API。

成功包用新名字且记录完整SHA256、大小与源码输入，不覆盖M2a。交接每项实际命令、退出码/数量、资源参数、首次错误与未验证边界；status和stoppedWriting=true，读回后主动回传确认送达。构建通过后主控立刻派设备时间线验收，未通过不得声称M2b运行完成。
