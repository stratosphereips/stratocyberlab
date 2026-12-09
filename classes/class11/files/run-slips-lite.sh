#!/usr/bin/env bash
set -euo pipefail

kit_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
src="$kit_root/src"
if ! grep -Fq 'self, redis_port=64212' "$src/managers/redis_manager.py" ||
   ! grep -Fq 'cls.rcache = cls._connect(64212, 1)' "$src/slips_files/core/database/redis_db/database.py" ||
   ! grep -Fq 'cache_redis_port: int = 64212' "$src/modules/web_interface/server.py"; then
    printf '%s\n' 'Class11 needs the patched Slips source. Rebuild the class image.' >&2
    exit 1
fi

source "$kit_root/activate.sh"

mode="${1:-pcap}"
case "$mode" in
    pcap)
        input="${2:-$src/dataset/test7-malicious.pcap}"
        if [ ! -f "$input" ]; then
            printf 'PCAP file not found: %s\n' "$input" >&2
            exit 1
        fi
        input="$(cd -- "$(dirname -- "$input")" && pwd -P)/$(basename -- "$input")"
        input_args=(-f "$input")
        ;;
    live)
        if [ "$#" -ne 2 ]; then
            printf '%s\n' 'Run: ./run.sh live <interface-with-172.20.x.x-address>' >&2
            exit 2
        fi
        input_args=(-i "$2")
        ;;
    -*)
        cd "$src"
        exec python3 -u slips.py "$@"
        ;;
    *)
        printf '%s\n' 'Run: slips pcap [file.pcap], slips live <interface>, or slips --help' >&2
        exit 2
        ;;
esac
cd "$src"
output_dir="$(mktemp -d "$kit_root/runs/$mode.XXXXXXXX")"
printf 'Slips classroom v5 (%s) · Redis cache 127.0.0.1:64212\n' "$mode"
exec python3 -u slips.py --profile lite -m "${input_args[@]}" \
    -o "$output_dir" -c "$kit_root/$mode.yaml" -w --web-port 55213
