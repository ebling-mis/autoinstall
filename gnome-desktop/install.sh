#!/bin/sh

# Dependancies
DEPENDENCIES="gnomeconfig.sh"

# Load environment
. ./env.sh || exit 1

# Checking apt cache space available
start_doing "Checking apt cache"
package_cache_clean
VARFREE=$(df /var/cache | grep / | sed 's?[a-z0-9/]* *[0-9]* *[0-9]* *\([0-9]*\) *[0-9]*% *[a-z/]*?\1?g')
if [ $VARFREE -ge 2097152 ]; then
    log "enough free space on /var/cache, proceeding with GNOME installation"
    finished_doing "$OK" "Apt cache successfully checked"
else
    log "error: not enough free space on /var/cache, 2GB are required at least, aborting GNOME installation"
    finished_doing "$FAIL" "Not enough free space in apt cache, aborting GNOME installation!"
    exit 1
fi

# Installing GNOME desktop
start_doing "Installing GNOME desktop (this may take a while)"
# We use tasksel if possible, and aptitude in case of failure
# see https://wiki.debian.org/fr/DebianGnome
# TODO: check tasksel targets with `tasksel --list-tasks` for a new distro
echo "Oui" >> interactive.tmp
if tasksel install desktop gnome-desktop > /dev/null 2>&1 || aptitude -q --without-recommends -o APT::Install-Recommends=no -y install ~t^desktop$ ~t^gnome-desktop$ < interactive.tmp > /dev/null 2>&1; then
    log "GNOME installation successfull"
    finished_doing "$OK" "Installation complete: GNOME desktop"
else
    log "error: failed to install GNOME desktop, aborting GNOME configuration"
    finished_doing "$FAIL" "Failed to install GNOME desktop, aborting GNOME configuration!"
    exit 1
fi
rm -f interactive.tmp

# Disabling XDMCP
start_doing "Disabling XDMCP"
if sed -i 's?^\[xdmcp\]$?[xdmcp]\nEnable=false?' /etc/gdm3/daemon.conf; then
    log "XDMCP disabled"
    finished_doing "$OK" "XDMCP disabled in GDM3 configuration"
else
    log "error: failed to disable XDMCP in /etc/gdm3/daemon.conf"
    finished_doing "$FAIL" "Failed to disable XDMCP, the X-server is not secured!"
    retval=1
fi

# Removing useless packages
package_remove alacarte || retval=1             # old GNOME v2 config editor
package_remove bijiben || retval=1              # note editor
package_remove cheese || retval=1               # webcam
package_remove gnome-bluetooth || retval=1
package_remove gnome-dictionary || retval=1
package_remove gnome-documents || retval=1
package_remove gnome-font-viewer || retval=1
package_remove gnome-games || retval=1
package_remove gnome-logs || retval=1           # Logs viewer
package_remove gnome-music || retval=1
package_remove gnome-nettool || retval=1        # Network diagnostic tool for GNOME
package_remove gnome-photos || retval=1
package_remove gnome-sound-recorder || retval=1
package_remove gnome-system-log || retval=1     # Logs viewer
package_remove gnome-todo || retval=1
package_remove gnome-weather || retval=1
package_remove im-config || retval=1            # Input mediums
package_remove malcontent malcontent-gui || retval=1 # Parental control
package_remove polari || retval=1               # IRC client
package_remove synaptic || retval=1             # Graphical package manager
package_remove transmission transmission-common transmission-gtk || retval=1 # Bittorent client
package_remove vinagre || retval=1              # Remote desktop client for GNOME
package_remove vino || retval=1                 # VNC client for GNOME

# Completing GNOME desktop installation
package_install libnotify-bin || retval=1
package_install gnome-control-center || retval=1
package_install gnome-tweaks || retval=1
package_install network-manager network-manager-gnome || retval=1
package_install nautilus || retval=1
package_install meld || retval=1
package_install gedit || retval=1
package_install file-roller || retval=1
package_install libreoffice libreoffice-gnome libreoffice-l10n-fr libreoffice-help-fr || retval=1

# Copying script to /home/
start_doing "Installing user gnomeconfig scripts"
rm -rf /home/lost+found/
for user in `ls /home`; do
    cp gnomeconfig.sh /home/$user/gnomeconfig.sh
    chown $user:$user /home/$user/gnomeconfig.sh
    chmod 750 /home/$user/gnomeconfig.sh
    log "copied gnomeconfig.sh to /home/$user/"
done
finished_doing "$OK" "User scripts for GNOME installed"

# Return value
exit $retval

