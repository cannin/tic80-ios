#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE_DIR="$(cd "${PROJECT_DIR}/../.." && pwd)"
TIC80_SRC_DIR="${TIC80_SRC_DIR:-${WORKSPACE_DIR}/_tic80_src}"
BUILD_DIR="${BUILD_DIR:-${PROJECT_DIR}/build/ios}"
ARCHIVE_PATH="${ARCHIVE_PATH:-${PROJECT_DIR}/build/archive/tios80_native.xcarchive}"
EXPORT_DIR="${EXPORT_DIR:-${PROJECT_DIR}/build/export}"
CONFIGURATION="${CONFIGURATION:-Release}"
BUNDLE_ID="${BUNDLE_ID:-com.example.tios80}"
TEAM_ID="${TEAM_ID:-}"

git -C "${TIC80_SRC_DIR}" submodule update --init --recursive
"${PROJECT_DIR}/scripts/apply_patches.sh"

cmake -S "${TIC80_SRC_DIR}" -B "${BUILD_DIR}" -G Xcode \
    -DCMAKE_TOOLCHAIN_FILE="${PROJECT_DIR}/cmake/ios.toolchain.cmake" \
    -DTIC80_EXTRA_CMAKE="${PROJECT_DIR}/cmake/tios80_native_app.cmake" \
    -DTIC80_IOS_PROJECT_DIR="${PROJECT_DIR}" \
    -DTIC80_IOS_BUNDLE_ID="${BUNDLE_ID}" \
    -DTIC80_IOS_DEVELOPMENT_TEAM="${TEAM_ID}" \
    -DTIC80_IOS_DEPLOYMENT_TARGET=16.0 \
    -DBUILD_STATIC=ON \
    -DBUILD_SDL=OFF \
    -DBUILD_SDLGPU=OFF \
    -DBUILD_LIBRETRO=OFF \
    -DBUILD_TOOLS=OFF \
    -DBUILD_PLAYER=OFF \
    -DBUILD_EDITORS=ON \
    -DBUILD_TOUCH_INPUT=ON \
    -DBUILD_WITH_ALL=OFF \
    -DBUILD_WITH_LUA=ON \
    -DBUILD_WITH_MOON=OFF \
    -DBUILD_WITH_YUE=OFF \
    -DBUILD_WITH_FENNEL=OFF \
    -DBUILD_WITH_WREN=OFF \
    -DBUILD_WITH_RUBY=OFF \
    -DBUILD_WITH_WASM=OFF \
    -DBUILD_WITH_SCHEME=OFF \
    -DBUILD_WITH_SQUIRREL=OFF \
    -DBUILD_WITH_PYTHON=OFF \
    -DBUILD_WITH_JS=OFF \
    -DBUILD_WITH_JANET=OFF \
    -DPREFER_SYSTEM_LIBRARIES=OFF

if [[ -z "${TEAM_ID}" ]]; then
    xcodebuild \
        -project "${BUILD_DIR}/TIC-80.xcodeproj" \
        -scheme tios80_native \
        -configuration "${CONFIGURATION}" \
        -sdk iphoneos \
        CODE_SIGNING_ALLOWED=NO \
        build

    APP_PATH="${BUILD_DIR}/bin/${CONFIGURATION}/Tios80.app"
    if [[ ! -d "${APP_PATH}" ]]; then
        echo "Could not find built app at ${APP_PATH}"
        exit 1
    fi

    rm -rf "${EXPORT_DIR}/Payload"
    mkdir -p "${EXPORT_DIR}/Payload"
    cp -R "${APP_PATH}" "${EXPORT_DIR}/Payload/"
    (
        cd "${EXPORT_DIR}"
        rm -f Tios80-unsigned.ipa
        /usr/bin/zip -qry Tios80-unsigned.ipa Payload
    )

    echo "Unsigned IPA output for AltStore/Sideloadly re-signing:"
    echo "${EXPORT_DIR}/Tios80-unsigned.ipa"
    exit 0
fi

xcodebuild \
    -project "${BUILD_DIR}/TIC-80.xcodeproj" \
    -scheme tios80_native \
    -configuration "${CONFIGURATION}" \
    -sdk iphoneos \
    -archivePath "${ARCHIVE_PATH}" \
    DEVELOPMENT_TEAM="${TEAM_ID}" \
    PRODUCT_BUNDLE_IDENTIFIER="${BUNDLE_ID}" \
    CODE_SIGN_STYLE=Automatic \
    archive

mkdir -p "${EXPORT_DIR}"
cat > "${PROJECT_DIR}/build/ExportOptions.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>development</string>
    <key>signingStyle</key>
    <string>automatic</string>
    <key>teamID</key>
    <string>${TEAM_ID}</string>
    <key>stripSwiftSymbols</key>
    <true/>
</dict>
</plist>
PLIST

xcodebuild -exportArchive \
    -archivePath "${ARCHIVE_PATH}" \
    -exportPath "${EXPORT_DIR}" \
    -exportOptionsPlist "${PROJECT_DIR}/build/ExportOptions.plist"

echo "IPA output:"
find "${EXPORT_DIR}" -maxdepth 1 -name "*.ipa" -print
