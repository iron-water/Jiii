# R5-PRODUCT 最终候选产品启动与数据保持交接卡

- task: R5-PRODUCT
- status: completed
- 会话: `01a139a2-6be9-7d10-a99c-a6e42e043f74`（devin/swe-2 免费档；全部为普通 adb/UIA 命令，无模型 API、无真实 AI 请求、无外部密钥）
- 设备: emulator-5584（JiiiM1，AVD 已在线，本轮未重启）
- 包: `com.mindful.android.jiii.debug`，versionCode=120 / versionName=1.2.0
- 固定包: `artifacts/releases/Jiii-M4b-R1-debug.apk`，SHA256=`ABD2C7EB689C24E91456C87E1D3A159A51D05FA1EFF715BEA23B02E5DDF92A79`（实测一致）
- 起止 HEAD: `8155d6f69ffccc85bccbea609181565fdd9aaab1`（本树 `c0b7`，开工即此 HEAD；本轮无提交）
- stoppedWriting=true

## 验证窗口（设备 GMT）

- 开工设备时间: Wed Oct 14 23:26:19 GMT 2026，uptime 2:48
- 收尾设备时间: Wed Oct 14 23:32:52 GMT 2026，uptime 2:55

## 安装前签名/包核对（passed）

- aapt badging: `package name='com.mindful.android.jiii.debug' versionCode='120' versionName='1.2.0'`。
- apksigner verify: Signer #1 `CN=Android Debug`，SHA-256=`0ec86f110d9872f81fb90748fad1c9df96e8be66173ede017810102ee4a08076`。
- 已装包 base.apk pull 后 apksigner 比对：签名 digest 完全一致 → 可替换，走 `install -r`，不触发卸载分支。

## 安装前基线快照（`artifacts/R5-PRODUCT/`）

- `pre-install-device.txt`: date/uptime/包信息/数据目录清单/进程/服务。
- `pre-install-prefs.xml`: SharedPreferences 全量，MD5=`62dc576ddc585459ffed49d067619eec`（与 R4-RESTORE 恢复源快照一致）。
- 语义计数（python 解析 JSON 值）: rules=8、events=20、observations=21、feedback=6、feedbackOperations=6、`enabled=false`、`notificationPermissionRequests=2`。
- 8 条规则 id/title 与 R4-RESTORE 卡逐一相符（R1SmokeTaski、P1AvoidSettings、P2LockNoMatch、P3ScreenOff、R2TaskComplete、R2AvoidSettings、R2ExpiryTaski、R4Offli）；无与恢复卡不同的新数据，无覆盖风险。
- 安装前 `dumpsys activity services`=(nothing)；进程 u0_a220 pid 6662 存活（R4 启动后遗留）。

## install -r（passed）

- `adb -s emulator-5584 install -r Jiii-M4b-R1-debug.apk` → `Performing Streamed Install` / `Success`，**退出码 0**。
- lastUpdateTime: 21:20:36 → 23:28:13（重装时刻），firstInstallTime 保持 21:20:36 → 数据目录未重建（`install -r` 保留数据语义）。

## 安装后数据保持（passed）

- `post-install-prefs.xml` 与 `pre-install-prefs.xml` 语义 diff（python 逐 key 比对，JSON 归一化）: **ALL KEYS SEMANTICALLY IDENTICAL**——rules/events/observations/feedback/feedbackOperations/state 六个 string key 与 enabled/notificationPermissionRequests 两个非 string key 全部相同。
- 安装后 MD5 仍为 `62dc576ddc585459ffed49d067619eec`。
- 启动（monkey LAUNCHER）后 prefs 未发生迁移改写，无正常迁移差异需要记录——如实为"全同"而非假设。
- `post-install-dirs.txt`: shared_prefs 新增 `UniquePrefs.xml`（279 B，`wellBeingSettings` 默认值，`allowedShortsTimeSec:1800` 等）——为应用本次启动写入的新文件，属新增而非覆盖，如实记录；`jiii_supervision_v1.xml` 未被触碰。
- Drift 库 `app_flutter/Mindful.sqlite`（81920 B，base64 拉取解出后 sqlite3 打开）: 15 张表全空——onboarding 未完成属预期（R4-RESTORE 卡已记录），无 AI 端点/密钥残留于库内。R4-AI-OFFLINE 保存的 `example.invalid`/`test-model` 端点配置**在本包数据中未检索到**（grep 全目录仅命中编译产物 kernel_blob.bin/isolate_snapshot_data），如实记录为"该配置在 R5 包上未随数据保留/未出现在可读存储"。

