#!/usr/bin/env bash
# Android test build. Runs in the mobile app folder (apps/mobile) of the checked-out app.
# BUILD_ARGS_SECRET = the test server's https origin (repo secret BUILD_ARGS). Refuses to build without it,
# so the testers can never reach the live service.
set -euo pipefail
ORIGIN=${BUILD_ARGS_SECRET:?the BUILD_ARGS secret (test server origin) is missing}
case "$ORIGIN" in https://*.pages.dev) ;; *) echo "BUILD_ARGS is not a test server origin"; exit 1 ;; esac
export DAPULO_API_ORIGIN=$ORIGIN EXPO_PUBLIC_WEB_ORIGIN=$ORIGIN CI=1
unset BUILD_ARGS_SECRET
df -h .; node -v
(cd ../.. && npm ci --no-audit --no-fund) & ROOT_INSTALL=$!
npm ci --no-audit --no-fund
wait $ROOT_INSTALL
npm run build:dapu-art
npm run build:sprite-renderer
npx expo prebuild --platform android --clean --no-install
grep -q "$ORIGIN" android/app/src/main/AndroidManifest.xml || { echo "The app would not use the test server"; exit 1; }
cd android
./gradlew assembleRelease -PreactNativeArchitectures=x86_64 --build-cache
df -h .
