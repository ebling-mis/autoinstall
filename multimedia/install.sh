#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

# Replacing the default video reader
package_remove totem || retval=1
package_install vlc || retval=1

# Add packages required to read a DVD
if package_install libdvd-pkg; then
    start_doing "Configuring libdvdcss2"
    TMP_FILE=$(mktemp)
    if ! dpkg-reconfigure -fnoninteractive libdvd-pkg > $TMP_FILE 2>&1; then
        log "error: cannot configure libdvdcss2"
        logtmpfile $TMP_FILE
        finished_doing "$FAIL" "Failed to configure libdvdcss2!"
        retval=1
    else
        log "configured libdvdcss2"
        finished_doing "$OK" "Package configuration completed: libdvdcss2"
    fi
    rm -f $TMP_FILE
else
    retval=1
fi

# Add packages required to extract (rip) an audio CD
if package_install abcde; then
    start_doing "Configuring abcde"
    ABCDE_CONFIG_FILE="/etc/abcde.conf"
    sed -i 's/^#\?PADTRACKS=.*/PADTRACKS=y/g' $ABCDE_CONFIG_FILE
    sed -i 's/^#\?FLAC=.*/FLAC=flac/g' $ABCDE_CONFIG_FILE
    sed -i 's/^#\?OUTPUTTYPE=.*/OUTPUTTYPE=flac/g' $ABCDE_CONFIG_FILE
    sed -i 's/^#\?OUTPUTFORMAT=.*/OUTPUTFORMAT='"'"'\${ARTISTFILE}\/\${ALBUMFILE}\/\${TRACKNUM}. \${TRACKFILE}'"'"'/g' $ABCDE_CONFIG_FILE
    sed -i 's/^#\?ONETRACKOUTPUTFORMAT=.*/ONETRACKOUTPUTFORMAT=\$OUTPUTFORMAT/g' $ABCDE_CONFIG_FILE
    sed -i 's/^#\?ALBUMARTFILE=.*/ALBUMARTFILE="cover.jpg"/g' $ABCDE_CONFIG_FILE
    sed -i 's/^#\?ALBUMARTTYPE=.*/ALBUMARTTYPE="JPEG"/g' $ABCDE_CONFIG_FILE
    sed -i 's/^#\?CONVERTOPTS=.*/CONVERTOPTS="-colorspace RGB -resize 500x500>"/g' $ABCDE_CONFIG_FILE
    sed -i 's/^#\?EJECTCD=.*/EJECTCD=y/g' $ABCDE_CONFIG_FILE
    finished_doing "$OK" "Package configuration completed: abcde"
else
    retval=1
fi

# Remove the default music reader
package_remove banshee || retval=1
package_remove rhythmbox || retval=1
package_remove goobox || retval=1 # default minimal CD reader

# Install DeaDBeeF
start_doing "Downloading deadbeef"
installer_url=https://sourceforge.net/projects/deadbeef/files/Builds/1.10.4/linux/deadbeef-static_1.10.4-1_amd64.deb/download
installer_file=/tmp/deadbeef.deb
if ! wget -O $installer_file $installer_url > /dev/null 2>&1; then
    log "error: cannot download deadbeef from sourceforge.net"
    finished_doing "$FAIL" "Failed to download deadbeef from sourceforge.net!"
else
    log "downloaded deadbeef from sourceforge.net"
    finished_doing "$OK" "Downloaded package deadbeef"
    package_install_from_deb "deadbeef" $installer || retval=1
    rm -f $installer
fi

# Install minimal audio/video codecs
package_install ffmpeg || retval=1
package_install flac || retval=1

# Installing soundconverter
package_install soundconverter || retval=1

# Installing puddletag (MP3 tags edition)
package_install puddletag || retval=1

# Replace the default picture reader
package_remove shotwell shotwell-common || retval=1
package_install gimp || retval=1
package_install inkscape || retval=1
package_install feh || retval=1
package_install exiv2 || retval=1

# Install & configure ImageMagick
if package_install imagemagick; then
    start_doing "Configuring imagemagick"
    POLICY_FILE=$(find /etc/ImageMagick-*/ -name 'policy.xml')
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
if package_install darktable liblensfun-bin; then
    start_doing "Updating LensFun correction database"
    lensfun-update-data > /dev/null 2>&1
    finished_doing "$OK" "LensFun correction database up-to-date"
else
    retval=1
fi

# Install Hugin (to build panoramas)
package_install hugin || retval=1

# Return value
exit $retval

