# R4-RESTORE 监督数据恢复交接卡

- task: R4-RESTORE（把 R4-AI-OFFLINE 最后完整快照恢复到被测试卸载清空的 debug 包）
- status: completed（SharedPrefs 恢复并回读核对通过；范围仅限 jiii_supervision_v1.xml，不含 Drift/其他偏好）
- 工作树: `C:/Projects/Jiii`（仅写本卡与 `artifacts/R4-RESTORE/`，未提交）
- 会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 免费档）
- 设备: emulator-5584（JiiiM1），包 `com.mindful.android.jiii.debug`
- stoppedWriting=true

## 恢复前校验（源快照）

- 源文件 `artifacts/R4-AI-OFFLINE/prefs-after-restart.xml`：SHA256=`674309789F95304068787E587D4451514059F92699D2333BE012947A9DCAFBCA`（亦存 `artifacts/R4-RESTORE/source-hash.txt`）；MD5=`62DC576DDC585459FFED49D067619EEC`，22189 B。
- XML 解析合法；keys = notificationPermissionRequests/feedback/state/feedbackOperations/enabled/events/observations/rules；`enabled=false`；rules=8、events=20、observations=21、feedback=6（与主控口径 8/20/6 一致，observations 实际 21 条）。

## 恢复前设备只读快照（`artifacts/R4-RESTORE/pre-restore-device.txt`）

- 数据目录仅 `cache/`、`code_cache/`；`shared_prefs/`、`files/`、`databases/` 均不存在 → **目标 prefs 不存在，无新数据可覆盖**，不涉及"备份目标 prefs"分支；本包无进程、无服务运行。
- 因目标 prefs 不存在，直接恢复为唯一正确动作，无需暂停报告。

## 恢复动作（全部经 run-as 本包身份，未触其他包/系统）

1. `am force-stop com.mindful.android.jiii.debug`（本来就没在跑）。
2. `adb push` 源 XML 到 `/data/local/tmp/r4restore-prefs.xml`。
3. `run-as` mkdir `shared_prefs/` → cp 到 `jiii_supervision_v1.xml.tmp` → `mv` 原子重命名为 `jiii_supervision_v1.xml`。
4. 修正权限：`chmod 660` 文件、`chmod 771` 目录（去掉 cp 带来的 world-writable），owner 均 `u0_a220`。
5. 写入后回读 `cat` 落盘 `post-write-readback.xml`：MD5=`62dc576ddc585459ffed49d067619eec`，与源文件完全一致。

## 恢复后核对（`post-launch-prefs.xml`）

- monkey LAUNCHER 启动本包（进程 6662 存活，前台 UI 为 onboarding——如实记录，未改 DB 伪造完成状态）。
- 应用启动后 prefs 逐 key 与源快照**完全一致**（数值内容 diff 为空；文件 16 字节差异仅为 SharedPreferences 重写排版的空白差异）。
- 计数复核：rules=8、events=20、observations=21、feedback=6、`enabled=false`。
- 8 条规则 id/title 逐一确认：R1SmokeTaski、P1AvoidSettings、P2LockNoMatch、P3ScreenOff、R2TaskComplete、R2AvoidSettings、R2ExpiryTaski、R4Offli。
- `dumpsys activity services` = (nothing) → 无 service 运行，符合 enabled=false。

## 恢复范围边界（不假称全量）

- 只恢复 `jiii_supervision_v1.xml`（rules/events/observations/feedback/state/feedbackOperations/enabled/notificationPermissionRequests）。
- Drift 数据库、其他 SharedPreferences 文件、files/ 目录在该快照中本就不含，设备侧也没有可恢复来源——不在本次范围。
- AI 配置（example.invalid/test-model 占位）未重建，按授权留待 UI 重新填。

## 未做事项

- 未跑 integration_test、未安装/卸载、未清数据、未改源码/权限/时钟/全局 ADB；未读 adbkey/密钥；未派代理；未提交 git。
- 恢复后未再触发 harness。

## 证据清单（`artifacts/R4-RESTORE/`）

| 文件 | 内容 |
|---|---|
| source-hash.txt | 源快照 SHA256 |
| pre-restore-device.txt | 恢复前目录清单/进程/服务（空数据证明） |
| post-write-readback.xml | 写入后回读，MD5 与源一致 |
| post-launch-prefs.xml | 应用启动后 prefs（内容与源一致） |
| services.txt | dumpsys services = nothing |
| post-restore-state.txt | 最终包/文件/权限/进程状态 |
