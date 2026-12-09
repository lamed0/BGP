#!/bin/sh
# Part 3 auto-configuration script executed when a router container starts in GNS3.
# Matches router role by hostname suffix (*-1 = RR, *-2/-3/-4 = Leaves) so it works
# regardless of the login prefix (nbaghoug-* or mlamrani-*).
set -e

HOST="$(hostname)"

# Wait for required GNS3 network interfaces to be attached (up to 30 seconds)
wait_ifaces() {
    for iface in "$@"; do
        i=0
        while ! ip link show "$iface" >/dev/null 2>&1; do
            i=$((i + 1))
            [ "$i" -ge 30 ] && echo "Warning: timeout waiting for $iface" && break
            sleep 1
        done
    done
}

# Select the matching Part 3 configuration script based on hostname suffix
case "$HOST" in
    *-1)
        echo "Auto-configuring Route Reflector ($HOST)..."
        wait_ifaces eth0 eth1 eth2
        SCRIPT="/usr/local/bin/_nbaghoug-1"
        ;;
    *-2)
        echo "Auto-configuring Leaf 1 ($HOST)..."
        wait_ifaces eth0 eth1
        SCRIPT="/usr/local/bin/_nbaghoug-2"
        ;;
    *-3)
        echo "Auto-configuring Leaf 2 ($HOST)..."
        wait_ifaces eth0 eth1
        SCRIPT="/usr/local/bin/_nbaghoug-3"
        ;;
    *-4)
        echo "Auto-configuring Leaf 3 ($HOST)..."
        wait_ifaces eth0 eth2
        SCRIPT="/usr/local/bin/_nbaghoug-4"
        ;;
    *)
        echo "Unknown Part 3 router hostname ($HOST); skipping auto-config."
        exit 0
        ;;
esac

# Start FRR daemons if not already running and wait for vtysh to accept commands
if ! pgrep -x watchfrr >/dev/null 2>&1; then
    /usr/lib/frr/frrinit.sh start
fi
i=0
while ! vtysh -c "show version" >/dev/null 2>&1; do
    i=$((i + 1))
    [ "$i" -ge 20 ] && break
    sleep 0.5
done

# Apply the router's Part 3 OSPF + BGP EVPN + VXLAN configuration
sh "$SCRIPT"
echo "$HOST configured successfully!"
