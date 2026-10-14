# R6-AI-ENTRY 未授权入口补验交接卡

- task: R6-AI-ENTRY
- status: completed
- 会话: `01a139a2-6be9-7d10-a99c-a6e42e043f74`（devin/swe-2 免费档；普通 adb/UIA 命令，无模型 API、无真实 AI 请求、无外部密钥）
- 执行线程 cwd: `C:\Users\mio\.codex\worktrees\c0b7\Jiii`（该树 HEAD=`8155d6f`，仅历史产物；**不作为构建输入**）
- 显式 workdir: `C:/Projects/Jiii`（root）
- root 开工 HEAD: `0a77f870090043dba46691a7e7432a9ba90ecf1b`；收尾 root HEAD: `0a77f870090043dba46691a7e7432a9ba90ecf1b`（未变、未提交）
- 构建输入（V7 卡记录）: `db86795` + 未跟踪测试文件；本卡不重复构建
- 设备: emulator-5584（JiiiM1，本轮未重启）
- 包: `com.mindful.android.jiii.debug`，versionCode=120 / versionName=1.2.0
- 固定包: `artifacts/releases/Jiii-AI-entry-debug.apk`，SHA256=`E1EE52FE7BF803BE705512ED15FE0AD413AC55D876B37ABDE358F549A4AA0696`（实测一致）
- stoppedWriting=true

## 验证窗口（设备 GMT）

- 开工: Wed Oct 14 23:46:02 GMT 2026，uptime 3:08
- 收尾: Wed Oct 14 23:56:36 GMT 2026，uptime 3:19

## 备份与签名核对（passed）

- `pre-device.txt`: 安装前 date/uptime/包信息/监督 prefs md5/services。
- `pre-prefs.xml` + `pre-uniqueprefs.xml` + `pre-dirs.txt`: 安装前 SharedPreferences 全量备份与目录清单。`jiii_supervision_v1.xml` MD5=`62dc576ddc585459ffed49d067619eec`。
- aapt badging: `name='com.mindful.android.jiii.debug' versionCode='120' versionName='1.2.0'`。
- apksigner: Signer #1 `CN=Android Debug`，SHA-256=`0ec86f110d9872f81fb90748fad1c9df96e8be66173ede017810102ee4a08076`，与 R5 已装包 digest 一致 → 可替换。
- `install -r` 退出码 0（Success），lastUpdateTime 23:28:13 → 23:46:21。

## 安装后数据保持（passed）

- `post-prefs.xml` 与 `pre-prefs.xml` 逐 key 语义 diff（python JSON 归一化）: **ALL IDENTICAL**——rules=8、events=20、observations=21、feedback=6、feedbackOperations=6、`enabled=false`、notificationPermissionRequests=2。
- 收尾 `jiii_supervision_v1.xml` MD5 仍 `62dc576ddc585459ffed49d067619eec`。

## AI 入口与配置（passed）

- `onboarding.png`/`onboarding-ui.xml`: 引导页顶部 **AI 策略草案 / 监督与提醒 / Skip** 三按钮并排（bounds [188,132][522,258] 起），清晰可见、无溢出。
- `ai-page.png`/`ai-page-ui.xml`: 点击"AI 策略草案"进入真实 `AiPolicyScreen`（`AI 策略草案`标题 + HTTPS 端点/模型/密钥 EditText + 说明文案 + "保存端点和模型" + "向上述端点生成草案"），初始"请求端点：未配置"。
- 输入 `https://example.invalid/v1/chat/completions` + `test-model`（密钥留空），点"保存端点和模型"：`saved.png`/`saved-ui.xml` 出现"已保存端点和模型；密钥仅保留在本次页面会话"与"请求端点：https://example.invalid/v1/chat/completions"——**未点生成、未联网**。
- 配置真实落盘: `files/ai_policy_config.json`（FileAiPolicyConfigStore，非 SharedPrefs——与任务书一致），内容 `{"fullEndpointUrl":"https://example.invalid/v1/chat/completions","model":"test-model"}`，无密钥字段。`config-location.txt` 含 find/grep 证据。

## 引导门禁不变（passed）

- 保存后 `input keyevent 4` 返回：落回 onboarding 首页（`back-onboarding.png`/`back-ui.xml`），"Master Focus." 仍在 → **引导未完成**。
- `perm-page.png`/`perm-page.xml` + `perm-page-after-tap.xml`: Skip 到第 4 页 Essential Permissions，5 项权限全 Not allowed，点击 Finish Setup **无导航**（页面不变）→ 确认门禁禁用，未因保存 AI 配置放行。

