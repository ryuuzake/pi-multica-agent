#!/bin/bash
set -e

MULTICA_CONFIG_DIR="$HOME/.multica"
MULTICA_CONFIG_FILE="$MULTICA_CONFIG_DIR/config.json"

echo " Starting MultiCA + Pi Agent Container"
echo "========================================="

# Function to setup MultiCA authentication
setup_multica_auth() {
    echo " Checking MultiCA authentication..."

    # Check if config already exists (from mounted volume)
    if [ -f "$MULTICA_CONFIG_FILE" ]; then
        echo " Using existing MultiCA configuration from mounted volume"
        echo " Current config (token hidden):"
        if command -v jq &> /dev/null; then
            jq '.token = "***REDACTED***"' "$MULTICA_CONFIG_FILE"
        else
            echo "   (install jq for detailed config view)"
        fi
        return 0
    fi

    if [ -n "$MULTICA_SERVER_URL" ]; then
        multica config set server_url $MULTICA_SERVER_URL
    else
        echo "  MULTICA_SERVER_URL not set!"
        exit 1
    fi

    if [ -n "$MULTICA_APP_URL" ]; then
        multica config set app_url $MULTICA_APP_URL
    else
        echo "  MULTICA_APP_URL not set!"
        exit 1
    fi

    # No existing config, check for environment variables
    if [ -n "$MULTICA_TOKEN" ]; then
        echo " Authenticating with MultiCA using provided token..."
        multica login --token "$MULTICA_TOKEN"

        echo " Authentication complete!"
    else
        echo "  No authentication method found!"
        echo ""
        echo "Please either:"
        echo "  1. Mount an existing config: -v ~/.multica:/home/multicauser/.multica"
        echo "  2. Provide MULTICA_TOKEN environment variable"
        echo ""
        echo " Tip: Run 'multica login --token <your_token>' on your host first"
        exit 1
    fi
}

# Verify Pi agent is available
if command -v pi &> /dev/null; then
    echo " Pi Coding Agent is available: $(pi --version 2>/dev/null || echo 'installed')"
else
    echo "  Warning: Pi Coding Agent not found in PATH"
fi

# Setup authentication
setup_multica_auth

# Verify multica is working
echo " Verifying MultiCA installation..."
multica --version

echo ""
echo " Starting MultiCA daemon in foreground..."
echo "========================================="
echo ""

# Start the daemon
exec multica daemon start --foreground