## 服务与权限终态（passed）

- `final-state.txt`: `dumpsys activity services`=(nothing)；进程 u0_a220 pid 6988 存活。
- `enabled=false`（prefs），监督页 Switch 关、"监督服务已停止"。
- 权限：GET_USAGE_STATS=`default`（appops；rejectTime 有记录）、POST_NOTIFICATION=ignore、SYSTEM_ALERT_WINDOW 未授予——与安装前一致，**未因 install -r 变动**，也本轮未授予。
- 界面权限卡与 appops 一致（"使用情况访问 未授权"/"通知权限 未允许"）。

## UI 核验（passed，含未验证边界）

- `post-launch.png`/`post-launch-ui.xml`: 冷启动落在 onboarding 首页（"Master Focus…"+ "监督与提醒"+"Skip"），非主页——与 R4-RESTORE 记录一致，如实。
- `supervision.png`/`supervision-ui.xml`（"监督与提醒"入口真实点击进入）: "本地监督"页正确板块：启用监督开关=关、所需权限卡（使用情况访问未授权/通知权限未允许）、当前观察=暂无观察结果、**规则 (8)** 列表逐条渲染（R1SmokeTaski/P1AvoidSettings/P2LockNoMatch 可见，R4Offli 等在滚动区）。
- `permissions-step.png`/`step2-ui.xml`: onboarding 第 4 页 Essential Permissions，5 项权限全 "Not allowed"，**"Finish Setup" 为禁用态**——未授予权限前无法走真实 UI 到达主页/AI 页。任务书禁止权限更改 → **首页 AI 页本轮不可达，如实 notRun**，不伪造、不授权越权。
- AI 密钥状态：监督页及 onboarding 各页 XML 中无任何密钥字段；密钥属会话内存不持久化（R4 卡已证"退出重进密钥为空"），本轮无密钥可泄。

## 结果矩阵

| 用例 | 结果 | 证据 |
|---|---|---|
| 固定包 SHA256 核对 | passed | ABD2C7EB…DDF92A79 一致 |
| applicationId+签名可替换 | passed | aapt/apksigner 双边 digest 一致 |
| install -r 退出码 0 | passed | Success |
| prefs 逐 key 语义全同（8/20/21/6/6, enabled=false） | passed | pre vs post diff=空 |
| SharedPrefs 文件 MD5 不变 | passed | 62dc576d… |
| 服务保持关闭、enabled=false | passed | dumpsys services=nothing |
| 权限不变（usage=default/notif=ignore/overlay 未授） | passed | appops+监督页 UI 一致 |
| 监督页真实 UI 8 规则渲染 | passed | supervision.png/xml |
| 首页 AI 页核验 | notRun | onboarding Finish Setup 禁用，需权限；不越权 |
| AI 端点配置保留核验 | notRun | 同上页面不可达；存储侧未检索到 example.invalid |

## 未做事项

- 未跑 integration_test/flutter test/-d/任何 harness；未 uninstall/clear-data；未全局 ADB 重启；未改时钟/权限；未触其他设备；未发真实 AI 请求；未改源码/提交/推送；未读 adbkey/密钥。
- 未安装 YT/IG/国产应用；未把源码规则当版本兼容验收。

## 证据清单（`artifacts/R5-PRODUCT/`）

| 文件 | 内容 |
|---|---|
| pre-install-device.txt | 安装前 date/uptime/包/目录/进程/服务 |
| pre-install-prefs.xml | 安装前 prefs 全量（MD5 62dc576d…） |
| post-install-prefs.xml | install -r 后 prefs（语义全同） |
| post-install-dirs.txt | 安装后 shared_prefs/files/databases 清单（含新增 UniquePrefs.xml） |
| post-launch.png / post-launch-ui.xml | 冷启动 onboarding 首页 |
| supervision.png / supervision-ui.xml | 本地监督页：8 规则、开关关、权限卡 |
| permissions-step.png / step2-ui.xml | onboarding 权限页：Finish Setup 禁用 |
| step1-ui.xml | Skip 后权限页 XML |
| nav-ui.xml | 监督页复进 XML |
| final-state.txt | 收尾 date/包/md5/权限/服务/进程 |
| Mindful.sqlite / mindful.b64 | Drift 库快照（15 表全空） |

stoppedWriting=true
