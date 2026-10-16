# 构建产物管理

当前唯一候选：`artifacts/releases/Jiii-notification-replies-debug.apk`。

- SHA256：`A85A26A3AFFF2DFFE5E520743BFFF97629F1B3266D5BCB5206B68DDDB0FB079B`
- 大小：215183771 字节。
- Android 开发调试包，非正式发布；验收边界见 [CURRENT-DELIVERY.md](CURRENT-DELIVERY.md)。

`artifacts/releases` 不是正式版本历史。此前每个开发增量都复制了一个大体积 APK，现合并为只保留当前候选及其 `SHA256.txt`。旧包清单与删除前哈希保存在 `RETIRED-ARTIFACTS-2026-10-16.json`，旧交付卡中的文件路径仅作历史记录，可能已不存在。

验收日志、截图和原始失败证据继续本地保留；不批量删除工作树、设备数据或工具链。`artifacts/`、`.tools/` 和 `.reference/` 不上传源码仓库。本机 `adbkey`/`adbkey.pub` 已明确忽略，保留原文件，不提交或显示内容。

后续增量复用当前候选文件，不再每次新增一份命名 APK；只有明确发布时才建立 GitHub Release。

2026-10-16 清理结果：删除20个旧APK及4个旧校验文件，共4093259875字节（约3.81GiB）。`artifacts/releases`仅余当前APK和`SHA256.txt`，当前APK哈希再次核实一致。源码已推送私有仓库 https://github.com/iron-water/Jiii ，本次没有创建GitHub Release。工作树、验收证据、工具链及本机凭据保留。
