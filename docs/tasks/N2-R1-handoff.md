# N2-R1 handoff — persistence verification

status=completed
stoppedWriting=true

## Identity

- Worktree: `C:\Users\mio\.codex\worktrees\m2-native-feedback\Jiii`
- Start HEAD: `5bcdcfafe206a557b2c9b662d1bbd5e54e40f95e`
- Implementation commit: `42c9c31264ed083b1040ad50f791404f42f8a2e7`
- The handoff card is committed separately after the implementation; the exact final HEAD is sent to the parent with this card.
- Existing ignored `app/android/local.properties` is retained as authorized. It points at the approved Android SDK and Flutter tree. `.dart_tool/`, Gradle `.gradle/`, and `app/build/` are ignored generated outputs. No Gradle file or global/main-tree config was changed in this task.

## Changes

- Added 8 JSON-backed Store tests using real `org.json` plus a synchronized, atomic-commit in-memory `SharedPreferences` fake.
- Covered legacy UUID version migration while preserving `taskSent`/`lastAlert`, unchanged save stability, changed-and-changed-back version replacement, delete/recreate version replacement, same-operation retry through a new Store instance without extending snooze twice, same-ID/different-arguments conflict, stale version rejection, 100-entry feedback/operation retention, concurrent writes through two Store instances sharing preferences, storage commit failure without recording feedback, and JSON feedback read after Store recreation.
- Fixed strict request parsing: `complete` and `resume` now reject a present `minutes` key even when its value is null. Added explicit-null counterexamples for both actions.

## Validation

- Runtime dependency evidence:
  `:app:dependencyInsight --dependency org.json:json --configuration debugUnitTestRuntimeClasspath --no-daemon`
  Result: resolved `org.json:json:20180813` runtime variant for `:app`.
- Test command, with explicit JDK 21.0.8, approved Android SDK and Flutter paths:
  `C:\Projects\Jiii\app\android\gradlew.bat -p C:\Users\mio\.codex\worktrees\m2-native-feedback\Jiii\app\android :app:testDebugUnitTest --no-daemon`
- Result: `BUILD SUCCESSFUL`; four XML suites report 27 tests, 0 failures, 0 errors, 0 skipped. The original 19 tests remain and pass. The 8 additional Store persistence tests pass.
- `git diff --check` passed before commit.
- First dependency-insight attempt used the nonexistent configuration name `testDebugUnitTestRuntimeClasspath` and failed before dependency resolution. Re-running with `debugUnitTestRuntimeClasspath` succeeded; test run itself succeeded.

## Boundaries / not verified

- `MemoryPreferences` models atomic in-process commit behavior and can inject commit failure. It is not Android disk storage. A new Store instance over the same fake verifies re-read from shared preferences state; it does not prove OS process restart durability, filesystem crash consistency, or cross-process locking.
- No APK build, device operation, Flutter integration/UI check, or physical storage/restart test was performed. No production JSON fixture from a real device was used.
- No feedback bridge registration, service, Gradle configuration, or unrelated code was changed. No device/app state was changed.
- No additional wiring requested. Main controller may integrate after reviewing this targeted verification result.
