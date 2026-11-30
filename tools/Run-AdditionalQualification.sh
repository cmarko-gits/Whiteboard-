#!/usr/bin/env bash
# Separate, additive matrix. It never changes the frozen application checkout or publishes packages.
set -euo pipefail
profile=${1:?Qualification profile is required}
case "$profile" in
  runtime-16k) api=36; tag=google_apis_playstore_ps16k ;;
  runtime-16k-standard) api=36; tag=google_apis_ps16k ;;
  release-16k) api=35; tag=google_apis_ps16k ;;
  themes-16k) api=36; tag=google_apis_playstore_ps16k ;;
  input-16k) api=36; tag=google_apis_playstore_ps16k ;;
  talkback) api=36; tag=google_apis_playstore ;;
  talkback-service) api=36; tag=google_apis_playstore ;;
  library-reopen) api=36; tag=google_apis_playstore ;;
  library-prefix) api=36; tag=google_apis_playstore ;;
  *) echo 'Unsupported additional qualification profile.' >&2; exit 2 ;;
esac
# The old API35/16KB image crashed system_server/launcher before app tests.
# API36 Play/16KB input completed its journey but Smartspace then crashed.
# Keep those failed cohorts; qualify the unchanged APK/suites on the newer
# stable-channel 36.1 image. A new image is not proof of the old crash's cause.
# The 36.1 userdebug diagnostic cohort passed144/13 but system traced aborted
# at its32MiB watchdog. Keep that failure; use the user Play image without
# changing application diagnostics, watchdog limits or any health assertion.
image_api=$api
case "$profile" in runtime-16k|runtime-16k-standard|input-16k) image_api=36.1 ;; esac
if [[ "${GITHUB_ACTIONS:-}" != true || "$(uname -s)" != Linux ]]; then
  echo 'Only the disposable Linux Actions device is supported; no local SDK/AVD changes were made.' >&2
  exit 2
fi
if [[ "$(git rev-parse HEAD)" != b34fc7da2bf6c484aab5cb6d0b3182d7873b6820 ]]; then
  echo 'Application checkout differs from the pinned qualified source.' >&2; exit 2
