# Security policy

## Reporting a vulnerability

Please report it privately through GitHub: the **Security** tab, then **Report a vulnerability**. Don't open a
public issue for it. Include what you found, the version, how to reproduce it, and what it lets an attacker do.

This is a small project maintained by one person, so I can't promise a fixed response time.

## What counts

- A student reaching another student's session, workspace, container or credentials.
- Escaping a lab container to the host or the lab network beyond what the workshop intends.
- Getting facilitator or admin access without the facilitator credential.
- Secrets (CA keys, tokens, student credentials) exposed through the UI, logs, images or the repo.

Not in scope: anything that needs the attacker to already control the host, the data directory or the secrets the
service is configured with.
