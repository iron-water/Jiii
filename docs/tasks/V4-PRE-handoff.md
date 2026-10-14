# V4-PRE AI 策略草案模块/入口独立验证交接

- task: V4-PRE
- status: completed（U4 模块+主控接线独立审查与验证通过；不含原生 commitDraft 与真实提供商）
- 实际 HEAD: `8430e55095c99a70784a588839405fd98d0adb18`（C:/Projects/Jiii main，U4 已集成并接 aiPolicyPath + home AI 按钮；N4 active 未集成，未等待）
- 本会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 免费档）
- 输出范围: `artifacts/V4-PRE/` 与本卡。未改产品源码、未提交、未操作设备、未调用外部 AI。
- stoppedWriting=true

## 审查结论（对照 M3-CONTRACT）

- **密钥不落盘**：`AiPolicyConfig` 类型上无 apiKey 字段；`FileAiPolicyConfigStore` 只持久化 fullEndpointUrl+model（原子 tmp+rename）；密钥仅存在于 controller/TextEditingController 内存，dispose 清空；错误路径不回显服务器正文或原始异常。
- **请求范围**：`buildAiPolicyRequest` user 仅含 goal/nowEpochMs/timezoneOffsetMinutes/排序后 allowedPackageNames/baseRules；不发 observations/events/feedback/截图/应用全量列表。页面有 sendingPreview 明示将发送内容，仅点击生成才联网，无静默连通测试/自动重试。
- **端点校验**：必须 https、非空 host、无 userInfo、无 fragment、model 非空；`request.followRedirects=false` 且 3xx 显式抛 `redirect_refused`，Authorization 不会送给重定向地址。
- **超时/上限**：总超时 30s（connectionTimeout + 整体 timeout），响应声明长度与流式实际字节均限 256KiB；非 2xx 固定安全错误。
- **严格 schema**：拒绝 markdown 包裹（裸 jsonDecode）、未知/缺失字段（`_keys` 双包含）、schemaVersion!=1、summary>500、空/>10 条、重复草案（规范化 identity）、非法时段/冷却/kind、task 非空包名、avoidApp 包名不在显式允许列表。epoch 上限防 DateTime 溢出。
- **旧响应/失效**：`_generation` 使配置/密钥/输入/允许包名/规则变化后的旧结果失效；`_readRequest` 防迟到 snapshot 覆盖；生成完成后重新读规则才置草案。
- **确认与重试**：确认前先读 snapshot 比较 baseRules（不一致报 stale_draft 清草案）；`commitDraft` 独立 channel 方法不 fallback saveRules；`_commitAttempted` 的响应不明确认保留同一 operationId+参数重试，由原生幂等判定；重试期间暂停背景 refresh；busy 防并发；`MissingPluginException`/unimplemented 明确提示版本不支持。
- **取消**：取消未确认草案不写；已尝试确认的取消明确提示"结果未核实，请刷新监督页"；dispose 取消 HTTP 并清密钥。
- **入口接线**：`app_routes.dart` 注册 `/aiPolicy` → `const AiPolicyScreen()`；home_screen IconButton pushNamed，tooltip 'AI 策略草案'。

## 实际验证（全部本地命令，无模型/外部 API）

| 步骤 | 结果 |
|---|---|
| `flutter analyze --no-pub`（ai_policy+supervision+navigation+home+对应 test 共 7 项） | exit 0，No issues found（73.6s），日志 `artifacts/V4-PRE/analyze.log` |
| `flutter test --no-pub test/features/ai_policy test/features/supervision test/onboarding` | exit 0，**44/44 全过**（AI 24 + 监督 18 + 引导 2），日志 `artifacts/V4-PRE/flutter-test.log` |

未编写额外 fake counterexample：U4 已覆盖超时/超限/重定向/严格 schema/stale/幂等重试/取消/迟到响应等用例，审查未发现需要补充复现的真实问题。

## 未验证边界

- 原生 `commitDraft`（N4 进行中）未集成：PROCESS_LOCK CAS、参数/ID/总数验证、幂等日志均未验证；Flutter 侧 fake 重试证据不等于原生实现。
- 未验证真实 HTTPS/TLS/第三方 OpenAI 兼容端点行为、真实密钥场景、APK/设备/导航实机点击。
- Dart 字符串/HTTP header 不做安全擦除（与 U4 卡声明一致），仅保证不持久化/不日志。
