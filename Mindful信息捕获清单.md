# Mindful 信息捕获清单

检查日期：2026-10-13。

检查对象：本地 `.reference/Mindful`，标签 `v1.3.5+145`，提交 `e99153a0fb4544d638ed44864d5e23256c4a12d7`。检查时该参考仓库没有工作区修改。

本清单基于源码调用链、采集字段和存储结构，未运行 APK。表中的“能读取”表示代码已实现对应读取路径，仍取决于权限、服务是否运行、系统是否提供事件，以及目标页面的适配情况。

## 结论

Mindful 已有四类对 AI 最有用的输入：应用使用行为、通知文字、浏览器地址、部分功能页面特征。它还接收解锁/熄屏等设备事件，并保存自己的专注会话。

当前实现已经覆盖多种信息来源，但没有把全部输入持续保存成统一的行为时间线。尤其要区分：处理过程读到的信息、数据库实际保存的信息，以及可以在现有无障碍入口上另行扩展的信息。

## 1. 现有源码实际读取了哪些信息

| 信息 | 已读取的字段或事件 | 当前存储情况 | 对 AI 的直接价值 |
| --- | --- | --- | --- |
| 应用使用时长 | UsageEvents 的包名、Activity 类名、时间戳、恢复/暂停/停止事件，计算按应用汇总的秒数 | `app_usage_table` 保存包名、日期、时长和流量；没有保存这些原始事件 | 分析时间分配、长时间使用 |
| 当前应用与切换 | 无障碍节点包名；备用查询路径处理 Activity 恢复/暂停/停止，推断当前应用 | 管理器内存状态和应用内广播；未形成持久切换日志 | 理解当前环境和近期应用切换；历史分析需要另存事件 |
| 应用打开次数计数 | 限制模块 `appsLaunchCount` | 仅内存；午夜清空，模块重建也不会恢复原计数 | 只能作为现有限制逻辑的计数，不能当作完整历史 |
| 已适配的功能页面 | 部分应用的控件 ID、节点文本、指定浏览器 URL 路径 | 用于即时匹配；没有按页面保存访问记录 | 识别进入 Shorts/Reels 等场景 |
| 短内容使用时间 | 对匹配到的短内容事件间隔做估算，累计毫秒数 | SharedPreferences 中一个共用累计值，午夜重置 | 提供短内容累计用量；没有每个页面或每个平台的独立历史 |
| 浏览器访问地址 | 地址栏节点文字、解析后的 host；安全搜索逻辑会读取 URL 的 `q` 参数或检查 URL | 主要即时处理，部分地址写入调试日志；未建浏览历史表 | 网站/路径、部分搜索词可成为上下文，但需新增采集与持久化出口 |
| 通知内容 | 通知 key、来源包名、发布时间、标题、正文、归一化类别 | 条件满足后写入 `notifications_table` | 消息摘要、提醒信息、事项线索；限通知实际提供的文字 |
| 解锁与熄屏 | `ACTION_USER_PRESENT`、`ACTION_SCREEN_OFF` | 回调用于启动/停止跟踪及移除弹层，未保存历史 | 划分手机使用会话；可新增解锁次数和时间段统计 |
| Home / 最近任务操作 | `ACTION_CLOSE_SYSTEM_DIALOGS` 广播的 `reason`：`homekey`、`recentapps` | 即时回调，未保存历史 | 有实现入口；是否能在目标系统收到须实测 |
| 应用安装/卸载 | `ACTION_PACKAGE_ADDED`、`ACTION_PACKAGE_REMOVED` 和包名 | 用于刷新配置，未保存安装/卸载时间线 | 应用环境变化 |
| 可启动应用清单 | 应用名、包名、图标、是否被程序归为重要系统应用 | 查询后交给 Flutter 使用，不是应用行为日志 | 将包名转换成人可理解的应用；列表来自 launcher 查询，并非所有后台包 |
| 设备基本信息 | 厂商、型号、Android 版本、SDK 版本、Mindful 版本 | 查询结果供 Flutter 使用 | 设备兼容性和分析上下文 |
| 应用流量 | 按 UID 查询 Wi-Fi / 移动网络接收与发送字节之和，转换为 KB，再关联应用 | 和每日应用时长一起存储 | 判断流量使用规模；不包含请求内容 |
| Mindful 专注会话 | 会话类型、状态、开始时间、时长、用户填写的 reflection | `focus_sessions_table` | 分析专注计划与完成记录；reflection 是用户输入，不是自动识别出的成果 |

使用历史保留配置默认 4 周，通知历史保留配置默认 2 周。午夜后台任务执行历史清理及昨日用量备份。这些是源码默认值，不代表某台手机当前的设置。

## 2. 通知捕获：已具备结构化文字数据

