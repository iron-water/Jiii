# F3-FLUTTER-PRODUCT-VERIFY 交接卡

- taskId: F3-FLUTTER-PRODUCT-VERIFY
- status: **completed（product verify 执行完；F4 边界修订：legacy 测试仅验证新首页路由参数/返回栈，不冒称真实 HomeScreen PopScope 已验）**
- 执行会话: 本线程（受管执行者，免费 devin/swe-2 档）
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- 工作目录: `C:\Projects\Jiii`（主树）
- 起点 HEAD: `e766c68fc0675fa97ca2de4cdeaa46d94f7aab4a`（含 F1 集成 + F2-R1 + 旧 Home root-only exit 修复 8ee00c4）
- finalHEAD: 本卡提交后用 `git rev-parse HEAD` 采集并在主动回传中给出
- stoppedWriting=true（本卡读回核对后只读，随后主动回传，之后 idle）
- 证据缓存: `artifacts/F3-FLUTTER-PRODUCT-VERIFY/`

## 任务范围

在已集成 F1（`AssistantHomeScreen` 四 tab）+ F2（Shizuku Mindful 页）+ `8ee00c4`（旧 Home root-only exit）的主树上执行产品验证：
1. scoped analyze `assistant_home`/`shizuku`/`app_routes`/`home_screen`；
2. 全量 `app/test` Flutter 回归（基线 148+F2 新 7=155，再加本任务 7=162）；
3. 新增 `app/test/features/assistant_home/**` 真实 widget/controller 测试；
4. `dart format` 仅 F1 四个新 Dart + 本任务新测试；
5. 离线 RepaintBoundary 明暗视图截图尝试（如实报告未成功）。

## 允许路径与实际改动

| 路径 | 操作 | 说明 |
|---|---|---|
| `app/test/features/assistant_home/assistant_home_screen_test.dart` | 新增 | 7 用例，Fake api/notifier 注入，不碰 channel/DB |
| `app/lib/features/assistant_home/*.dart`（4 文件） | `dart format` 仅格式化 | 任务明确允许，纯排版无逻辑 |
| `docs/tasks/F3-FLUTTER-PRODUCT-VERIFY-handoff.md` | 新增 | 本卡 |
| `artifacts/F3-FLUTTER-PRODUCT-VERIFY/` | 新增 | 证据缓存（ignored） |

未碰 `shizuku_api.dart`、`app_routes.dart`、`home_screen.dart` 产品逻辑、共享入口、Momentum 未跟踪文档、其他 feature、依赖、原生、设备、AI、凭据。

## 验证结果（实测）

| 验证 | 命令 | 结果 |
|---|---|---|
| scoped analyze | `flutter analyze lib/features/assistant_home lib/features/shizuku lib/config/navigation/app_routes.dart lib/ui/screens/home/home_screen.dart test/features/assistant_home` | 8 issues，全部 `info curly_braces_in_flow_control_structures`；7 个在 F1 `a618a11` 交付文件、1 个 `shizuku_api.dart:125`，均 pre-existing 且不在本任务允许修改路径。本任务新增 test 自身 `analyze` 单独跑 `No issues found!` |
| 全量回归 | `flutter test` | `+162: All tests passed!`（155 基线 + 7 新） |
| assistant_home 新测试 | `flutter test test/features/assistant_home/assistant_home_screen_test.dart` | `+7: All tests passed!` |
| dart format | `dart format lib/features/assistant_home test/features/assistant_home` | 5 files formatted, 0 逻辑改动 |

## 新测试覆盖（真实行为，非镜像实现）

1. `four real tabs render without a centre add button`：四 tab 文案齐、无 FAB。
2. `capabilities tab exposes settings entry and real destinations`：设置入口、Shizuku/更新日志/未接入沙箱如实显示。
3. `usage read failure shows unknown — never a fabricated zero`：用量读取失败显示「暂不可确认」+「使用量暂不可确认」，断言无 `0 秒` 假值。
4. `stale in-flight snapshot cannot overwrite a newer read`：旧代次迟到回包被 `_generation` 丢弃。
5. `background suppresses reads; resume re-reads current generation`：`paused` 20s 内零调用，`resumed` 恢复读取。
6. `switching to conversation tab stops snapshot polling`：对话 tab 无 snapshot 轮询。
7. `legacy route still maps Map tab argument to legacy HomeScreen`：路由参数解析正确（`{tab:1}` → LEGACY-TAB-1 替身）；返回栈 pop 回 AssistantHomeScreen 正常，但**该测试用替身 Scaffold 验证路由参数与返回栈，不验证真实 HomeScreen 的 PopScope/SystemNavigator 行为**（F4 补真实 PopScope 反例）。

## 未完成 / 如实未验证

- **截图未生成**：RepaintBoundary→PNG 写出 0 字节、测试进程异常挂起（疑似 `_midnight` 跨日 Timer 与 fake 时钟交互），无法在验证预算内可靠产出；已删 capture 文件，**标注为未验证，不把任何截图为设备验收**。
- **真机/设备验收未做**：无 ADB/安装/真实 Shizuku 授权/权限授予/AI 端点。
- **release 构建未做**：S12 已记录离线 `flutter_embedding_release` jar 阻塞。
- **F1 产品文件 7 个 info lint** 为 `a618a11` 原交付残留，不在本任务允许修改路径；不改动以免越权。
- **48 页映射/视觉/动效**：未做人工/截图视觉验收，仅 widget 行为测试通过。

## 副作用与恢复

- 无设备、权限、AI 配置、用户数据或临时服务变更；无恢复需求。
- 仅允许路径文件 + ignored artifacts；`docs/MOMENTUM-INTEGRATION-ANALYSIS.md` 保持 untracked 未动。
- 无推送、历史改写、删树或额外执行者派发。


