#!/bin/zsh
# Double-click in Finder to build the signed release bundle (.aab) for Google Play.
# Log is saved to build_release_log.txt in this folder, so Claude can read it.
cd "$(dirname "$0")"
F="$HOME/development/flutter/bin/flutter"
if [ -z "$JAVA_HOME" ]; then
  for d in "$HOME/development/jdk17/Contents/Home" "$HOME/development/jdk17"; do
    if [ -x "$d/bin/java" ]; then export JAVA_HOME="$d"; break; fi
  done
fi
{
  echo "JAVA_HOME=$JAVA_HOME"
  "$F" build appbundle --release
  echo "BUILD_EXIT=$?"
  ls -l build/app/outputs/bundle/release/app-release.aab
  echo DONE
} 2>&1 | tee build_release_log.txt
echo
echo "Finished. You can close this window."
