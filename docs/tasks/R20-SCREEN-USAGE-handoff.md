# R20-SCREEN-USAGE 交接卡

## 范围与边界
- 新候选 `Jiii-screen-usage-debug.apk` 保留数据 install-r + **screenUsage 只读查询**真实链路验收。纯 ADB + `jiii-control.ps1`；无 reboot/权限/白名单/规则/config 变更、无 harness/卸载/清数据/build/真实 AI/GUI 点击。
- 仅 `JiiiIntegrationOnly`/`emulator-5586`；仅 `C:\Projects\Jiii\artifacts\R20-SCREEN-USAGE\` + 本卡；不改源码/STATUS/提交；不触 adbkey。
- **设备仅启动一次**（沿 R18 教训），结尾 `emu kill`。

## 环境
- 工作树根 `C:\Projects\Jiii`（主树）。开工 HEAD `84f423391b6cf210de85a9678143940c50eae3e1`，收尾 HEAD `0d35d7e35db9d61aaa9721b00b124a6f3f8ed3ce`（他线程推进，本任务未改源码）。
- 设备 `emulator-5586` / `JiiiIntegrationOnly`，`-no-snapshot-load -gpu swiftshader_indirect`。**结束 `emu kill`，AVD 保留**。
- 模型 devin/swe-2（免费）。

## 安装（passed，pull 核 hash 防 R17 重演）
- 本地候选 SHA256=`B7A37699241AC9BA38C35A1E310D17E2E7292E719533926A88F460C80B96DA4B`/215186094B。
- `install -r` EXIT=0 Success；pull `installed.apk` 实测 hash=`B7A376…4B` **匹配**（文件保留）。证据 `install.txt`/`installed.apk`/`pkg-before/after.txt`。

## screenUsage 核心查询（passed）
- `am start -a android.settings.SETTINGS` 发出系统设置启动 intent（`am-start.txt`：Starting Intent）。**更正**：`resumed.txt` 实为 0 字节空文件；Settings 前台证据实际来自另一命令的 dumpsys 输出（`topResumedActivity=…SettingsHomepageActivity`、`mFocusedApp=…settings`），**未落独立文件**，故"resumed 已核"不能引用 `resumed.txt`。结果证明实际读取链路返回正数，**不称秒表精度或与约 10 秒精确对应**；`resumed`/`apps` 不为补证重启。未点击任何设置/未改时钟。
- 等 ~10s 用**设备时钟** `date +%s%3N` 构造 end≤now（now=1792133572579）、start=now−300000（近 5 分钟），`packageNames=[com.android.settings,org.example.never_installed]`（`args-screenUsage.json`）。
- 响应 `ok=true`：`schemaVersion=1`/`source=android_usage_events`/`unit=seconds`/`durationsSeconds={"com.android.settings":37}`/`coverageLimited=true`/`isExact=false`/`absenceMeansUnused=false`/`rawQueryOutcomeAvailable=false`（`screenUsage.txt`）。
  - **正秒数**说明真实 UsageStats→ScreenUsageHelper→provider→CLI 链路返回正数，**不证明秒表精度**（不冒称精确/全天统计）。
  - `org.example.never_installed` **未填零**、无原始事件/className/应用名/未请求包/图标。
- 非法区间（end≤start）→ 非 0 `invalid_argument`（`screenUsage-bad.txt`），不改权限造失败。

## 数据持久化（passed，前后全等）
- prefs-supervision（含 draftOperations/rules/state/19 obs）/UniquePrefs/`ai_policy_config.json` **逐字节相等**；`snapshot.result` 逐字段相等（仅 requestId 不同），`enabled=false`/`serviceRunning=false`/rules=2/obs=19。
- 系统 UsageStats 因 Settings 前台新增事件为预期副作用（如实记，不称全设备无写）。

## 设备启动/退出
- 单次启动 `emulator-5586`，boot_completed=1；全部采集完成后 `emu kill`。`devices-final.txt` 为收尾前采样（仍列 5586 未断开）；**真终态**为 `devices-final2.txt`（重新 `emu kill` 后 `adb devices` 为空 = 5586 已退出）。AVD `JiiiIntegrationOnly` 定义保留（实测存在）。他设备未触；5554 采样时未在线，不宣称其状态。

## 未完成 / notVerified
- `resumed.txt` 空文件——Settings 前台 resumed 证据未落盘（仅在交互输出），不据此断言；`apps`/dumpsys off 无独立日志。
- 秒表精度/全天统计覆盖（正秒数不证明）；`absenceMeansUnused`/`rawQueryOutcomeAvailable=false` 如实保持。
- 真机、OEM UsageStats 差异。

stoppedWriting=true

## 主控独立审核（优先于上方摘要）

- 已核卡+主动回传+idle，实际HEAD0d35d7e与交接一致。主控重算installed.apk完整hash=B7A37699241AC9BA38C35A1E310D17E2E7292E719533926A88F460C80B96DA4B，与交付包一致。
- 原始screenUsage.txt返回Settings37秒、四个有限性标记正确、无额外包键；请求窗口300000ms。screenUsage-bad.txt是invalid_argument文本，真实非零退出码另在执行线程command dv_Y2FsbF9hZWIxOTA3MTNjMmM0Njg5YmM0NWQ0OTYjNTc4OGE2ODBkMDRkNDk3MzkwZDdkZDM3YTI2OWYxYWY输出BAD_EXIT=1，已实际读取，不能只从文本推退出码。
- resumed.txt为空不作证据；主控读取执行线程command dv_Y2FsbF8yZDc3NGY3NDljNWI0YjMyOWU1MTlhNmIjNWFkM2YwMWNiY2QwNDRjOTg2ZTFmMTQ4NGJmNDM1ZmI成功输出，确有topResumedActivity=SettingsHomepageActivity/state=RESUMED/mFocusedApp=settings。仅引用该实际工具输出，不假称另存文件，不重启或补造日志。正数证明读取链路，不证明精准37秒或一定覆盖某个内部配对分支。
- 监督prefs与UniquePrefs各自前后SHA256相等、config原文相等，snapshot.result规范JSON相等，2停用规则/19观察/enabled=false/serviceRunning=false保留。
- pkg-after.txt实际未生成，上方pkg-before/after引用只采现存pkg-before；安装后身份以保留installed.apk主控实算hash为依据。devices-final.txt随后已被执行者覆盖为退出后采样，final2也空；主控直接adb devices也空，5586确退出，不推断其他设备状态。AVD保留。
