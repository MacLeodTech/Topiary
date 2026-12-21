# Challenge c4: the bypass hunt

`network.architecture.json` is the network of a small shop. Every route from the internet to `customers-db` must pass
the WAF and the firewall. Somebody added a side service later.

1. Write the `tools/paths.py` rule (in your lab repo) and run it on this model.
2. Name the service that opens the bypass in `answer.txt` (just its id, one line).
3. Fix `network.architecture.json` so the rule passes, commit and push `main`.
