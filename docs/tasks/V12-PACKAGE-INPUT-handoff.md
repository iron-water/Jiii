# V12-PACKAGE-INPUT 包名保真验证交接卡

- task: V12-PACKAGE-INPUT（核对 R11 设备上手填 `org.manual` 在 IME/弹层边界变 `org.manuagle` 的源码路径 + 定向回归 + 构建）
- status: completed — **screen/picker 无字符串替换路径确认；37/37 定向测试过；分析无问题；新 APK 构建成功**
- 工作树: `C:/Projects/Jiii`（root 主树 main；仅改 1 个测试文件 + 新建本卡/artifacts；未改产品/依赖/配置/STATUS/设备）
- 核对 HEAD: `a0f3ecf`（autocorrect:false/enableSuggestions:false 修复提交）；构建时 HEAD `a92fa8e`（仅 R11 卡+STATUS 文档前进，app 源码不变）
- 验证后 HEAD: `dfe9707a40bee938cada435ba1eb7b3cc00ca42a`（本任务测试 `69c2f2e` + 卡提交，main 分支）
- 会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 / high）
- stoppedWriting=true

## 根因核对（screen/picker 无替换路径）

`ai_policy_screen.dart` 与 `ai_policy_app_picker.dart` 中包名字串全程**无替换/大小写变换**：
- `_allowedPackages` 仅 `split(RegExp(r'[\s,，]+'))` 分隔、`where` 非空——不 touch 字串内容。
- `trim()` 只用于 endpoint/model 与 picker 内 `packageName.trim().isNotEmpty` 判空、`name/packageName.toLowerCase()` 仅用于**搜索比较**，均不写回包名本身。
- picker 传出的是 `Set<String>` 包名原样；`sendingPreview.allowedPackageNames` 与 `transport.sent` 实测含完整字串。

结论：IME 把 `org.manual` 变形为 `org.manuagle` 属输入层（输入法 autocorrect/suggestion），主控 `a0f3ecf` 给 `_packages` TextField 加 `autocorrect:false`/`enableSuggestions:false` 是直接对症修复；代码层无第二条可改路径。**不假称 IME 实机已解决**——widget 测试不驱动真实 IME，设备复测由后续隔离任务承担。

## 定向回归与保真断言（`artifacts/V12/`）

```powershell
flutter test --no-pub test\features\ai_policy
# test.log: 37/37 PASS（picker 7 + ai_policy 18 + transport 6 + entry 等）
# test-r1.log: 新增保真断言首跑红——期望值顺序错（allowedPackageNames 经 sort，org.manuagle<org.manual），修正后 test-r2.log 37/37 PASS

flutter analyze lib\features\ai_policy test\features\ai_policy
# No issues found! (43.9s, analyze.log)
```

`ai_policy_app_picker_test.dart` 既有"confirm retains manual packages..."测试增补两种相似英文包名 `org.manual`/`org.manuagle`：手填两包名→picker 确认→`sendingPreview` 与 `transport.sent` 均断言含完整 `org.manuagle` 字串（独立断言两相似串不塌缩为公共前缀）。首轮红为期望 list 排序写错（`org.manuagle` 排在 `org.manual` 前），修正期望值后绿——测试自身问题，非产品 bug。

## 产物

| 项 | 值 |
|---|---|
| 文件 | `artifacts/releases/Jiii-package-input-debug.apk` |
| SHA256 | `8F64A062189574347E5E8EB24F72E246DE0C0F069AC6898718B8AFF052E0328C` |
| 大小 | 215,186,094 字节 |
| 构建输入 | app 源码 @ `a0f3ecf`（构建时 HEAD `a92fa8e` 仅文档差异） |
| 旧包 | 各既有 release 保留未覆盖 |

## 边界与未验证

- IME 实机保真**未验证**：widget 测试无法驱动真实输入法；`autocorrect:false`/`enableSuggestions:false` 是对症修复，是否消除设备上 `org.manual→org.manuagle` 需隔离设备实测。
- APK 仅构建成功+hash，未安装未运行。
- 未跑原生/摘要全测、未触设备/STATUS/`adbkey`。

## 改动清单（本任务产生）

- `69c2f2e` `test: assert full-string package fidelity through picker`（测试提交）
- 本卡提交（文档，单独）
- `artifacts/V12/`：test.log、test-r1.log、test-r2.log、analyze.log、build.log（ignored）
