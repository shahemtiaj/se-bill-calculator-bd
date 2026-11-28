#!/bin/zsh
# Double-click in Finder to run the tests and analyzer.
# Results are saved to flutter_check.txt in this folder, so Claude can read them.
cd "$(dirname "$0")"
F="$HOME/development/flutter/bin/flutter"
{ "$F" --version; "$F" test; "$F" analyze; echo DONE; } 2>&1 | tee flutter_check.txt
echo
echo "Finished. You can close this window."
