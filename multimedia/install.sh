#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

# Replacing the default video reader
package_remove totem || retval=1
package_install vlc || retval=1

# Add packages required to read a DVD
if [ $(grep -ic videolan /etc/apt/sources.list) -eq 0 ]; then
    start_doing "Adding VideoLAN repository to sources.list"
    log "updating APT sources.list with VideoLAN repository"
    cat <<EOT >> /etc/apt/sources.list
# VideoLAN repository, required to read DVD
deb http://download.videolan.org/pub/debian/stable/ /

EOT
    if ! wget --max-redirect=0 -O - http://download.videolan.org/pub/debian/videolan-apt.asc 2> /dev/null | apt-key add - > /dev/null 2>&1; then
        log "error: cannot add VideoLAN key to APT"
        finished_doing "$FAIL" "Failed to add VideoLAN repository to sources.list!"
    else
        package_update
        finished_doing "$OK" "VideoLAN repository now part of APT sources.list"
    fi
fi
package_install libdvdcss2

# Remove the default music reader
package_remove banshee || retval=1
package_remove rhythmbox || retval=1
package_remove goobox || retval=1 # default minimal CD reader

# Install DeaDBeeF
start_doing "Downloading deadbeef"
installer=/tmp/deadbeef-static_1.8.4-1_amd64.deb.deb
if ! wget -O $installer https://sourceforge.net/projects/deadbeef/files/travis/linux/1.8.4/deadbeef-static_1.8.4-1_amd64.deb/download > /dev/null 2>&1; then
    log "error: cannot download deadbeef from sourceforge.net"
    finished_doing "$FAIL" "Failed to download deadbeef from sourceforge.net!"
else
    log "downloaded deadbeef from sourceforge.net"
    finished_doing "$OK" "Downloaded package deadbeef"
    package_install_from_deb "deadbeef" $installer || retval=1
    #rm -f $installer
fi

# Install a minimal audio/video converter
package_install ffmpeg || retval=1

# Installing soundconverter
package_install soundconverter || retval=1

# Installing puddletag (MP3 tags edition)
package_install puddletag || retval=1

# Replace the default picture reader
package_remove shotwell shotwell-common || retval=1
package_install gimp || retval=1
package_install feh || retval=1

# Install & configure ImageMagick
if package_install imagemagick; then
    start_doing "Configuring imagemagick"
    POLICY_FILE="/etc/ImageMagick-6/policy.xml"
    sed -i 's/\(.*policy domain="resource" name="memory" value="\).*\(".*\)/\11GiB\2/g' $POLICY_FILE
    sed -i 's/\(.*policy domain="resource" name="map" value="\).*\(".*\)/\12GiB\2/g' $POLICY_FILE
    sed -i 's/\(.*policy domain="resource" name="width" value="\).*\(".*\)/\164KP\2/g' $POLICY_FILE
    sed -i 's/\(.*policy domain="resource" name="height" value="\).*\(".*\)/\164KP\2/g' $POLICY_FILE
    sed -i 's/\(.*policy domain="resource" name="area" value="\).*\(".*\)/\1512MP\2/g' $POLICY_FILE
    sed -i 's/\(.*policy domain="resource" name="disk" value="\).*\(".*\)/\14GiB\2/g' $POLICY_FILE
    finished_doing "$OK" "Package configuration completed: imagemagick"
else
    retval=1
fi

# Install Darktable (to process RAW files)
package_install darktable || retval=1

# Install Hugin (to build panoramas)
package_install hugin || retval=1

# Return value
exit $retval

