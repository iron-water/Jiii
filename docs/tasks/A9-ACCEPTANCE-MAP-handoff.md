# A9-ACCEPTANCE-MAP 验收映射核对卡

- task: A9-ACCEPTANCE-MAP（只读核对 `docs/ACCEPTANCE.md` 未勾条目与既有任务/原始证据对应，区分"可按有限边界勾选"与"确实未验"，列 U5 后排队缺口）
- status: completed
- 工作树: `C:/Projects/Jiii`（root，只读核对；仅新建本卡；未改任何其他文件、未跑测试/设备/构建、未提交）
- 核对 HEAD: `8c4c40e`（`8c4c40e` = "test: verify AI transport against local HTTP server"，主控已集成 R8-R1）
- 会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 / high）
- stoppedWriting=true

## 核对口径

只按"已勾项有真实运行/构建证据"标准核对未勾项；单元/JVM/fake 测试只算模块证据，不算 Android 运行验收。旧卡矛盾处以 STATUS 记录的最新更正为准。未扫描凭证、`adbkey`。

## 未勾条目逐条核对

| 条目（原文） | 判定 | 证据 / 缺口 |
|---|---|---|
| 无效时间段、重复ID、非法类型整批拒绝，已有规则保留 | **模块证据已存在；设备运行未验** | `SupervisionRulesTest` `invalidInputRejectsTheWholeList`（非法 kind + 重复 id 双断言整批抛 `IllegalArgumentException`）、`malformedTypesAndRangesAreRejected`（startsAtMs>=endsAtMs、title 非 String、cooldown>1440、avoidApp 无包名），`SupervisionStorePersistenceTest` 版本迁移/同 ID 冲突。属 JVM 单测；UI 创建失败路径由 `supervision_screen_test.dart` 的 `save_failed` widget 测试覆盖。**不能在无设备证据时勾为运行验收。** |
| 监督启停、权限状态与真实服务状态一致；失败不显示已开启 | **可按有限边界勾选（基本成立）** | `P1-RUNTIME`：缺权限启用被拒且开关保持关闭（`enable-missing.png`）、通知被拒门禁、停用后 dumpsys 无 `SupervisionService`、`enabled=false`；`R3-REVOKE`/`R3-PERMISSION` 撤 usage 后服务停止。残留边界：停用后副标题短暂陈旧（P1-RUNTIME FAIL→手动刷新恢复）、引导页权限字段陈旧（P2-RUNTIME 已修并 PASS）。**建议在条内注明"最终一致，停用瞬间存在短暂陈旧展示"。** |
| 生效时段内任务提醒一次；结束时刻不再提醒 | **可按有限边界勾选（已有真实证据）** | `R1-SMOKE`（task 自然到点实际通知，taskSent）；`R2-EXPIRY`（暂停到期后约 0.93s 真实恢复提醒，规则未结束）。每个规则版本单次提醒由 N1 实现+单测。结束时刻不重复提醒的显式反例未单列——现有 `R2-EXPIRY` 的"到期前静默"采样是最近证据。**若接受该边界可勾并注明"提醒一次已实测；结束时刻不再提醒由冷却/版本单测+到期静默采样间接覆盖，未单独反例"。** |
| 冷却、停用、规则更新、服务重启不会制造过时或重复提醒 | **确实未验（部分覆盖）** | 已覆盖：冷却 ~60s 不重复（P1-RUNTIME）、停用清状态/停服务（多处）、规则版本变更去重（N1 单测 `ruleVersion`）。**未覆盖**：规则更新后旧上下文清除的设备反例、服务重启（BootReceiver）不产生重复/过时提醒的设备反例。R2-EXPIRY 的 force-stop 仅覆盖暂停态持久化，非"重启不重复提醒"。 |
| 熄屏/锁屏、权限撤销、未知前台有明确处理 | **部分已验，锁屏未验** | 熄屏清状态/未知前台：`R3-TIMELINE` `screenOff reason=screen_off`、唤醒恢复、unknown→known 均 PASS；`P3-SCREEN` 146s Asleep 无新增提醒（边界事件未归因）；权限撤销 `R3-REVOKE`/`R3-PERMISSION` PASS。**真实 keyguard 仍未 RUN**（设备无锁），且 P3-SCREEN 唤醒边界事件 `238d0cf8` 因果未闭合——**保持未勾正确**。 |
| 真机权限、后台与通知链路 | **确实未验** | 全部证据均在 API36 专用模拟器（JiiiM1/emulator-5584、JiiiIntegrationOnly/emulator-5586）；无真机、无 OEM、无物理后台存活证据。 |
| OS级重启、真实锁屏、OEM后台存活、物理磁盘失败与崩溃一致性（M2a 未勾） | **确实未验** | R2-EXPIRY 仅覆盖 force-stop 进程级重启；无 OS reboot、`reboot`/`boot_completed` 实采、无 OEM、无磁盘失败。 |
| 真实keyguard、OEM、OS内重启恢复及物理磁盘崩溃一致性（M2b 未勾） | **确实未验** | 同上；M2b 另有"观察列表截图"已验（R3-PERMISSION `screenshot-observations.png`）。 |
| **行为时间线与提醒反馈、延期/放行** | **确实未验（跨子系统关联未做）** | M2a 反馈（R2-FEEDBACK/R2-EXPIRY）与 M2b 时间线（R3-*）各自已验，但**没有把时间线观察与具体反馈/延期/放行事件关联的端到端证据**（例如：观察→提醒→延期→放行→恢复 在同一 session 的关联序列）。保持未勾正确，属真实开发缺口。 |
| 自然语言目标经AI生成策略草案，机主确认后执行 | **确实未验（外部条件阻塞）** | R7 隔离 AVD 用 fake transport 验证了 controller→MethodChannel→native commitDraft 链路 3/3；真实端点/密钥未提供。属外部依赖，非代码缺口。 |
| **AI不可用时本地已确认策略仍可执行** | **可按有限边界勾选（R4 已实测）** | `R4-AI-OFFLINE`：未配置/缺密钥时生成失败不联网不写规则；已保存配置下本地 task 规则真实提醒（`reminder-check.txt` 通知投递+`prefs-rule-added.xml` `taskSent:true`）；force-stop 后规则/事件保留。STATUS/R4 卡对此已有实测。**可勾，注明"离线本地任务提醒已实测；AI 不可用下已确认规则仍执行"。** 注意：该条主语是"已确认策略"（本地规则），非"AI 生成确认后执行"——后者仍受真实端点阻塞。 |
| B站、微信视频号、小红书、YouTube Shorts、Instagram Reels逐项适配与版本记录 | **确实未验** | M4-SCOUT 只读侦察：YT/IG 有上游规则分支但当前版本未运行；国产三家无页面特征证据，不能猜。M4A/M4B 仅做注册元数据收敛与 URL 边界修复，不等于适配验收。 |
| 目标手机后台存活、重启恢复、权限撤销、规则变更及防沉迷行为实测 | **确实未验** | 全部模拟器证据；无真机。 |

