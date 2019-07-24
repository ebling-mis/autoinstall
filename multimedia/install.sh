#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Replacing the default video reader
package-remove totem || retval=1
package-install vlc || retval=1

# Add packages required to read a DVD
if [ $(grep -ic videolan /etc/apt/sources.list) -eq 0 ]; then
    echo -en "$UNKNOWN Adding VideoLAN repository to sources.list..."
    log "updating APT sources.list with VideoLAN repository"
    echo -en "# VideoLAN repository, required to read DVD\ndeb http://download.videolan.org/pub/debian/stable/ /\n\n" >> /etc/apt/sources.list
    if ! wget --max-redirect=0 -O - http://download.videolan.org/pub/debian/videolan-apt.asc 2> /dev/null | apt-key add - &> /dev/null; then
        log "error: cannot add VideoLAN key to APT"
        echo -en "\r$FAIL Failed to add VideoLAN repository to sources.list!\n"
    else
        package-update
        echo -en "\r$OK VideoLAN repository now part of APT sources.list     \n"
    fi
fi
package-install libdvdcss2

# Replacing the default music reader
package-remove banshee || retval=1
package-remove rhythmbox || retval=1
package-remove goobox || retval=1 # default minimal CD reader
package-install gmusicbrowser || retval=1

# Install a minimal audio/video converter
package-install ffmpeg || retval=1

# Installing soundconverter
package-install soundconverter || retval=1

# Installing puddletag (MP3 tags edition)
package-install puddletag || retval=1

# Replace the default picture reader
package-remove shotwell shotwell-common || retval=1
package-install gimp || retval=1
package-install feh || retval=1

# Install & configure ImageMagick
if package-install imagemagick; then
    echo -en "$UNKNOWN Configuring imagemagick..."
    POLICY_FILE="/etc/ImageMagick-6/policy.xml"
    sed -i 's/\(.*policy domain="resource" name="memory" value="\).*\(".*\)/\11GiB\2/g' $POLICY_FILE
    sed -i 's/\(.*policy domain="resource" name="map" value="\).*\(".*\)/\12GiB\2/g' $POLICY_FILE
    sed -i 's/\(.*policy domain="resource" name="width" value="\).*\(".*\)/\164KP\2/g' $POLICY_FILE
    sed -i 's/\(.*policy domain="resource" name="height" value="\).*\(".*\)/\164KP\2/g' $POLICY_FILE
    sed -i 's/\(.*policy domain="resource" name="area" value="\).*\(".*\)/\1512MP\2/g' $POLICY_FILE
    sed -i 's/\(.*policy domain="resource" name="disk" value="\).*\(".*\)/\14GiB\2/g' $POLICY_FILE
    echo -en "\r$OK Package configuration completed: imagemagick\n"
else
    retval=1
fi

# Install Hugin (to build panoramas)
package-install hugin || retval=1

# Return value
exit $retval

