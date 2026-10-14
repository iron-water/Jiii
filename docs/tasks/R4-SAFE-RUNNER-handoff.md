# R4-SAFE-RUNNER 测试安全收尾交接卡

- task: R4-SAFE-RUNNER（把 tearDownAll 卸载事故固化为硬性 runner 门槛）
- status: completed（脚本 + README 已提交；仅静态/注入式验证，未触任何设备）
- 工作树: `C:/Users/mio/.codex/worktrees/r4-native-bridge/Jiii`
- 起点 HEAD: `2108e55`（docs: add R4-NATIVE-R1 handoff）
- 提交: `02ad2ff`（test: add gated native integration runner (JiiiIntegrationOnly only)），新增 `scripts/verify-native-bridge.ps1` + `app/integration_test/README.md`，110 行
- 会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 免费档）
- stoppedWriting=true

## 更正声明（不覆盖原证据）

R4-NATIVE 与 R4-NATIVE-R1 交接卡中"未删旧规则/数据"的表述**错误**：`flutter test -d` 的 tearDownAll 自动 `adb uninstall` 清掉了 emulator-5584 上 `com.mindful.android.jiii.debug` 的全部数据。事实链见主控已核对的 `docs/tasks/R4-DATA-handoff.md`；数据已由 R4-RESTORE 从 `prefs-after-restart.xml` 快照恢复。此处只做更正记录，不改原卡、不改原日志。

## 实现（`scripts/verify-native-bridge.ps1`）

硬性门槛，任一不符即 `Write-Error` 拒绝，无 Force/Wipe/SkipSafety 参数：

1. `-Serial` 必须精确等于 `emulator-5586`（拒绝 emulator-5584/JiiiM1/真机/缺 serial）——静态检查，先于此不触设备。
2. `adb -s <serial> emu avd name` 必须精确返回 `JiiiIntegrationOnly`（第一行精确匹配，非模糊）。
3. `pm list packages` 中不得出现 `com.mindful.android` 或 `com.mindful.android.jiii.debug`（存在即判定 AVD 不洁净并拒绝）。
4. 全部通过后才 `flutter test <TestTarget> -d <Serial>`，原样透传退出码。

runner 不创建 AVD、不安装、不卸载、不清数据、不改时钟、不 kill-server、不碰其他设备。

## 验证（全部无真实设备写入）

| 检查 | 方式 | 结果 |
|---|---|---|
| PS 语法 | `Parser::ParseFile` AST 错误数 | 0（修复一处 `$Serial:` 变量解析歧义后通过） |
| 拒绝：错 serial | `-Serial emulator-5584`，假 adb 路径 | 拒绝于静态门槛，adb 从未被调用 |
| 拒绝：AVD 名不符 | 假 adb 返回 `JiiiM1` | 拒绝，报实际名 vs 要求名 |
| 拒绝：debug 包在位 | 假 pm 输出含 `com.mindful.android.jiii.debug` | 拒绝 |
| 拒绝：base 包在位 | 假 pm 输出含 `com.mindful.android` | 拒绝 |
| 放行链路 | 干净假 pm + stub flutter.bat | 调 `flutter test … -d emulator-5586`，退出码 7 原样透传 |

假 adb/stub 均为临时注入文件，未调用真实 adb、未触 emulator-5584 或任何设备。

## README 要点（`app/integration_test/README.md`）

明示 tearDownAll 自动卸载事故、禁止在含数据设备跑 `flutter test -d`、唯一入口为 verify-native-bridge.ps1、隔离 AVD 跑完即视为脏需人工重建、"3/3 绿不等于数据安全"。

## 未验证边界

- 未在任何真实设备上执行 runner（任务要求不动设备）；门槛逻辑只经注入式验证。
- `JiiiIntegrationOnly` AVD 尚未由任何人创建；runner 不负责创建，届时缺 AVD 会在 `emu avd name` 处拒绝——符合设计。
- 未重跑 harness、未恢复/安装/卸载、未碰恢复后的 app；未改产品源码/Gradle/现有测试；未派代理。
