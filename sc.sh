#!/bin/sh

echo "======================================"
echo " RECONSTRUCTION DNS IMMORTALWRT"
echo " TENDA BE12 PRO"
echo "======================================"

set -e

echo "[1/8] Configuration OPKG"

cat > /etc/opkg/distfeeds.conf <<'EOF'
src/gz immortalwrt_core https://downloads.immortalwrt.org/releases/24.10-SNAPSHOT/targets/mediatek/filogic/packages
src/gz immortalwrt_base https://downloads.immortalwrt.org/releases/24.10-SNAPSHOT/packages/aarch64_cortex-a53/base
src/gz immortalwrt_luci https://downloads.immortalwrt.org/releases/24.10-SNAPSHOT/packages/aarch64_cortex-a53/luci
src/gz immortalwrt_packages https://downloads.immortalwrt.org/releases/24.10-SNAPSHOT/packages/aarch64_cortex-a53/packages
src/gz immortalwrt_routing https://downloads.immortalwrt.org/releases/24.10-SNAPSHOT/packages/aarch64_cortex-a53/routing
src/gz immortalwrt_telephony https://downloads.immortalwrt.org/releases/24.10-SNAPSHOT/packages/aarch64_cortex-a53/telephony
EOF

echo "[2/8] Installation des paquets"

opkg update
opkg install dnsmasq-full libunbound unbound-daemon luci-app-unbound bind-host

echo "[3/8] Configuration DNSMASQ"

uci set dhcp.@dnsmasq[0].port='53'
uci set dhcp.@dnsmasq[0].noresolv='1'
uci set dhcp.@dnsmasq[0].resolvfile='/tmp/resolv.conf.d/resolv.conf.auto'

uci -q delete dhcp.@dnsmasq[0].server
uci add_list dhcp.@dnsmasq[0].server='127.0.0.1#5335'

uci set dhcp.@dnsmasq[0].domainneeded='1'
uci set dhcp.@dnsmasq[0].boguspriv='1'
uci set dhcp.@dnsmasq[0].rebind_protection='1'
uci set dhcp.@dnsmasq[0].rebind_localhost='1'
uci set dhcp.@dnsmasq[0].local='/lan/'
uci set dhcp.@dnsmasq[0].domain='lan'
uci set dhcp.@dnsmasq[0].expandhosts='1'
uci set dhcp.@dnsmasq[0].min_cache_ttl='3600'
uci set dhcp.@dnsmasq[0].use_stale_cache='3600'
uci set dhcp.@dnsmasq[0].cachesize='1000'
uci set dhcp.@dnsmasq[0].nonegcache='1'
uci set dhcp.@dnsmasq[0].authoritative='1'
uci set dhcp.@dnsmasq[0].dns_redirect='1'
uci set dhcp.@dnsmasq[0].ednspacket_max='1232'
uci set dhcp.@dnsmasq[0].filter_a='0'
uci set dhcp.@dnsmasq[0].filter_aaaa='0'
uci set dhcp.@dnsmasq[0].localservice='1'

echo "[4/8] Configuration DHCP LAN IPv4/IPv6"

uci set dhcp.lan.interface='lan'
uci set dhcp.lan.start='100'
uci set dhcp.lan.limit='150'
uci set dhcp.lan.leasetime='12h'
uci set dhcp.lan.dhcpv4='server'
uci set dhcp.lan.dhcpv6='disabled'
uci set dhcp.lan.ra='server'
uci set dhcp.lan.ra_slaac='1'
uci set dhcp.lan.ra_dns='1'
uci set dhcp.lan.max_preferred_lifetime='2700'
uci set dhcp.lan.max_valid_lifetime='5400'

echo "[5/8] Configuration WAN IPv4"

uci set network.wan.device='eth2.100'
uci set network.wan.proto='dhcp'
uci set network.wan.clientid='34495BD852F8'
uci set network.wan.vendorid='BYGTELIAD'
uci set network.wan.peerdns='0'

echo "[6/8] Configuration WAN IPv6"

