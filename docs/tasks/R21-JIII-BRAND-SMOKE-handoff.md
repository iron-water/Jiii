# R21-JIII-BRAND-SMOKE 交接卡（**partial**）

> **状态：partial**。安装身份 + 数据保留通过；**Jiii 界面/品牌视觉未验证**。原卡先按"passed 采集但内容受限"上报，**主控查看 `screencap.png` 后发现画面为"System UI isn't responding"并要求更正为 partial**（发现顺序如实：`resumed.txt` 中 `mCurrentFocus`/`mFocusedWindow`=`Application Not Responding: com.android.systemui`，SystemUI ANR 遮挡）。MainActivity 仅 RESUMED 活动状态（进程/Flutter 引擎已起），不声称界面或品牌视觉通过。

## 范围与边界
- 新品牌候选 `Jiii-product-debug.apk` 保留数据 install-r + 一次 `am start` 启动冒烟。纯 ADB；无点击/填表/force-stop/重启/harness/卸载/清数据/权限/规则/AI 配置/重构建；不碰 5554/5584，不读 adbkey。
- 仅 `C:\Projects\Jiii\artifacts\R21-JIII-BRAND-SMOKE\` + 本卡；主树源码只读。
- 设备单次启动，结尾 `emu kill` 保留 AVD。

## 环境
- 工作树根 `C:\Projects\Jiii`（主树）。开工 HEAD `a65d9c12b2b7211905b54966b24ef2b9e34fa289`，收尾 HEAD `fe4ec52b074c1659566a1d1214841fb7ab284165`（他线程推进，本任务未改源码/STATUS）。
- 设备 `emulator-5586` / `JiiiIntegrationOnly`，`-no-snapshot-load -gpu swiftshader_indirect`，emu avd name 核对一致。模型 devin/swe-2（免费）。

## 安装（passed）
- 本地候选 SHA256=`A93033BB7C1A98D822DE1DE5FDA0B6C757BA1F188E2C94FB408F42663377F8E9` / 215183771B。
- `install -r` EXIT=0 Success；pull `installed.apk` 实测 hash=`A93033…F8E9` **匹配**（保留）。`install.txt`/`pkg-before.txt`/`installed.apk`（无 `pkg-after.txt`，不引用不存在文件）。
- 安装前备份：`prefs-supervision-pre.xml`（supervision_v1 原始 XML，含 `draftOperations`/`rules`/`state` 字段原文）+`prefs-unique-pre.xml`+`aiconfig-pre.json`+`snapshot-pre.txt`（`enabled=false`/`svc=false`/rules2/obs19）。`draftOperations` 以 prefs XML 内嵌字符串存在并已备份（不扩为重启恢复验收）。

## 启动冒烟（passed + 一处截图受限如实记）

| # | 步骤 | 结果 | 证据 |
|---|---|---|---|
| 1 | launcher 解析 | **passed** `MainActivity` 为 LAUNCHER 入口 | `launcher-resolve.txt` |
| 2 | am start MainActivity | **passed** `topResumedActivity`/`ResumedActivity`=`MainActivity` RESUMED，t12 | `am-start.txt` `resumed.txt`（非空） |
| 3 | logcat | **passed** Flutter/Impeller 启动（`Using the Impeller rendering backend`、`FlutterRenderer`、`viewport metrics`），进程 PID 3662 | `logcat-start.txt` `logcat-pre-start.txt` |
| 4 | screencap | **partial** 57KB PNG 画面为"System UI isn't responding"对话框，`mCurrentFocus`=`Application Not Responding: com.android.systemui`；**Jiii 首屏品牌像素未验** | `screencap.png` `resumed.txt`（`anr-evidence.txt` 为 0 字节空文件，非有效 ANR 日志） |
| 5 | 品牌/launcher 资源 | **passed** aapt `application-label='Jiii 监督助手（开发版）'`、`application-icon-*=res/mipmap-anydpi-v26/ic_launcher.xml` | `badging.txt` `pkg-meta.txt` |

## 数据持久化（passed，前后全等）
- `snapshot.result` 逐字段相等（仅 requestId 不同）；`prefs-supervision`/`prefs-unique`/`aiconfig` 逐字节相等；`enabled=false`/`serviceRunning=false`、2 规则、19 obs 全保留。
- 未开启监督。

## 设备启动/退出
- 单次启动 `emulator-5586`（boot_completed=1）；首次 `emu kill` 后 `devices-final.txt` 曾瞬态仍列 5586，**二次 `emu kill` 后 `adb devices` 为空**（`devices-final.txt` 覆盖为真终态）；AVD `JiiiIntegrationOnly` 保留。他设备未触。

## 副作用 / 恢复
- 设备包已更新至 A93033 候选；数据无变化；guest 出现"System UI isn't responding"（**原因及其与 Jiii 因果未确定**，不归为环境性、也不归责 Jiii）。
- `emu kill` 二次才退出（如实记）；无残留 emulator 进程属本任务（残留 `emulator` 进程为他设备）。

## ANR 证据与因果
- `resumed.txt`：`mCurrentFocus`/`mFocusedWindow`=`Window{8df722f u0 Application Not Responding: com.android.systemui}`。
- `screencap.png`：画面即该系统对话框（Close app / Wait）。
- `anr-evidence.txt` 为 **0 字节空文件**（采样 logcat 无可用 ANR/FATAL 条目），不当有效 ANR 日志；`logcat-start.txt` 证实 Jiii 进程 3662 Flutter/Impeller 正常启动。
- **因果未确定**：仅可断定 SystemUI ANR 遮挡了 Jiii 首屏；ANR 原因及其与 Jiii 的因果**未确定**（采样 logcat 无可用 ANR/FATAL 条目）。既不归责 Jiii，也不假称 Jiii 无崩溃。后续可行：dumpsys dropbox/ANR trace 取证，或换无此 guest 复现的时机/AVD 重截。

## 未完成 / notVerified
- **Jiii 首屏品牌视觉未验证**（SystemUI ANR 遮挡）；MainActivity RESUMED 仅活动态，页面像素未取。
- 真实 AI/全页面/真机验收（本冒烟不替代）。

stoppedWriting=true
