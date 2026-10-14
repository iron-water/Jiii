# P2-RUNTIME 权限刷新复验

原N1会话，gpt-6-luna/low。工作C:/Projects/Jiii当前提交，固定包artifacts/releases/Jiii-P2-debug.apk，hash见P2-handoff。只操作JiiiM1/emulator-5584、Jiii debug包，不清数据、不改产品源码、不提交。允许artifacts/P2-RUNTIME/**、docs/tasks/P2-RUNTIME-handoff.md。

先记录设备状态、包hash与HEAD。用系统UI关闭一项监督权限以进入引导，保持至少一项上游必要权限缺失以免返回引导后立即自动完成导致无法观察（例如临时撤销悬浮窗，并记录最终恢复）。从引导进入监督、系统UI重新授权、回到监督再返回引导，验证授权字段实际刷新，缺失的另一权限仍准确显示。再补回权限并观察正常引导完成行为，不伪造完成。

补锁屏非误触发：UI创建短时avoidApp规则，1分钟冷却，记录实际设备时间；匹配应用启动后锁屏超过一轮冷却，确证无新提醒历史。必要时等待分段操作；如果无法可靠锁屏或窗口过期，写NOT RUN及原因，不直接改偏好。保留原规则。最终监督停止，记录权限、服务、规则与实际证据；不得把异步停止副标题延迟擅自改代码。

交接passed/failed/notRun、截图与只读证据路径、时间/hash/HEAD、stoppedWriting=true。停写后主动回传主控。
