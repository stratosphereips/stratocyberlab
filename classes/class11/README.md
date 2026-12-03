# Class11 Slips Lite

Class11 builds Slips Lite from pinned Slips and Pigeon revisions and uses pinned
Python and Zeek images. The first build downloads the dependencies. The class
gives Slips 1.5 CPUs and keeps Lite at one profiler worker.

Start Class11 from the StratoCyberLab dashboard. From the hackerlab terminal,
connect to `root@172.20.0.101` using the class password.

## Analyze a PCAP

```bash
slips pcap /data/class11-capture1.pcapng
```

You can also use `/data/training-capture-009.pcap`. Each analysis writes to a new
directory under `/opt/slips-classroom/runs/`. Press Enter when prompted to keep the
dashboard open after analysis. Press Ctrl+C to exit Slips when you finish.

## Capture live traffic

With the PCAP session stopped, use `ip -br -4 addr show` to find the interface
with the class IP, then start Slips on that interface. The command below uses `eth0`.

```bash
slips live eth0
```

Both modes analyze both traffic directions. The Lite PCAP mode disables P2P.
Live capture enables P2P. Slips chooses a free Redis analysis port automatically.

## Manage Slips instances

Run standard Slips options directly in the Class11 shell.

```bash
slips --list-instances
slips --help
```

The `slips pcap` and `slips live` commands configure the classroom presets.
Arguments beginning with `-` go directly to the Slips command-line parser.

## Dashboard

From your Mac, use hackerlab as the SSH jump host to forward the class
container's dashboard to your browser.

```bash
ssh -J root@127.0.0.1:2222 -L 127.0.0.1:15513:127.0.0.1:55213 root@172.20.0.101
```

Open [the dashboard](http://127.0.0.1:15513/) and log in using the password
generated in the class container. Read it in your SSH session after Slips starts:

```bash
sed -n 's/^requirepass //p' /opt/slips-classroom/src/permanent/redis_auth.conf
```
