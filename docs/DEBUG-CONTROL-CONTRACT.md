# 开发版直接控制 v1

只读扩展screenUsage遵循DEBUG-USAGE-CONTRACT.md；严格限制区间/显式包名，结果保留统计不完整及底层失败状态未知边界，不修改原协议其他命令。

只读扩展shizukuSnapshot：arguments严格为空对象，返回SHIZUKU-CONTRACT定义的snapshot，不请求Shizuku授权、不绑定UserService、不修改Android权限或监督状态。仅debug及既有DUMP调用权限可访问，不进入release；忙/超时/读取异常/主线程调用分别返回shizuku_busy/shizuku_timeout/shizuku_unavailable/shizuku_wrong_thread，不回显内部异常。CLI用`-Command shizukuSnapshot`，设备尚未安装含该扩展的新包时不得宣称可用。

目标：电脑通过ADB调用开发版，不使用鼠标/UIA/测试harness配置应用。不改release暴露面，不直接写prefs/数据库，不绕过规则校验、CAS或系统权限。

仅src/debug声明ContentProvider，authority=${applicationId}.debugcontrol；exported=true但readPermission/writePermission均android.permission.DUMP，普通第三方应用不能调用。call入口必须显式context.enforceCallingPermission(android.permission.DUMP,...)（不只依赖manifest，call路径不能假设读写权限自动执行）；onCreate与call还须检查FLAG_DEBUGGABLE。不启监听端口，不携带API密钥。

调用：adb -s SERIAL shell content call --uri content://com.mindful.android.jiii.debug.debugcontrol --method execute --arg BASE64_UTF8_JSON。JSON顶层严格{requestId:String,command:String,arguments:Object}，请求<=64KiB。返回Bundle字段result_b64=base64utf8JSON：{requestId,ok,result}或{requestId,ok:false,error:{code,message}}。未知命令/字段/密钥拒绝，不回显请求/异常/敏感正文。requestId只关联响应，不声称写操作幂等；feedback/draft沿用已有operationId。

命令：snapshot（与现有supervision Snapshot一致）；apps（launchable包名/名称，不含图标，只有显式命令本地返回）；saveRules（arguments.rules，复用SupervisionRules.parseRules/store）；feedback（复用parseFeedbackRequest/applyFeedback）；commitDraft（复用parseRequest/store，保留CAS）；setEnabled（arguments.enabled，使用现有权限检查和服务启动/停止语义，不授予权限，后台启动被OS拒绝则错误并回滚enabled）；aiConfig.get / aiConfig.set（仅fullEndpointUrl/model，与Flutter files/ai_policy_config.json兼容，必须HTTPS无userinfo/fragment，model非空；原子保存，禁止apiKey）。不提供清数据/卸载/任意文件/任意反射执行命令。配置后页面已打开时需退出重进载入，不伪称实时同步。

主机scripts/jiii-control.ps1：强制显式Serial，无默认设备；固定debug包/authority，检查debug可run-as；Command ValidateSet，ArgumentsPath读取UTF8 JSON对象或无参数{}，禁止shell拼接原始JSON/凭证，只传base64安全字符。解析result_b64输出JSON，设备/工具/协议失败退出非0，不假成功，不自动安装/启动AVD/授权限/联网。提供中文用例和请求JSON样例，无真实密钥。

工作分工：原生执行者仅src/debug/**及对应test允许路径；主机执行者仅scripts/jiii-control.ps1/docs/DEBUG-CONTROL.md及样例。主控拥有本协议、审核/集成与必要共享接线。最多两执行者，测试/试跑显式免费devin/swe-2。真实验证在专用隔离AVD，普通install-r；禁止harness/卸载/清数据/产品设备。
