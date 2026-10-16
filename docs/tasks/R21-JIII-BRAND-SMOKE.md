# R21：新品牌候选保留数据安装与启动

仅在 V23 新 APK 构建、主控核实 SHA256 后派单。显式 devin/swe-2/high 免费；主控单写代码，本任务仅验证。主控 threadId：01a13916-2d49-7073-9078-6fd144498681。

## 范围

- 主树 C:/Projects/Jiii 只读源码；仅写 artifacts/R21-JIII-BRAND-SMOKE/ 与本任务 handoff 卡。新包绝对路径和主控核实完整 hash 在实际派单消息提供，禁止使用旧候选。
- 仅 JiiiIntegrationOnly / emulator-5586；先核真实 AVD 名称和现存设备。不碰5554/5584，不启动第二次，不重启OS，不kill他人进程，不删除AVD。Start-Process后台隐藏窗口。若5586被占用或不符目标立即报告。
- 不运行 flutter test/integration_test/harness，不 uninstall/clear-data，不更改权限、规则、AI配置、全局设置。没有真实端点/密钥，不请求AI。不读根目录adbkey。

## 一次执行

1. 保存原设备清单。仅必要时一次启动隔离5586并等待boot；主控上一收尾为关机，AVD数据必须保留。
2. 安装前读取并备份 supervision prefs、UniquePrefs、AI非密钥配置及 CLI snapshot；记录旧hash/规则/观察/服务状态。敏感资料不输出聊天。无法备份就停止安装。
3. 只用 adb -s emulator-5586 install -r <实际新包绝对路径>。拉取实际 base.apk，算完整SHA256和主控新包对比，不能仅靠install Success或时间猜身份。
4. 一次普通 am start 启动主Activity，保存resumed/focus/logcat的有效非空证据、screencap PNG；不模拟点击、填表、强制stop或重启。核 app_name/launcher信息及新J图标所能观察的实际状态。截图不证明所有页面/真实AI/真机已通过。
5. 对比安装前后 prefs/config/snapshot（允许实际启动带来的系统字段须逐项解释；规则/版本/反馈/旧观察必须保留，不开启监督）。恢复本次自有AVD开机前的关闭状态，保留AVD与数据；记录adb devices后态及无恢复遗留。

任何失败或数据异常立即停止后续安装/写入，主动通知主控实际步骤、错误、副作用与可继续独立工作。保留失败证据，不重新启动凑截图，不虚称未删数据。

## 交付

生成 docs/tasks/R21-JIII-BRAND-SMOKE-handoff.md：status、真实执行路径/HEAD、产物hash、改动/证据、实际验证、未执行/未验证、设备/权限/服务临时状态、恢复结果/遗留与接线需求；卡读回提交后停写，stoppedWriting=true。向主控主动发送真实finalHEAD、卡路径、证据和边界，检查发送成功；失败必须在最终答复写“主控回传失败”。

授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
