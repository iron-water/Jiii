# M4B 浏览器页面误拦修复

难度中，免费devin/swe-2，新会话/worktree。实际缺陷：registry当前contains(marker)导致无关网站的query/fragment包含目标URL也触发拦截，见V5-PRE crafted URL反例。本包明确改变该缺陷，不再遵循M4A“保留contains”限制；其他节点识别/计时/Back/权限行为保持。

允许ShortsPlatformRegistry.kt及对应ShortsPlatformRegistryTest.kt、docs/tasks/M4B-handoff.md。不改其他产品/枚举/UI/持久化/Gradle/协议。`matchesExistingUrl(feature,url)`签名保留，使用java.net.URI纯JVM可测解析实际host+path；只接受http/https或浏览器地址栏省略scheme的host/path，拒绝userinfo/无host/非法URI/非http(s)。host大小写不敏感；路径大小写敏感、按段边界匹配，不匹配query/fragment内URL；不递归解码未知形式。

允许host来自现有markers，另允许已有浏览器实际可见www前缀（官方base/www/m及Snapchat web的明确集合，不允许任意子域/后缀）；沿用现有feature路径前缀，允许该段根路径无尾斜线及后续子路径。非目标普通watch/搜索/主页不命中，Reddit无browser仍不命中。不要增加未证实App节点或其他feature路径。

先保留/展示旧实现craftedURL会误命中的红证据，修后期待false。补反例：邪恶host后缀/前缀、user@host、query/fragment嵌入目标URL、javascript/data、缺host、相似路径前缀、编码斜线/段、host大小写、正常无scheme/https/www/m/web、真实目标query不影响、普通watch页不命中。原有不可变map/list及时间/feature覆盖测试不得削减。

只做轻量K2/JDK21纯元数据JUnit，完整Gradle65+APK由主控后续免费会话验证；禁止设备/AVD/安装/真实AI/全局锁/重型构建/新增子代理。必要本树ignored配置授权，原始失败保留。实际起点HEAD/实现提交/卡最终HEAD分别采，提交实现与独立卡，卡status/测试/未验证/行为改变点/stoppedWriting=true读回主动回传确认成功；失败阻塞即时报告落卡。
