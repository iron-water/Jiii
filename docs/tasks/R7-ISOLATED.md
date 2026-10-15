# R7-ISOLATED 隔离设备补验

- 主控：01a13916-2d49-7073-9078-6fd144498681。
- 执行：01a139a2-d6df-7a71-b933-4c74a4645014，显式 devin/swe-2 / high，已发送。
- 起点：cd4c07a；不修改产品或安全脚本。
- 目标：使用已安装镜像新建专用 JiiiIntegrationOnly / emulator-5586，通过 verify-native-bridge.ps1 运行现有 AI native fixture，补齐真实隔离运行证据。
- 允许：artifacts/R7-ISOLATED、对应交接卡、新建专用AVD。禁止覆盖已有AVD或数据、下载镜像、触碰JiiiM1/emulator-5584及真实AI端点。端口、资源或数据条件不满足即报告blocked。
- 验收：记录设备身份、安全门禁、真实测试结果和副作用、最终恢复状态；模型替身不等于真实提供商验收。
- 交付：成功/失败/阻塞均写交接卡，实际HEAD、证据、未完成和stoppedWriting=true，并主动回传主控。

受管会话授权原文：
“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
