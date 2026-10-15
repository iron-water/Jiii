# 直接控制增量验收（主控）

实现者：D1线程01a13f51-5606-7481-a427-a3def58420f4，daf7工作树；D2线程01a13f51-dd75-7dd2-87b5-f227b3efb691，78f4工作树。起点581fb4a。最大两执行者，无GUI配置。

主控审核：debug source set限定、manifest和call双重DUMP门禁、debuggable检查、严格命令/参数白名单、真实权限/服务与回滚、store校验/CAS复用、配置文件兼容/无密钥、错误不回显。脚本必须显式serial且无原始JSON进入shell、requestId匹配、服务失败非0。

免费验证依赖：实现者停写/卡/HEAD对齐后集成，再定向Kotlin/脚本离线反例、debug构建与release merged manifest排除检查。无需重复未改Flutter全套。

设备：仅专用JiiiIntegrationOnly/5586普通install-r。使用jiii-control.ps1查询snapshot/apps、读取设置→修改仅占位endpoint/model→读回；写新增停用fixture规则并读回；非法整批拒绝且之前规则不变；CAS/operationId沿协议可验证。状态/权限不自动改变，setEnabled缺权限或OS拒绝须真实失败且disabled。测试不生成真实AI，不读凭证，不卸载清数据，不触其他设备。无UI点击、UIA或输入法依赖。

交付：脚本命令/参数文件样例、APK真实hash/源码输入、实际pass/fail/notRun及release不暴露边界。未通过的设备/API项留未验证，不拿离线fake结果替代。
