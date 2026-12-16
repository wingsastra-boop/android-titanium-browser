#!/bin/bash
source common.sh
set -eo pipefail
trap 'rm -rf -- "$SCRIPT_DIR/keys"' EXIT
set_keys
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
git checkout --detach FETCH_HEAD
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
git am --committer-date-is-author-date --whitespace=nowarn --keep-non-patch $SCRIPT_DIR/vanadium/patches/*.patch

gclient sync -D --no-history --nohooks
gclient runhooks
./build/install-build-deps.sh --no-prompt

source $SCRIPT_DIR/patch.sh
# Use a single ARM64 build directory and skip release-only optimization work for tests.
sed 's/^target_cpu = "arm"$/target_cpu = "arm64"/' "$SCRIPT_DIR/args.gn" > out/Default/args.gn
if [[ ${WINGS_FAST_TEST:-false} == true ]]; then
    sed -i -e 's/^is_official_build = true$/is_official_build = false/' \
           -e 's/^generate_linker_map = true$/generate_linker_map = false/' out/Default/args.gn
    printf '\nchrome_pgo_phase = 0\nuse_thin_lto = false\n' >> out/Default/args.gn
fi
if [[ -n ${WINGS_COMPILE_DEADLINE:-} ]]; then
    printf '\ncc_wrapper = "ccache"\n' >> out/Default/args.gn
fi
mkdir -p out/tmp out/release
gn gen out/Default
if [[ -n ${WINGS_COMPILE_DEADLINE:-} ]]; then
    remaining=$((WINGS_COMPILE_DEADLINE - $(date +%s)))
    if (( remaining <= 0 )); then
        echo "::error::Preparation exhausted the compilation budget"
        exit 1
    fi
    status=0
    timeout --signal=INT --kill-after=60s "${remaining}s" autoninja -C out/Default chrome_public_apk || status=$?
    ccache --show-stats
    if [[ $status == 124 ]]; then
        echo "checkpoint=true" >> "$GITHUB_OUTPUT"
    fi
    if (( status != 0 )); then exit "$status"; fi
else
    autoninja -C out/Default chrome_public_apk
fi
mv $(find out/Default/apks -name 'Chrome*.apk') out/tmp/$VERSION-arm64-v8a.apk


export PATH=$PWD/third_party/jdk/current/bin/:$PATH
export ANDROID_HOME=$PWD/third_party/android_sdk/public

sign_apk out/tmp/$VERSION-arm64-v8a.apk out/release/$VERSION-arm64-v8a.apk

