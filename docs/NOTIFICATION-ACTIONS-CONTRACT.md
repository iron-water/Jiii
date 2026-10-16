# N9 通知本地交互契约（主控冻结）

目标：监督提醒正文直达监督页，通知提供确定性的本地反馈；不接RemoteInput/网络/后台AI，不新增Flutter协议/存储格式/权限。依赖既有M2a applyFeedback原子真源。

- 正文使用显式MainActivity ACTION_VIEW与既有 com.mindful.android://open/supervision 深链接，getActivity immutable；禁止Receiver/Service跳板启动Activity。服务常驻通知也可直达监督页。
- API31+：任务按钮“已完成”(complete)、“延后10分钟”(snooze/10)，应用提醒“放行5分钟”(allow/5)。每个变更动作setAuthenticationRequired(true)；用户设置/锁屏实际行为仍需设备验证。API24..30保守降级：正文/按钮只进入监督页，由应用原有访问保护与反馈UI确认，不在锁屏广播直接改变规则。锁定状态Receiver再检查Keyguard，拒绝写入，避免仅依赖UI标记。
- 每次实际发布提醒绑定当前原生ruleVersion、预生成UUID operationId及固定动作参数；同一已发布动作重送复用ID，不能点击时生成新ID。PendingIntent身份必须包含唯一动作URI或requestCode，不仅用extras区分，防串规则/串版本；显式Receiver目标、immutable，无外部可用intent-filter。
- 仅本包Receiver，主控Manifest注册exported=false。解析严格白名单，固定分钟值，验证UUID/包内目标/操作类型；不得信任Intent title/text/任意分钟。动作不修改服务enabled、不授权、不绕过既有native规则版本/过期/启用校验。
- Receiver调用SupervisionStore.applyFeedback并沿既有规则状态锁和持久化；不可另维护影子规则。成功后才撤原通知；失败不得撤销假装成功，可同ID更新为失败说明并保留进入监督页的入口，错误文案固定不回显任意输入。外来/无效/锁屏广播不产生成功反馈。异常必须捕获，不崩溃、不日志泄漏用户规则正文。
- 幂等边界沿原最近100条操作账本，不宣称无限重放保护。不扩大现有store的语义。旧版本/删除/过期按钮不得影响新规则；通知消失不是反馈成功证据。
- 每次发布也携带唯一publicationId（可用event.id），PendingIntent身份含它。同规则通知可沿稳定tag/id替换，但旧动作重放不得撤掉/覆盖后来发布的新通知；成功撤销或失败更新前必须核当前通知publicationId，且注意发布与检查/更新的串行性。仅核ruleVersion不足，因为同一规则版本也会多次提醒。旧成功operationId在store可能幂等返回，不能误当本次新修改并覆盖后来的通知。
- 通知默认PRIVATE及简短publicVersion摘要，不在锁屏暴露规则标题/应用细节。已有渠道/通知权限失败策略、postReminder返回值和recordAlert先后语义保持；不绕过关通知状态或刷通知。
- 代码边界：worker可新增NotificationActions.kt/ReminderActionReceiver.kt及必要纯策略辅助、修改SupervisionService通知构造；不改MainActivity/Manifest/共享Bridge/Store/Rules/M2a语义。主控单写Manifest。若发现共享改动必要立即报主控，不擅改。
- 验证重点：不同规则/版本/action的PendingIntent身份、固定参数、旧版本/重复动作/保存失败不冒成功、锁屏与低版本降级、恶意/空参数、post失败不记提醒。优先独立纯策略/存储fixture测试，真实PendingIntent/系统解锁/通知操作只有隔离设备证据才可标通过。
