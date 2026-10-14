# V7-ENTRY AI 入口修复验证交接卡

- task: V7-ENTRY（root `db86795` onboarding 加 AI 策略草案入口 + Row→Wrap，验证行为不越权）
- status: completed — **Flutter widget 测试 48/48 全绿（原 44 + 新 4），debug APK 构建成功**
- 工作树: `C:/Projects/Jiii`（root；仅新增 `app/test/onboarding/ai_policy_entry_test.dart`、写 `artifacts/V7/`、本卡；未提交）
- 验证 HEAD: `db86795c37e95015405663f2d5103d391808743e`（fix: expose AI policy configuration before supervision permissions）
- 会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 免费档）
- stoppedWriting=true

## 源码核验（root db86795 实测 diff）

- `onboarding_screen.dart` 唯一改动：overlay 按钮区 `Row` → `Wrap`（防挤压换行），新增 `TextButton.icon("AI 策略草案")` → `Navigator.pushNamed(AppRoutes.aiPolicyPath)`（`/aiPolicy` → `AiPolicyScreen`）。监督入口/Skip/Finish Setup/权限门禁逻辑零改动。
- AI 路由在 `app_routes.dart` 已存在（非新增接线）；`AiPolicyScreen` 不依赖监督权限。

## 新增测试（`app/test/onboarding/ai_policy_entry_test.dart`，4 项 widget 反例）

| 测试 | 断言 |
|---|---|
| AI entry navigates to aiPolicy route with all permissions denied | 全权限 denied 下点"AI 策略草案"仍到 fake ai policy route |
| returning from AI page does not mark onboarding done | pop 回 onboarding 后 `markOnboardingDone` 未调、`isOnboardingDone` 仍 false、仍在 OnboardingScreen |
| supervision entry and skip button remain after AI entry added | "AI 策略草案"+"监督与提醒"+Skip 共存；监督入口 pop 不标 done |
| permission gate unchanged: finish setup stays disabled | 末页 Finish Setup `onPressed==null`（权限全 denied），`markOnboardingDone` 未调 |

测试基建：`_NoPermissionsNotifier`（PermissionNotifier 全拒）、`_SpySettingsNotifier`（override `init` 避开 DriftDbService，计 `markDoneCount`）、`MethodChannelService` mock `getDeviceInfo` + `setUpAll init()` 填 `late _deviceInfo`（PermissionsPage.build 需要）。

## 实际命令与结果

| 命令 | 结果 |
|---|---|
| `flutter analyze --no-pub app\test\onboarding app\lib\ui\onboarding app\lib\ui\screens\home` | 首轮 2 unused-import warning → 删后 **No issues found**（`analyze2.log`） |
| `flutter test --no-pub test`（全量） | **48/48 All tests passed**（`test-all.log`）——44 基线 + 4 新增 + onboarding 原 2 |
| `flutter build apk --debug --no-pub` | 24.4s `√ Built app-debug.apk`（`build.log`） |

仅 Flutter 源码变化，按任务书未重跑 native 72 项。

## 产物

- `artifacts/releases/Jiii-AI-entry-debug.apk`，size=202,310,851 B，SHA256=`E1EE52FE7BF803BE705512ED15FE0AD413AC55D876B37ABDE358F549A4AA0696`（`SHA256-AI-entry.txt`）。构建输入 HEAD=`db86795` + 未跟踪新测试文件（测试不入 APK）。

## 未验证边界

- 未跑 `flutter test -d`/integration_test/harness；未触设备/AVD/权限/真实 AI；未提交 git。
- 新增测试文件未提交（任务书允许新增到 `app/test/onboarding/**`，未授权提交）。
- APK 未安装验证；`Row→Wrap` 视觉换行未做截图/真实窄屏验证（仅逻辑层）。
- `?? adbkey` 既有未跟踪文件未触碰。
