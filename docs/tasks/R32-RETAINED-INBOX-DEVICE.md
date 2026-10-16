# R32 保留数据的收件页补验

- 难度medium，显式免费devin/swe-2/high。只在既有AVD `JiiiNotificationAcceptance` / `emulator-5588` 操作；不得创建/删除AVD、复制userdata、安装/卸载/clear-data/wipe/测试harness、读根adbkey或调用云AI。候选A85A26…079B已安装，监督关闭，合成回复R29已保留。
- 起点主树596a1ff及随后文档，产品代码冻结。先读AGENTS、R29修订卡、R31最终卡和STATUS最新源码入口定位；旧ANR原因未知，不推断SystemUI反复重启。
- 本次与R29不同：先建立可归属的持续日志/时间线，再走已有“监督与提醒”→收件入口，而非强行走完整旧引导。只一次保留数据冷启动，禁任何wipe参数与重装，启动预算5分钟；用绝对ADB路径，login:false，Start-Process Hidden。固定允许启动参数只有 `-avd JiiiNotificationAcceptance -port 5588 -no-snapshot-load -no-snapshot-save -no-boot-anim -gpu swiftshader_indirect`。启动前将完整参数/真实目标ini/config与进程/端口核查结果写入证据。
- 一旦ADB在线立即启动本任务专属 `adb -s emulator-5588 logcat -b all -v threadtime` 原始文件记录，保存其宿主PID，最终只停止自己的采集进程。不清logcat，保留boot/首次am_start/ANR前后。设备时间epoch与host UTC/Tijuana对齐。
- 应用启动前实际核installed base.apk hash、监督off/回复R29仍在。禁止改变规则/开监督/额外授予电池、闹钟、overlay权限。已有权限仅只读记录。实际UI须先截图+XML查看再用真实bounds，首屏已有“监督与提醒”按钮，无需跳过引导/加后门。
- 稳定时验证监督页→通知收件：原文R29/待查看可见；标记已查看后prefs reviewed=true；“用作策略草案”只预填R29，不点击生成/发送/确认，不写规则。记录每阶段真实截图/XML、focus和prefs来源。不得按截图文件名判页面通过。
- 遇ANR/系统弹窗/断连：立即主动回传任务ID/错误/副作用，停止所有UI输入，不点Wait/Close/monkey、不重启绕过。仅只读取证，记录真实am_anr/主体与时间；空文件不算证据。资源启动不足或相同阻塞重现就partial结束，不盲试。
- 完成或失败：保证监督仍off（原本off，不应被开启），记录最终snapshot/回复prefs/权限、停止日志采集和自己启动的模拟器，保留AVD与数据。若关闭失败明确报告，不kill-server/无关进程。
- 允许修改仅ignored `artifacts/R32-RETAINED-INBOX-DEVICE/**` 和自己卡 `docs/tasks/R32-RETAINED-INBOX-DEVICE-handoff.md`，不改任何产品/测试/全局配置，不stage其他卡。收尾用apply_patch原位写自己的卡，禁止先删除再重写；提交前核 `git diff --cached --name-only` 只含自己卡，否则停止提交并报告。
- 无论成功/partial/blocked/failed，卡写读提交，真实source/finalHEAD、命令、包hash、逐项结果/证据、权限设备恢复、stoppedWriting=true，主动向主控回传并确认工具成功。禁止只给执行线程最终答复。

主控threadId：01a13916-2d49-7073-9078-6fd144498681。
授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
