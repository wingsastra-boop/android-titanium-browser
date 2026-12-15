# Wings Personal Components

Status: local extension prototype and build-script improvements. Not bundled into APK yet.

## Test independently
Use chrome://extensions > Developer mode > Load unpacked and select wings-extension/. Titanium supports loading unpacked extensions; Android API support must be tested. The extension overrides the new-tab page while enabled. Disable it to restore the original new tab. No user data or credentials are in this repository.

Shield uses 15 seeded third-party domain rules, not a full EasyList parser. Standard/Aggressive/Off and per-site allowAllRequests exceptions are implemented using DNR. Existing Titanium source already downloads EasyList, EasyPrivacy and anti-adblock compatibility filters during gclient hooks; audit native filtering before bundling, avoid overlapping blockers. Native filter activation and service compatibility are unverified. Never promise undetectability or bypass DRM or paywalls.

Performance Center uses tabs.discard only when supported. It excludes active, pinned, audible, incognito and non-discardable tabs, and requires confirmation because unsaved form data can be lost. It does not estimate RAM or CPU. Home has local shortcuts and search. Settings changes only extension theme and native page zoom via tabs.setZoom where supported; browser UI density, text zoom, vertical tabs and native theme remain separate integration tasks.

## Build optimizations
The ARM64 script now generates the GN graph once, checks out the fetched exact Chromium ref, logs phase duration/disk, removes signing files on exit, verifies the APK signature, and writes SHA-256. Linker-map output is disabled for personal builds. The workflow checks JS and JSON syntax and uploads checksums. No automatic compile trigger was added while the first build is running.

Full incremental reuse requires a persistent compatible Chromium checkout and Siso output directory, or a supported remote cache. Standard GitHub-hosted jobs are ephemeral; do not assume cache of all Chromium objects will fit GitHub cache limits. Do not enable ccache blindly alongside Siso. If a persistent runner becomes available, retain out/Default and dependency checkout, use the same source/toolchain/args, and let Siso rebuild changed inputs; ensure cache keys and permissions isolate incompatible revisions. Evaluate storage, runtime and cache-hit rate before selecting a paid runner. No paid resources are authorized.

## Next integration gate
First successful baseline ARM64 APK, then verify signature/package/ABI and install on device; test unpacked extension APIs and native filters. Only then package the chosen reviewed extension or native code. Build on a separate development branch; no public Releases. Public Actions artifacts are not confidential.

Reference: https://chromium.googlesource.com/chromium/src/+/main/docs/android_build_instructions.md
Reference: https://github.com/chromium/chromium/blob/main/docs/siso_tips.md
