# 当前可安装增量

## 前端 Flutter 实现（2026-10-17，未提交、未安装）

HTML 48 页已全部有对应 Flutter 实现：20 页复用既有页面，7 页本轮与上轮新写，其余为既有功能页。

**新增（`app/lib/`）**

| 文件 | 页面 |
|---|---|
| `features/assistant_home/assistant_chat_controller.dart` | 多轮对话状态：显式发送、可取消、代次保护、失败保留消息、密钥仅内存 |
| `features/assistant_home/assistant_chat_view.dart` | 对话 UI：四类气泡、空状态建议、未配置引导 |
| `features/assistant_home/assistant_permissions_screen.dart` | 权限总览：逐项真实状态，resume 后重读 |
| `features/assistant_home/assistant_app_picker_screen.dart` | 选择应用：搜索、手填包名、返回选中列表 |
| `features/assistant_home/assistant_sandbox_screen.dart` | 执行沙箱：未启用，只说明约束，无执行入口 |
| `features/assistant_home/assistant_notification_history_screen.dart` | 通知历史：已发送提醒 |
| `features/assistant_home/assistant_dnd_help_screen.dart` | 勿扰访问：说明为何无法自动授予 + 手动路径 |
| `features/supervision/supervision_rule_editor.dart` | 规则编辑器（从监督页抽出） |
| `features/supervision/supervision_rule_detail_screen.dart` | 规则详情：状态、记录、版本 |

新路由：`/permissions`、`/ruleDetail`、`/appPicker`、`/sandbox`、`/notificationHistory`、`/dndHelp`

**刻意不重复实现**：应用详情、AI 草案与预览、AI 复盘、通知回复详情、设置 6 子页、Shizuku 单项授予 —— 现有实现已完整，复制会绕开既有 CAS/版本/停用默认等约束。

**验证**：`flutter analyze` 零问题；`assistant_home + supervision` 48/48；`assembleDebug` 42s 成功；APK `app/build/app/outputs/apk/debug/app-debug.apk` 215183771 字节，SHA256 `606FFA165FE35E4F9C32EC56051BC7815917B9D3FB3DB933CDAA3622BE1ED313`；kernel 内 7 个新类实测入包。

**实施中修复的真实缺陷**：`saveRules` 为整批替换，规则详情页初版编辑会删除其他全部规则；已改为先读最新快照再合并写回，并加回归测试。

**未验证**：真机未安装（用户要求）、真实应用列表、真实通知事件、vivo 勿扰跳转、小屏与大字号布局。
## 当前Flutter产品候选（F5，尚未设备验收）

安装包：`C:/Projects/Jiii/artifacts/current-candidate/Jiii-current-debug.apk`，215183771字节，SHA256 `41F876CB91D7B5104D70CD6544433A1F229D62A256008E2267E923068277DA9C`。构建源码00016a7，F5卡37f2a3c；主控核真实文件hash及Flutter/assets/package任务实际执行成功。包名com.mindful.android.jiii.debug，v120/1.2.0，min24/target36。

新增真实Flutter今天/对话/提醒/能力四栏首页及现有组件化Shizuku页；对话栏目前接现有AI复盘/策略流程，不提供伪造多轮聊天。旧统计/通知/睡眠保留入口。全Flutter回归162通过，后续首页定向9通过及定向分析无问题；真实旧Home回退红绿反例已验。该APK尚未安装，实际视觉/动效/真机Shizuku/真实AI/release仍未验，48页完整实现未完成。此前设备安装拒绝未绕过，旧包与数据未擅自清理；下方旧通知候选仅留作历史证据。

主机工具后续D4：`scripts/jiii-control.ps1`收到ADB空/纯空白响应时，现在明确返回“未收到有效控制响应”并退出1，取代PowerShell参数绑定错误；不重试或伪造成功。离线fake-adb25项通过并已集成，Android APK不变。R33回执完成按钮实测因SystemUI ANR而blocked，关键步骤未执行，不能将R32收件UI通过推广到这一项。

## 最新通知文字回复开发候选

安装包：`C:/Projects/Jiii/artifacts/releases/Jiii-notification-replies-debug.apk`，215183771字节，SHA256 `A85A26A3AFFF2DFFE5E520743BFFF97629F1B3266D5BCB5206B68DDDB0FB079B`。构建输入08c9ff7，产品接线4a1c749；后续仅文档提交。主控独立核hash、Manifest中两个交互Receiver均非导出/无filter/默认进程、classes13.dex实际ReplyReceiver/Actions/Store/Bridge及classes11.dex中的`jiii.notificationReplies.v1`。

