# M1 开发增量交付

日期：2026-10-14。主控：01a13916-2d49-7073-9078-6fd144498681。

## 已实现并集成

- 基于固定Mindful源码建立app/产品仓库，原参考仓库不修改。
- 首页增加监督提醒入口，独立Flutter/原生MethodChannel。
- 机主创建、编辑、删除和启停单次时段规则：任务提醒、指定应用使用提醒。
- 原生持久化、启停、权限检查、前台服务、5秒观察、提醒冷却、任务版本去重、最近100条提醒历史。
- 锁屏/熄屏/未知前台不猜测，权限缺失和通知频道关闭可见，提醒失败不记成功。
- UI读写异步代次保护、保存失败保留编辑内容、返回前台刷新与可见时轮询。

## 安装包

- 路径：`artifacts/releases/Jiii-M1-debug.apk`。
- 大小：175094257字节（约167MiB，debug开发包）。
- SHA256：`B9E9EAC8FCBA6AC27A55A3FA0452C17E4ACF80A0DB644359E8B8952E889E3167`。
- 独立debug包名后缀`.jiii.debug`，本地debug签名，不覆盖Mindful正式版。
- 产品构建输入：`ca8bc071330933e1ee1e42ec899becc45d30abc1`；后续`ab5564d`仅统一原生测试运行脚本。

## 实际验证

| 验证 | 结果 | 证据 |
| --- | --- | --- |
| scoped Flutter分析 | 通过 | V1a/V1b卡与日志 |
| Flutter协议和界面测试 | 6项通过，含2个乱序反例 | V1a/V1b |
| 完整Dart bundle | 编译通过 | artifacts/V1b/flutter-build-bundle.log |
| 完整Android debug APK | 构建通过，205.3秒 | V1d构建日志 |
| 真实Gradle原生测试 | 11项，0失败/0错误/0跳过 | app/build/app/test-results/testDebugUnitTest/TEST-com.mindful.android.supervision.SupervisionRulesTest.xml |
| 全lib分析 | 未全绿：5处上游TableMigration warning、2处Radio弃用info | V1a全lib日志 |
| 模拟器运行 | 核心任务提醒闭环通过，API36专用JiiiM1 | docs/tasks/R1-SMOKE-handoff.md与artifacts/R1-SMOKE/history.png |
| 真机/OEM后台 | 未验证 | 后续任务 |

早期Gradle下载及两次native memory崩溃均保留证据。最终成功构建使用本项目内存/线程限制与提高JVM堆基址，未停止其他项目进程、未改全局代理或系统内存设置。

## 未完成范围

AI尚未接入；本包不宣称AI理解或判断。周期安排、行为完整时间线、提醒反馈、延期/临时放行、功能页面逐项扩展及真实手机验收后续继续。现有Mindful模块保留，但未将其原有页面适配宣称在本包完成验收。

运行验收用ADB配置测试权限，不代表真实用户授权UI通过。上游权限引导会在撤销权限后拦截进入监督页，因此本轮未完成该页settings跳转/缺权限展示验收；avoidApp、重启与OEM后台也未运行。专用AVD保留但监督服务已停止，最后GET_USAGE_STATS为ignore、通知权限最终未独立确认，后续复核先检查权限现场。

## 执行与后续

N1和U1使用独立受管工作树开发，主控核对停写、HEAD、交接卡后复核、返工、cherry-pick集成。验证轮次使用gpt-6-luna/low；最多两个执行者并行。详情见docs/tasks/dispatch-ledger.md。

每2小时主控补漏任务`jiii`已创建并核对ACTIVE。整体产品尚未验收，因此继续保留；全部约定目标实际完成后才停用。

未推送、未改写历史、未删除工作树、未登录/付费/公开部署。
