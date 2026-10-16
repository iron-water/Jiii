# S9-RETAINED-INSTALL 交接卡

- taskId: S9-RETAINED-INSTALL
- status: **blocked**（系统层安装确认被拒，未安装；原 V28 完整保留未变）
- 执行会话: 本线程（受管执行者，显式 devin/swe-2 范围）
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- 文档起点 HEAD: `e1eb40c`；开工实采 `348f4cc`（主控 docs 推进）
- finalHEAD: 本卡独立提交后用 `git rev-parse HEAD` 采集并在主动回传中给出
- stoppedWriting=true（本卡提交读回后只读核对与主动回传）
- 证据缓存: `artifacts/S9-RETAINED-INSTALL/`（preflight.txt / install.txt / post-state.txt + 运行脚本）

## 前置条件核对（全部满足才执行）

| 项 | 实测 | 判定 |
|---|---|---|
| 设备 | `10AF681LPP001F7` authorized `device` | 通过 |
| current user | `am get-current-user` = **0** | 通过 |
| 原安装 UID | `appId=10455`（与 S6/S7 基线一致） | 通过 |
| split | `pm path` 单条 base.apk，无 split | 通过 |
| 设备 base 哈希 | `a85a26a3…fb079b` = V28（仍预期旧包） | 通过 |
| 候选 hash | `E616434B…C0C3E`（S5） | 预期目标 |

## 执行与结果

命令（一次、无 -g/-d、无 harness）：
```
adb -s 10AF681LPP001F7 install --user 0 -r "C:\Projects\Jiii\artifacts\S5-SHIZUKU-APK\Jiii-shizuku-debug.apk"
```

- `Performing Streamed Install` → **`adb.exe: failed to install … Failure [INSTALL_FAILED_ABORTED: User rejected permissions]`**，`ADB_EXIT=1`。
- 该错误是 **vivo/Android 安装器弹出的"权限/安装确认"被用户/系统拒绝**（与 S8 的签名校验不同——签名已一致，此为用户确认层中止）。未自动 uninstall/clear/fallback、未改 user、未重试。

## 安装后实际状态（blocked 后实测）

- `pm path` 仍单条 base.apk；`sha256sum` 仍 **`a85a26a3…fb079b`（V28，未变）**。
- `appId=10455`、`versionCode=120`、`firstInstallTime=lastUpdateTime=2026-10-16 20:22:31` 全部与基线一致。
- → **设备上仍是原 V28 包，未发生任何替换/数据变化。**

## 边界 / 副作用

- 零数据改动：安装被拒于 stream 阶段，未落地；`/data/data` 未触。
- 未启动/切应用/UI/授权/权限改动/force-stop/重启/改规则或服务/云AI/读业务数据或凭据/网络/模型试跑/adbkey/harness。
- 未主动停任何进程；安装中止本身无副作用进程。
- 未把"证书一致"当"安装成功"——本任务证明签名一致 ≠ 安装通过（用户确认层独立拒绝）。

## 主控复核更正

原始错误仅确认安装被拒绝，未查看设备弹窗，不能确定具体是未知来源、USB安装确认、用户操作或OEM策略。未读取业务数据或进程前后证据，因此上文“零数据变化”“/data/data未触”“无副作用进程”均属证据不足，不作为验收结论。实际只确认设备APK哈希与所查安装元数据未变；未执行卸载/clear/权限变更/主动停进程。

## 待主控决策（本任务不执行）

- 该 vivo 设备 `install` 触发安装器 UI 确认，需用户在真机上**显式允许安装未知来源/确认**，或由主控改走 `adb install` 之外路径；S9 范围不含用户交互绕过。
- 如需重试：建议明确用户在设备上允许后重发同一 `install --user 0 -r`；不得转 uninstall&&install（会清数据）。
