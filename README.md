# Jiii 手机监控与提醒助手

基于 Mindful 的 Android / Flutter 二次开发。产品目标：按机主设置的动态安排监督手机使用，提醒该做的事和该停止的行为。

产品代码在 app/。上游基线 v1.3.5+145 / e99153a0fb4544d638ed44864d5e23256c4a12d7；保留 app/LICENSE 与上游作者标记。

当前安装包与使用步骤见 [docs/CURRENT-DELIVERY.md](docs/CURRENT-DELIVERY.md)。已实现本地规则监督、提醒反馈/临时放行、采样观察时间线及可配置AI策略草案，确认后新增规则默认停用。AI仅在机主显式生成时请求配置的兼容端点；真实提供商和目标手机仍待验收。

已支持通知内文字回复、本地收件、标记已查看，以及原文预填 AI 策略草案。Flutter 148 项、原生 144 项测试通过；Android 36 模拟器已验证回复接收、收件、已查看与草案预填。回执反馈按钮、锁屏、目标真机/OEM 和真实 AI 联调仍待验收。

计划见 docs/PLAN.md，状态见 docs/STATUS.md，共享协议见 docs/CONTRACT.md 和 docs/M3-CONTRACT.md。产品品牌使用 Jiii 与原创 J 图形；上游版权和开源来源单独保留。

构建产物只保留一个当前候选，见 [产物管理](docs/ARTIFACTS.md)。开发工具、测试证据、构建缓存和本机凭据不提交 Git。
