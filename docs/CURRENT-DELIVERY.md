# 当前可安装增量

安装包：`C:/Projects/Jiii/artifacts/releases/Jiii-ai-context-debug.apk`。
大小：215186094字节。SHA256：`A96604F94B38DFE7E4477C6E37A036E3C6F1F467BEDF1C03EDC6AACD9D26E613`。
产品源码70697ed，后续仅记录；debug应用ID `com.mindful.android.jiii.debug`，不替换原Mindful。所有旧候选保留。

已实现：本地任务/应用提醒、完成/延期/临时放行、采样观察时间线、本地事实摘要；兼容AI端点配置、严格草案预览及原生原子确认；AI允许应用本地多选与手填；ADB直接控制接口。

本轮新增AI统计摘要：默认关闭，仅当前页面显式勾选且点击生成时附带有限保留记录计数、服务状态及用户允许包名前台变化次数。发送前可展开预览；统计摘要本身不附原始记录、ID、时间、标题、正文、未允许包或应用全量，不将次数当时长/全天统计。原有目标与规则基线仍按请求契约发送，包含规则标题和时段。开关或实际投影变化使旧草案失效，响应后及确认前重新核对。密钥仅页面会话，不保存；开关不持久化。真实提供商尚未代机主调用。

电脑控制：`scripts/jiii-control.ps1`，显式指定Serial和Command，JSON参数示例见[DEBUG-CONTROL.md](DEBUG-CONTROL.md)。支持snapshot/apps、端点模型读写、规则保存、反馈、草案CAS及监督启停，仅debug包+DUMP权限，不直接改数据库或绕过Android权限。

实际证据：V15完整Flutter94/94、定向分析和产品APK构建90秒成功；D1六项JUnit、CLI22项离线回归；debug/release合并清单已核，release无控制入口。R13隔离设备真实纯CLI配置/规则/CAS/幂等及非法批拒绝通过。R14监督开启真实前台服务、关闭后off、force-stop后规则/版本/配置保留；R15监督关闭时guest OS reboot后snapshot原样保留（配置后态证据缺失，未验证）。

R16已独立核实：新包install-r成功；监督开启态guest OS重启后，新PID真实前台服务恢复，规则/版本/反馈和旧观察保留，AI配置后态实读一致。新服务session为b433cf09，最终观察11条（包含开机系统应用变化与停服），已关闭监督并停止5586，仅保留AVD。模拟器处于SYSTEM_ALLOW_LISTED条件，不外推OEM限制。主控另核APK kernel包含摘要字段与勾选文案、dex包含直接控制provider。

源码8a64b11另修复界面/开机入口忽略服务启动null返回的错误回滚漏洞；免费V16正在原生回归与构建，当前上方APK尚不含该修复，不能以源码修复冒称已更新产物。

尚未完成：真实AI提供商/TLS及真机生成确认、真机/OEM后台与锁屏、后台FGS拒绝回滚、非shell DUMP拒绝、目标应用页面逐版本兼容。B站/视频号/小红书没有实测节点，YT/IG是上游既有识别，当前目标版本未运行验收。U7目前为纯函数/controller/widget与构建证据，不冒称真实AI已分析成功。

首次使用：引导页进入“AI策略草案”，填写完整HTTPS Chat Completions端点（含路径）和模型，保存不联网；密钥重新进页需重填。输入目标与允许应用，检查发送预览后显式生成。新增草案确认后规则仍停用，需在监督页手动启用；不自动强屏蔽。

历史数据保护事件：旧测试harness曾自动卸载专用AVD包并丢失数据；监督8规则/20提醒/21观察/6反馈已从快照恢复并回读一致，其他无备份偏好/Drift未恢复。后续harness只限隔离安全runner；当前直接控制流程仅普通install-r与命令，不卸载/清数据。
