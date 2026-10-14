# N3 原生最小观察时间线交接

status=partial
stoppedWriting=true

## 身份与范围

- 工作树：`C:/Users/mio/.codex/worktrees/m2b-observation-native/Jiii`。
- 开工实际 HEAD：`1190aa2901e8df44f915799072d736fd1702ab62`；开工工作树干净。
- implementationCommit / 写卡时实际 HEAD：`e8e255c4fe8cf613dfb10ef281ec571ef899a509`；实现已提交供独立审阅，编译与测试尚未通过。
- 本卡最终单独提交，提交后实际最终 HEAD 会主动回传主控 `01a13916-2d49-7073-9078-6fd144498681`。
- 本轮仅修改 supervision Kotlin、对应测试和本卡；ignored 本地工具配置、依赖元数据与构建诊断保留本树。
- 未改共享协议、Gradle、Manifest、入口或 Flutter 产品代码，未操作设备、未推送。

## 实现

- 独立 `observations` 偏好键和快照字段，保留旧 rules/events/feedback 协议。旧数据读取缺省为空，不回填观察。
- Observation 包含 UUID id/sessionId、观察采样时 wall/elapsed 时间、kind、可空包名、固定原因；最新追加在前，限 200 条，时钟回拨也不重排。
- 每个 service 实例创建新 session。serviceStarted、foreground、unknown、screenOff 与尽力写入的 serviceStopped 均使用同一 Store 追加路径。连续相同 session/kind/packageName/reason 去重；unknown 恢复到同包重新追加。
- 熄屏广播与轮询调用同一个实时 Power/keyguard/UsageEvents 观察路径；延迟广播不被直接当作当前熄屏证据。熄屏/锁屏/查询 null 的包名均为空，查询 null 原因为 query_unavailable。
- 开始查询不补采启动前历史；wall/elapsed 差异超过 10 秒、wall 回拨或 elapsed 变小会重置查询窗口和 reducer。elapsed 只属于本次设备启动，不用于跨 session 使用时长推算。
- setEnabled(false) 后拒绝普通观察，允许最终停止标记；getSnapshot 仅读取 observations。显式停用、权限撤销、销毁区分相应停止原因；未获得 onDestroy 的杀进程不补造停止标记。
- 追加与反馈/规则共享 PROCESS_LOCK，同步 commit 失败抛 storage_error。针对 Android 内存可能先于磁盘 commit 失败更新的边界，按 SharedPreferences 实例在共享锁内保留待提交标志；重复状态重试仍须重新 commit，不能把内存重复值当成持久化成功。
- 既有 MemoryPreferences 默认行为保持；只开放测试内可见性，并新增可选“先更新内存再失败”注入模式。原 27 项测试未删除或改写断言。

## 验证与失败记录

- 使用普通、无模型 API 的 Gradle 命令；未另开昂贵测试 lead。
- 首跑：显式 JDK21，主控 wrapper 只读执行并通过 `-p` 指向本树，`:app:testDebugUnitTest --no-daemon`。在 `:app:compileFlutterBuildDebug` 因缺 `.dart_tool/package_graph.json` 失败（BUILD FAILED in 1m 2s），未执行测试。
- 第二次：临时复制该元数据后重试。到 `:app:compileDebugKotlin` 时 daemon PID11128 原生内存崩溃，未执行测试。hs_err 显示 C2 CompilerThread0 malloc 1557456 bytes failed，JVM elapsed 299.636s；此时 FreeVirtualMemory 约 1366876 KB。未删除测试、未停止其他进程。
- 主控要求改用本树元数据生成：本树 `app` 执行 `C:/Projects/Jiii/.tools/flutter/bin/flutter.bat pub get --offline --enforce-lockfile`，退出码 0，Got dependencies；后续 `git diff --exit-code -- app/pubspec.lock` 退出码 0，锁文件未变。初次复制的 ignored 元数据已由本树工具重新生成。
- 崩溃/daemon 原始日志保留在 `.tools/N3/`（ignored、未提交）。仅把本轮自己产生的两个根目录崩溃日志移入该目录，移动前后 SHA256 一致：hs_err_pid11128.log=`65E3FB76715BC49B597F0B606CBEE1E24E54194E3EDD16548C70AC3A179FC748`；replay_pid11128.log=`E816F5239BD3FE48A07D5E5DCD5A1A6E34F5970EAC8C7B5BC0AA559CCCFEC739`。daemon-11128.out.log 从全局缓存只读复制保留，未改原文件。
- `git diff --check` 通过。
- 新增 11 项观察测试：广播/轮询去重及 unknown 恢复；启动未知/null 查询/锁屏原因；停用不采样且一次停止；新 session 与权限停止；Store 重读且不补造杀进程停止；200 条/回拨追加顺序；失败提交与跨 Store 重试；旧数据无虚构观察；规则/反馈/观察并发；查询窗口时钟跳变；start/stop 失败可重试。
- 最终资源检查：收到主控确认 U3 构建完成、释放唯一一次重试后，先只读采集内存：FreePhysicalMemory=838788 KB（约 0.80 GiB），FreeVirtualMemory=1901648 KB（约 1.81 GiB）。仍不足以给 Gradle 编译和单测子 JVM 留足余量，按主控“若仍不足则直接 partial”指令结束；没有启动第三次 Gradle，也没有停止任何非归属进程。
- 计划的命令级恢复措施为显式 JDK21、`--max-workers=1`，临时 JVM `-Xms128m -Xmx1024m -XX:HeapBaseMinAddress=32g -XX:MaxMetaspaceSize=384m -XX:ActiveProcessorCount=2 -XX:CICompilerCount=2 -XX:TieredStopAtLevel=1`；本轮因上述资源检查未实际执行，不作为通过证据。

| 验证项 | 状态 | 实际结果 |
|---|---|---|
| 本树离线依赖生成 / enforce-lockfile | passed | 退出码 0，锁文件无差异 |
| git diff --check / staged diff --check | passed | 退出码 0 |
| 首次 Gradle 准备 | failed | 缺 ignored package_graph.json，测试未启动；随后工具生成恢复 |
| 第二次 Gradle Kotlin 编译 | failed | daemon11128 原生内存崩溃，编译未完成，测试未启动 |
| 资源释放后的唯一重试 | notRun | 内存仍不足，依指令不强跑 |
| 原 27 项原生单测 | notRun | 本轮没有测试结果，未删除原测试 |
| 新增 11 项观察单测 | notRun | 已提交测试，尚未执行 |
| APK / 整合 / 设备运行 | notRun | 不属本执行包验证范围；未操作设备 |

## 未验证与接线

- 测试依赖真 org.json + 内存 SharedPreferences fake；未验证物理磁盘失败、进程崩溃一致性、Android service/broadcast 实际回调顺序、真实 Power/keyguard、设备切换及 OS reboot。
- 这是约 5 秒抽样状态时间线，不是完整应用使用时长。中断边界由 U3 界面标注，系统杀进程可能没有停止记录。
- 无新增共享入口/Manifest/Gradle 接线需求；主控先审阅实现，再由资源空闲的免费验证会话运行原 27 + 新增 11 原生测试并确认 Kotlin 编译，不能把本卡当作模块或设备通过。之后再与 U3 兼容读取合并，进行整合与设备验证。
- 没有设备/权限/服务副作用需恢复。
