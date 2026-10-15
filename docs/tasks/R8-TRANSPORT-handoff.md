# R8-TRANSPORT 离线实际传输层验收交接卡（R1）

- task: R8-TRANSPORT（为 `HttpAiPolicyTransport` 补真实 `dart:io` 传输层测试，替换既有 FakeClient 覆盖缺口）
- status: completed — **6/6 真实 loopback HTTP 测试通过，产品无改动，监听器已关闭**
- 工作树: `C:/Projects/Jiii`（root；仅写 `app/test/features/ai_policy/ai_policy_transport_real_http_test.dart`、`artifacts/R8-TRANSPORT/`、本卡；未提交）
- 验证 HEAD: `af21d5d8a2f39e65f868e24dc97d97140457ffbe`
- 会话: `01a139a2-d6df-7a71-b933-4c74a4645014`
- 返工: R1 按主控审阅补证据（取消握手、close(force) 断言、超时无 timer、401 不泄 trace、文件头修正）
- stoppedWriting=true

## 方法

既有 `ai_policy_transport_test.dart` 全部使用 FakeClient，从未走真实 socket。新测试绑定 `HttpServer` 到 `127.0.0.1:0`（随机空闲端口），`clientFactory` 注入 `_LoopbackClient`——包装真实 `HttpClient()`，仅在 `postUrl` 中把 `https://127.0.0.1:port` 改写到 `http://127.0.0.1:port` 发到本地服务。

**wire 为明文 HTTP：TLS 握手与证书校验未被本测试触发。** 产品层 `validatedEndpoint()` 的 HTTPS 门禁仍执行（config 保持 `https://...`）；仅 socket scheme 在文件内 client 包装层降级。Authorization、redirects 标志、超时、取消、`close(force:true)` 全部走真实实现；无外网请求、无真实端点/密钥、未禁证书校验。

`_LoopbackClient` 记录每次 `close` 的 `force` 参数到 `closeForceCalls`，取消/超时用例据此断言产品确实调用了 `close(force: true)`。

## 测试覆盖（6 项，全部走真实 wire）

| 用例 | 验证点 | 结果 |
|---|---|---|
| real POST sends exact path/query, JSON body and Bearer | 服务器实测 `method=POST`、path `/v1/chat/completions`、query `x=1`、`Authorization: Bearer <secret>`、`Content-Type: application/json`、body JSON 逐字段相等 | PASS |
| 302 is not followed | `followRedirects=false` 生效：302 → `redirect_refused`，redirect 目标 path 收到 0 次请求 | PASS |
| 401 error body and secret are never exposed | `http_error` 且异常文本同时不含 secret、`'server detail'`、`'trace=abc'`（不只测 secret） | PASS |
| chunked 200 > 256KiB rejected mid-stream | 无 Content-Length、6×64KiB chunked 写入触发 `response_too_large` | PASS |
| in-flight cancellation | 服务端 `requestReceived` Completer（5s timeout）确认请求到达且 hits=1 后才 `token.cancel()` → `cancelled`；断言 `createdClients.single.closeForceCalls` 含 `true`；`release` Completer 在 finally 释放 handler，无固定时长等待 | PASS |
| timeout while server stalls | handler 挂起在 `release` Completer（无 10s timer），client 300ms 超时 → `timeout`；断言 `closeForceCalls` 含 `true`；finally 释放 handler | PASS |

## 实际命令与日志（`artifacts/R8-TRANSPORT/`）

```powershell
cd C:\Projects\Jiii\app
flutter test --no-pub test\features\ai_policy\ai_policy_transport_real_http_test.dart
# 00:00 +6: All tests passed!   （test-r1.log，exit 0；R0 日志 test.log）

flutter analyze test\features\ai_policy\ai_policy_transport_real_http_test.dart
# No issues found! (ran in 7.3s)   （analyze-r1.log，exit 0）
```

每个 `setUp` 新建 `HttpServer`、重建 `requestReceived` Completer；`tearDown` `server.close(force: true)`。测试结束无残留监听端口、无异步泄漏报错。

## 取消/超时证据边界

断言的是：产品在取消/超时路径上对注入 client 调用了 `close(force: true)`，且错误码为 `cancelled`/`timeout`。**未断言服务器侧实际观察到 socket 断开**——`dart:io` HttpServer 不向 handler 暴露对端断开的可直接断言事件；本文件不含此类证据，不做该声称。

## 收尾状态

- 未改产品/依赖/共享接口；未提交 git；未触设备、AVD、`adbkey`、全局配置。
- 未跟踪文件 `?? adbkey`、`?? docs/tasks/R8-TRANSPORT.md` 属任务既有状态，未动；`docs/STATUS.md` 的 ` M` 修改在任务开始前已存在，未动。

## 未验证边界

- TLS/证书校验未在 loopback 实测（wire 为 http）；产品 `validatedEndpoint()` 对非 https scheme 的拒绝仍由既有 fake 测试覆盖。
- 服务器侧 socket 断开未观测（见上节）。
- 仅传输层；模型替身/真实提供商验收不在本任务范围；未重跑 48 Flutter / 72 native 全测、未 build APK。
