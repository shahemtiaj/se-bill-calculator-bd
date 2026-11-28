#!/bin/zsh
# 1) Reinstalls the broken Android NDK 28.2.13676358 with Google's sdkmanager.
#    The broken folder is renamed (not deleted) so nothing is lost.
# 2) Builds the release bundle. Log: build_release_log.txt (Claude reads it).
cd "$(dirname "$0")"
export JAVA_HOME="$HOME/development/jdk17/Contents/Home"
SDK="$HOME/Library/Android/sdk"
NDK="$SDK/ndk/28.2.13676358"
F="$HOME/development/flutter/bin/flutter"
{
  echo "JAVA_HOME=$JAVA_HOME"
  if [ ! -f "$NDK/build/cmake/android.toolchain.cmake" ]; then
    if [ -d "$NDK" ]; then
      mv "$NDK" "$NDK.broken-$(date +%Y%m%d%H%M%S)" && echo "Renamed broken NDK folder."
    fi
    echo "Installing NDK 28.2.13676358 (large download, please wait)..."
    "$SDK/cmdline-tools/latest/bin/sdkmanager" --install "ndk;28.2.13676358"
    echo "SDKMANAGER_EXIT=$?"
  else
    echo "NDK already complete."
  fi
  ls "$NDK/build/cmake/android.toolchain.cmake" && echo "NDK_OK"
  "$F" build appbundle --release
  echo "BUILD_EXIT=$?"
  ls -l build/app/outputs/bundle/release/app-release.aab
  echo DONE
} 2>&1 | tee build_release_log.txt
echo
echo "Finished. You can close this window."
