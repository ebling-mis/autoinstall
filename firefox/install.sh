#!/bin/bash

# Dependancies
DEPENDENCIES="firefox.desktop"

# Load environment
. env.sh || exit 1

# Remove Iceweasel transional package and update Firefox ESR installation
package-remove iceweasel iceweasel-l10n-fr xul-ext-adblock-plus || retval=1
package-install firefox-esr firefox-esr-l10n-fr || retval=1

# Installing Java plugin
package-install icedtea-plugin || retval=1

# Installing Flash plugin (we let the user disable it if he wants)
package-install flashplugin-nonfree
if [ $? -eq 0 ]; then
    # Update flash to the latest version available on Adobe's servers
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
    retval=1
fi

# (Re)install Firefox if the user selected it in vars.sh
if [ $USE_LATEST_FIREFOX -ne 0 ]; then
    echo -en "$UNKNOWN Installing Firefox..."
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
    echo -en "\r$UNKNOWN Downloading Firefox:     "
    wget "$DOWNLOAD_URL" -O /opt/firefox.tar.bz2 --progress=dot 2>&1 | grep --line-buffered "%" | sed -u -e "s,\.,,g" | awk '{printf("\b\b\b\b%4s", $2)}'
    if [ $? -ne 0 ]; then
        log "error: failed to download Firefox"
        echo -en "\r$FAIL Failed to download Firefox!\n"
        exit 1
    fi
    # Extract archive and copy firefox to /opt/ (proper way to install a programm in Debian)
    echo -en "\r$UNKNOWN Extracting Firefox...             "
    tar -xjvf /opt/firefox.tar.bz2 --directory /opt/ &> /dev/null
    rm -f /opt/firefox.tar.bz2
    # Install symlink and GNOME Shell icons
    echo -en "\r$UNKNOWN Installing Firefox...             "
    ln -sf /opt/firefox/firefox /usr/bin/firefox &> /dev/null
    cp firefox.desktop /usr/share/applications/firefox.desktop
    chmod 644 /usr/share/applications/firefox.desktop
    if ! grep -q "NoDisplay=true" /usr/share/applications/firefox-esr.desktop; then
        echo "NoDisplay=true" >> /usr/share/applications/firefox-esr.desktop
    fi
    log "default browser: firefox"
    echo -en "\r$OK Installation completed: firefox      \n"
else
    log "default browser: firefox-esr"
fi

# Return value
exit $retval

