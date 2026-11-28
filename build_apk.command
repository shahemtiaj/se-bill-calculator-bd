#!/bin/zsh
# Double-click in Finder to build a test APK you can install directly on a phone.
# Log is saved to build_apk_log.txt in this folder, so Claude can read it.
cd "$(dirname "$0")"
F="$HOME/development/flutter/bin/flutter"
if [ -z "$JAVA_HOME" ]; then
  for d in "$HOME/development/jdk17/Contents/Home" "$HOME/development/jdk17"; do
    if [ -x "$d/bin/java" ]; then export JAVA_HOME="$d"; break; fi
  done
fi
APK="build/app/outputs/flutter-apk/app-release.apk"
{
  echo "JAVA_HOME=$JAVA_HOME"
  "$F" build apk --release
  echo "BUILD_EXIT=$?"
  ls -l "$APK"
  echo DONE
} 2>&1 | tee build_apk_log.txt
[ -f "$APK" ] && open -R "$APK"
echo
echo "Finished. You can close this window."
