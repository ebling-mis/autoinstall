#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Update Firefox ESR installation
package-install firefox-esr firefox-esr-l10n-fr || retval=1

# Install Keepass2 password manager
package-install keepass2 mono-complete xdotool || retval=1
mkdir -p /usr/lib/keepass2/plugins
# Download the KeePassRPC plugin allowing to connect to other application
KEEPASS_VERSION=$(keepass2 --version 2> /dev/null | grep KeePass)
echo -en "$UNKNOWN Downloading KeePassRPC plugin..."
if [ "$KEEPASS_VERSION" = "KeePass 2.35" ]; then
    KEEPASS_RPC_URL=https://github.com/kee-org/keepassrpc/releases/download/v1.7.3.1/KeePassRPC.plgx
else
    KEEPASS_RPC_URL=https://github.com/kee-org/keepassrpc/releases/latest/download/KeePassRPC.plgx
fi
if ! wget --max-redirect=2 -O /usr/lib/keepass2/plugins/KeePassRPC.plgx $KEEPASS_RPC_URL &> /dev/null; then
    log "error: failed downloading KeePassRPC from $KEEPASS_RPC_URL for $KEEPASS_VERSION"
    echo -en "\r$FAIL Failed to download KeePassRPC\n"
    retval=1
else
    log "downloaded KeePassRPC from $KEEPASS_RPC_URL for $KEEPASS_VERSION"
    echo -en "\r$OK Installed KeePassRPC plugin     \n"
fi

# Return value
exit $retval

