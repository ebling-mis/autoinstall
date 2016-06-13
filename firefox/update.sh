#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Remove Iceweasel transional package and update Firefox ESR installation
package-remove iceweasel iceweasel-l10n-fr xul-ext-adblock-plus || retval=1
package-install firefox-esr firefox-esr-l10n-fr || retval=1

# Updating Flash plugin if installed
if [ -x /usr/sbin/update-flashplugin-nonfree ]; then
    echo -en "$UNKNOWN Updating flashplugin-nonfree..."
    if update-flashplugin-nonfree --install &> /dev/null; then
        log "updated flash plugin"
        echo -en "\r$OK Update completed: flashplugin-nonfree\n"
    else
        log "error: failed to update flash plugin"
        echo -en "\r$FAIL Failed to update flash plugin!\n"
        retval=1
    fi
else
    log "flash plugin is not installed, skipping"
fi

# Do some special stuff if latest Firefox is installed in replacement of Firefox ESR
if [ -x /opt/firefox/firefox ]; then
    echo -en "$UNKNOWN Updating Firefox..."
    CURRENT_VERSION=$(/opt/firefox/firefox -v | sed -e 's/Mozilla Firefox //g')
    CANDIDATE_VERSION=$(wget -q -O - https://www.mozilla.org/en-US/firefox/all/ | grep "os=linux64&amp;lang=fr" | sed 's/.*<a href="\(.*product=firefox-\(.*\)-SSL.*\)" title=.*/\2/g')
    if ! [ "$CURRENT_VERSION" = "$CANDIDATE_VERSION" ]; then
        log "installed firefox version: $CURRENT_VERSION; upgrading to $CANDIDATE_VERSION"
        # Download 32 or 64 bits archive from Mozilla website
        if [ "$(arch)" = "x86_64" ] || [ "$(arch)" = "amd64" ]; then
            DOWNLOAD_URL=$(wget -q -O - https://www.mozilla.org/en-US/firefox/all/ | grep "os=linux64&amp;lang=fr" | sed 's/.*<a href="\(.*\)" title=.*/\1/g')
        elif [ "$(arch)" = "i386" ]; then
            DOWNLOAD_URL=$(wget -q -O - https://www.mozilla.org/en-US/firefox/all/ | grep "os=linux&amp;lang=fr" | sed 's/.*<a href="\(.*\)" title=.*/\1/g')
        else
            log "error: could not determine the version to download"
            echo -en "\r$FAIL Could not determine if you have a 32 or a 64 bits installation!\n"
            exit 1
        fi
        echo -en "\r$UNKNOWN Downloading Firefox $CANDIDATE_VERSION:     "
        wget "$DOWNLOAD_URL" -O /opt/firefox.tar.bz2 --progress=dot 2>&1 | grep --line-buffered "%" | sed -u -e "s,\.,,g" | awk '{printf("\b\b\b\b%4s", $2)}'
        if [ $? -ne 0 ]; then
            log "error: failed to download Firefox"
            echo -en "\r$FAIL Failed to download Firefox!             \n"
            exit 1
        fi
        # Extract archive and copy firefox to /opt/
        echo -en "\r$UNKNOWN Extracting and installing Firefox $CANDIDATE_VERSION..."
        tar -xjvf /opt/firefox.tar.bz2 --directory /opt/ &> /dev/null
        rm -f /opt/firefox.tar.bz2
        echo -en "\r$OK Update completed: Firefox                     \n"
    else
        log "no firefox upgrades available"
        echo -en "\r$OK Nothing to do for: Firefox                    \n"
    fi
    # Restore symlinks and GNOME Shell icons
    ln -sf /opt/firefox/firefox /usr/bin/firefox &> /dev/null
    if ! grep -q "NoDisplay=true" /usr/share/applications/firefox-esr.desktop; then
        echo "NoDisplay=true" >> /usr/share/applications/firefox-esr.desktop
    fi
fi

# Return value
exit $retval

