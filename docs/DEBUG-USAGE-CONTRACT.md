# 开发版只读screenUsage v1

目的：通过既有debug+DUMP入口调用实际ScreenUsageHelper查询指定区间与显式包名，打通无需GUI的设备统计读取。仅调试诊断，不接AI/自动分析，不写记录或更改监督/权限，不扩展release。

command=screenUsage，arguments严格仅startMs/endMs/packageNames。时间为JSON整数（不得浮点/字符串/布尔），0<=startMs<endMs<=本次nowMs，跨度最大86400000毫秒；先严格类型/大小判定再相减避免溢出。packageNames为1..20唯一合法Android包名字符串，无重复/空/未知字段，不自行枚举已安装应用。沿SupervisionRules.isPackageName校验，不声称列表中包已安装。

返回固定字段：schemaVersion=1、source=android_usage_events、unit=seconds、startMs、endMs、packageNames（独立不可变拷贝）、durationsSeconds（仅请求包且底层有>0秒条目，键排序；不能为缺包填零）、coverageLimited=true、isExact=false、absenceMeansUnused=false、rawQueryOutcomeAvailable=false。最后一项反映原ScreenUsageHelper内部runCatching不报告读取失败，空集合或缺包不能断言未使用或查询成功；明确只得有限底层结果。不得回传原始事件/className/未请求包/应用名称/图标/网络流量，不能承诺精确或所有事件完整覆盖。

现有权限：provider调用时先hasUsageAccess，不满足抛usage_access_required，禁止disable或写prefs；查询前后权限可再次检查，不满足同错误。主控负责provider接线：parse→权限→UsageStatsManager→ScreenUsageHelper.fetchUsageForInterval→render；成功只表示控制命令完成，不能推导底层全部事件查询成功。超时仍使用宿主既有30秒，不新增监听/后台任务。其他错误沿固定安全码，不泄露异常正文。

原生执行者仅新增debug/java/com/mindful/android/supervision/DebugControlUsage.kt与testDebug/java/com/mindful/android/debugcontrol/DebugControlUsageTest.kt和D3交接卡，提供parse(args, nowMs)与render(query, usages:Map<String,Long>)纯函数，主控单写provider/宿主CLI/共享文档。验证用免费devin/swe-2；必须覆盖合法端点、超一天/未来/负/反转/非整数/溢出输入、空多重复非法包、未知字段、未请求包不泄露、缺包不造零、输入集合修改不能污染query/result与map不可变、元数据固定真实性。独立worktree实现；无设备/harness/真实AI。定向验证困难如实报告，不改主树/全局。
