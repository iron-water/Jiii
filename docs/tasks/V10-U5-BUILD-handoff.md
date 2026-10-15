# V10-U5-BUILD 构建交接卡

- task: V10-U5-BUILD（主树当前产品 debug APK 构建，U5 集成后候选包）
- status: completed — **assembleDebug 197.0s 成功，APK 已产出并复制**
- 工作树: `C:/Projects/Jiii`（root 主树；仅写 `artifacts/V10-U5-BUILD/`、`artifacts/releases/Jiii-app-picker-debug.apk`、本卡；未提交）
- 构建输入 HEAD: `cbe765061fc8f5d05a1903abb35453badf7fc42a`（含 U5 实现 `53f1275` + V9 修正 `d5f09a9` + 主控文档 `3fe5ed8`/`34ecefb`/`cbe7650`）
- 会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 / high）
- stoppedWriting=true

## 构建

```powershell
cd C:\Projects\Jiii
pwsh -NoProfile -File scripts\verify.ps1 -Task Build
# Running Gradle task 'assembleDebug'... 197.0s
# √ Built build\app\outputs\flutter-apk\app-debug.apk   （build.log，exit 0）
```

无重跑已过测试、无设备、无模型 API；构建期仅 Gradle 版本/AGP/KGP/NDK 弃用提示（不阻塞，未改配置）。

## 产物

| 项 | 值 |
|---|---|
| 文件 | `artifacts/releases/Jiii-app-picker-debug.apk` |
| SHA256 | `0BBA54262D71512E9C2BED36143C329980FEF9408888E8E1A4A8F82799D4C80C` |
| 大小 | 215,186,094 字节 |
| 构建输入 HEAD | `cbe765061fc8f5d05a1903abb35453badf7fc42a` |
| 构建命令 | `verify.ps1 -Task Build` → `flutter build apk --debug --no-pub` |
| 旧包 | `Jiii-AI-entry-debug.apk`（202,310,851 字节）保留未覆盖 |

主控文档边界：`docs/STATUS.md` 主控未提交变更（+4 行记录 V9/U5/A9 收取）**未动**；`docs/tasks/R10-U5-DEVICE.md`（主控新建）未动；`adbkey` 未读未动。

## 收尾状态

- 未改代码/配置/依赖/STATUS；未提交 git。
- 未触设备/AVD/adbkey/全局配置；未杀进程、未删锁。
- 仅产出 APK、build.log、本卡；隔离设备 UI 验收由主控另行派发（R10），不在本任务范围。

## 未验证边界

- APK 仅构建成功+hash；未安装、未运行、未做设备 UI 验收（由 R10 承担）。
- 构建期 Gradle/AGP/KGP/NDK 弃用提示为既有警告，未处理。
