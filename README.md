# Configuration files and scripts for a Debian automatic installation


## Overview

This repository contains a tool that helps the installation of a computer
running Linux Debian by hardening the default system and by automating most of
the software setup.

Currently supported versions include:

  * Debian 8 _(Jessie)_
  * Debian 9 _(Stretch)_ (partially)
  * Raspbian (partially)


## Prerequisites

### Base system installation
The AutoInstall tool is intended to be launched after the default system
installation performed by the
['netinstall' image of Debian](https://www.debian.org/distrib/netinst), though
any type of Debian image could be used to install the basic system. During
the installation process, select only the "base system components", since the
desktop environment and all required programs will be installed and configured
by the AutoInstall.

### Dependancies
After the installation of the base system using official images, one need to
install a few depedancies by hand before downloading the AutoInstall itself:

 * _git_ to clone this repository and manage AutoInstall automatic updates,
 * _make_ to launch the AutoInstall.

    apt-get -y install git make
    git clone https://bitbucket.org/linuxtools/autoinstall.git

It is recommanded to clone the AutoInstall repository somewhere in the /root
directory of the computer.

### Philosophy
The AutoInstall distinguishes two major installation templates:

 * the _client_ will have a graphical user interface (GNOME Desktop in our
   case) providing several tools such as a web browser, audio/video readers,
   an office suite, ...
 * the _server_ will expose routing capabilities (it will consequently have two
   network interfaces, one connected to the Internet and the other to a Local
   Area Network, or LAN) as long as DNS, DHCP and SSH servers.


## API

This paragraph briefly describes the public API of the AutoInstall v1.X _Anvil_.

### Invocation
The AutoInstall is invoked through a Makefile providing at least the following
targets (run _make_ to see a list of all of them):

 * _make client-install_ will install a client as described above
 * _make server-install_ will install a rooter/server as described above
 * _make pre-install_ will update the autoinstall scripts and check that your
   computer is ready to proceed with the automatic installation, without actually
   launching it
 * _make security-install_ will start the automatic installation, but will stop
   immediately after having your Debian installation secured; common software
   won't be installed with this command
 * _make common-install_ will start the automatic installation, but will stop
   after having installed and configured the common pieces of software (_vim_
   for example)
 * _make ssh-server-install_ will install and configure an SSH server on your
   machine, assuming you have already proceeded with either a _client_
   installation or a _server_ one before (otherwise it will fail)
 * _make analyze-install_ will check several parameters related to your kernel
   and the daemons running after the installation process, this could be usefull
   after having installed a _server_
 * _make update_ will look for system updates and new versions of configuration
   files and install them
 * _make firewall-update_ will allow the user to install a new version of the
   firewall ; this target has to be launched after the _make update_ command
   since it uses it to get the latest version of the firewall scripts (because
   of the variability of the firewall, a non-interactive update is not possible)

### Configuration
The AutoInstall loads a customizable environment in each of its scripts through
the _env.sh_ file. This file loads the variables stored in the _vars.sh_ file,
and then the functions of the _functions.sh_ file.

The AutoInstall detects the Linux distribution installed on your computer and
can adapt to it. However, if the distribution is not supported, the AutoInstall
will stop to avoid errors. This behaviour is controlled by the variable
*CHECK_LINUX_DISTR* in the _vars.sh_ file.

The basic user can change the AutoInstall behaviour by editing _vars.sh_ and
defining specific values (root email address for example) that would otherwise
be prompted during the installation process.

Advanced users could also use the _functions.sh_ to adapt the installation to
other distributions, by editing the package-manager-related functions for
instance.


## Development, release notes and bugs

Further informations about AutoInstall development can be found in
[the wiki of this repository](https://bitbucket.org/linuxtools/autoinstall/wiki).

If you find any bug, please submit it to
[webmailadress1@gmail.com](mailto:webmailadress1@gmail.com). Thanks!

