#!/bin/sh
# Universal Part 3 config launcher (works with ANY container login/prefix:
# nbaghoug-*, mlamrani-*, router-mlamrani-*, host-nbaghoug-*, host-mlamrani-*, etc.)
#
# Usage:
#   ./run_p3.sh hosts   [P3_DIR]   -> Configure ONLY the 3 hosts (assign 20.1.1.1/.2/.3)
#   ./run_p3.sh routers [P3_DIR]   -> Configure ONLY the 4 routers manually (if not using auto-start)
#   ./run_p3.sh all     [P3_DIR]   -> Configure both routers and hosts

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
MODE="${1:-hosts}"
P3_DIR="${2:-$SCRIPT_DIR}"

if [ ! -d "$P3_DIR" ]; then
    echo "Error: P3 directory not found at '$P3_DIR'"
    echo "Usage: $0 [hosts|routers|all] [path/to/P3]"
    exit 1
fi

apply_routers() {
    echo "=== Applying Part 3 router configs from $P3_DIR ==="
    for cid in $(docker ps -q); do
        # Only target containers that have FRRouting (vtysh) installed
        docker exec "$cid" sh -c 'command -v vtysh >/dev/null 2>&1' 2>/dev/null || continue
        h=$(docker exec "$cid" hostname 2>/dev/null || continue)
        case "$h" in
            *-1) f="_nbaghoug-1" ;;
            *-2) f="_nbaghoug-2" ;;
            *-3) f="_nbaghoug-3" ;;
            *-4) f="_nbaghoug-4" ;;
            *)   continue ;;
        esac
        echo "-> Router $h ($cid)  <=  $f"
        docker exec -i "$cid" sh < "$P3_DIR/$f"
    done
}

apply_hosts() {
    echo "=== Applying Part 3 host configs from $P3_DIR ==="
    for cid in $(docker ps -q); do
        h=$(docker exec "$cid" hostname 2>/dev/null || continue)
        case "$h" in
            *[Hh]ost*-1|*-1_host) f="_nbaghoug-1_host" ;;
            *[Hh]ost*-2|*-2_host) f="_nbaghoug-2_host" ;;
            *[Hh]ost*-3|*-3_host) f="_nbaghoug-3_host" ;;
            *)                    continue ;;
        esac
        echo "-> Host   $h ($cid)  <=  $f"
        docker exec -i "$cid" sh < "$P3_DIR/$f"
    done
}

case "$MODE" in
    routers) apply_routers ;;
    hosts)   apply_hosts ;;
    all)     apply_routers; apply_hosts ;;
    *)
        echo "Usage: $0 [hosts|routers|all] [path/to/P3]"
        exit 1
        ;;
esac
echo "Done!"