## 建议更正（精确到文件）

`docs/ACCEPTANCE.md` 建议改动（仅列出建议，本任务未改文件）：

1. "监督启停、权限状态与真实服务状态一致" → 建议勾 `[x]` 并附注 `(P1-RUNTIME/R3-REVOKE；停用瞬间副标题短暂陈旧已记录，最终一致)`。
2. "生效时段内任务提醒一次；结束时刻不再提醒" → 建议勾 `[x]` 并附注 `(R1-SMOKE/R2-EXPIRY；提醒一次实测，结束不提醒由冷却+版本单测+到期静默采样间接覆盖)`。
3. "AI不可用时本地已确认策略仍可执行" → 建议勾 `[x]` 并附注 `(R4-AI-OFFLINE：缺密钥不联网，本地 task 真实提醒，force-stop 数据保留)`。
4. "无效时间段、重复ID、非法类型整批拒绝" → **不勾**，建议改为子项注释 `模块单测已覆盖（SupervisionRulesTest），设备运行验收未做`。
5. 其余未勾项全部保持未勾正确；其中 P3-SCREEN 唤醒边界事件 `238d0cf8` 因果未闭合属已知未解。

## U5 后排队：不依赖用户的必要开发缺口

按 PLAN/CONTRACT 既有需求与真实代码缺口，不新增功能：

| 缺口 | 性质 | 建议任务边界 |
|---|---|---|
| 时间线↔反馈/延期/放行端到端关联 | 未勾验收项、无关联证据 | 在专用 AVD 同一 session 跑"观察→提醒→snooze/allow→resume→时间线"完整序列；仅模拟器，不触真机/AI。 |
| 规则更新/服务重启不制造过时或重复提醒的设备反例 | 未勾验收项 | 改既有规则版本后观察去重；`BootReceiver`/服务重启恢复不重复提醒；force-stop→重启反例。 |
| 真实 keyguard 熄屏/锁屏反例 | 未勾验收项 | 需可设锁屏的 AVD/真机；当前 JiiiM1 无锁。在专用隔离 AVD 设锁屏复测 P3-SCREEN 边界事件归因。 |
| OS 级 `reboot`/`boot_completed` 恢复 | 未勾验收项 | 专用 AVD `emu reboot`/`adb reboot` 后 `enabled`/session/观察持久化核验。 |
| saveRules 整批拒绝的设备/UI 运行验收 | 模块单测已绿、运行未验 | UI 注入非法/重复规则观察整批拒绝且旧规则保留；属运行验收补测，非新功能。 |

真机/OEM/物理磁盘项、真实 AI 提供商端点属**外部依赖**（机主提供），不列为可主动排队缺口。

## 未验证边界

- 未重跑任何测试/设备；全部判定基于既有任务卡、STATUS、测试源码与 ACCEPTANCE 文本的只读对照。
- "可勾"项均附边界注记；最终是否勾选由主控决定。
- U5（AI 应用多选）任务书已读，当前在独立会话开发中，与本核对无关；未触碰其任务书/STATUS 未提交变更。
