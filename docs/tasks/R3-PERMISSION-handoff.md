# R3-PERMISSION 专用AVD恢复与权限撤销补验交接

- task: R3-PERMISSION
- status: completed（AVD 恢复、权限撤销补验与正确时间线截图均完成）
- 工作树: C:\Projects\Jiii（主控树，仅写 artifacts/R3-PERMISSION 与本卡，未改源码/提交/推送）
- 开工 HEAD: `40a928d14ed35d64f5adbeead77b7b675feeeab7`（含 R3 卡收取提交）
- 结束 HEAD（卡写时实测）: `40a928d14ed35d64f5adbeead77b7b675feeeab7`
- 模型: devin/swe-2（免费）；全部为普通 adb/进程命令，无模型 API 调用
- 设备: JiiiM1 / emulator-5584（项目 .tools/avd，原数据/镜像/端口 5584）
- 包: com.mindful.android.jiii.debug, versionCode 120，沿用固定 M2b 包（lastUpdateTime 保持 2026-10-14 17:48:38）
- 验收时段(设备 GMT): 2026-10-14 18:05 – 18:11
- 证据目录: C:\Projects\Jiii\artifacts\R3-PERMISSION\

## 结果矩阵

| 用例 | 结果 | 证据 |
|---|---|---|
| 原 AVD 无进程/端口占用核对 | passed | 启动前 qemu/emulator 进程与 5584/5585 端口均无占用；AVD 目录与锁文件保留未删 |
| 恢复启动已退出的 JiiiM1（隐藏窗口、原数据） | passed | emulator-launch.txt: PID 4136，约 40 秒 device 上线；boot-check.txt: boot_completed=1，uptime 全新计数 |
| 旧数据/包核对 | passed | restore-check.txt: observations 12 条（含 R3 两个 session 完整链）保留；enabled=false；权限 allow/granted；服务未运行 |
| 撤 usage access → 监督停止 | passed | appops set deny 后 ~10s：enabled=false、SupervisionService 计数=0、进程保留（PID 2379） |
| permission_revoked 停止记录 | notRun（如实） | obs-revoked.txt：撤销后无 serviceStopped/permission_revoked 新增——package/进程保留但服务被系统直接停掉未触发 onDestroy（OS 直接杀服务属合同保留的中断边界，不伪造记录） |
| 撤销期间 UI 真实状态 | passed | u-sup-revoked.xml：使用情况访问显示"未授权，无法观察前台应用"，提供"打开设置"入口，服务已停止 |
| 恢复权限，最终服务停用 | passed | restored.txt/final-state.txt：GET_USAGE_STATS=allow，enabled=false，服务计数 0 |
| 正确观察时间线截图 | passed | screenshot-observations.png + 同刻 screenshot-observations.xml（u-scr3.xml）：可见"观察时间线"标题、采样/中断说明、"监督服务已停止·监督已停用"、"无法确定前台应用·无法读取前台应用"、"监督服务已启动"、"前台应用·com.mindful.android.jiii.debug/com.android.settings"、"熄屏/锁屏·屏幕已关闭"等条目 |

## 更正记录（不覆盖旧证据）

- R3 卡中 screenshot-timeline.png 实际显示的是"操作记录"段（反馈历史），不是观察时间线；本卡改用 screenshot-observations.png/xml 作为观察列表可见性证据。R3 旧截图保留于 artifacts/R3-TIMELINE，不改。
- R3 中曾执行全局 `adb kill-server` 属范围失误（本任务书记录），本任务改用限定操作；全局 adb daemon 当时已重启且其他设备状态未受影响（任务期间无其他设备连接）。

## 设备最终状态（18:11:18 GMT 实测）

- enabled=false，SupervisionService 未运行
- GET_USAGE_STATS=allow，SYSTEM_ALERT_WINDOW=allow，POST_NOTIFICATIONS=granted
- 全部规则/事件/反馈/12 条观察保留
- JiiiM1 模拟器（PID 4136）仍在运行，未关闭——按项目"专用AVD保留运行"惯例

## 未验证项

- permission_revoked 服务停止记录：本机撤销路径下服务被直接停止而无 onDestroy 回调，符合合同"系统终止可能无停止记录"的中断边界；UI 提示已覆盖。
- OS reboot / 物理磁盘崩溃一致性仍属既有未验证边界。

stoppedWriting=true
