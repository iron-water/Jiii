# R4-AI-OFFLINE M3a 设备离线验收交接

- task: R4-AI-OFFLINE
- status: completed
- 工作树: C:\Projects\Jiii（仅写 artifacts/R4-AI-OFFLINE/** 与本卡，未改源码/提交/推送/全局 ADB/清数据/改时钟）
- 开工 HEAD: `fa59c083e142eb471ffdcfb814bbb2c7520fdfdb`（首段启动点，未在卡外采集）
- 结束 HEAD: `f9591bcfecee8d567a316a3abd678d98efbb2288`（中断恢复后实测）
- 模型: devin/swe-2（免费）；全部为普通 adb/UIA 命令，无模型 API 调用、无真实 AI 调用、无外部密钥
- 设备: JiiiM1 / emulator-5584（重启过一次：见下）
- 包: com.mindful.android.jiii.debug, versionCode 120 / versionName 1.2.0
  - M3a 包 `Jiii-M3a-debug.apk` SHA256=`16A3362635162764C7B339A52B95F52B987CE38748FBD071F783B64F033AC813`
  - install-r 保留数据，lastUpdateTime=2026-10-14 19:01:27
- 验收时段(设备 GMT): 2026-10-14 19:01 – 20:49（中断于 ~20:44，恢复于 ~20:38，重启 emulator 见下）
- 证据目录: C:\Projects\Jiii\artifacts\R4-AI-OFFLINE\

## 中断与恢复说明

- 中断时设备 emulator-5584 掉线（qemu/emulator 进程已退出，PID 4136 不再运行），adb `devices` 空。
- 已用项目 .tools/avd 下既有 JiiiM1 重启：`-avd JiiiM1 -port 5584 -no-snapshot-load`，约 30s 上线。
- 重启后包/规则/观察/权限/AI 配置全部保留（含上次中断前未完成的 7 条规则 + 本次新增 1 条）。
- 中断点：UI 新建 task 对话框（标题已填 R4Offli 但未点保存）。恢复后重新打开对话框补完标题保存成功。

## 结果矩阵

| 用例 | 结果 | 证据 |
|---|---|---|
| 首页 AI 按钮进入配置页 | passed | u-home.xml/u-ai-page.xml: "AI 策略草案"按钮 bounds=[671,143][797,269]，点击进入配置页 |
| 未配置/缺密钥 → 生成明确失败不联网不写规则 | passed | u-after-gen.xml: "请填写 HTTPS 完整端点和模型；端点不能包含用户信息或片段。"；u-gen-nokey2.xml: "请输入本次会话的 API 密钥。"；rules 仍为 7 条不变 |
| 保存 example.invalid + test-model 配置 | passed | u-after-save2.xml: "已保存端点和模型；密钥仅保留在本次页面会话"、"请求端点：https://example.invalid/v1/chat/completions" |
| 退出重进后端点/模型保留、密钥为空 | passed | u-reenter.xml: 端点 EditText text="https://example.invalid/v1/chat/completions"、模型 text="test-model"、密钥 EditText text=""（password=true） |
| "查看将发送的目标与规则"预览区 | passed | u-preview.xml: 展开后显示 JSON payload `{"goal":"Another goaly","allowedPackageNames":[],"baseRules":[...]}`，仅目标+已有规则字段，无密钥 |
| AI 不可用下本地 task 真实提醒 | passed | reminder-check.txt + prefs-rule-added.xml: dumpsys 记录 `jiii_supervision_1792010730962154` 通知投递到 `jiii_supervision_reminder` 通道；prefs 中该规则 `taskSent:true`、`lastAlert:1792010888980` |
| 停用监督 → enabled=false、无服务 | passed | post-disable.txt: `enabled=false`、SupervisionService 计数=0、pid 2864 存活 |
| force-stop 本包 + 重启 → 数据保留 | passed | prefs-after-restart.xml: 8 条规则全保留（含 R4Offli）、events 含新"请完成：R4Offli"、observations 保留、enabled=false 保持；u-home2.xml 首页正常加载 |
| 最终权限状态 | passed | resumed.txt: GET_USAGE_STATS=allow；SYSTEM_ALERT_WINDOW 未动（沿用先前值） |

## 配置/规则/权限前后对照

- AI 配置：端点 `https://example.invalid/v1/chat/completions`、模型 `test-model`（已保存到 SharedPreferences，跨页面会话/重启保留）；密钥字段为空。
- 规则：7 → 8 条（新增 `R4Offli`，id=`1792010730962154`，kind=task，20:48–21:43 UTC+8 窗口，冷却 10min，`enabled:true`、`taskSent:true`）。
- 权限：GET_USAGE_STATS=allow（沿用）；未改其他权限。
- 服务：最终 `enabled=false`、SupervisionService 计数=0（停用后未自重启）。

## 未验证/未执行项

- **真实 commitDraft 由模型草案驱动**：设备端"向上述端点生成草案"按钮在缺密钥时只报"请输入本次会话的 API 密钥"，**未发送网络请求**；真实 CAS/幂等提交路径（需真实密钥+外网端点）本任务**未覆盖**，如实标 notRun——不能据 JVM 单元测试宣称设备验收。
- 通知权限撤销路径（notifications_revoked）；
- 系统 UI 授权对话框撤销 usage access；
- 真实锁屏、OEM 厂商杀进程、物理磁盘崩溃一致性；
- AI 配置页"保存端点和模型"在仅有端点无模型时的边界（本任务始终同时填两项）。

## 更正记录

- 恢复后补采：prefs-resumed.xml 显示 rules=7（中断时标题填了但未保存成功，对话框被关闭）；补做完保存后 rules=8、events/observations/state 全保留。

stoppedWriting=true