fi
: "${ANDROID_HOME:?}" "${RUNNER_TEMP:?}"
export ANDROID_SERIAL=emulator-5554
export ANDROID_AVD_HOME="$RUNNER_TEMP/whiteboard-additional-avd"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
output=artifacts/qa-extra
mkdir -p "$output" "$ANDROID_AVD_HOME"
emulator_pid=''
assert_extra_health() {
  local phase=$1
  bash tools/Assert-CiDeviceHealth.sh "$phase"
  timeout 15s adb logcat -b crash -d -v brief > "$output/$phase-native-crashes.txt"
  if grep -Eq 'Fatal signal [0-9]+|signal [0-9]+ \(SIG' "$output/$phase-native-crashes.txt"; then
    echo "Native process crash recorded at $phase; environment is not qualified." >&2
    return 1
  fi
}
cleanup() {
  result=$?; trap - EXIT
  if [[ -n "$emulator_pid" ]]; then
    # Only generated fixture snapshots; never pull arbitrary app files or heaps.
    for label in failure-physicalLongPressOpensTheSharedMenuAndDuplicateUndoRedoSurviveSaveReopen object-menu-long-press; do
      for suffix in png xml input-method.txt; do
        remote="/sdcard/Android/data/dev.whiteboard.app.debug/files/$label.$suffix"
        size=$(timeout 5s adb shell stat -c %s "$remote" 2>/dev/null | tr -d '\r' || true)
        if [[ "$size" =~ ^[0-9]+$ ]] && ((size <= 3000000)); then
          timeout 15s adb pull "$remote" "$output/$label.$suffix" >/dev/null 2>&1 || true
        fi
      done
    done
    timeout 15s adb logcat -d | tail -c 4000000 > "$output/logcat.txt" || true
    timeout 15s adb logcat -b crash -d -v brief | tail -c 524288 > "$output/native-crashes.txt" || true
    timeout 10s adb shell dumpsys activity lastanr > "$output/last-anr.txt" 2>&1 || true
    timeout 10s adb exec-out screencap -p > "$output/final-screen.png" 2>/dev/null || true
    timeout 10s adb emu kill >/dev/null 2>&1 || true
    if kill -0 "$emulator_pid" 2>/dev/null; then kill "$emulator_pid" 2>/dev/null || true; fi
  fi
  printf '%s\n' "$result" > "$output/process-exit-code.txt"
  exit "$result"
}
trap cleanup EXIT
image="system-images;android-$image_api;$tag;x86_64"
printf '%s\n' "$image" > "$output/requested-image.txt"
timeout 600s sdkmanager --install emulator "$image" --channel=0 --verbose 2>&1 | tee "$output/sdk-install.log"
image_directory="$ANDROID_HOME/system-images/android-$image_api/$tag/x86_64"
cp "$image_directory/source.properties" "$output/image-source.properties"
cp "$image_directory/package.xml" "$output/image-package.xml"
printf 'no\n' | avdmanager create avd --force --name whiteboard-extra --package "$image" --device pixel_2 2>&1 | tee "$output/avd-create.log"
config="$ANDROID_AVD_HOME/whiteboard-extra.avd/config.ini"
guest_ram=3072
# A separate 4GB control: the previous 3GB Play/16KB run retained actual LMKD
# kills of the active Gboard. Those failures remain evidence, not passing retries.
if [[ "$api" == 36 && "$tag" == google_apis_playstore_ps16k ]]; then guest_ram=4096; fi
guest_cores=2
host_cores=$(getconf _NPROCESSORS_ONLN)
host_memory_kb=$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)
{
  printf 'hostCpuCores=%s\nhostMemoryKb=%s\n' "$host_cores" "$host_memory_kb"
  cat /proc/pressure/cpu /proc/pressure/memory /proc/pressure/io
} > "$output/host-profile.txt"
if [[ "$profile" == input-16k || "$profile" == runtime-16k ]]; then
  # Previous cold-boot GMS/Play receiver ANRs retained >90% guest CPU pressure.
  # This is a bounded resource control, not an application minimum-RAM claim.
  if [[ ! "$host_cores" =~ ^[0-9]+$ || ! "$host_memory_kb" =~ ^[0-9]+$ ]] ||
      ((host_cores < 4 || host_memory_kb < 6291456)); then
    echo 'Runner lacks resources for the explicit four-core/four-GB control.' >&2; exit 1
  fi
  guest_ram=4096
  guest_cores=4