uci set network.wan6.device='eth2.100'
uci set network.wan6.proto='dhcpv6'
uci set network.wan6.reqaddress='try'
uci set network.wan6.reqprefix='auto'
uci set network.wan6.norelease='1'
uci set network.wan6.clientid='0003000134495BD852F8'
uci set network.wan6.peerdns='0'

echo "[7/8] Configuration UNBOUND"

uci set unbound.ub_main.listen_port='5335'
uci set unbound.ub_main.recursion='default'
uci set unbound.ub_main.protocol='mixed'
uci set unbound.ub_main.interface_auto='1'
uci set unbound.ub_main.validator='1'
uci set unbound.ub_main.validator_ntp='1'
uci set unbound.ub_main.localservice='1'
uci set unbound.ub_main.dhcp_link='dnsmasq'
uci set unbound.ub_main.root_age='9'
uci set unbound.ub_main.manual_conf='0'
uci set unbound.ub_main.unbound_control='0'
uci set unbound.ub_main.query_minimize='1'
uci set unbound.ub_main.query_min_strict='0'
uci set unbound.ub_main.ttl_min='120'
uci set unbound.ub_main.ttl_neg_max='1000'
uci set unbound.ub_main.edns_size='1232'
uci set unbound.ub_main.resource='small'
uci set unbound.ub_main.num_threads='1'
uci set unbound.ub_main.verbosity='1'
uci set unbound.ub_main.dns64='0'
uci set unbound.ub_main.add_extra_dns='0'
uci set unbound.ub_main.add_local_fqdn='3'
uci set unbound.ub_main.add_wan_fqdn='0'
uci set unbound.ub_main.domain='lan'
uci set unbound.ub_main.domain_type='static'
uci set unbound.ub_main.rebind_protection='1'
uci set unbound.ub_main.rebind_localhost='0'
uci set unbound.ub_main.hide_binddata='1'
uci set unbound.ub_main.extended_stats='0'
uci set unbound.ub_main.rate_limit='0'
uci set unbound.ub_main.dhcp4_slaac6='0'
uci set unbound.ub_main.exclude_ipv6_ga='0'
uci set unbound.ub_main.iface_wan='wan'

uci -q delete unbound.ub_main.iface_trig
uci add_list unbound.ub_main.iface_trig='lan'
uci add_list unbound.ub_main.iface_trig='wan'

echo "[8/8] Désactivation des redirecteurs DNS"

uci set unbound.auth_icann.enabled='0'
uci set unbound.fwd_isp.enabled='0'
uci set unbound.fwd_google.enabled='0'
uci set unbound.fwd_cloudflare.enabled='0'

echo "Enregistrement des configurations"

uci commit network
uci commit dhcp
uci commit unbound

/etc/init.d/dnsmasq enable
/etc/init.d/unbound enable
/etc/init.d/firewall enable

echo "Redémarrage des services"

/etc/init.d/network reload
sleep 5

/etc/init.d/firewall restart
/etc/init.d/odhcpd restart
/etc/init.d/unbound restart
/etc/init.d/dnsmasq restart

sleep 5

echo ""
echo "======================================"
echo " VERIFICATION DNS"
echo "======================================"

echo "--- WAN IPv4 / IPv6 ---"
ifstatus wan
ifstatus wan6

echo "--- DNS Unbound ---"
host -p 5335 openwrt.org 127.0.0.1

echo "--- DNS local ---"
nslookup openwrt.org 127.0.0.1

echo "--- DNSSEC ---"
host -p 5335 dnssec-failed.org 127.0.0.1

echo "--- Ports DNS ---"
netstat -lnptu | grep -E ':53 |:5335 ' || true

echo "--- DNS WAN ---"
uci show network.wan | grep -E 'peerdns|device|proto'
uci show network.wan6 | grep -E 'peerdns|device|proto|reqprefix|reqaddress'

echo ""
echo "======================================"
echo " CONFIGURATION TERMINEE"
echo "======================================"