新增：提醒通知“回复说明”，本地收件页显示原文/收到时间/待查看状态，最多50条且不静默丢弃未读；标记已查看不等于完成任务。监督页顶部收件入口可打开列表；机主选择“用作策略草案”只预填原文，仍须自行生成、预览和确认，不自动调用AI、上传回复或更改规则。通知附加回复失败不阻断原提醒。

免费验证：V27主树Flutter全量148/148和四范围定向分析无问题；V26独立原生、V28接线后主树原生均17套件144/144，失败/错误/跳过全0。V28主树原生构建2分22秒、APK offline构建1分31秒通过，主控核原始日志/XML与交接卡，执行者已停写。

R29已在新隔离Android36 AVD首次安装本包，设备base.apk完整hash一致；真实SystemUI文字回复发送后出现成功回执，两个N9动作仍可见，实际prefs存有R29一条未查看回复且来源版本/发布一致。主控亲看通知截图并核XML原文；这只是该模拟器的回复接收证据，不证明回执后反馈点击、锁屏认证、进程/崩溃持久性或真机/OEM。收件页/已查看/草案预填被首次引导和SystemUI ANR遮挡，仍未验。真实AI端点仍待机主在应用配置；不是完整成品验收。旧候选保留。

R29执行偏差另记：启动新空AVD时错误使用了任务禁止的-wipe-data，且未及时主动报告ANR，主控发现后打回修正卡。旧AVD未启动，收尾实际enabled=false/serviceRunning=false、自有模拟器已关闭并保留新AVD测试数据。R31日志诊断只确认早期多进程ANR与后续弹窗，根因未知；不同PID打印AconfigPackage命名空间不证明SystemUI重启。详见R29/R31交接卡，不将功能证据与执行合规混为一谈。

R32后续已补齐此前UI缺项：同一已安装候选保留数据冷启动，经现有“监督与提醒”入口打开收件，R29原文/待查看可见，点击已查看后UI与实际prefs均为true；“用作策略草案”在实际草案页预填R29，端点/模型/密钥为空，未点生成/确认。主控已亲看三张截图并核会话实际prefs/hash输出、停写卡afa83ab与设备退出结果。未重装/wipe/新增权限，监督全程off，测试数据保留。该次UI窗口没有弹窗，启动阶段仍有其他系统ANR；不代表R31根因已解，锁屏/OEM/真实AI仍未验。

## 最新通知交互开发候选

安装包：`C:/Projects/Jiii/artifacts/releases/Jiii-notification-actions-debug.apk`。大小215183771字节，SHA256：`3C07167D4F8CC22DB1B7A49621D005DC3E40EDBB43A837DF0E89389CDEBC912D`。构建源码HEAD ea8aec7（N9与主控Manifest接线cc6e8d6、N11反馈持久化修复2175e97）。主控已核具体字节/包名`com.mindful.android.jiii.debug`、标签“Jiii 监督助手（开发版）”及classes13.dex中的ReminderActionReceiver/N9NotificationPolicy/pendingFeedbackWrites，不能只凭文件名或大小判断新旧包。

V25整合原生13套件115项，失败/错误/跳过均0；offline assembleDebug 38秒成功，未重复无Dart变更的Flutter120。V24两新增模块21项通过且debug/release merged接收器非导出、无filter/独立进程；N11独立58项及有效旧源码红3/1证据另存卡。构建/测试证据不等于通知系统手势验收。

新增通知交互：正文和常驻通知进入监督页；Android API31+提供任务“已完成 / 延后10分钟”、应用提醒“放行5分钟”，要求设备解锁且接收器再次检查锁定状态。API24..30保守回应用确认。失败时保留同条通知为“操作结果未核实”，去掉变更按钮，仅留核对入口；旧通知/publication和重复操作隔离，复用原反馈账本，不自动启停监督。该版本不含RemoteInput、后台AI或气泡。

修复反馈存储commit失败后内存提前变形可能导致同ID重试误报成功：同ID重试仍需重新提交当前raw状态，成功才清pending，不覆盖期间新状态。红绿来自SharedPreferences内存发布fixture，不声称物理磁盘断电通过。