fi
awk -v guest_ram="$guest_ram" -v guest_cores="$guest_cores" -f ../tools/Configure-CiAvd.awk "$config" > "$config.tmp"
mv "$config.tmp" "$config"
cp "$config" "$output/avd-config.txt"
bash ./gradlew --stop
emulator -avd whiteboard-extra -port 5554 -no-window -gpu swiftshader -no-snapshot -noaudio -no-boot-anim -feature -Vulkan,-QuickbootFileBacked > "$output/emulator.log" 2>&1 &
emulator_pid=$!
deadline=$((SECONDS + 600))
booted=false
while ((SECONDS < deadline)); do
  if ! kill -0 "$emulator_pid" 2>/dev/null; then echo 'Emulator exited before boot.' >&2; exit 1; fi
  boot=$(timeout 5s adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r' || true)
  uptime=$(timeout 5s adb shell cat /proc/uptime 2>/dev/null | awk '{print int($1)}' | tr -d '\r' || true)
  if [[ "$boot" == 1 && "$uptime" =~ ^[0-9]+$ ]] && ((uptime >= 60)); then booted=true; break; fi
  sleep 2
done
if [[ "$booted" != true ]]; then echo 'Boot timed out; no application tests ran.' >&2; exit 1; fi
assert_extra_health extra-boot
observed_api=$(adb shell getprop ro.build.version.sdk | tr -d '\r')
page_size=$(adb shell getconf PAGE_SIZE | tr -d '\r')
if [[ "$observed_api" != "$api" || ! "$page_size" =~ ^[0-9]+$ ]]; then echo 'Unexpected device API/page size.' >&2; exit 1; fi
if [[ "$profile" == *16k* && "$page_size" != 16384 ]]; then echo 'This device is not actually running 16KB pages.' >&2; exit 1; fi
{
  printf 'source=%s\ntooling=%s\nprofile=%s\napi=%s\npageSize=%s\nimage=%s\nimageApi=%s\n' "$(git rev-parse HEAD)" "$GITHUB_SHA" "$profile" "$observed_api" "$page_size" "$image" "$image_api"
  printf 'guestRamMiB=%s\n' "$guest_ram"
  printf 'guestCpuCores=%s\n' "$guest_cores"
  adb shell grep '^MemTotal:' /proc/meminfo
  adb shell getprop ro.build.fingerprint
  adb shell getprop ro.product.model
} > "$output/device-profile.txt"
if [[ "$profile" == input-16k || "$profile" == runtime-16k || "$profile" == runtime-16k-standard ]]; then
  # This app's first release is offline. The online 36.1 first-boot control
  # retained an LMKD kill of Gboard during Google service/module downloads.
  # The diagnostic control also retained a GMS SIM_STATE_CHANGED startup ANR.
  # Test the same actual journeys with the guest network disabled. Never
  # stop a package, clear a crash, fake an IME result or extend its deadline.
  adb shell cmd connectivity airplane-mode enable
  adb shell svc wifi disable
  adb shell svc data disable
  # The emulated modem can retain an active network despite Settings values.
  # Unregister it through the emulator console and verify actual OS connectivity.
  adb emu gsm data unregistered
  adb emu gsm voice unregistered
  capture_offline_state() {
    printf 'scope=offline-%s-fixture\nairplaneMode=%s\nwifi=%s\nmobileData=%s\n' "$profile" \
      "$(adb shell settings get global airplane_mode_on | tr -d '\r')" \
      "$(adb shell settings get global wifi_on | tr -d '\r')" \
      "$(adb shell settings get global mobile_data | tr -d '\r')"
    adb shell cmd wifi status | tr -d '\r'
    adb emu gsm status | tr -d '\r'
    adb shell dumpsys connectivity | tr -d '\r'
  }
  network_deadline=$((SECONDS + 15))
  while true; do
    capture_offline_state > "$output/network-before.txt"
    if awk -f ../tools/Check-CiOfflineNetwork.awk "$output/network-before.txt"; then break; fi
    if ((SECONDS >= network_deadline)); then echo 'Offline fixture network state did not settle.' >&2; exit 1; fi
    sleep 1
  done
fi
adb shell settings put system screen_off_timeout 2147483647
adb shell wm dismiss-keyguard
for setting in window_animation_scale transition_animation_scale animator_duration_scale; do adb shell settings put global "$setting" 0; done
# No unlock key, launcher coordinates, dialog dismissal or test retry is used.
# Record the original production binary independently of instrumentation installation.
adb install --no-streaming -r "$output/qualified-preview.apk" 2>&1 | tee "$output/install-qualified-preview.log"
adb shell am start -W -n dev.whiteboard.app/.MainActivity > "$output/qualified-preview-start.txt"
assert_extra_health extra-preview-start
adb shell am force-stop dev.whiteboard.app
verify_installed() {
  local package=$1 expected_apk=$2 location actual expected
  location=$(adb shell pm path "$package" | tr -d '\r')
  location=${location#package:}
  if [[ ! "$location" =~ ^/data/app/[A-Za-z0-9._~+/=-]+/base\.apk$ ]]; then echo 'Unexpected installed APK path.' >&2; return 1; fi
  actual=$(adb shell sha256sum "$location" | awk '{print $1}' | tr -d '\r')
  expected=$(sha256sum "$expected_apk" | awk '{print $1}')
  if [[ "$actual" != "$expected" ]]; then echo "Installed APK differs: $package" >&2; return 1; fi
}
if [[ "$profile" == library-reopen || "$profile" == library-prefix ]]; then
  adb install --no-streaming -r -t app/build/outputs/apk/debug/app-debug.apk 2>&1 | tee "$output/install-debug-app.log"
  adb install --no-streaming -r -t app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk 2>&1 | tee "$output/install-app-test.log"
  verify_installed dev.whiteboard.app.debug app/build/outputs/apk/debug/app-debug.apk
  verify_installed dev.whiteboard.app.debug.test app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk
  sha256sum app/build/outputs/apk/debug/app-debug.apk app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk > "$output/focused-packages.sha256"
  focused_classes=dev.whiteboard.app.CanvasAccessibilityTest
  focused_count=8
  if [[ "$profile" == library-prefix ]]; then
    # Preserve every class that preceded the original failure at case 8. This is
    # a sequence diagnosis, not another isolated retry or a full140 replacement.
    focused_classes=dev.whiteboard.app.AlignmentFlowTest,dev.whiteboard.app.AppLanguageFlowTest,dev.whiteboard.app.AssetLifecycleTest,dev.whiteboard.app.CanvasAccessibilityTest
    focused_count=13
  fi
  printf 'profile=%s\nclasses=%s\nexpectedCases=%s\n' "$profile" "$focused_classes" "$focused_count" > "$output/focused-scope.txt"
  timeout 900s adb shell am instrument -w -r -e class "$focused_classes" \
    dev.whiteboard.app.debug.test/androidx.test.runner.AndroidJUnitRunner 2>&1 | tee artifacts/additional-reopen-app-tests.txt
  FOCUSED_EXPECTED="$focused_count" pwsh -NoProfile -Command '$text=Get-Content artifacts/additional-reopen-app-tests.txt -Raw; if($text -notmatch ("OK \("+$env:FOCUSED_EXPECTED+" tests\)") -or $text -match "FAILURES!!!|INSTRUMENTATION_FAILED|Process crashed") { throw "Focused accessibility/reopen cases failed" }'
  assert_extra_health extra-reopen
  printf 'PASS: %s focused cases (%s) only; this does not replace the failed full140 result.\n' "$focused_count" "$profile" > "$output/passed.txt"
  exit 0
fi
if [[ "$profile" != release-16k && "$profile" != themes-16k && "$profile" != input-16k && "$profile" != talkback-service ]]; then
sha256sum app/build/outputs/apk/debug/app-debug.apk app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk data/build/outputs/apk/androidTest/debug/data-debug-androidTest.apk > "$output/native-packages.sha256"
# adb -t permits genuine instrumentation APKs. Keep the raw installer failure rather
# than losing it behind the frozen helper's generic installation exception.
adb install --no-streaming -r -t data/build/outputs/apk/androidTest/debug/data-debug-androidTest.apk 2>&1 | tee "$output/install-data-test.log"
adb install --no-streaming -r -t app/build/outputs/apk/debug/app-debug.apk 2>&1 | tee "$output/install-debug-app.log"
adb install --no-streaming -r -t app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk 2>&1 | tee "$output/install-app-test.log"
# The frozen helper verifies the data APK SHA. The full UI suite has a separate
# 30-minute bound and streams every case, so a timeout retains its actual progress.
pwsh -NoProfile -File ./tools/Test-Android.ps1 -AdbPath "$(command -v adb)" -Suite data -SkipInstall -ReportPrefix additional-native 2>&1 | tee "$output/native.log"
verify_installed dev.whiteboard.app.debug app/build/outputs/apk/debug/app-debug.apk
verify_installed dev.whiteboard.app.debug.test app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk
timeout 1800s adb shell am instrument -w -r \
  -e notClass dev.whiteboard.app.MemoryQualificationTest,dev.whiteboard.app.FrameQualificationTest,dev.whiteboard.app.RealTalkBackTest \
  dev.whiteboard.app.debug.test/androidx.test.runner.AndroidJUnitRunner 2>&1 | tee artifacts/additional-native-app-tests.txt
pwsh -NoProfile -Command '
  $ErrorActionPreference="Stop"
  foreach($suite in @{app=144;data=13}.GetEnumerator()) {
    $text=Get-Content "artifacts/additional-native-$($suite.Key)-tests.txt" -Raw
    if($text -notmatch ("OK \("+$suite.Value+" tests\)") -or $text -match "FAILURES!!!|INSTRUMENTATION_FAILED|INSTRUMENTATION_ABORTED") { throw "Unexpected native inventory or failure" }
  }
'
assert_extra_health extra-native
else
  printf 'Full 144/13 not attempted: explicitly separate %s scope.\n' "$profile" > "$output/native-not-attempted.txt"
fi
talkback_result=0
if [[ "$profile" == talkback-service ]]; then
  adb install --no-streaming -r -t app/build/outputs/apk/debug/app-debug.apk 2>&1 | tee "$output/install-debug-app.log"
  adb install --no-streaming -r -t app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk 2>&1 | tee "$output/install-app-test.log"
  verify_installed dev.whiteboard.app.debug app/build/outputs/apk/debug/app-debug.apk
  verify_installed dev.whiteboard.app.debug.test app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk
  sha256sum app/build/outputs/apk/debug/app-debug.apk app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk > "$output/service-packages.sha256"
fi
if [[ "$profile" == talkback || "$profile" == talkback-service ]]; then
  pwsh -NoProfile -File ../tools/Test-RealTalkBack.ps1 -AdbPath "$(command -v adb)" 2>&1 | tee "$output/talkback.log" || talkback_result=$?
fi
if [[ "$profile" == talkback-service ]]; then
  assert_extra_health extra-service
  if ((talkback_result == 0)); then
    printf 'PASS: two real TalkBack integration cases only; no full144/13, R8 journey or spoken-audio review.\n' > "$output/passed.txt"
  fi
  exit "$talkback_result"
fi
# Keep regular/service APK hashes above; the opt-in external R8 client is a different pair.
bash ./gradlew :app:assembleDebug :app:assembleDebugAndroidTest -Pwhiteboard.releaseUiClient=true -Pwhiteboard.leakDetection=false \
  -Pkotlin.compiler.execution.strategy=in-process --max-workers=1 --no-parallel \
  '-Dorg.gradle.jvmargs=-Xmx1024m -Dfile.encoding=UTF-8' --console=plain --stacktrace
bash ./gradlew --stop
adb install -r app/build/outputs/apk/debug/app-debug.apk
adb install -r -t app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk
sha256sum app/build/outputs/apk/debug/app-debug.apk app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk > "$output/ui-client-packages.sha256"
if [[ "$profile" == themes-16k ]]; then
  printf 'Separate appearance-only fixture; keyboard smoke is not attempted or qualified here.\n' > "$output/release-smoke-not-attempted.txt"
  pwsh -NoProfile -File ../tools/Test-ThemeAppearance.ps1 -AdbPath "$(command -v adb)" -CreateFixture 2>&1 | tee "$output/theme-appearance.log"
else
  smoke_options=(-ConnectedColorApply -CheckRotation -CheckLayers -CheckAlignment -CheckObjectMenu -CheckConnections -CheckMindMaps)
  if [[ "$profile" == input-16k ]]; then smoke_options=(-ConnectedColorApply -DiagnoseFailedApply); fi
  pwsh -NoProfile -File ../tools/Smoke-Test.ps1 -ArtifactsDirectory artifacts -AdbPath "$(command -v adb)" -Package dev.whiteboard.app \
    -ApkPath "$output/qualified-preview.apk" "${smoke_options[@]}" 2>&1 | tee "$output/release-smoke.log"
  if [[ "$profile" != input-16k ]]; then
    pwsh -NoProfile -File ../tools/Test-ThemeAppearance.ps1 -AdbPath "$(command -v adb)" 2>&1 | tee "$output/theme-appearance.log"
  fi
fi
if [[ "$profile" == input-16k || "$profile" == runtime-16k || "$profile" == runtime-16k-standard ]]; then
  capture_offline_state > "$output/network-after.txt"
  awk -f ../tools/Check-CiOfflineNetwork.awk "$output/network-after.txt"
fi
assert_extra_health extra-release
if ((talkback_result != 0)); then echo 'Real TalkBack integration failed; retained separate native and R8 evidence is not a whole-job pass.' >&2; exit "$talkback_result"; fi
printf 'PASS: pinned candidate additional qualification (%s), API %s, page size %s.\n' "$profile" "$observed_api" "$page_size" | tee "$output/passed.txt"
