#!/bin/bash

# Configuration script for GNOME
# Use 'gsettings list-recursively' to show a list of commands

gsettings set org.gnome.desktop.background show-desktop-icons false > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.background primary-color "#00000000" > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.background secondary-color "#00000000" > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.background color-shading-type "solid" > /dev/null 2>&1 || echo "WARN: $LINENO"

gsettings set org.gnome.desktop.calendar show-weekdate true > /dev/null 2>&1 || echo "WARN: $LINENO"

gsettings set org.gnome.desktop.input-sources sources "[('xkb', 'fr+latin9')]" > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.interface clock-format '24h' > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.interface clock-show-date true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.interface clock-show-weekday true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.interface clock-show-seconds false > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.interface cursor-theme 'Adwaita' > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.interface enable-animations true > /dev/null 2>&1 || echo "WARN: $LINENO"

gsettings set org.gnome.desktop.media-handling automount-open false > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.media-handling automount false > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.privacy remove-old-temp-files true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.privacy old-files-age 14 > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.privacy remove-old-trash-files true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.privacy recent-files-max-age 14 > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.session idle-delay 300 > /dev/null 2>&1 || echo "WARN: $LINENO"

gsettings set org.gnome.desktop.wm.preferences action-double-click-titlebar 'toggle-maximize' > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.wm.preferences action-right-click-titlebar 'menu' > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.wm.preferences button-layout ':minimize,maximize,close' > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.wm.preferences theme 'Adwaita' > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.wm.preferences titlebar-uses-system-font false > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.desktop.wm.preferences titlebar-font 'Cantarell Bold 11' > /dev/null 2>&1 || echo "WARN: $LINENO"

# Configuring EOG (Photo Browser)
gsettings set org.gnome.eog.view transparency 'background' > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.eog.view background-color 'rgb(0,0,0)' > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.eog.ui sidebar false > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.eog.ui statusbar false > /dev/null 2>&1 || echo "WARN: $LINENO"

gsettings set org.gnome.gedit.preferences.editor auto-indent true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.gedit.preferences.editor auto-save false > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.gedit.preferences.editor bracket-matching true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.gedit.preferences.editor create-backup-copy false > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.gedit.preferences.editor display-line-numbers true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.gedit.preferences.editor highlight-current-line true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.gedit.preferences.editor insert-spaces true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.gedit.preferences.editor tabs-size 4 > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.gedit.preferences.editor use-default-font true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.gedit.preferences.editor right-margin-position 80 > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.gedit.preferences.editor display-right-margin true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.gedit.preferences.print print-line-numbers 1 > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.gedit.preferences.print print-syntax-highlighting false > /dev/null 2>&1 || echo "WARN: $LINENO"

gsettings set org.gnome.login-screen disable-user-list true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.login-screen enable-smartcard-authentication false > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.login-screen enable-fingerprint-authentication false > /dev/null 2>&1 || echo "WARN: $LINENO"

gsettings set org.gnome.mutter workspaces-only-on-primary false > /dev/null 2>&1 || echo "WARN: $LINENO"

gsettings set org.gnome.nautilus.preferences always-use-location-entry true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.nautilus.preferences default-folder-viewer 'list-view' > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.nautilus.preferences confirm-trash true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.nautilus.preferences show-image-thumbnails 'never' > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.nautilus.preferences default-folder-viewer 'list-view' > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gtk.Settings.FileChooser sort-directories-first true > /dev/null 2>&1 || echo "WARN: $LINENO"
# Largeur du panneau de gauche dans l'explorateur
gsettings set org.gnome.nautilus.window-state sidebar-width 190 > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.nautilus.window-state start-with-location-bar true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.nautilus.window-state start-with-sidebar true > /dev/null 2>&1 || echo "WARN: $LINENO"

gsettings set org.gnome.settings-daemon.peripherals.touchpad touchpad-enabled true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.settings-daemon.peripherals.touchpad tap-to-click true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.settings-daemon.peripherals.touchpad natural-scroll false > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.settings-daemon.peripherals.touchpad horiz-scroll-enabled true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.settings-daemon.peripherals.touchpad disable-while-typing false > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.settings-daemon.peripherals.keyboard remember-numlock-state true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.settings-daemon.peripherals.keyboard numlock-state 'on' > /dev/null 2>&1 || echo "WARN: $LINENO"
xrandr -o normal # fix screen orientation
gsettings set org.gnome.settings-daemon.peripherals.touchscreen orientation-lock true > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type 'nothing' > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.settings-daemon.plugins.power critical-battery-action 'hibernate' > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gnome.settings-daemon.plugins.power power-button-action 'nothing' > /dev/null 2>&1 || echo "WARN: $LINENO"

gsettings set org.gnome.system.location enabled false > /dev/null 2>&1 || echo "WARN: $LINENO"

# Colors for the Terminal
gsettings set org.gtk.Settings.ColorChooser selected-color "(true, 0.93333333333333335, 0.93333333333333335, 0.92549019607843142, 1.0)" > /dev/null 2>&1 || echo "WARN: $LINENO"
gsettings set org.gtk.Settings.ColorChooser custom-colors "[(0.0, 1.0, 0.0, 1.0)]" > /dev/null 2>&1 || echo "WARN: $LINENO"

# Favorite apps
if [ -f /usr/share/applications/firefox.desktop ]; then
    gsettings set org.gnome.shell favorite-apps "['firefox.desktop', 'org.gnome.Nautilus.desktop', 'libreoffice-writer.desktop', 'gnome-terminal.desktop']" > /dev/null 2>&1 || echo "WARN: $LINENO"
else
    gsettings set org.gnome.shell favorite-apps "['firefox-esr.desktop', 'org.gnome.Nautilus.desktop', 'libreoffice-writer.desktop', 'gnome-terminal.desktop']" > /dev/null 2>&1 || echo "WARN: $LINENO"
fi

# KeePassXC configuration
if [ -f $HOME/.config/keepassxc/keepassxc.ini ]; then
    echo "" >> $HOME/.config/keepassxc/keepassxc.ini
    echo "[Browser]" >> $HOME/.config/keepassxc/keepassxc.ini
    echo "AllowExpiredCredentials=true" >> $HOME/.config/keepassxc/keepassxc.ini
    echo "Enabled=true" >> $HOME/.config/keepassxc/keepassxc.ini
    echo "SearchInAllDatabases=true" >> $HOME/.config/keepassxc/keepassxc.ini
fi

# Informations
echo "Please edit ~/.config/user-dirs.dirs to configure your directories."