入口：[MindfulNotificationListenerService.kt](/C:/Projects/Jiii/.reference/Mindful/android/app/src/main/java/com/mindful/android/services/notification/MindfulNotificationListenerService.kt:74)。

字段提取：[Notification.kt](/C:/Projects/Jiii/.reference/Mindful/android/app/src/main/java/com/mindful/android/models/Notification.kt:32)。

当前处理条件：

- 通知监听服务已连接。
- 排除 Mindful 自己、不可清除、分组摘要及 ongoing 通知。
- 只有被选入批处理的应用，或开启 `storeNonBatchedToo` 后的其他应用通知，才进入内容处理。
- 标题和正文都非空才继续保存。
- 标题取 `EXTRA_TITLE`，没有时取 `EXTRA_TITLE_BIG`；正文取 `EXTRA_TEXT`，没有时取 `EXTRA_BIG_TEXT`。
- 当前不解析 MessagingStyle 的完整消息数组，也没有把图片、附件、所有通知操作按钮保存为数据。

数据库中的 `isRead` 是 Mindful 的内部状态，不是机主在原应用中真实读过消息的证明。新通知会先按“是否来自批处理应用”设置该值，之后再由 Mindful 自身逻辑标记。

通知的 `contentIntent` 另有内存缓存，最多 100 项、缓存年龄上限 24 小时，用来打开对应通知；它不随通知字段一起持久化。

## 3. 无障碍捕获：现有读取范围与可扩展范围

配置：[mindful_accessibility_config.xml](/C:/Projects/Jiii/.reference/Mindful/android/app/src/main/res/xml/mindful_accessibility_config.xml:15)。

处理入口：[MindfulAccessibilityService.kt](/C:/Projects/Jiii/.reference/Mindful/android/app/src/main/java/com/mindful/android/services/accessibility/MindfulAccessibilityService.kt:137)。

该服务配置了读取窗口内容和报告控件 ID，接收窗口变化、窗口状态变化和滚动三类事件。当前会取得 `rootInActiveWindow` 或事件 source 节点，并使用包名进行应用跟踪。

页面分析不是无条件运行：`shouldBlockContent()` 为真时才进一步处理；随后只分派给配置中的系统设置页、短内容平台或浏览器处理器。因此，不能把它当前的页面识别描述成“所有应用、所有页面都在持续识别”。

已有页面特征：

- Instagram：Reels 容器和 Explore 搜索框的控件 ID。
- YouTube：Shorts 播放器控件 ID。
- Snapchat：Spotlight / Discover 控件 ID。
- Facebook：特定评论提示文本，源码中仅列了英语和印地语字符串。
- Reddit：特定节点的 view ID。
- 系统设置：Mindful 相关的设备管理/无障碍设置节点和文字。

源码还包含 [NodeInfoLogger.kt](/C:/Projects/Jiii/.reference/Mindful/android/app/src/main/java/com/mindful/android/services/accessibility/NodeInfoLogger.kt:19)，能遍历节点并将类名、控件 ID、文字写入调试日志。但检索调用点后，未发现该工具在其他生产代码中的调用；不能把这个文件的存在算成已启用的全屏文字采集。

**可在现有入口上扩展的内容**：提取当前可获得节点的文字和结构、归一化页面类型、生成页面摘要。需要新增提取和输出逻辑，并逐个核对目标应用暴露了什么。现有实现没有通用的文章正文、视频标题、聊天窗口内容采集器。

滚动事件目前是触发识别的信号，没有保存成滚动次数、滑动轨迹或逐次操作日志。当前事件配置也没有点击和文字变化事件，不能据此声称已捕获所有点击或输入过程。

## 4. 浏览器捕获的具体边界

入口：[BrowserManager.kt](/C:/Projects/Jiii/.reference/Mindful/android/app/src/main/java/com/mindful/android/services/accessibility/BrowserManager.kt:191)。

它通过一组已知地址栏控件 ID 获取文字，也会检查根节点是否是 EditText。然后校验文字、解析域名、匹配短内容路径，或提取搜索参数做关键词检查。

- 已有读取路径能拿到地址栏当时暴露的字符串；不保证始终包含完整 URL。
- Chromium 地址建议下拉框出现时，代码主动返回空字符串。
- 当前没有从浏览器历史数据库读取历史记录。
- 当前没有通用网页正文或 DOM 抽取。
- URL 中的搜索词、路径或视频 ID 可以作为扩展分析的原料，但当前并未统一输出给 AI 或建立浏览时间线。

## 5. 两项不能直接当作精确统计的数据

### 应用启动次数

[RestrictionManager.kt](/C:/Projects/Jiii/.reference/Mindful/android/app/src/main/java/com/mindful/android/services/tracking/RestrictionManager.kt:80) 的计数发生在限制判断路径。已经被限制、没有对应限制配置等情况会提前返回；服务的计时结束或重新检查也可能再进入该方法。

