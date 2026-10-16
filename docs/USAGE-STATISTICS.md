# 使用时长与监督样本的区别

源码核查对象为当前app/，不是根据产品介绍推断能力。

| 数据 | 来源与单位 | 现有消费方 | 边界 |
| --- | --- | --- | --- |
| 应用屏幕使用时长 | Android UsageEvents，经ScreenUsageHelper活动resume/pause/stop计算，返回秒 | AppsUsageHelper→getAppsUsageForInterval→UsageModel.screenTime；每日应用限额；桌面统计 | 依赖系统事件、权限与配对算法，不等于用户注意力或全部屏幕活动 |
| 前台状态观察 | Jiii监督服务约5秒采样，最近200条 | 监督时间线、默认关闭的AI保留计数摘要 | 状态变化次数不是使用时长；unknown不能当未使用，不补采服务前历史 |
| 原Mindful短视频计时 | 已有短视频识别服务保存的计数 | getShortsScreenTimeMs等原有入口 | 单位与screenTime秒不同；具体页面/版本仍需目标应用实测 |

N8修复对象：ScreenUsageHelper会向请求start之前回溯3小时找resume；对仍打开的活动，原先按end-resume计算而未裁剪start。若在23:50打开、统计次日00:00至00:10，原算20分钟，区间内应为10分钟。修复仅处理单段与请求区间的交集，不宣称解决多窗口重复、漏事件或活动配对的所有误差。

已交付：4495e1e，闭合段与仍打开段共用clipToInterval；无效查询区间提前返回空。N8红反例与绿6项由主控核XML，V17整合原生84项通过及新候选构建成功；R18已核新候选保留数据安装与实际APK哈希。产物见CURRENT-DELIVERY.md，真实UsageStats使用时长查询流仍未验证，不能把安装通过当作统计精度通过。

当前错误边界：ScreenUsageHelper用runCatching包裹系统事件读取；Dart MethodChannelService.fetchAppsUsageForInterval异常也会返回空Map。该空集合不能证明使用时长为零，更不能自动作为AI约束依据。U7的AI可选摘要只使用监督保留计数，未接入此屏幕时长数据。本轮不为复用旧接口而新增自动网络请求或统计权限。

后续D3提供debug-only screenUsage只读入口，显式包名与最多24小时区间，rawQueryOutcomeAvailable=false/isExact=false/absenceMeansUnused=false如实保留上述边界。R20实际系统查询返Settings37秒，证明系统→helper→provider→CLI链路，无秒表精度承诺；监督存储/配置未改，未自动上传AI。使用见DEBUG-CONTROL.md。

关键源码：app/android/app/src/main/java/com/mindful/android/helpers/usages/ScreenUsageHelper.kt、AppsUsageHelper.kt；services/tracking/RestrictionManager.kt；widgets/ScreenUsageWidgetProvider.kt；app/lib/core/services/method_channel_service.dart；app/lib/models/usage_model.dart。
