# S8-UPGRADE-PREFLIGHT 交接卡

- taskId: S8-UPGRADE-PREFLIGHT
- status: completed（升级前本地预检完成；无 ADB/手机/安装操作）
- 执行会话: 本线程（受管执行者，显式 devin/swe-2 范围）
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- 文档起点 HEAD: `8426428`；开工实采 `6e26486`（主控 docs 推进）
- finalHEAD: 本卡独立提交后用 `git rev-parse HEAD` 采集并在主动回传中给出
- stoppedWriting=true（本卡提交读回后只读核对与主动回传）
- 证据缓存: `artifacts/S8-UPGRADE-PREFLIGHT/verify.txt`（验签+hash+aapt 原始输出）

## 签名 / hash（纯本地，build-tools 36.0.0）

| 包 | SHA256 | 代表 |
|---|---|---|
| `artifacts/releases/Jiii-notification-replies-debug.apk`（**设备现装**） | `A85A26A3AFFF2DFFE5E520743BFFF97629F1B3266D5BCB5206B68DDDB0FB079B` | V28 候选（S7 已证=设备上装包） |
| `artifacts/S5-SHIZUKU-APK/Jiii-shizuku-debug.apk`（**待升级目标**） | `E616434B16AC336F2DE1711F85F5E45A2727A898BF2D055437A900D482FC0C3E` | S5 候选 |

`apksigner verify --print-certs` 两包：
- **同一 signer**：`C=US, O=Android, CN=Android Debug`，证书 SHA-256 **`0ec86f110d9872f81fb90748fad1c9df96e8be66173ede017810102ee4a08076`**（SHA-1 `ded14143…`、MD5 `d82b1737…`）。
- → 签名一致，**`install -r` 不会被签名校验拒绝**（不表示已执行安装）。

## aapt 兼容性

两包**逐字段完全一致**：`package name='com.mindful.android.jiii.debug'`、`versionCode=120`、`versionName='1.2.0'`、`sdkVersion(min)='24'`、`targetSdkVersion='36'`、label `Jiii 监督助手（开发版）`、compileSdk 36。
→ 同 applicationId + 同 versionCode（**非升级也非降级，属于同版本替换安装**），`install -r` 语义成立。

## 源码变更审计（旧→S5，git diff --stat 实采）

merge-base `08c9ff7`（V28 源码基准）→ `71eafd9`（S5 源码基准）之间 app/ 仅 4 个提交：`883fe41` Shizuku bridge+UserService、`ae0820c` 保留+manager可见性、`e466d46` ready态修正、`c2d4e1a` UI接线。**22 文件 +1529/-1，纯新增**：
- 新增 `shizuku/**` Kotlin(9)+AIDL(2)+test(3)、`features/shizuku/*`(2 dart)、`app_routes.dart` 注册 `/shizuku` 路由 + `supervision_screen.dart` 入口、`build.gradle`（aidl/buildConfig + shizuku 13.1.5 依赖）、`AndroidManifest` ShizukuProvider、`proguard-rules` UserService 保留。
- **未发现**：存储 schema/DB 迁移、SharedPreferences/键名变更、package 名变更、既有监督规则/数据格式改动。
- **未知项（如实）**：无法确认 V28 已装包运行时是否写过任何 Shizuku 相关持久化状态（其源码本无 shizuku 模块，预期无）；`install -r` 保留 `/data/data/<pkg>`，新增 SharedPreferences（`offload_permissions` 类）首启将新建，不回冲旧数据。

## 给主控的升级命令（仅建议，本任务未执行、不自行执行）

```
adb -s 10AF681LPP001F7 install -r "C:\Projects\Jiii\artifacts\S5-SHIZUKU-APK\Jiii-shizuku-debug.apk"
```

数据保护边界（主控审核要点）：
- **`install -r` 不备份数据**——只表示同签名同包名的就地覆盖安装，`/data/data/<pkg>` 保留；它**不是**数据备份手段，升级前如需留底应另用 `adb backup`/导出（本任务未做）。
- 严禁 `uninstall`/`pm clear`/降级（同 versionCode 不构成降级，但若未来目标 versionCode 更低 Android 会拒绝）；不自动 fallback 到 uninstall。
- `install -r` 仅签名一致才可行（已证同 debug 签名）；若签名校验失败需显式决策，**不得** 自动转 `uninstall && install`（那会清数据）。
- 设备多 user（0/12/666/999），`install -r` 默认作用当前/所有 user 的既有安装；受限执行侧按 S1 契约用真实安装 UID 的 userId。

## NOT RUN / 边界

- 无 ADB/手机/安装/授权/卸载/降级/启动/UI/业务数据/密钥读取/网络/模型试跑。
- 未构建新 APK、未改产品/前端/任何源码、未碰 `artifacts/releases/` 已有包。
- 命令仅提供文本；是否执行由主控决定。

## 副作用

- 零设备/零系统改动；仅写 ignored `artifacts/S8-UPGRADE-PREFLIGHT/`（run-verify.ps1、run-aapt.ps1、verify.txt）+ 本卡。无 push/历史/删树。