## 重进配置保留/密钥空（passed）

- `reenter.png`/`reenter-ui.xml`: 重新进入 AI 页，端点=`https://example.invalid/v1/chat/completions`、模型=`test-model` 均回填；密钥 EditText `text=''`、`password=true`（空）；"请求端点：https://example.invalid/v1/chat/completions"。

## 监督入口与旧数据（passed）

- `supervision.png`/`supervision-ui.xml`: "监督与提醒"入口正常打开本地监督页：启用监督 Switch 关/"监督服务已停止"、权限卡（使用情况访问未授权/通知权限未允许）、当前观察=暂无、**规则 (8)** 逐条渲染。
- `final-state.txt`: `dumpsys activity services`=(nothing)；GET_USAGE_STATS=`default`（rejectTime 记录，未授予）、POST_NOTIFICATION=`ignore`、SYSTEM_ALERT_WINDOW 未授予——**权限全程未授予、未改变**；进程 u0_a220 pid 7549 存活。

## 过程中如实记录：Gboard stylus 演示干扰

- emulator 触控源含 STYLUS，每次 EditText 聚焦触发 Gboard "Try out your stylus" 演示层，`input text` 落入演示框（见 `demo3.png`/`demo4.png`）。
- 解法：`input keyevent 4`（Back）关闭演示后不再 tap 输入框，字段保持 focused，`input text` 经 commitText 直达字段。未改 IME、未改权限、未写 Gboard 数据（其 shared_prefs 非本包无权访问）。
- 副作用：首轮 `%` 转义失误输入 `https%://` 后经 MOVE_END+DEL 全清重填正确值，最终字段内容以 `e3.xml`/`e4.xml`/`saved-ui.xml` 为准。

## 结果矩阵

| 用例 | 结果 | 证据 |
|---|---|---|
| 固定包 SHA256 核对 | passed | E1EE52FE…4AA0696 一致 |
| applicationId+签名可替换 | passed | apksigner digest 一致 |
| install -r 退出码 0 | passed | Success；lastUpdateTime 更新 |
| prefs 逐 key 全同（8/20/21/6/6, enabled=false） | passed | pre/post diff=空；MD5 不变 |
| 引导页 AI 入口可见不溢出 | passed | onboarding.png/xml 三按钮并排 |
| 点击进入真实配置页 | passed | ai-page.png/xml |
| 保存 example.invalid/test-model 不联网不填密钥 | passed | saved.png/xml + ai_policy_config.json |
| 返回引导未完成、Finish Setup 仍禁用 | passed | back/perm-page-after-tap 无导航 |
| 重进配置保留/密钥空 | passed | reenter.png/xml（密钥 pwd=true 空） |
| 监督入口旧数据在、服务关闭 | passed | supervision.png/xml + services=nothing |
| 权限全程未授予/未变 | passed | appops default/ignore |
| 真实联网生成/commitDraft | notRun | 任务书禁止，未点生成 |

## 未做事项

- 未跑 integration_test/flutter test/-d/任何 harness；未 uninstall/clear-data；未全局 ADB；未改时钟/权限；未触其他设备；未发真实 AI 请求；未改源码/提交/推送；未读机器密钥/adbkey；未安装其他应用。

## 证据清单（`artifacts/R6-AI-ENTRY/`）

| 文件 | 内容 |
|---|---|
| pre-device.txt / pre-prefs.xml / pre-uniqueprefs.xml / pre-dirs.txt | 安装前备份 |
| post-prefs.xml | install -r 后 prefs（语义全同） |
| onboarding.png / onboarding-ui.xml | 引导页 AI 入口可见 |
| ai-page.png / ai-page-ui.xml | AI 配置页初始态 |
| filled-ui.xml / e2/e3/e4.xml | 字段填入过程核对 |
| saved.png / saved-ui.xml | 保存成功提示 + 请求端点回显 |
| ai-config.json / config-location.txt | FileAiPolicyConfigStore 落盘位置与 JSON 内容 |
| back-onboarding.png / back-ui.xml | 返回引导未完成 |
| perm-page.png / perm-page.xml / perm-page-after-tap.xml | 权限页 + Finish Setup 禁用证据 |
| reenter.png / reenter-ui.xml | 重进配置保留/密钥空 |
| supervision.png / supervision-ui.xml | 监督页旧数据 |
| final-state.txt | 收尾 date/包/md5/appops/服务/进程 |
| focus-check/demo2-4/model-tap/next/state.png | Gboard stylus 演示干扰过程证据 |

stoppedWriting=true
