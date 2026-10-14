# R4-AI-OFFLINE M3a设备离线验收

免费devin/swe-2，原设备验证会话续接，主控树源码只读；允许artifacts/R4-AI-OFFLINE/**及docs/tasks/R4-AI-OFFLINE-handoff.md，不提交。只操作JiiiM1/emulator-5584与debug包，固定Jiii-M3a-debug.apk，SHA25616A3362635162764C7B339A52B95F52B987CE38748FBD071F783B64F033AC813。先采实际HEAD/hash/AVD身份，install-r保留数据。

不配置真实AI、不读取凭证、不调用外网、不开代理服务；不能为端到端成功伪造产品AI。验收：首页AI按钮进入配置页；未配置/缺密钥生成明确失败不联网、不写原生规则；可填端点https://example.invalid/v1/chat/completions与模型test-model仅保存配置（不填密钥不发送），退出重进确认端点/模型保留、密钥为空；确认草案入口无草案不可写。保存配置错误不得假成功。

原规则/反馈/观察历史仍在；AI无配置时本地监督继续工作：UI新建短task，启用后真实通知/历史出现，AI无关；停用/force-stop本包重开数据保留与配置保留。权限不改动，最终enabled=false/无service。禁止全局ADB重启/清数据/改时钟/动其他设备。

真实commitDraft由模型草案驱动尚无提供商授权；本次原生CAS/幂等不冒称设备验收通过，保持JVM55证据边界。若可通过既有调试工具真实调用channel但需改产品/临时APK则先报告不要擅自加入口。若入口/渲染缺陷即时反馈准确截图/XML，不静默修。

逐项passed/failed/notRun，真实起止HEAD与包/设备时间、规则前后数量/配置文件只读（不含密钥）、最终权限服务状态。完整卡读回stoppedWriting=true主动回传确认成功。不得把未配置失败当真实AI调用成功。