本包未安装、真实通知点击/锁屏认证/系统PendingIntent/进程重建与OEM行为未验证。前一R21仅对应下列A93033候选的安装数据保留，截图被SystemUI ANR遮挡；不得挪作本包运行证明。本轮无设备/AI/密钥操作。首次使用仍需配置权限、保存启用规则和开启监督；旧包/数据/工作树保留。

## 前一 Jiii 品牌与 AI 复盘候选

R21当前主控复核：专用模拟器普通install-r后pull实际APK，完整hash与下列新候选一致；监督/UniquePrefs字节hash相等，AI配置原文及snapshot.result规范JSON相等（2停用规则、19观察、监督off/serviceRunning=false）。MainActivity实际RESUMED，但截图被“System UI isn't responding”遮挡，focus为com.android.systemui ANR，因此新界面/品牌视觉未验，不能把活动状态当页面正常。SystemUI异常与本应用的因果未确定；未重启补证，自有5586已停、AVD数据保留。此项只收取安装身份/数据保留证据，不是完整运行验收。

安装包：`C:/Projects/Jiii/artifacts/releases/Jiii-product-debug.apk`。大小215183771字节，SHA256：`A93033BB7C1A98D822DE1DE5FDA0B6C757BA1F188E2C94FB408F42663377F8E9`。

产品源码含dc363bd品牌/复盘接线、ceeefce项目内测试依赖固定及e8b9c57生成文件格式；构建输入HEAD a65d9c1。全app/test 120/120通过，分析仅2条既有Radio弃用info、无error/warning。正常Flutter构建先遇Maven metadata403，离线调用纠正参数后仍缺动态列表；项目内固定AndroidX测试依赖，再补齐正常Flutter CLI的NDK属性后offline assembleDebug 53秒成功。首失败日志完整保留，不冒称首次构建成功，不改全局网络/SDK。R21安装身份/数据保留已核，视觉受限见上。

新增：在首页或监督页打开“AI近期复盘”，输入近期安排、选择允许应用，检查发送预览后显式请求兼容端点；保留记录聚合计数默认关闭。AI返回摘要、限制和下一步建议；机主选择建议后仅预填策略草案页面，仍需显式生成、预览、确认，新增规则默认停用。密钥不保存、不跨页传递。此增量不含后台自主AI调用，真实端点尚未联调。

品牌：原创J启动/通知/引导图形，中文新安装默认值；47张原产品/宣传PNG和3个闲置推广SVG已删除，旧捐赠/社交/宣传入口移除，文档更新为Jiii。应用包内旧插画/推广SVG缺席及新XML资源主控已核；GPL/原作者法律来源独立保留，技术包名/数据库/既有存储标识不迁移。真实设备视觉、完整页面适配仍待验证。

## 前一使用时长候选（保留历史证据）

安装包：`C:/Projects/Jiii/artifacts/releases/Jiii-screen-usage-debug.apk`。
大小：215186094字节。SHA256：`B7A37699241AC9BA38C35A1E310D17E2E7292E719533926A88F460C80B96DA4B`。

最新只读screenUsage入口源码58c27f5（D3解析59a721b，CLI ac99828），V19原生91/91及产品build成功、CLI23/23，主控核hash和classes13.dex新类存在。R20已在专用模拟器保留数据安装，拉取实际APK核hash一致；真实近5分钟请求返回Settings37秒，仅请求包且四项有限性标记正确，缺包不补零；非法区间返回invalid_argument/BAD_EXIT=1。原始监督prefs/UniquePrefs/配置与完整snapshot前后相等，19观察保留、服务off；一次启动后自有5586已退出，AVD保留。这个正数是实际系统统计读取链路证据，不是秒表精度/全天完整性验收，也未接入AI自动上传。原B702及旧候选保留。
上一B702候选：产品源码4495e1e（构建输入HEAD b6f40e5）；debug应用ID `com.mindful.android.jiii.debug`，不替换原Mindful。所有旧候选保留。R18已在专用模拟器保留数据安装该包，主控核设备拉取APK哈希一致；监督/UniquePrefs及AI配置安装前后字节一致，完整snapshot相等、19观察保留，监督关闭。执行者额外启动一次违反该任务边界，已记录并关闭5586，保留AVD；不称全流程无偏离。R17正常开启/系统重启证据仍对应更早4924候选，不挪作时长修复系统验证。

