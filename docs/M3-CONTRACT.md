# M3a AI策略草案接口（主控冻结）

增量U7：可选摘要请求扩展以AI-CONTEXT-CONTRACT.md为准。默认仍不发送观察/提醒/反馈；仅当前页面显式勾选后，生成请求可附带严格白名单的有界计数及允许包名前台变化次数，不附原始记录/标题/正文。输出schema、配置持久化、密钥会话内存与原生CAS不变。U7尚在开发，不能据本段宣称已验收。

目标：配置OpenAI兼容Chat Completions端点与模型，机主输入自然语言→显式生成→严格校验草案→查看确认；未确认不得写规则。先交付Flutter功能，主控随后接线原生原子确认。没有密钥/网络时显示不可用，现有本地监督不受影响。代理不得真实调用外部模型、读取其他项目凭证或花费API费用。

范围app/lib/features/ai_policy/**（独立功能），tests同路径。入口`AiPolicyScreen` const构造，主控负责路由/主页/监督页入口。复用SupervisionApi读取规则、错误显示与createFeedbackOperationId UUID工具，不能修改supervision feature。无新增依赖，dart:io HttpClient，测试注入transport/client。

配置：fullEndpointUrl（必须https，无userinfo/fragment；默认空）、model非空、apiKey（仅内存本次会话，不写文件/日志/异常/反馈，不读环境变量/机器配置）。端点/模型可通过path_provider本地JSON持久化，存取失败可见不假成功；不保存密钥，重启需重填。HTTP默认不自动重定向，不能把Authorization送给重定向地址；超时30s、响应上限256KiB、非2xx给固定安全错误不回显服务器正文。关闭页面可取消/丢弃响应；配置/输入/规则变化或新请求使旧结果失效，busy防并发。

POST用户填写的完整端点：Authorization Bearer、JSON `{model,messages:[system,user],stream:false,response_format:{type:json_object}}`。user只含机主主动输入目标、当前epoch/时区偏移、当前规则基线（用于建议时可只传机主规则字段，明确展示将发送内容）；不发送observations/events/feedback、聊天正文、截图或设备应用全量列表。发请求前UI明确端点及将发送范围，只有机主点生成才联网；无静默连通测试/自动重试。官方格式参考 https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create ，兼容第三方行为未验证。

解析choices[0].message.content为严格JSON对象`{schemaVersion:1,summary:String,rules:List<DraftRule>}`；拒绝markdown包裹、未知schema/type、未知字段、空rules或>10条、重复草案及过长标题/summary（summary<=500）。DraftRule只含title/kind/packageName/startsAtMs/endsAtMs/cooldownMinutes，沿用M1严格类型/时段/[start,end)与标题约束。task包名空，avoidApp包名须在本次用户显式填写/选定的允许包名列表中，不能由模型猜包名。rules生成时enabled=false，预览逐条展示本地时间及“确认后仍为停用，可手动启用”；不支持的周期等需求由summary说明，不悄悄扩展能力。

草案保留生成时准确baseRules（规范化全字段且顺序一致）及输入/配置generation。确认前重新读取Snapshot：不一致提示stale_draft必须重生成；一致时调用原生新方法`commitDraft`进行最终原子检查，防止读取后并发变化。API定义在独立ai_policy模块的MethodChannel('jiii.supervision.v1')，不改原supervision_api。

commitDraft参数`{operationId:UUID,baseRules:List<Rule>,rules:List<Rule>}`；rules为新增1..10条、客户端生成唯一UUID id、enabled必须false。返回完整M2 Snapshot。原生在PROCESS_LOCK下严格验证、将当前rules与baseRules按字段与顺序精确比较，拒绝stale_draft；总数<=50且ID无冲突，一次commit保存现有+新增并保留全局enabled与原规则反馈/版本。最多100个成功operationId/完整参数同事务保存；同ID同参返回当前snapshot不重复追加，异参operation_conflict。失败storage_error；无原生方法时提示当前版本不支持确认，不得fallback普通saveRules绕过原子性。草案不修改已有规则，不自动启动服务。

界面明确草案非已生效规则、确认新增停用规则、取消不写；确认busy，成功显示新增数量并清草案。存储/请求/解析/旧结果/确认异常不清除已有原生规则，不伪造AI成功或用规则模板代替AI。未配置可以演示测试fake但产品不提供假AI生成。

验收：真实schema与异常解析、超时/超限/重定向拒绝、密钥不落盘/不出错误、旧请求/配置变更/规则变更拒绝、确认幂等与原子CAS、取消无写，mock transport不等于外部模型成功。代理整合与设备测试均使用免费devin/swe-2；真实提供商由机主后续自行配置授权。
