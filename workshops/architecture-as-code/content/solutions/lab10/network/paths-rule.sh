#!/usr/bin/env bash
# Every route from the internet to the orders database must pass a WAF and a firewall.
cd "$(dirname "$0")/.."
python3 -B tools/paths.py --arch network/network.architecture.json --from internet --to orders-db \
  --must-pass-type net:waf --must-pass-type net:firewall
