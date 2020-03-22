#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

# Update Firefox ESR installation
package_install firefox-esr firefox-esr-l10n-fr || retval=1

# Install Keepass2 password manager
package_install keepass2 mono-complete xdotool || retval=1
mkdir -p /usr/lib/keepass2/plugins
# Download the KeePassRPC plugin allowing to connect to other application
KEEPASS_VERSION=$(keepass2 --version 2> /dev/null | grep KeePass)
start_doing "Downloading KeePassRPC plugin"
if [ "$KEEPASS_VERSION" = "KeePass 2.35" ]; then
    KEEPASS_RPC_URL=https://github.com/kee-org/keepassrpc/releases/download/v1.7.3.1/KeePassRPC.plgx
else
    KEEPASS_RPC_URL=https://github.com/kee-org/keepassrpc/releases/latest/download/KeePassRPC.plgx
fi
if ! wget --max-redirect=2 -O /usr/lib/keepass2/plugins/KeePassRPC.plgx $KEEPASS_RPC_URL > /dev/null 2>&1; then
    log "error: failed downloading KeePassRPC from $KEEPASS_RPC_URL for $KEEPASS_VERSION"
    finished_doing "$FAIL" "Failed to download KeePassRPC!"
    retval=1
else
    log "downloaded KeePassRPC from $KEEPASS_RPC_URL for $KEEPASS_VERSION"
    finished_doing "$OK" "Installed KeePassRPC plugin"
fi

# Return value
exit $retval

