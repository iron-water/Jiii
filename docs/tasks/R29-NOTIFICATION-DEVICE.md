# R29 通知回复独立设备验收

- 难度medium；验证lead显式devin/swe-2/high，最多一执行者拥有本任务设备。
- 主控01a13916-2d49-7073-9078-6fd144498681；源码冻结c615f04，候选A85A26A3AFFF2DFFE5E520743BFFF97629F1B3266D5BCB5206B68DDDB0FB079B。
- 目标：取得候选真实Android安装、中文收件页面、真实RemoteInput输入→本地收件→不改变规则/不自动AI的运行证据；不得拿直接写prefs/广播伪装系统PendingIntent。
- 新建独立空数据AVD JiiiNotificationAcceptance（只复用已安装系统镜像与硬件配置，不复制旧userdata/账号/密钥）；端口5588若占用则停止并回报，不碰其他设备。确认现有设备/进程/镜像/资源后单次启动，等待分段≤60秒，总启动预算5分钟。不重启凑图，不启动旧JiiiIntegrationOnly，不wipe-data。
- 先确认包不存在再普通adb install候选（不用flutter/integration harness）；权限变化仅新设备本包。使用scripts/jiii-control.ps1创建临时本地task规则并启监督，实际系统通知必须绑定该规则与当前版本。
- 优先ADB深链/系统notification展开/uiautomator真实bounds/input进入回复；只操作本任务新设备与本包，不凭猜测坐标点按钮。原始截图/XML/notifications/执行时间线保留，说明ADB输入语言限制；不要求为了过测增加产品debug后门。
- 不调用云AI/不读取凭证/根adbkey；不设置应用AI端点。回复只是人工合成非敏感测试文本。验证收件内容、已查看、草案预填仅在实际可观察时通过；无法证明标未验证。区分任务通知系统副作用与自动AI。
- 若SystemUI ANR/设备断连/平台输入阻塞，立即保留首失败并回报，继续独立可只读检查，不重启循环、不清数据、不卸载。不改产品/测试/依赖/全局配置，不kill-server或其他进程。
- 收尾停止新设备上的监督，记录最终状态；仅关闭自己新启动的模拟器并保留AVD数据，失败不能恢复明确报告。允许路径artifacts/R29-NOTIFICATION-DEVICE/**及docs/tasks/R29-NOTIFICATION-DEVICE-handoff.md；仅提交自己卡。
- 无论completed/partial/blocked/failed，卡写读提交、实际HEAD/包hash/逐项证据与未验证/权限设备状态恢复/stoppedWriting=true，主动回传主控并核发送成功。

授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