本轮N8修复Mindful屏幕使用时长的区间外过计：查询前已打开且结束时仍运行的活动，现在只计请求区间内部分。两统计分支共用区间交集，保留秒数单位和原事件配对/回溯。真实Gradle红反例100000期望vs3700000旧算式实际、绿6/6，主控核红绿XML并审核集成；V17整合原生84/84（9套件，零失败/错误/跳过）及产品APK构建成功，主控核日志与哈希。未验真实UsageStats事件流/多窗口，未修改异常吞空行为，不据此宣称系统时长完全精确。来源与限制见USAGE-STATISTICS.md。

已实现：本地任务/应用提醒、完成/延期/临时放行、采样观察时间线、本地事实摘要；兼容AI端点配置、严格草案预览及原生原子确认；AI允许应用本地多选与手填；ADB直接控制接口。

本轮新增AI统计摘要：默认关闭，仅当前页面显式勾选且点击生成时附带有限保留记录计数、服务状态及用户允许包名前台变化次数。发送前可展开预览；统计摘要本身不附原始记录、ID、时间、标题、正文、未允许包或应用全量，不将次数当时长/全天统计。原有目标与规则基线仍按请求契约发送，包含规则标题和时段。开关或实际投影变化使旧草案失效，响应后及确认前重新核对。密钥仅页面会话，不保存；开关不持久化。真实提供商尚未代机主调用。

电脑控制：`scripts/jiii-control.ps1`，显式指定Serial和Command，JSON参数示例见[DEBUG-CONTROL.md](DEBUG-CONTROL.md)。支持snapshot/apps、端点模型读写、规则保存、反馈、草案CAS及监督启停，仅debug包+DUMP权限，不直接改数据库或绕过Android权限。

实际证据：V15完整Flutter94/94、定向分析和产品APK构建90秒成功；D1六项JUnit、CLI22项离线回归；debug/release合并清单已核，release无控制入口。R13隔离设备真实纯CLI配置/规则/CAS/幂等及非法批拒绝通过。R14监督开启真实前台服务、关闭后off、force-stop后规则/版本/配置保留；R15监督关闭时guest OS reboot后snapshot原样保留（配置后态证据缺失，未验证）。

R16已独立核实：新包install-r成功；监督开启态guest OS重启后，新PID真实前台服务恢复，规则/版本/反馈和旧观察保留，AI配置后态实读一致。新服务session为b433cf09，最终观察11条（包含开机系统应用变化与停服），已关闭监督并停止5586，仅保留AVD。模拟器处于SYSTEM_ALLOW_LISTED条件，不外推OEM限制。主控另核APK kernel包含摘要字段与勾选文案、dex包含直接控制provider。

源码8a64b11修复界面/开机入口忽略服务启动null返回的错误回滚漏洞；免费V16原生78/78（含debug协议6项）、实际编译和正常debug APK构建82.3s成功，主控核日志/XML/hash及停写交接。R17对应4924候选已补正常启动/重启设备验证；最新B702时长候选继承该修复，R18只验安装后数据保留，未重验服务启停或真实使用时长链路。null真实系统路径未触发，运行期回滚仍未验证。草案幂等操作账本重启后原始存储未采证，不能以本次安装前后相等替代该项重启验收。

尚未完成：真实AI提供商/TLS及真机生成确认、真机/OEM后台与锁屏、后台FGS拒绝回滚、非shell DUMP拒绝、目标应用页面逐版本兼容。B站/视频号/小红书没有实测节点，YT/IG是上游既有识别，当前目标版本未运行验收。U7目前为纯函数/controller/widget与构建证据，不冒称真实AI已分析成功。

首次使用：引导页进入“AI策略草案”，填写完整HTTPS Chat Completions端点（含路径）和模型，保存不联网；密钥重新进页需重填。输入目标与允许应用，检查发送预览后显式生成。新增草案确认后规则仍停用，需在监督页手动启用；不自动强屏蔽。

历史数据保护事件：旧测试harness曾自动卸载专用AVD包并丢失数据；监督8规则/20提醒/21观察/6反馈已从快照恢复并回读一致，其他无备份偏好/Drift未恢复。后续harness只限隔离安全runner；当前直接控制流程仅普通install-r与命令，不卸载/清数据。
