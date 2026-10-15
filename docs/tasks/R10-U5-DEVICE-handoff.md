# R10-U5-DEVICE 隔离设备 UI 验收交接卡（partial / blocked）

- task: R10-U5-DEVICE
- status: **partial — 设备 System UI 未响应对话后 guest 挂死，adb/console 均失联，UI 验收未能执行**
- 会话: `01a139a2-6be9-7d10-a99c-a6e42e043f74`（devin/swe-2；普通 adb/UIA 命令，无模型 API、无真实 AI、无外部密钥）
- 执行线程 cwd: `C:\Users\mio\.codex\worktrees\c0b7\Jiii`（该树 HEAD=`8155d6f`，仅历史产物；**不作为构建输入**）
- 显式 workdir: `C:/Projects/Jiii`（root）
- root HEAD（开工采样时）: `2338e4cc2da2b4ee16ea0210b4999649921602e1`（任务开始时的一次性采样）
- root HEAD（收尾复测 `git rev-parse`）: `47bdd48b5c5cdcd60419b4f70c9720887a141083`——执行期间主控集成 U6，变更归主控，本会话未提交
- 构建输入（V10 卡记录）: `cbe7650`；本卡不重复构建
- 设备: 专用 `JiiiIntegrationOnly` / emulator-5586（R7 已建镜像，本次唯一目标）；**JiiiM1/5584 与其他设备全程未启动、未触碰**
- 包: `com.mindful.android.jiii.debug`，versionCode=120 / versionName=1.2.0
- 固定包: `artifacts/releases/Jiii-app-picker-debug.apk`，SHA256=`0BBA54262D71512E9C2BED36143C329980FEF9408888E8E1A4A8F82799D4C80C`，215,186,094 B（实测一致）
- stoppedWriting=true

## 时间线（设备 GMT / 本机）

- 10:24:02 GMT 起：ADB `emulator-5586` boot_completed=1，`emu avd name`=`JiiiIntegrationOnly`。
- `pm list packages` 无任何 mindful 包 → 全新数据、无覆盖风险。
- aapt/apksigner：applicationId 正确、Signer `CN=Android Debug` SHA-256=`0ec86f11…76`（与 R6 同 debug key）。
- `adb -s emulator-5586 install -r Jiii-app-picker-debug.apk` → `Success`，**退出码 0**（约 28s）。
- monkey LAUNCHER 启动后 ~8s：UIA dump 返回 `System UI isn't responding / Close app / Wait` 对话框（`onboarding.png`、`onboarding-ui.xml`/`onboarding2-ui.xml`）。
- 采集 `resource-state.txt`：该时刻 guest 指标 RAM 4GB/Free 2.08GB、400%cpu 中 268% idle、Jiii 进程 52.9% CPU 运行中——**仅表示该采样时点 guest 内未显示耗尽**；宿主资源/GPU 加速/快照状态/挂起死锁等根因**未定**，不据此断言非资源类故障。
- 点击 Wait（bounds [70,1068][1010,1194]）后 ~10s 起 `adb -s emulator-5586` 失联：`device not found`；`emu avd name`/console 端口 5586 `connection refused`；`adb devices` 仅剩 5554。
- qemu 进程 30788 仍在但 10s 内 CPU 增量=0（挂死非恢复）；`emu kill` 因 console 断连失败。
- 按协调指示 `Stop-Process -Id 30788` 停止自己启动的 qemu（不删 AVD）；`final-devices.txt`=adb 空、`final-procs.txt`=无残留 qemu/emulator。AVD 定义 `~/.android/avd/JiiiIntegrationOnly.ini` 保留。

## 最后成功步骤与阻塞点

- **最后成功**：固定包 install-r 成功（EXIT=0）；包已装到隔离 AVD。
- **阻塞点**：首次 UI 启动即遇 `System UI isn't responding`，点 Wait 后整个 guest adb/console 失联——**无法到达引导页/AI 入口，picker 验收 0 项可执行**。
- 中途协调两次确认不反复试点；未再重启该 AVD。

## 结果矩阵（全部如实）

| 用例 | 结果 | 证据 |
|---|---|---|
| 候选包 SHA256 核对 | passed | 0BBA5426…D4C80C 一致 |
| AVD 名/端口/无既有包数据 | passed | pre-device.txt、avd name 精确 |
| 签名可替换 | passed | debug key digest 一致 |
| install -r 退出码 0 | passed | Success |
| 引导→AI 入口 | notRun | 应用实际到达权限引导页（`sysui-dialog.png` 实为 Essential Permissions，Send Notifications=Allowed、Finish Setup 禁用）但随后 guest 挂死，未及进 AI 页 |
| picker 点击加载/检索/勾选/取消/确认 | notRun | 未达 UI |
| 预览仅含选中包 | notRun | 同上 |
| 密钥留空/不生成/不联网 | notRun | 同上 |
| 监督权限不授予/服务关闭 | notRun | 同上 |
| 取消/返回/空态/键盘 | notRun | 同上 |

## 证据归属更正（主控复核后修订）

- `onboarding.png`（10:26）= **System UI isn't responding 对话框截图**（Close app / Wait）。这是唯一对应对话的位图证据；`onboarding-ui.xml`/`onboarding2-ui.xml` 为同刻 UIA XML。
- `sysui-dialog.png`（10:28）= **Essential Permissions 权限引导页**（非对话框）：Send Notifications=**Allowed**、其余 4 项 Not allowed、Finish Setup 禁用。命名误导，内容归"应用到达的页面"而非对话框。
- 权限状态：图中通知=Allowed 为该新装包在该设备的真实默认授予态（非本会话授权动作）；usage/overlay/battery/alarms 仍 Not allowed。本会话**未授予/未改变任何权限**，仅记录所见。

## 设备终态与副作用

- emulator-5586 guest 挂死后已由本任务 Stop-Process 终止（PID 30788）；**该 AVD 上已安装 app-picker 包**（数据留在 AVD 镜像内，下次启动仍在）。
- 未 uninstall/clear-data/wipe；未改 RAM/CPU；未杀其他进程；未碰 5554（他设备，List 中保留）、未碰 JiiiM1/5584。
- 未改产品/脚本/配置/shared；未提交 git；未读 adbkey/密钥。

## 待主控判断

- 隔离 AVD 首次真实 UI 启动失败：System UI 未响应 + guest 挂死。根因未定（镜像/快照/宿主兼容性/加速均可能），**本卡不猜根因**。
- 候选包本身 install-r 通过；UI 验收 0 项执行——picker 任何"设备通过"结论不成立。
- 后续选择：重启同 AVD 再试一次 / 换硬件加速参数 / 重建 AVD——均待主控决定，本任务不擅自循环。

## 证据清单（`artifacts/R10-U5-DEVICE/`）

| 文件 | 内容 |
|---|---|
| pre-device.txt | AVD 身份/date/无包证明 |
| onboarding.png / onboarding-ui.xml / onboarding2-ui.xml | System UI 未响应对话（10:26） |
| sysui-dialog.png | 实际为 Essential Permissions 权限引导页（10:28，Wait 后到达，命名误导） |
| resource-state.txt | meminfo/top/loadavg（非资源耗尽） |
| final-devices.txt / final-procs.txt | 收尾 adb/进程状态（5586 已停） |

stoppedWriting=true
