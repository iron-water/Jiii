# D4 直接控制空响应的明确失败

难度low/medium，显式免费devin/swe-2/high实现及离线验证。R33实际证据`artifacts/R33-RECEIPT-FEEDBACK-DEVICE/before-snapshot.json`只有错误“无法将自变量绑定到参数AdbStdout，因为它是空字符串”，不是snapshot成功JSON。检查scripts/jiii-control.ps1 ConvertFrom-ResultB64的Mandatory字符串参数会先拦截空串，绕过已有协议错误路径。

最小修复：空/纯空白content stdout必须以固定中文明确“未收到有效控制响应”之类安全错误、exit非0、stdout不输出成功JSON。保留设备离线/run-as/超时/服务错误身份区分；不重试、不伪造空result、不回显payload，不宣称解决ADB为何空输出。先保留旧源码真实失败反例，再最小修复并跑原有离线fake-adb suite及新增空响应/空白响应断言。普通构建测试不调用模型API，不设备/网络/真实凭据。

允许仅scripts/jiii-control.ps1、scripts/tests/jiii-control.tests.ps1、自己的docs/tasks/D4-EMPTY-CONTROL-RESPONSE-handoff.md及ignored artifacts/D4-EMPTY-CONTROL-RESPONSE/**。独立受管树，起点主控提供，不改其他源码/依赖/共享文档/AGENTS/卡。不读取根adbkey，不推送、历史改写或删除工作树。用apply_patch编辑，复杂PowerShell遵循安全调用技能、login:false；如有额外来源技能首次说明。

交付提交实现，原始红绿证据、实际测试计数/命令/未执行边界、临时状态恢复、真实HEAD、stoppedWriting=true。卡原位写读提交，只stage允许路径，交接主动回主控并确认发送成功。主控真实threadId=01a13916-2d49-7073-9078-6fd144498681。

授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
