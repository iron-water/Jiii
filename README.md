# Jiii 手机监控与提醒助手

基于 Mindful 的 Android / Flutter 二次开发。产品目标：按机主设置的动态安排监督手机使用，提醒该做的事和该停止的行为。

产品代码在 app/。上游基线 v1.3.5+145 / e99153a0fb4544d638ed44864d5e23256c4a12d7；保留 app/LICENSE 与上游作者标记。

当前安装包与使用步骤见 [docs/CURRENT-DELIVERY.md](docs/CURRENT-DELIVERY.md)。已实现本地规则监督、提醒反馈/临时放行、采样观察时间线及可配置AI策略草案，确认后新增规则默认停用。AI仅在机主显式生成时请求配置的兼容端点；真实提供商和目标手机仍待验收。

计划见 docs/PLAN.md，状态见 docs/STATUS.md，共享协议见 docs/CONTRACT.md 和 docs/M3-CONTRACT.md。已支持允许应用本地选择与默认关闭的有界统计摘要；新增近期安排 AI 复盘及建议预填草案，120项整合测试通过，新候选已构建。产品品牌使用 Jiii 与原创 J 图形；上游版权和开源来源单独保留。
