# R1-SMOKE Emulator Acceptance Handoff

## Result

Scope: Android emulator runtime smoke acceptance for the existing debug APK. No product source files were changed and no Git commit was created.

- **PASS** — Installed and launched the supplied debug APK on the dedicated Android 36 x86_64 AVD `JiiiM1` (`emulator-5584`). APK SHA-256: `B9E9EAC8FCBA6AC27A55A3FA0452C17E4ACF80A0DB644359E8B8952E889E3167`.
- **PASS** — Completed onboarding after test-only shell permission grants and entered the supervision screen.
- **PASS** — Initial supervision screen displayed stopped service, authorized permissions, empty observation state, `规则 (0)`, and empty notification history. No synthetic rules or observations appeared.
- **PASS** — Created task rule `R1SmokeTaski` through the UI and saved it. It remained present after refreshing/re-entering the supervision screen.
- **PASS** — Enabled supervision; Android listed `com.mindful.android.jiii.debug/com.mindful.android.supervision.SupervisionService` as a foreground service.
- **PASS** — At the rule's naturally reached emulator time (Oct 14, 2026 10:58 AM), Android `dumpsys notification --noredact` showed an actual package notification on `jiii_supervision_reminder`: title `R1SmokeTaski`, body `请完成：R1SmokeTaski`.
- **PASS** — Supervision screen history showed the same title, body, and scheduled time.
- **PASS** — Disabled supervision in the UI. Screen showed `监督服务已停止`; subsequent `dumpsys activity services` query no longer listed `SupervisionService`.
- **PASS** — Empty-rule and notification-history empty states were truthful before rule creation; history updated after delivery.
- **NOT RUN** — Open usage-access or notification settings from the supervision screen. Final permission probes returned the app to its onboarding permission page, so no settings destination was confirmed from that screen.
- **NOT RUN** — A distinct notification-denied state inside the supervision screen. The permission revocation returned the app to onboarding before it could be observed there.
- **NOT RUN** — `avoidApp` rule flow, real device/OEM behavior, reboot persistence, background delivery outside the current emulator session, and production/user acceptance.

## Test device and permissions

- Dedicated AVD files: `C:\Projects\Jiii\.tools\avd\JiiiM1.ini` and `C:\Projects\Jiii\.tools\avd\JiiiM1.avd\config.ini`. Uses the existing API 36 Google APIs x86_64 image. The AVD remains running at handoff and should be kept for review.
- App ID: `com.mindful.android.jiii.debug`; target SDK 36.
- Test-only setup used `adb shell pm grant` for `POST_NOTIFICATIONS`, `appops set ... GET_USAGE_STATS allow`, `appops set ... SYSTEM_ALERT_WINDOW allow`, `appops set ... SCHEDULE_EXACT_ALARM allow`, and `dumpsys deviceidle whitelist +com.mindful.android.jiii.debug`. These shell grants are emulator test setup only; they do not establish that Android user-facing permission flows were accepted.
- During the final missing-permission probe, `POST_NOTIFICATIONS` was revoked and `GET_USAGE_STATS` set to `ignore`. They were not restored after the main-control stop request. `appops get` confirmed `GET_USAGE_STATS: ignore`; `pm check-permission` was unavailable on this image, so final notification-permission state was not independently verified. Supervision service remained stopped. Do not treat this emulator's final state as a user-ready permission setup.

## Evidence

Screenshots and corresponding UI dumps captured under `C:\Projects\Jiii\artifacts\R1-SMOKE\`, including `supervision2.png`, `saved2.png`, `enabled.png`, `reload.png`, `history.png`, `stopped.png`, and `missing.png`. Notification and foreground-service observations were read from ADB commands scoped to `emulator-5584` and the Jiii package.

## Boundary

This is an APK-level emulator smoke result, not a release or whole-product acceptance. The emulator uses an accelerated/independent clock (observed Oct 14, 2026); scheduled delivery was allowed to occur naturally on that device without editing system time or app storage. No other AVD was operated. Main workspace HEAD at final read: `ee7ea6576b83f1bc419987548fbd9b764b2d5b9e`.

`stoppedWriting=true`
