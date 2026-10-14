# R3-PERMISSION 专用AVD恢复与权限撤销补验

免费devin/swe-2，原设备验证会话续接。只写artifacts/R3-PERMISSION/**及docs/tasks/R3-PERMISSION-handoff.md，不改产品/提交。只恢复项目已有JiiiM1（.tools/avd/JiiiM1.ini与同名.avd），同端口5584；先核对是否仍有该AVD进程/端口占用，不创建重复实例。

允许启动已退出的原AVD，沿用原数据、镜像、端口。不得wipe-data、删除锁文件/快照/数据、设置密码、修改系统时钟、重启全局ADB、停止其他设备/进程或修改全局配置。命令进程级ANDROID_AVD_HOME指向项目.tools/avd，Start-Process隐藏窗口。若资源/占用/锁错误无法安全解决则blocked卡，不擅自清锁或改端口。允许正常启动等待分段<=60秒；有限重试，不无限等待。

上线先确认序列号/AVD名、原M2b包及旧数据还在、服务和权限真实状态。只有原数据保留才补：启用监督→系统UI撤销usage access→观察停止及serviceStopped/permission_revoked记录，UI错误/开关真实；恢复原权限，最终服务停用。不得直接改偏好伪造记录。若Android撤权限直接杀进程不给onDestroy，保留实际证据，不强行判定必有停止记录或伪造。

补充UI截图：R3旧screenshot-timeline.png实际显示操作记录，不能作为观察列表可见证据。滚动到观察时间线，保存同一时刻截图和XML，清楚显示观察标题/内容及采样中断提示；若先前u-tl6已含可见观察则注明具体节点，不能沿用错图。

记录旧R3使用全局adb kill-server为范围失误，今后目标限定；不修改原始卡。交接状态/实际起止HEAD/命令/资源与设备状态/每项passed failed notRun、临时权限恢复、stoppedWriting=true，卡读回主动回传。不能恢复则说明具体阻塞和当前无法确认项。
