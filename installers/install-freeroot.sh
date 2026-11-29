#!/usr/bin/env bash

set -e

echo "=================================="
echo "   LAPIO - FOXTOUX INSTALLER"
echo "=================================="

cd "$HOME"

if [ ! -d "$HOME/freeroot" ]; then
    git clone --depth 1 \
      https://github.com/foxytouxxx/freeroot.git
else
    echo "Freeroot folder already exists."
fi

cd "$HOME/freeroot"

echo ""
echo "Foxytoux repository downloaded."
echo ""
echo "Review the installer before running it:"
echo "$HOME/freeroot/root.sh"
echo ""
echo "To run it manually:"
echo "cd ~/freeroot && bash root.sh"
echo ""
echo "Note: this is a userspace environment, not actual VPS root."
