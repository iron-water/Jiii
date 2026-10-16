# S7-INSTALLED-APK-IDENTITY 交接卡

- taskId: S7-INSTALLED-APK-IDENTITY
- status: completed（设备已装包身份精确核实；**结论：设备上不是 S5 候选**）
- 执行会话: 本线程（受管执行者，显式 devin/swe-2 范围）
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- 文档起点 HEAD: `83b9645`；开工时实采 `b1514d8`（主控 docs 推进，与设备/源码无关）
- finalHEAD: 本卡独立提交后用 `git rev-parse HEAD` 采集并在主动回传中给出
- stoppedWriting=true（本卡提交读回后只读核对与主动回传）
- 证据缓存: `artifacts/S7-INSTALLED-APK-IDENTITY/`（audit.txt 原始回显 + run.ps1）

## 实测（只读，单设备 `10AF681LPP001F7` authorized）

- `pm path com.mindful.android.jiii.debug` → 单条：
  `package:/data/app/~~SosTOywCVYxIWup6CxbaCQ==/com.mindful.android.jiii.debug-eucqDi0L8yPZPuGa2huLCw==/base.apk`
- **仅 base.apk，无 split**（pm path 返回唯一一条），属"完整 base 单 APK"情形。
- `adb shell sha256sum <上述精确路径>`（路径经 `/data/app/.*\.apk` 白名单校验后按参数传入）：
  **`a85a26a3afff2dffe5e520743bfff97629f1b3266d5bcb5206b68dddb0fb079b`**（`a85a26a3…fb079b`）

## 结论

| 对比 | SHA256 | 判定 |
|---|---|---|
| 设备已装 `com.mindful.android.jiii.debug` | `a85a26a3…fb079b` | = **V28 `Jiii-notification-replies-debug.apk`**（S5 卡已记录该 SHA256） |
| S5 候选 `Jiii-shizuku-debug.apk` | `E616434B…C0C3E` | **不一致** |

→ **设备上当前安装的 debug 包是 V28 notification-replies 候选，不是 S5 Shizuku 候选。**
已装包 versionCode/name 与 S5 相同（120/1.2.0），但 hash 不替代——此差异正是版本号/安装时间不能证明二进制的实证。S6 的"无法区分"现已定论。

## 边界 / NOT RUN

- 未 pull / install / uninstall / clear / start / force-stop / UI / 授权 / 改配置 / 业务数据 / 凭据 / 网络 / 模型试跑 / adbkey / harness。
- 未升权限、未绕过；`sha256sum` 与 `pm path` 均受支持、无拒绝。
- 未对已装 V28 包做任何改动；未继续安装 S5（任务禁止，且身份核实非部署）。

## 副作用

- 零设备改动；仅写 ignored `artifacts/S7-INSTALLED-APK-IDENTITY/` + 本卡。无 push/历史/删树。
