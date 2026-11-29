#!/usr/bin/env bash

set -e

echo "=================================="
echo "     LAPIO - FOXTOUX INSTALLER"
echo "=================================="

cd "$HOME"

if [ ! -d freeroot ]; then
    git clone --depth 1 \
      https://github.com/foxytouxxx/freeroot.git
else
    echo "freeroot already exists."
fi

cd freeroot

echo ""
echo "Repository downloaded successfully."
echo ""
echo "Review the installer before executing:"
echo "$HOME/freeroot/root.sh"

echo ""
echo "To run the upstream installer manually:"
echo "cd ~/freeroot && bash root.sh"
