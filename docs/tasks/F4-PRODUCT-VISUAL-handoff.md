# F4-PRODUCT-VISUAL 交接卡

- taskId: F4-PRODUCT-VISUAL
- status: **superseded（原 PopScope 测试场景不覆盖——pop 的是子路由而非 HomeScreen 自身，旧 callback 也会通过；已由 F4-R1-LEGACY-POPSCOPE-REWORK 以"PRODUCT root → push 真实 HomeScreen → pop HomeScreen 路由本身"+独立树旧 callback 红反例取代。F1 curly lint 修复仍有效；离线截图未生成；未做主树集成决策/产品验收）**
- 执行会话: 本线程（受管执行者，免费 devin/swe-2 档）
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- 工作目录: `C:\Projects\Jiii`（主树）
- 起点 HEAD: `c300c172b07de2f307912eef1a90a8f6bc258b14`（含 F1/F2 集成 + shizuku_api curly 修复）
- finalHEAD: 本卡提交后用 `git rev-parse HEAD` 采集并在主动回传中给出
- stoppedWriting=true（本卡读回核对后只读，随后主动回传，之后 idle）
- 证据缓存: `artifacts/F4-PRODUCT-VISUAL/evidence.txt`

## 实际改动（允许路径内）

| 文件 | 操作 |
|---|---|
| `app/lib/features/assistant_home/{controller,screen,widgets}.dart` | 仅加 `{}` 修 7 条 `curly_braces_in_flow_control_structures` info lint，无逻辑改动 |
| `app/test/features/assistant_home/legacy_home_popscope_test.dart` | 新增（**后经 F4-R1 判定场景无效并重写**）：原版本 push 子路由再 pop 子路由，HomeScreen 自身 onPopInvoked 不被触发，对 8ee00c4 无回归效力 |
| `docs/tasks/F3-FLUTTER-PRODUCT-VERIFY-handoff.md` | 边界修订：legacy 测试用替身 Scaffold 只验证路由参数，不冒称真实 HomeScreen PopScope 已验 |
| `docs/tasks/F4-PRODUCT-VISUAL-handoff.md` | 本卡 |
| `artifacts/F4-PRODUCT-VISUAL/` | 证据（ignored） |

## 验证结果（实测）

| 验证 | 命令 | 结果 |
|---|---|---|
| scoped analyze | `flutter analyze lib/features/assistant_home lib/features/shizuku lib/config/navigation/app_routes.dart lib/ui/screens/home/home_screen.dart test/features/assistant_home` | `No issues found! (ran in 19.8s)` — F1 7 条 + shizuku_api 1 条（已由主控 c300c17 修）全部清零 |
| focused | `flutter test test/features/assistant_home/` | `+8 All tests passed!`（7 旧 + 1 新 PopScope） |
| ~~新反例~~（F4-R1 更正） | `flutter test test/features/assistant_home/legacy_home_popscope_test.dart` | `+1` 但**场景无效**：pop 的是子路由，HomeScreen 的 PopScope 不触发，旧 callback 同样会通过；真实覆盖见 F4-R1 卡 |
| `dart format`（F4 范围内文件） | `dart format lib/features/assistant_home test/features/assistant_home` | 5 files formatted，纯排版 |

## 未完成 / 如实未验证

- **离线截图未生成**：`RepaintBoundary.toImage`/`OffsetLayer.toImage`/`toImageSync` 在 flutter_tester fake-clock 下全部挂起——`toImage` 需要真 raster 回合，`runAsync` 重新启用真 timer 又触发 pending-timer 不变量，`drawFrame` 在 runAsync 内死锁。3 次真实尝试（0 字节文件 + 2 次进程超时）后删除 capture 文件、如实标注未生成，不把任何 mock 图当设备验收。真实截图需主控侧 `flutter run`/`flutter drive` 或真机/模拟器进行。
- **真机/设备/ADB/安装/真实 Shizuku 授权/AI 端点** 未做。
- **release 构建** 未做（S12 离线 jar 阻塞）。
- F3 卡已更正：`legacy route still maps Map tab argument` 用替身 Scaffold 只验证路由参数与返回栈；真实 HomeScreen PopScope 由本卡 `legacy_home_popscope_test` 覆盖。

## 副作用与恢复

- 内存 Drift `AppDatabase` 在 `addTearDown` close；无设备/权限/AI 配置/用户数据/临时服务变更，无恢复需求。
- `docs/MOMENTUM-INTEGRATION-ANALYSIS.md` 保持 untracked 未动。
- 无推送、历史改写、删树或额外执行者派发。
