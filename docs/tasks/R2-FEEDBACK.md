# R2-FEEDBACK M2a 运行验收

原N1会话，显式免费devin/swe-2。主控树只读源码，允许artifacts/R2-FEEDBACK/**及docs/tasks/R2-FEEDBACK-handoff.md，不提交、不改产品、不清数据、不改锁屏策略。只操作JiiiM1/emulator-5584和Jiii debug包。固定APK artifacts/releases/Jiii-M2a-debug.apk，SHA256 E79A09C65D2022F84E1664F5BA2BF26BEC07D9A7A01E3C6146CBF64346122AF3。

起点最新main；先核对包hash、设备状态和保留规则。UI创建当前有效新任务/Settings avoidApp规则，不删除旧数据。逐项证据passed/failed/notRun：

1. 旧规则与历史迁移仍在，新反馈菜单与状态出现；完成task后不再提醒，恢复后真实通知与历史新增。
2. task延期，显示截止时间且真实service期间不提醒；恢复后可提醒。可将规则结束时间设为几分钟内以验证min(until,end)边界，不用修改偏好。
3. avoidApp匹配基线通知后临时放行，Settings前台超过1分钟冷却不再提醒；UI恢复后按冷却判定再次提醒，不宣称立即保证送达。
4. 反馈通过真实channel保存，操作记录一次一条，使用只读prefs核对版本/operationId/截止值。
5. 停止监督后force-stop仅本包并重新启动（保留数据），核对完成/暂停状态与操作记录仍在；不要把新Store实例测试当进程重启。若需验证暂停持久化先保留未过期暂停规则，再停止/重启。

不得等待默认10分钟阻断整次工作：延期/放行到期仅在短规则结束min边界可达时验证，恢复行为单独验证；未覆盖非结束时段自然到期则写未验证。每段等待<=60秒，必要先回报进度。物理写盘失败/崩溃一致性不在此任务。

最终UI停用服务，核对enabled=false、无service，临时权限恢复，保留规则和证据。失败/阻塞立即主动回传，不无卡结束。卡包括模型实际身份若可知、真实HEAD/hash/设备时间、每项证据与未验证，stoppedWriting=true；读回卡后回传并确认工具成功。
