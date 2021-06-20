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
# Games
package_remove gnome-games || retval=1
# Cheese (webcam), Empathy (instant messaging), Polari (IRC client)
package_remove cheese || retval=1
package_remove empathy empathy-common || retval=1
package_remove polari || retval=1
# A la carte, not suited for GNOME Shell
package_remove alacarte || retval=1
# Note editor Bijiben
package_remove bijiben || retval=1
# Gnome Photos & Documents, Music
package_remove gnome-photos simple-scan gnome-documents gnome-music gnome-sound-recorder gnome-font-viewer gnome-dictionary || retval=1
# Vinagre (Remote desktop client for GNOME) & VINO (VNC client for GNOME)
package_remove vinagre vino || retval=1
# Nettool (Network diagnostic for GNOME)
package_remove gnome-nettool || retval=1
# Bluetooth
package_remove gnome-bluetooth || retval=1
# Logs viewers
package_remove gnome-system-log gnome-logs || retval=1
# Package manager (graphical)
package_remove synaptic || retval=1
# Transmission (Bittorrent client)
package_remove transmission transmission-common transmission-gtk || retval=1
# Gnome Weather
package_remove gnome-weather || retval=1
# Gnome TODO
package_remove gnome-todo || retval=1
# Inputs mediums
package_remove im-config || retval=1
# Parental control
package_remove malcontent malcontent-gui || retval=1

# Completing GNOME desktop installation
package_install libnotify-bin || retval=1
package_install gnome-control-center || retval=1
package_install gnome-tweak-tool || retval=1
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

