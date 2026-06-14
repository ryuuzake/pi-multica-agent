#!/bin/sh
set -e

echo " Detecting system information..."

# Detect operating system
OS=$(uname -s | tr '[:upper:]' '[:lower:]')
case "$OS" in
    linux|darwin)
        echo " Detected OS: $OS"
        ;;
    *)
        echo " Unsupported OS: $OS"
        exit 1
        ;;
esac

# Detect architecture
ARCH=$(uname -m)
echo " Detected architecture: $ARCH"

# Normalize architecture name for MultiCA releases
case "$ARCH" in
    x86_64|amd64)
        ARCH="amd64"
        ;;
    aarch64|arm64)
        ARCH="arm64"
        ;;
    *)
        echo " Unsupported architecture: $ARCH"
        exit 1
        ;;
esac
echo " Normalized architecture: $ARCH"

# Get the latest release tag from GitHub
echo " Fetching latest MultiCA release..."
LATEST=$(curl -sI https://github.com/multica-ai/multica/releases/latest | grep -i '^location:' | sed 's/.*tag\///' | tr -d '\r\n')

if [ -z "$LATEST" ]; then
    echo " Failed to fetch latest release"
    exit 1
fi

echo " Latest version: $LATEST"

# Remove 'v' prefix for filename
VERSION="${LATEST#v}"
DOWNLOAD_URL="https://github.com/multica-ai/multica/releases/download/${LATEST}/multica-cli-${VERSION}-${OS}-${ARCH}.tar.gz"

echo " Downloading MultiCA from: $DOWNLOAD_URL"
curl -sL "$DOWNLOAD_URL" -o /tmp/multica.tar.gz

if [ ! -f /tmp/multica.tar.gz ] || [ ! -s /tmp/multica.tar.gz ]; then
    echo " Download failed or file is empty"
    exit 1
fi

echo " Extracting MultiCA binary..."
tar -xzf /tmp/multica.tar.gz -C /tmp multica

if [ ! -f /tmp/multica ]; then
    echo " Extraction failed - binary not found in archive"
    exit 1
fi

echo " Installing MultiCA to /usr/local/bin/multica"
# Note: In Docker build, we're root, so no sudo needed
mv /tmp/multica /usr/local/bin/multica
chmod +x /usr/local/bin/multica

# Clean up
rm /tmp/multica.tar.gz

echo " MultiCA installed successfully!"
/usr/local/bin/multica --version
