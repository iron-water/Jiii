# V15-U7-INTEGRATED 整合验证交接卡

- task: V15-U7-INTEGRATED（U7 可选本地上下文接入主树后完整回归 + 构建）
- status: completed — **完整 flutter test app/test 94/94 通过、定向 analyze 无问题、testDebug/release 源集边界核实、debug APK 构建成功**
- 工作树: `C:/Projects/Jiii`（root 主树 main；仅新建本卡/artifacts，无测试修订；未改产品/依赖/gradle/原生/STATUS/设备）
- 核对 HEAD: `70697ed789ac288056781750a564181e6e698cb3`（含 U7 `e8a36f9` + V14 修正 `9c8f577` + D 系集成；期间主控文档前进）
- 会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 / high）
- stoppedWriting=true

## 验证命令与结果（`artifacts/V15-U7/`）

```powershell
cd C:\Projects\Jiii\app
flutter test --no-pub test
# test.log: 94/94 PASS, exit 0（含 context16 + picker7 + ai_policy18 + supervision19 + onboarding/entry + transport 等）

flutter analyze lib\features\ai_policy test\features\ai_policy
# No issues found! (11.0s, analyze.log, exit 0)
```

## testDebug/release 源集边界（主控 5e92d39 移动后核实）

- `app/android/app/src/testDebug/java/.../DebugControlProtocolTest.kt`：存在，注释明确 `Debug-only tests: release variants do not contain DebugControlProtocol`。
- `src/test/**` 与 `src/main/**` 中 **无** `debugcontrol`/`DebugControl` 引用（`Select-String` 无匹配）——release/main 源集不引用 debug-only 类。
- 无 `src/release/` 目录。
- 未重复旧原生 72 或 D1 相同 JUnit（任务书范围外）。

## 构建

```powershell
# JAVA_TOOL_OPTIONS 进程级低内存（与此前 V13-R1 build-r3 相同、日志显式 Picked up）
flutter build apk --debug --no-pub
# build.log: assembleDebug 90.0s √ Built, exit 0
```

| 项 | 值 |
|---|---|
| 文件 | `artifacts/releases/Jiii-ai-context-debug.apk` |
| SHA256 | `A96604F94B38DFE7E4477C6E37A036E3C6F1F467BEDF1C03EDC6AACD9D26E613` |
| 大小 | 215,186,094 字节 |
| 构建输入 HEAD | `70697ed789ac288056781750a564181e6e698cb3` |
| 构建方式 | 正常 `flutter build apk --debug`（产品 `lib/main.dart`，非 harness）；`JAVA_TOOL_OPTIONS` 低内存进程级生效 |
| 旧包 | 各既有 release 保留未覆盖 |

## 边界与未验证

- APK 仅构建成功+hash；未安装、未运行、无设备/真机/真实 AI/外网/密钥/GUI。
- 测试修订：无（全部通过，无需修正）。
- `adbkey` 未读；STATUS/gradle.properties/全局未改；未杀进程。

## 改动清单（本任务产生）

- `artifacts/V15-U7/`：test.log、analyze.log、build.log（ignored）
- `docs/tasks/V15-U7-INTEGRATED-handoff.md`：本卡
- 无测试修订提交（全部通过）。
