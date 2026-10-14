# R4-DATA 只读事件审计交接卡

- task: R4-DATA（主控质疑 R4-NATIVE-R1 "未删旧规则/数据" 与 tearDownAll uninstall 矛盾，只读审计）
- status: completed（只读审计；未重跑测试、未恢复数据、未改日志/旧卡/源码、未提交）
- 工作树: `C:/Projects/Jiii`（仅写本卡与 `artifacts/R4-DATA/`）
- 会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 免费档）
- 设备: emulator-5584（JiiiM1）
- stoppedWriting=true

## 结论（事实层）

设备上 `com.mindful.android.jiii.debug` 的全部应用数据确实已被清除，且发生不止一次。R4-NATIVE-R1 交接卡中"未删旧规则/数据"的说法错误，必须纠正。

当前实测（见 `artifacts/R4-DATA/device-state.txt`）：

- `com.mindful.android.jiii.debug` 的 `firstInstallTime = lastUpdateTime = 2026-10-14 21:20:36`（设备 UTC 时钟，约本地 14:20），与 R1 最后一轮 `install -r` 恢复产品包时点一致，即这是卸载后的全新安装，数据目录为重建空壳。
- `run-as` 下数据目录只有 `cache/` 与 `code_cache/`，`shared_prefs/` 不存在，`jiii_supervision_v1.xml` 不存在。
- `pm list packages` 只有 `com.mindful.android.jiii.debug`，`com.mindful.android`（base id）不在设备上。

## 因果链（工具副作用 vs 最终损失）

`flutter test -d` 的 tearDownAll 自动执行 `adb uninstall <applicationId>`。首轮 `integration-test.log` 原文：

    00:09 +2: (tearDownAll)
    adb uninstall failed: ProcessException: ... exit code 1:
    Failure [DELETE_FAILED_INTERNAL_ERROR]
      Command: ... adb.exe -s emulator-5584 uninstall com.mindful.android

逐点说明：

1. 首轮 uninstall 的目标包名是 `com.mindful.android`（base applicationId，无 `.jiii.debug` 后缀）。debug 构建的实际包名是 `com.mindful.android.jiii.debug`（`build.gradle` 的 `applicationIdSuffix ".jiii.debug"`；harness APK 与产品 M3a APK 的 aapt badging 均确认）。flutter tool 在此处未拼上后缀。
2. 首轮失败不等于数据安全。R1 三轮日志里 tearDownAll 均无 `adb uninstall failed` 输出；结合当前 `firstInstallTime` 被重置、`shared_prefs/` 不存在的事实，至少一次对 `com.mindful.android.jiii.debug` 的卸载实际成功。日志只保留失败行，"哪一轮、以哪个包名成功"无法从日志定论，如实记为未完全定位；但"卸载发生过"由设备状态确证。
3. `install -r` 不能恢复已卸载的数据：`-r` 仅对已安装包保留数据；包卸载后数据目录已删除，再装回得到全新空目录。R1 每轮的恢复动作恢复的是 APK 本体，不是数据。
4. 因此"未删旧规则/数据"不成立：即使 uninstall 是 harness 自动副作用而非人工操作，最终结果是 8 条规则及全部 events、observations、feedback、draftOperations、fixture 数据丢失，与人工 `pm clear` 等价。

## 损失范围与可恢复证据（已有归档快照，本审计未改动原件）

逐份清点见 `artifacts/R4-DATA/recoverable-prefs-inventory.txt`。要点：

| 快照 | 时间 | rules | events | observations | feedback |
|---|---|---|---|---|---|
| `R4-AI-OFFLINE/prefs-after-restart.xml` | 13:49（最新最全） | 8 | 5906B | 6799B | 1769B |
| `R4-AI-OFFLINE/prefs-{rule-added,after-save,resumed}.xml` | 13:38–13:46 | 7–8 | 有 | 有 | 有 |
| `R3-TIMELINE/prefs-*.txt`（3 份） | 10:49 | 7 | 有 | 未导出 | 有 |
| `R2-EXPIRY/prefs-*.txt`（4 份） | 09:21–09:38 | 7 | 有 | 未导出 | 有 |
| `R2-FEEDBACK/prefs-baseline.xml` 等 | 08:55–09:16 | 4–6 | 有 | 未导出 | 部分 |
| P3/P2/P1-RUNTIME prefs（4 份） | 04:59–06:22 | 2–4 | 有 | 未导出 | 未导出 |

- 最近完整快照 = `artifacts/R4-AI-OFFLINE/prefs-after-restart.xml`（13:49:55，8 条规则全字段 + state + events + observations + feedback + feedbackOperations），距数据被清约 30 分钟。丢失窗口仅限其后 R4-NATIVE-R1 会话写入的 fixture（每轮 UUID、enabled=false，属测试残留，无保留价值）。
- `observations` 仅 R4-AI-OFFLINE 目录 4 份快照含有；更早快照只覆盖 rules/events/feedback。
- 快照为 XML，可用于人工核对/重建；本审计未做任何回写，是否恢复、如何恢复由主控决定。

## 未定位/未验证

- 各轮 uninstall 实际成功的包名与精确时点（flutter tool 不打印成功 uninstall）。
- flutter tool 漏掉 applicationIdSuffix 的机制（只读边界，未深挖）。
- 未读/打印任何 adbkey 或凭据；未派新代理；未提交 git 变更。

## 接线需求（供主控决策）

1. 更正 R4-NATIVE-R1 交接卡：删改"未删旧规则/数据"，改为"工具 tearDown 自动卸载导致 supervision 数据全部丢失，损失与可恢复快照见 R4-DATA 审计"。
2. 后续 `flutter test -d` 前先备份 run-as prefs，或改用不触发 tearDown 卸载的方式。
3. 如需恢复，`prefs-after-restart.xml` 是唯一含 observations 的完整快照；恢复操作超出本审计边界。
