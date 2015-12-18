#!/bin/bash

# Configuration script for GNOME
# Use 'gsettings list-recursively' to show a list of commands

gsettings set org.gnome.system.location enabled false

gsettings set org.gnome.desktop.media-handling automount-open true
gsettings set org.gnome.desktop.media-handling automount true

gsettings set org.gnome.desktop.privacy remove-old-temp-files true
gsettings set org.gnome.desktop.privacy old-files-age 14
gsettings set org.gnome.desktop.privacy remove-old-trash-files true
gsettings set org.gnome.desktop.privacy recent-files-max-age 14

gsettings set org.gnome.desktop.background show-desktop-icons false
gsettings set org.gnome.nautilus.desktop home-icon-name 'Dossier personnel'
gsettings set org.gnome.nautilus.desktop home-icon-visible true
gsettings set org.gnome.nautilus.desktop trash-icon-name 'Corbeille'
gsettings set org.gnome.nautilus.desktop trash-icon-visible true
gsettings set org.gnome.nautilus.desktop network-icon-name 'Réseau'
gsettings set org.gnome.nautilus.desktop network-icon-visible false
gsettings set org.gnome.nautilus.desktop volumes-visible true
gsettings set org.gnome.nautilus.preferences always-use-location-entry true
gsettings set org.gnome.nautilus.preferences default-folder-viewer 'list-view'
gsettings set org.gnome.nautilus.preferences confirm-trash true
gsettings set org.gnome.nautilus.preferences sort-directories-first true
gsettings set org.gtk.Settings.FileChooser sort-directories-first true
# Largeur du panneau de gauche dans l'explorateur
gsettings set org.gnome.nautilus.window-state sidebar-width 190
gsettings set org.gnome.nautilus.window-state start-with-location-bar true
gsettings set org.gnome.nautilus.window-state start-with-sidebar true

gsettings set org.gnome.desktop.notifications show-banners false

gsettings set org.gnome.desktop.wm.preferences action-double-click-titlebar 'toggle-maximize'
gsettings set org.gnome.desktop.wm.preferences action-right-click-titlebar 'menu'
gsettings set org.gnome.desktop.wm.preferences button-layout ':minimize,maximize,close'
gsettings set org.gnome.desktop.wm.preferences theme 'Adwaita'
gsettings set org.gnome.desktop.wm.preferences titlebar-uses-system-font false
gsettings set org.gnome.desktop.wm.preferences titlebar-font 'Cantarell Bold 11'
gsettings set org.gnome.desktop.session idle-delay 300
gsettings set org.gnome.desktop.interface clock-format '24h'
gsettings set org.gnome.desktop.interface clock-show-date true
gsettings set org.gnome.desktop.interface clock-show-seconds false
gsettings set org.gnome.desktop.interface cursor-theme 'Adwaita'
gsettings set org.gnome.desktop.interface enable-animations true
gsettings set org.gnome.desktop.input-sources sources "[('xkb', 'fr+latin9')]"

gsettings set org.gnome.settings-daemon.peripherals.touchpad touchpad-enabled true
gsettings set org.gnome.settings-daemon.peripherals.touchpad tap-to-click true
gsettings set org.gnome.settings-daemon.peripherals.touchpad natural-scroll false
gsettings set org.gnome.settings-daemon.peripherals.touchpad horiz-scroll-enabled true
gsettings set org.gnome.settings-daemon.peripherals.touchpad disable-while-typing false
gsettings set org.gnome.settings-daemon.peripherals.keyboard remember-numlock-state true
gsettings set org.gnome.settings-daemon.peripherals.keyboard numlock-state 'on'
gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type 'nothing'
gsettings set org.gnome.settings-daemon.plugins.power critical-battery-action 'hibernate'
gsettings set org.gnome.settings-daemon.plugins.power button-power 'nothing'

gsettings set org.gnome.login-screen disable-user-list true
gsettings set org.gnome.login-screen enable-smartcard-authentication false
gsettings set org.gnome.login-screen enable-fingerprint-authentication false

# WARNING: GEDIT May not be installed by default on Jessie !
gsettings set org.gnome.gedit.preferences.editor auto-indent true
gsettings set org.gnome.gedit.preferences.editor auto-save false
gsettings set org.gnome.gedit.preferences.editor bracket-matching true
gsettings set org.gnome.gedit.preferences.editor create-backup-copy false
gsettings set org.gnome.gedit.preferences.editor display-line-numbers true
gsettings set org.gnome.gedit.preferences.editor highlight-current-line true
gsettings set org.gnome.gedit.preferences.editor insert-spaces true
gsettings set org.gnome.gedit.preferences.editor tabs-size 4
gsettings set org.gnome.gedit.preferences.editor use-default-font true
gsettings set org.gnome.gedit.preferences.print print-line-numbers 1
gsettings set org.gnome.gedit.preferences.print print-syntax-highlighting false

# Configuring EOG (Photo Browser)
gsettings set org.gnome.eog.view transparency 'background'
gsettings set org.gnome.eog.view background-color 'rgb(0,0,0)'
gsettings set org.gnome.eog.ui toolbar false
gsettings set org.gnome.eog.ui.sidebar false
gsettings set org.gnome.eog.ui.statusbar false


# Colors for the Terminal
gsettings set org.gtk.Settings.ColorChooser selected-color "(true, 0.93333333333333335, 0.93333333333333335, 0.92549019607843142, 1.0)"
gsettings set org.gtk.Settings.ColorChooser custom-colors "[(0.0, 1.0, 0.0, 1.0)]"

# Favorite apps
gsettings set org.gnome.shell favorite-apps "['iceweasel.desktop', 'org.gnome.Nautilus.desktop', 'libreoffice-writer.desktop', 'gnome-terminal.desktop']"

# Informations
echo "Please edit ~/.config/user-dirs.dirs to configure your directories."
