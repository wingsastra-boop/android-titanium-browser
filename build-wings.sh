#!/bin/bash
source common.sh
set -eo pipefail
trap 'rm -rf "$SCRIPT_DIR/keys"' EXIT
set_keys
phase() { printf '\n[Wings] %s UTC | %s\n' "$(date -u +%FT%TZ)" "$*"; df -h .; }
export VERSION=$(git -C vanadium describe --tags | grep -m1 -o '^[0-9]\+\(\.[0-9]\+\)\{3\}')
export CHROMIUM_SOURCE=https://chromium.googlesource.com/chromium/src.git # https://github.com/chromium/chromium.git
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update
sudo apt-get install -y sudo lsb-release file nano git curl python3 python3-pillow imagemagick librsvg2-bin
sudo dpkg --add-architecture i386; sudo apt-get update; sudo apt-get install -y libgcc-s1:i386

git clone --depth 1 https://chromium.googlesource.com/chromium/tools/depot_tools.git
export PATH="$PWD/depot_tools:$PATH"
mkdir -p chromium/src/out/Default; cd chromium/src
git init
git remote add origin $CHROMIUM_SOURCE
git fetch --depth 1 $CHROMIUM_SOURCE +refs/tags/$VERSION:chromium_$VERSION
git checkout --detach "refs/heads/chromium_$VERSION"
cp $SCRIPT_DIR/.gclient ../.gclient

# https://grapheneos.org/build#browser-and-webview
rm -rf $SCRIPT_DIR/vanadium/patches/*trichrome-{apk-build-targets,browser-apk-targets}.patch
rm -rf $SCRIPT_DIR/vanadium/patches/*{detailed,supported}-language*.patch
rm -rf $SCRIPT_DIR/vanadium/patches/*javascript-optimizer-{site-setting,settings-UI}.patch
rm -rf $SCRIPT_DIR/vanadium/patches/*component-updates.patch
rm -rf $SCRIPT_DIR/vanadium/patches/*{pdf,PDF,for-content-public,toolbar-button,configs-from-config-app,config-app-parsing,new-tab-card,predictive-back}*.patch
# rm -rf $SCRIPT_DIR/vanadium/patches/*crashpad*.patch
replace "$SCRIPT_DIR/vanadium/patches" "VANADIUM" "TITANIUM"
replace "$SCRIPT_DIR/vanadium/patches" "Vanadium" "Titanium"
replace "$SCRIPT_DIR/vanadium/patches" "vanadium" "titanium"
git am --whitespace=nowarn --keep-non-patch $SCRIPT_DIR/vanadium/patches/*.patch

phase 'Dependency sync'
time gclient sync -D --no-history --nohooks
phase 'Dependency hooks'
time gclient runhooks
./build/install-build-deps.sh --no-prompt

phase 'Apply Wings patches'
source $SCRIPT_DIR/patch.sh
cp $SCRIPT_DIR/args.gn out/Default/args.gn
mkdir -p out/tmp out/release

sed -i 's/target_cpu = "arm"/target_cpu = "arm64"/' out/Default/args.gn
phase 'Generate ARM64 build graph'
time gn gen out/Default
phase 'Compile ARM64 APK'
time autoninja -C out/Default chrome_public_apk
mv $(find out/Default/apks -name 'Chrome*.apk') out/tmp/$VERSION-arm64-v8a.apk


export PATH=$PWD/third_party/jdk/current/bin/:$PATH
export ANDROID_HOME=$PWD/third_party/android_sdk/public

phase 'Sign and verify APK'
sign_apk out/tmp/$VERSION-arm64-v8a.apk out/release/$VERSION-arm64-v8a.apk
"$apksigner" verify --verbose --print-certs "out/release/$VERSION-arm64-v8a.apk"
sha256sum "out/release/$VERSION-arm64-v8a.apk" > "out/release/$VERSION-arm64-v8a.apk.sha256"

rm -rf $SCRIPT_DIR/keys
