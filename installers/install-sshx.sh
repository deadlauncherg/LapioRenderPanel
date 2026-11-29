#!/usr/bin/env bash

set -e

echo "=================================="
echo "       LAPIO - SSHX INSTALLER"
echo "=================================="

if ! command -v curl >/dev/null 2>&1; then
    echo "curl is not installed."
    exit 1
fi

echo "Installing SSHX..."

curl -sSf https://sshx.io/get | sh

echo ""
echo "SSHX installation finished."
echo ""
echo "Start a sharing session using:"
echo "sshx"
