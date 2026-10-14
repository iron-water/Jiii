# P3-SCREEN handoff

status=partial
stoppedWriting=true

## Identity

- Worktree: `C:\Projects\Jiii`
- HEAD at handoff: `4dae4f69e7bede4c46d6948df2774e05746ebdfe` (uncommitted evidence and handoff files)
- Device: `JiiiM1` / `emulator-5584`, Android 16 API 36
- Package: `com.mindful.android.jiii.debug` 1.2.0
- APK: `artifacts/releases/Jiii-P2-debug.apk`, SHA256 `DD44440823CC9A872D0F2ECF6F986802014FF3C9A0867C39F2E296C3481A6DF0`

## Result

- Through the homepage bell/local supervision UI, created active `P3ScreenOff` Settings avoidApp rule, 1-minute cooldown, ID `1791983611132249`; start `1791983813629`, end `1791987113629`.
- Preserved all three old rules and existing events. The rule's first Settings event was `e7399b91-4af0-4a0e-a55e-4f6be9af4b2d` at `13:17:08.178 GMT`.
- Screen-off keyevent 26 was bracketed by device date and `/proc/uptime`. Three read-only samples, about 30 seconds apart, all showed `mWakefulness=Asleep`; the observed no-input interval was 146 seconds, longer than two cooldown cycles. The final Asleep and preferences snapshot was saved before any wake input. P3 event count remained 1 through that snapshot. The result passes only for this observed interval.
- Wake keyevent 26 was separately bracketed by device date and uptime. Event `238d0cf8-4472-48a9-a208-3f060813a958` appeared in the first post-wake snapshot at `13:20:48.812 GMT`, within the host-observed wake input boundary. It was absent in the final pre-wake snapshot. Its cause and exact relation to the keyevent are unresolved; do not attribute it to the preceding screen-off interval.
- `timeline.txt` and raw power/preferences snapshots are under `artifacts/P3-SCREEN/`.

## Final device state

- Supervision disabled in preferences; `SupervisionService` absent after stopping through the UI.
- Temporary overlay revocation was restored through Android system UI: `SYSTEM_ALERT_WINDOW=allow`.
- `GET_USAGE_STATS=allow`; `POST_NOTIFICATIONS granted=true`.
- Existing rule/event data preserved. No source changes, rebuild, device password change, data clear, commit, or operation on another device.
- Device has no keyguard; real keyguard remains NOT RUN.

## Prior handoff miss and correction

- The first attempt ended without a handoff card or proactive report and left the temporary overlay permission denied. This was an actual handoff failure; it is not erased by the later successful completion of the bounded screen-off sampling.
- On the authorized continuation, the current UI was rechecked, the actual supervision page was entered, the screen-off run was completed, service was stopped, and the original overlay allow state was restored and verified. This card and the proactive parent report close that omission.

## Verification / remaining

- Verified APK SHA256 and package version; verified device identity, rule ID/settings, event counts at each saved snapshot, Power states, final enabled=false, service absence, and restored permission states.
- Scope is partial because the second P3 event is temporally coincident with wake and unresolved. No causal claim is made. Real keyguard validation was not run.
- Integration/wiring needed: none. Main controller should record the boundary event as unresolved and decide any next diagnostic task.