所以这里的“次数”是限制逻辑维护的计数，不是从系统原始事件完整重建并持久化的所有应用启动次数。

### 短内容使用时间

[ShortsPlatformManager.kt](/C:/Projects/Jiii/.reference/Mindful/android/app/src/main/java/com/mindful/android/services/accessibility/ShortsPlatformManager.kt:112) 用两次命中事件的时间差累计时长，并根据平台设置最大可计入间隔，约每 30 秒写一次 SharedPreferences。

它保存的是一个共用累计值。识别依赖已选的限制功能，不是默认统计所有平台。不能直接用它回答“每条视频看了多久”“每个平台分别看了多久”。

## 6. 未发现的现成采集实现

在本版本 Android 主源码、Manifest、无障碍配置和 Flutter 调用链中，未发现以下对应采集实现：

- 持续截图、录屏、屏幕 OCR 或视觉模型识别。
- 麦克风录音、环境音识别、摄像头采集。
- GPS 定位、行走/运动传感器轨迹。
- 直接读取联系人、短信数据库、通话记录、日历或相册内容。
- 直接访问其他 App 的私有数据库，或获取完整聊天历史。
- 通用剪贴板监听、逐键输入记录、所有点击的操作轨迹。
- 对每个网络请求做抓包、DNS 查询历史或 HTTPS 内容解析。

其中，短信或聊天内容可能以通知正文的形式出现，属于通知来源的数据；这不等于已读取短信数据库或聊天历史。无障碍可能暴露的部分页面文字也需要与直接数据库访问区分。

[MindfulVpnService.kt](/C:/Projects/Jiii/.reference/Mindful/android/app/src/main/java/com/mindful/android/services/vpn/MindfulVpnService.kt:132) 目前建立针对选定应用的本地 VPN 来限制联网，没有读取 TUN 包并解析请求的实现。流量统计来自 NetworkStatsManager。

## 7. 关键源码索引

| 证据 | 文件 |
| --- | --- |
| 使用事件与时长计算 | [ScreenUsageHelper.kt](/C:/Projects/Jiii/.reference/Mindful/android/app/src/main/java/com/mindful/android/helpers/usages/ScreenUsageHelper.kt:33) |
| 当前应用与备用查询 | [LaunchTrackingManager.kt](/C:/Projects/Jiii/.reference/Mindful/android/app/src/main/java/com/mindful/android/services/tracking/LaunchTrackingManager.kt:29) |
| 使用统计的持久化字段 | [app_usage_table.dart](/C:/Projects/Jiii/.reference/Mindful/lib/core/database/tables/app_usage_table.dart:14) |
| 午夜备份和清理 | [bg_executor_service.dart](/C:/Projects/Jiii/.reference/Mindful/lib/core/services/bg_executor_service.dart:86) |
| 通知持久化字段 | [notifications_table.dart](/C:/Projects/Jiii/.reference/Mindful/lib/core/database/tables/notifications_table.dart:14) |
| 解锁与熄屏事件 | [DeviceLockUnlockReceiver.kt](/C:/Projects/Jiii/.reference/Mindful/android/app/src/main/java/com/mindful/android/receivers/DeviceLockUnlockReceiver.kt:61) |
| Home / 最近任务事件 | [DeviceNavigationReceiver.kt](/C:/Projects/Jiii/.reference/Mindful/android/app/src/main/java/com/mindful/android/receivers/DeviceNavigationReceiver.kt:43) |
| 安装与卸载事件 | [DeviceAppsChangedReceiver.kt](/C:/Projects/Jiii/.reference/Mindful/android/app/src/main/java/com/mindful/android/receivers/DeviceAppsChangedReceiver.kt:55) |
| 可启动应用信息 | [DeviceAppsHelper.kt](/C:/Projects/Jiii/.reference/Mindful/android/app/src/main/java/com/mindful/android/helpers/device/DeviceAppsHelper.kt:21) |
| 设备信息字段 | [AppUtils.kt](/C:/Projects/Jiii/.reference/Mindful/android/app/src/main/java/com/mindful/android/utils/AppUtils.kt:95) |
| Wi-Fi / 移动数据统计 | [NetworkUsageHelper.kt](/C:/Projects/Jiii/.reference/Mindful/android/app/src/main/java/com/mindful/android/helpers/usages/NetworkUsageHelper.kt:95) |
| 自身专注会话字段 | [focus_sessions_table.dart](/C:/Projects/Jiii/.reference/Mindful/lib/core/database/tables/focus_sessions_table.dart:16) |

本次只读取参考源码和写入本清单，没有修改 Mindful 实现，也没有验证具体手机上的事件完整性、延迟或页面识别成功率。
