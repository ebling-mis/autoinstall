#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

# Analyzing kernel
printf "$INFO Analyzing kernel...\n"
kernfile=`readlink -f /vmlinuz`
kernel=`dpkg -S $kernfile | awk -F : '{print $1}'`
apt-cache policy $kernel
printf "$REQ Press Enter to continue "
read dummy

# Analyzing services
printf "$INFO Analyzing services...\n"
for i in `lsof -i | grep LISTEN | cut -d " " -f 1 | sort -u`; do
    user=`lsof -i | grep LISTEN | grep $i | sed 's?\( \)\{1,\}?\1?g' | cut -d " " -f 3 | uniq`
    pack=`dpkg -S $i | grep bin | cut -f 1 -d : | uniq | head -n 1`
    printf " > Service $i (paquet: $pack) démarré en $user";
    init=`dpkg -L $pack | grep init.d/`
    if [ ! -z "$init" ]; then
        printf " par $init"
    fi
    printf "\n"
done
printf "$REQ Press Enter to continue "
read dummy

# Analyzing listening sockets
printf "$INFO Checking listening IPv4 sockets...\n"
ss -lp --ipv4 | less
printf "$INFO Checking listening IPv6 sockets...\n"
ss -lp --ipv6 | less
printf "$REQ Press Enter to quit "
read dummy

# Analyzing open ports
#printf "$INFO Analyzing open ports...\n"
# http://nmap.org/man/fr/man-port-scanning-techniques.html
# Options for nmap :
#  -sS: TCP scan using SYN flag (-sT if not superuser)
#  -sU: UDP scan
#  -sV: look for service version
#  -p-: scan all ports from 1 to 65535
# Complete scan lasts approximately 30 (without firewall)
# to >60 min (with a statefull firewall dropping connexions)
#nmap -sS -sU -sV -Pn -p- 127.0.0.1

# Return value
exit $retval

