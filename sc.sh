#!/bin/sh
set -e

echo "=== SAUVEGARDE ==="

BACKUP="/root/dns-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP"
cp /etc/config/unbound "$BACKUP/"
cp /etc/config/dhcp "$BACKUP/"
cp /etc/config/network "$BACKUP/"

echo "=== CONFIGURATION UNBOUND ==="

uci set unbound.ub_main='unbound'
uci set unbound.ub_main.listen_port='53'
uci set unbound.ub_main.protocol='mixed'
uci set unbound.ub_main.recursion='default'

uci set unbound.ub_main.validator='1'
uci set unbound.ub_main.validator_ntp='1'

uci set unbound.ub_main.dhcp_link='dnsmasq'
uci set unbound.ub_main.domain='lan'
uci set unbound.ub_main.domain_type='static'
uci set unbound.ub_main.add_local_fqdn='3'

uci set unbound.ub_main.interface_auto='1'
uci set unbound.ub_main.localservice='1'
uci set unbound.ub_main.rebind_protection='1'
uci set unbound.ub_main.edns_size='1232'

uci set unbound.ub_main.query_minimize='1'
uci set unbound.ub_main.query_min_strict='0'

uci set unbound.ub_main.num_threads='1'
uci set unbound.ub_main.resource='small'

# Désactiver les éventuels relais DNS publics
uci -q set unbound.fwd_google.enabled='0'
uci -q set unbound.fwd_cloudflare.enabled='0'
uci -q set unbound.fwd_isp.enabled='0'

uci commit unbound

echo "=== CONFIGURATION DNSMASQ ==="

uci set dhcp.@dnsmasq[0].port='1053'
uci set dhcp.@dnsmasq[0].noresolv='1'
uci set dhcp.@dnsmasq[0].cachesize='1000'

uci -q del_list dhcp.lan.dhcp_option='option:dns-server,0.0.0.0'
uci add_list dhcp.lan.dhcp_option='option:dns-server,0.0.0.0'

uci set dhcp.lan.ra='server'
uci set dhcp.lan.ra_slaac='1'
uci set dhcp.lan.ra_dns='1'

uci commit dhcp

echo "=== CONFIGURATION WAN ==="

uci set network.wan.peerdns='0'
uci -q delete network.wan.dns

uci set network.wan6.peerdns='0'
uci -q delete network.wan6.dns

uci commit network

echo "=== DEMARRAGE ==="

/etc/init.d/unbound enable
/etc/init.d/dnsmasq restart
/etc/init.d/unbound restart
/etc/init.d/odhcpd restart

sleep 5

echo "=== VERIFICATIONS ==="

/etc/init.d/unbound status

echo "--- PORTS ---"
netstat -lnptu 2>/dev/null | grep -E ':53|:1053' || true

echo "--- TEST DNS ---"
nslookup openwrt.org 192.168.1.1

echo "--- CONFIGURATION ---"
uci show unbound.ub_main

echo "--- JOURNAL ---"
logread -e unbound | tail -30

echo "=== TERMINE ==="
echo "Sauvegarde : $BACKUP"
