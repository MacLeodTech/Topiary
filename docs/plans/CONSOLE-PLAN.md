# CONSOLE-PLAN: a web console for running Topiary

Status: **draft, nothing built** (2026-12-11). Every decision in section 3 was answered 2026-12-11
(section 14). Name:
**Topiary Console**. It is not "admin",
because `/admin` is already the facilitator workspace inside a running stack (and E7 moves it to `admin.<host>`).

**Audience: anyone who hosts Topiary, not only this home lab.** That includes a business on an Azure VM with Entra ID
SSO, an on-premises team, or someone else's home lab. It must be easy to run yourself: out of the box it signs in with a username and
password and needs no outside service. Every other sign-in method, the identity provider and the network exposure are
configuration, with secure defaults, never hard-coded to one setup. The reference deployment (this project's own) is
on the LAN, with a VPN for remote access.

## 1. Goal

Run a workshop without SSH. An authorized operator opens one URL, signs in with the organization's identity provider
(a username and password by default, with optional TOTP, or single sign-on with Google, Entra ID, GitHub or any
OIDC provider if the host turns it on), and from there can:

- browse the catalogue: workshops by track, what each one teaches, its modules, labs, slides and the docs;
- start a workshop (profile, class size, terminal flavor, demo bots, access code), watch it come up, and get the
  student and facilitator URLs;
- monitor the running stack: services and health, the roster, logs and the machine's headroom;
- wrap up: export results and feedback, back up, stop, and browse past runs.

Everything the console does, `./dojo` can already do in a terminal. The console adds no new capabilities to the stack.

## 2. Non-goals

- **Replacing `/admin`.** The console manages the stack's lifecycle; `/admin` stays the in-class facilitator workspace.
  The console links to it (section 9 covers single sign-on later).
- **A shell in the browser.** No `dojo exec`/`dojo shell`, and no web terminal on the host.
- **Editing secrets or settings files.** No `dojo setup` and no `.env` editing. Settings are shown with secrets
  redacted; the only setting the console changes is class size (`dojo students N`).
- **More than one stack per machine.** The CLI allows only one stack per machine, and so does the console.
- **Authoring.** `new-workshop`, `validate` fixes and content editing stay in git.

## 3. Decisions

| ID | Topic | Decision |
|---|---|---|
| CP-D1 | Placement | A new top-level `console/` folder, **outside `engine/`**. It is a long-running host service beside the stack, never part of it: `./dojo stop` deletes the stack's volumes and containers, and must not touch the console |
| CP-D2 | How it drives Topiary | **Subprocess `./dojo …`** only, no import of `engine/dojo` internals for actions. The CLI stays the one contract: the same run lock (`/tmp/topiary-<uid>.lock`), the same "another workshop is running" refusal, the same `history.jsonl`. Read-only helpers (`envfiles`, `paths`) may be imported to find files |
| CP-D3 | Stack | Python standard library `http.server` (as the allocator does) plus `markdown-it-py`, already pinned in `engine/dojo/requirements.lock`. **No new Python dependencies.** Plain HTML/JS front end with no build step; live output over server-sent events |
| CP-D4 | Runs as | The **same Unix user** as the checkout, so it shares rootless podman and the run lock. A `systemd --user` unit with `loginctl enable-linger`, so it survives logout |
| CP-D5 | Sign-in | **Pluggable sign-in methods, each one on or off** (decided 2026-12-11). **Username and password is the default** and the only method on out of the box. TOTP is an optional second factor. SSO (OIDC, OAuth2) and the others are off until a host turns them on. Everything is built into the console: no oauth2-proxy and no dependence on a particular reverse proxy. Detail in section 5a |
| CP-D6 | SSO providers | When turned on, presets for **Google** (home labs: allow by email or Workspace domain), **Entra ID** (enterprise: allow by app role or group), **GitHub** (OAuth2: allow by user, org or team) and **generic OIDC** (Keycloak, Authentik, Okta, Auth0 and others through their discovery URL). Several at once; the sign-in page shows one button per provider next to the password form |
| CP-D7 | Reach | **Whatever the host chooses** (decided 2026-12-11). The console speaks HTTP on a configurable listen address and works behind any reverse proxy (Caddy, nginx, Azure Application Gateway, a cloud load balancer) or directly on a LAN port. Deployment guides: LAN plus VPN (the reference deployment), a public hostname with TLS, Azure VM, localhost. Secure defaults rather than restrictions (section 8). In every deployment it gets its **own origin**, never the student or admin origin of a stack: the console can start containers on the host |
| CP-D8 | Roles | Three roles: **viewer** (catalogue, status, logs, history), **operator** (also start, stop, restart, export, backup, maintenance) and **admin** (also users, sign-in settings and the audit log). Local users get a role when they are created; SSO users get one from their provider's rules (section 5a) |
| CP-D9 | Concurrency | **One changing job at a time** (start, stop, restart, build, backup, restore, prune). The CLI's own lock stays the authority; the console's queue only makes the refusal clean. Read-only calls run alongside |
| CP-D10 | Locally | On this WSL2 machine: `http://localhost:8090`, with a dev-only sign-in bypass that is refused unless the console listens on loopback (like `--allow-default-passwords`) |
| CP-D11 | Name and folder | **Topiary Console** in `console/` (decided 2026-12-11): the platform's name, not the student-facing "dojo" brand |
| CP-D12 | First run and recovery | Out of the box there is one local user, `admin` (decided 2026-12-11). **There is no known default password:** the first start generates a random one, prints it once on the host's terminal or journal, and stores only its scrypt hash. It must be changed at first sign-in, and the console then offers TOTP enrolment. Recovery is always from the host, whatever is turned off: `console/run user passwd|add|disable`, `console/run totp reset USER`, `console/run method enable local` |
| CP-D13 | Scope | **C1-C3 in order** (decided 2026-12-11); C4 later |

## 4. Architecture

```text
browser ──> [optional: the host's reverse proxy / TLS / load balancer] ──> console :8090 (console.<host>)
                                                                             │ ├── OIDC / OAuth2 ──> Google, Entra ID,
                                                                             │ │                      GitHub, generic OIDC
                                                                             │ ├── ./dojo <cmd> (subprocess, setsid)
                                                                             │ ├── reads workshops/, docs/, results/,
                                                                             │ │   .build-state/{current.json,history.jsonl}
                                                                             │ └── .console/ (sessions, jobs, audit log)
stack (unchanged): gateway :8080 → allocator, Forgejo, terminals, slides …
```

- **Separate from the stack:** the console is not a Compose service of the stack project, so `./dojo stop` never
  removes it.
- **State:** `.console/` at the repo root, git-ignored, mode 0700:
  - `sessions/` (server-side; the cookie holds only a random id);
  - `jobs/<id>.log` and `jobs/<id>.json` (who, what, args, exit code, start and end);
  - `audit.jsonl`;
  - `users.json` (local users: password hashes, TOTP secrets, hashed recovery codes; 0600).
- **Settings:** a `[console]` section in `dojo.toml` (defaults) and `dojo.local.toml` (this machine): listen address,
  `public_url`, trusted proxies, session lifetimes, and one `[console.providers.<name>]` table per provider (type,
  issuer or tenant, client id, role rules). Client secrets go in a `[console]` section of `.env`. The console reads
  these itself, so nothing changes in `engine/dojo/config.py`. Example blocks for each provider ship in
  `console/examples/`.

## 5a. Sign-in methods

Each method is on or off in `[console.auth]` (`dojo.toml` defaults, `dojo.local.toml` per machine):

```toml
[console.auth]
methods = ["local"]          # default; e.g. ["local", "oidc"] or ["entra"] (SSO only)
totp = "optional"            # off | optional | required_for_operators | required
totp_for_sso = false         # SSO users normally rely on their provider's MFA
```

| Method | Default | What it is |
|---|---|---|
| `local` | **on** | Usernames and passwords kept by the console. Several users, each with a role |
| `totp` | available (`optional`) | A second factor for `local` users (RFC 6238): any authenticator app. The policy can make it required for operators and admins, or for everyone |
| `google`, `entra`, `github`, `oidc` | off | Single sign-on through a provider (table below) |
| `trusted_header` | off | For a host that already runs an auth proxy (Authelia, oauth2-proxy, Cloudflare Access): the console takes the user and groups from headers, **only** from addresses in `trusted_proxies` and only with a shared secret header. Explicit opt-in, with a warning at start |
| `passkey` | later (C4) | WebAuthn passkeys. Checking their signatures needs a cryptography library, so this waits for a decision to add a pinned dependency |

**Turning methods off.**
- The config file decides which methods are on; the console's Users screen shows the state but doesn't change it. Changing
  methods from the UI comes later, with a guard against locking yourself out.
- The console refuses to start with no method on.
- With `local` off, it refuses to start unless at least one SSO method has a rule that gives the `admin` role.
- Host-side recovery (CP-D12) works whatever is off.

**Local accounts.**
- **Storage:** `.console/users.json` (0600). Passwords are hashed with scrypt (stdlib `hashlib.scrypt`, N=2^15,
  r=8, p=1, a per-user salt).
- **Password rules:** at least 12 characters; passphrases are welcome (up to 256); the username, and a short list of
  common passwords shipped with the console, are refused.
- **Admins** create users (role, a one-time password that must be changed at first sign-in), reset passwords, reset
  TOTP, disable users and end their sessions.
- **Every user** can change their own password, enrol or remove TOTP (unless the policy requires it), see their own
  sessions and sign out everywhere.
- **Brute force:** attempts are rate-limited per client address and per username. An account locks for 15 minutes
  after 5 failures, and the error never says whether the username exists.

**TOTP.**
- SHA-1, 6 digits, 30 s steps, ±1 step of clock drift; a code is refused if it was already used in its window.
- The secret must be readable to check codes, so it sits in `users.json` (0600) with the hash. Encrypting it with a
  key in the same folder would add little; the file mode and the host's security are the protection, and the plan
  says so plainly.
- Enrolment shows the `otpauth://` URI as text and as a QR code, drawn in the browser by a small vendored, pinned QR
  library (no outside service). The user confirms with a first code.
- 10 one-time recovery codes, shown once and stored hashed.
- When the policy requires TOTP, a user who hasn't enrolled is sent to enrolment right after the password step.

**SSO providers** (`google`, `entra`, `github`, `oidc`):
1. **Authorization code with PKCE** (S256), plus a random `state` and `nonce`, held server-side for 10 minutes and
   used once.
2. The redirect URI is always `public_url` + `/auth/callback/<provider>`, never built from request headers.
3. The ID token comes straight from the token endpoint over TLS with certificate checks. OIDC Core 3.1.3.7 lets a
   client rely on that TLS check instead of the token's signature. The console still checks `iss`, `aud`, `azp`,
   `exp`, `iat` and `nonce`. **So it needs no cryptography library**, which keeps CP-D3's no-new-dependencies rule.
   Spike CP-S1 confirms this holds for each preset; if a provider needs more, `userinfo` is the fallback, and JWT
   signature checks are a later, pinned addition.
4. A provider's discovery document (`.well-known/openid-configuration`) is fetched at start and cached; an issuer
   that doesn't match the configured one is an error.

| Preset | Configure | Who may sign in (rules → role) | Notes |
|---|---|---|---|
| `google` | client id and secret | `email` (with `email_verified`), or Workspace domain (`hd` claim) | Plain Google accounts have no groups, so the rules are emails and domains. Workspace groups would need the Admin SDK: out of scope |
| `entra` | tenant id, client id and secret | **App roles** (`roles` claim, recommended), or group object IDs (`groups` claim) | Single tenant by default. The setup guide walks through the app registration, the redirect URI and the app roles `Console.Viewer`, `Console.Operator` and `Console.Admin`. App roles are recommended because users in more than 200 groups hit Entra's group overage. Works for Azure-hosted and on-premises hosts alike |
| `github` | client id and secret (OAuth app) | user login, org membership, `org/team` | OAuth2, not OIDC: an adapter reads `/user`, `/user/orgs` and `/user/teams` with the access token (scope `read:org`), then drops it |
| `oidc` | issuer URL, client id and secret, scopes, which claim holds roles or groups | any claim: `email`, `groups`, `roles`, or a custom one | Keycloak, Authentik, Okta, Auth0, Zitadel, Dex and others |

- **Rules** are an ordered list per provider, e.g. `{ role = "operator", groups = ["<id>"] }`,
  `{ role = "viewer", domains = ["example.com"] }`. A user gets the highest matching role, or is refused with a page
  that shows their identity, so an admin can add them. **No rules means nobody gets in**: there is no "any signed-in
  user" default.
- SSO users appear in the Users list after their first sign-in, where an admin can disable them. They have no
  password in the console.

**Sessions (every method).**
- A random 256-bit id in a cookie named `__Host-topiary_console` (`Secure`, `HttpOnly`, `SameSite=Lax`, so an SSO
  redirect back works), stored server-side in `.console/sessions/`.
- A new id after each sign-in step (password, TOTP).
- Idle timeout 8 h, absolute 24 h (configurable).
- SSO roles are re-evaluated at each sign-in; provider tokens are not kept.
- Sign-out, a password change and an admin's "end sessions" remove the server-side sessions.
- `console/run check-config` checks the auth settings (and fetches each SSO discovery document) before starting.

## 5. Driving the CLI

**Reads.** Commands that print `--json` feed the pages: `list`, `modules`, `status`, `ps`, `doctor`, `urls`, `roster`.
Each result is cached for about 3 s and shared across browsers. This follows the engine's rule of one container-list
call per request. Polling the console must never fan out into a `podman ps` per tab.

**Jobs.** A changing action becomes a job:

1. The console checks its own queue, then the CLI lock holder (`state.py`: `{pid, what, started_at}`); if either is
   busy it refuses with "busy: <what> started by <who> at <time>".
2. It runs `./dojo <cmd> …` in a new session (`setsid`), stdin closed, `NO_COLOR=1`, stdout and stderr to
   `.console/jobs/<id>.log`. With no TTY the CLI already prints one line per event (`monitor.py`) and Rich wraps at
   160 columns, so the log reads well as is (to confirm in spike CP-S3).
3. The browser tails the log over server-sent events.
4. **Cancel** sends SIGTERM to the process group. The CLI treats SIGTERM like Ctrl-C (`cli.py`: it releases the lock and
   stops its live view and child processes).
5. **Console restart mid-job:** the child is in its own session, so it keeps running. On boot the console reattaches
   to any job whose pid is still alive and marks the rest "ended, outcome unknown" (exit code from the lock and
   history where possible).

**Prompts.** No job may hit an interactive prompt (`reset-student` and `restore` ask for confirmation). The console
asks for confirmation in its own UI, then passes `--yes`. Every command the console runs is listed in an allow-list
with its allowed flags. Arguments are built from validated form fields (workshop name from `list --json`, service
from `status --json`, integers in range) and passed as an argv list, never through a shell.

**Logs.** `./dojo logs SERVICE --follow --tail N` streamed over SSE, one process per open viewer, killed when the
viewer disconnects, at most 4 at once.

## 6. Screens

| Screen | Shows | Backed by |
|---|---|---|
| **Home** | What is running (workshop, profile, uptime, health), the current job, quick links (student URL, `/admin`, slides), host CPU, memory and disk | `status --json`, `urls --json`, `/proc`, `df` |
| **Catalogue** | Workshops by track, title, description, modules, terminal flavor. Per workshop: README, lab list and rendered labs, slide sources, cheat sheet | `list --json`, `modules --json`, `workshops/<name>/` files |
| **Launch** | Form: workshop, profile (`--env`), class size, terminal flavor, demo bots (`--test N`, `--fast`), access code (`--pass`). Then **Preview** (`--dry-run`, shows rebuilds and manifest checks) and **Start** | `config`, `students`, `start --dry-run`, `start` |
| **Job** | Live log, elapsed time, cancel, outcome; afterwards the URLs and class logins (revealing a password is an audited, operator-only click) | job log, `urls --json` |
| **Live** | Services and health, roster (who holds a slot, terminal state), per-service logs, restart one service, reset one student (operator) | `status --json`, `roster --json`, `logs`, `restart SVC`, `reset-student --yes` |
| **Wrap up** | Export results and feedback (download), optional backup, then **Stop**: a confirmation that names what gets deleted and what `stop` archives to `results/`, and asks you to type the workshop name | `export-results`, `export-feedback`, `backup`, `stop` |
| **History** | Past runs from `history.jsonl`; each run's `results/<run>/` folder (scores, feedback, roster) to browse and download | files |
| **Machine** | `doctor`, `capacity`, `version`, `validate`, `build-all`, `prune`; the audit log | the matching commands |
| **Docs** | `docs/*.md`, `README.md`, `workshops/README.md`, rendered | files |
| **Users** (admin) | Local and SSO users, role, TOTP on or off, last sign-in, sessions; create, reset password, reset TOTP, disable, end sessions; which sign-in methods are on | `users.json`, sessions |
| **My account** | Change password, enrol or remove TOTP, recovery codes, my sessions, sign out everywhere | `users.json`, sessions |

Rendering rules (CLAUDE.md applies here too):
- Markdown is rendered server-side with `markdown-it-py`, raw HTML off, links checked against a scheme allow-list.
- Strict CSP: no inline script or style, `frame-ancestors 'none'`.
- Anything from students (roster names, feedback text) is set with `textContent` only.
- Code blocks are coloured by highlight.js, vendored and pinned, with the same extra grammars as the slides if they
  can be shared without editing `engine/`.

Slides when no stack is running: Phase C1 shows the Marp source and links to the live deck when a stack is up;
pre-rendered static decks are Phase C4 (spike CP-S5).

## 7. HTTP API (console-internal)

The browser calls same-origin JSON endpoints. Every `POST` needs the `X-Requested-With: topiary-console` header and an
`Origin` matching `public_url`; the session cookie is described in section 5a.

```text
GET  /auth/login   POST /auth/login (password)   POST /auth/totp   POST /auth/logout
GET  /auth/login/<provider>  /auth/callback/<provider>          SSO, when on
GET/POST /api/me (password, TOTP enrol/remove, sessions)   GET/POST /api/users (admin)
GET  /api/state                         status + urls + current job (cached)
GET  /api/workshops  /api/workshops/<w> catalogue
GET  /api/workshops/<w>/file?path=…      a content file (path confined to the pack)
GET  /api/roster  /api/doctor  /api/machine
GET  /api/history  /api/results/<run>/…  past runs
POST /api/jobs {cmd, args}               start | stop | restart | backup | restore | export | build-all | prune | reset-student | students
GET  /api/jobs/<id>  /api/jobs/<id>/stream (SSE)  POST /api/jobs/<id>/cancel
GET  /api/logs/<service>/stream (SSE)
GET  /api/audit
```

Who may call each `POST` is decided per role (CP-D8). Every `POST` and every password reveal writes one line to
`audit.jsonl`: time, user (from the identity header), action, arguments, job id and outcome.

## 8. Security model

The console can start any container as the checkout's user, and that user's rootless podman is close to that user's
shell. Treat it as the most sensitive thing in the project.

- **Sign-in** only through a method that is on (section 5a). The console trusts **no identity headers** unless a
  host turns on `trusted_header`, and even then only from `trusted_proxies` with the shared secret. A reverse proxy,
  a local process or a container that reaches the port gets nothing by setting `X-Auth-User` or similar.
- **Behind a proxy:** `trusted_proxies` (a list of addresses, empty by default) decides whose `X-Forwarded-For`
  and `X-Forwarded-Proto` are believed. They are used for the audit log's client address only, never for
  identity or redirect URLs (those come from `public_url`).
- **Secure defaults, not limits** (CP-D7). A host can expose the console however they like, but the console refuses
  to start when:
  - no sign-in method is on, or `local` is off and no SSO rule gives the `admin` role;
  - the first-run `admin` password has not been generated yet and stdout is not a terminal or the journal (the
    console never starts silently with an account nobody can read the password of);
  - `public_url` is not `https://` and the host is not `localhost` (cookies would travel in clear). An explicit
    `allow_insecure_http = true` covers a LAN without TLS, and the console prints a warning at each start.
- **Sign-in abuse:** password, TOTP and callback attempts are rate-limited per client address (after
  `trusted_proxies`) and per username; lockout and error wording as in section 5a.
- **Reachability from the stack:** spike CP-S2 checks whether student terminals (rootless podman, pasta networking)
  can reach the console's port. Sign-in protects it either way. If they can, the install guide binds the console to
  an address the stack network can't reach, or to loopback behind the host's proxy.
- **Own origin** (CP-D7), so no stack page can script it. Security headers on every response: strict CSP, HSTS
  when on https, `X-Content-Type-Options: nosniff`, `Referrer-Policy: same-origin`.
- **Fixed commands:** only allow-listed commands and flags, run as an argv list, never through a shell; workshop and
  service names are checked against `list --json` and `status --json`.
- **Secrets:**
  - Never shown by default; `config` runs without `--show-secrets`.
  - Revealing class logins is an explicit, audited operator action.
  - `.env` is never served. File-serving endpoints are confined to `workshops/<w>/content/`, `docs/` and `results/`,
    and refuse symlinks and `..`.
- **Destructive actions** (stop, restart `--clean`, restore, reset-student, prune) need operator role, a typed
  confirmation, and are audited.

## 9. Engine touch points (each needs a yes first)

None are needed for C1-C3. Later, optional:

| # | Change | Why |
|---|---|---|
| CP-E1 | A machine-readable progress stream from `start` (e.g. `--progress-json`: one JSON event per line) | A real progress bar and per-service states in the Job screen instead of a text log |
| CP-E2 | `--json` on `history` and `export-*` listings, if parsing files turns out brittle | Fewer file-format assumptions in the console |
| CP-E3 | Single sign-on into the stack's `/admin`: the console, already signed in through OIDC, hands the facilitator a one-time login to the admin origin | No second facilitator password. Depends on E7 (ROADMAP 3.1) landing first, and touches auth and cookies, so it gets its own design |
| CP-E4 | A `./dojo console` subcommand (`install`, `status`, `logs`) | Single entry point; until then `console/run` and `console/install.sh` stand alone |

## 10. Phases

| Phase | Scope | Effort | Done when |
|---|---|---|---|
| **C0 Spikes** | CP-S2 to CP-S5 (section 11); CP-S1 just before C3b | S-M | Each spike has a written result in this plan |
| **C1a Sign-in** | Server skeleton, method switches, local users and roles (viewer, operator, admin), first-run `admin` with a generated password, TOTP with recovery codes, the Users and My account screens, sessions, secure-default start checks, `check-config`, host-side recovery commands, audit log | M-L | Locally: first start prints a password once; first sign-in forces a change; an admin creates an operator and a viewer; TOTP enrol, sign-in with a code, a recovery code, and `console/run totp reset`; lockout after 5 failures; `methods = []` refuses to start; a non-https `public_url` on a LAN address stops the start unless `allow_insecure_http` is set |
| **C1b Read-only console** | Home, Catalogue (with rendered labs and docs), Live (status, roster, URLs), History, Machine (doctor, version, validate) | M | A viewer sees a running stack on the LAN (the reference deployment) and cannot call any `POST` |
| **C2 Lifecycle** | Job runner, Launch with dry-run preview, Job screen with live log and cancel, Stop with archive and typed confirmation, restart (all or one service), log streaming, reattach after console restart | M-L | Locally: start `git-fundamentals --test 3 --fast` from the console, wait for the bots' done markers, stop from the console, and `podman ps -a` and `podman volume ls` show nothing left of the stack |
| **C3a Operations** | Exports and downloads, backup and restore, reset-student, class size, build-all, prune, host resource view | M | Each action run once on a live stack, with an audit line for each |
| **C3b SSO and guides** | The `google`, `entra`, `github`, `oidc` and `trusted_header` methods with role rules; the hosting guides (LAN plus VPN, public hostname with TLS, Azure VM with Entra ID, localhost) and a setup page per provider | M-L | Sign in with Google, with a test Entra tenant (app role → operator) and with GitHub (org → viewer); a user who matches no rule is refused; `local` off with an SSO admin rule works, and without one refuses to start; each guide followed once from a clean checkout (Azure **[you]**) |
| **C4 Extras** | Passkeys (WebAuthn), changing sign-in methods from the UI with a lock-out guard, pre-rendered slides (CP-S5), CP-E1 progress, CP-E3 single sign-on to `/admin` (after E7), a notification when a long job ends | L | Per item |

## 11. Spikes

| ID | Question | How |
|---|---|---|
| CP-S1 | Stdlib-only sign-in: code flow with PKCE against Google, Entra ID (app roles and groups claims) and GitHub, with the ID token checked by claims over TLS (section 5a). Does any preset need signature checks or `userinfo`? | A 100-line throwaway client; test app registrations **[you]**: a Google OAuth client, an Entra app with two app roles, a GitHub OAuth app |
| CP-S2 | Can a student terminal reach the console's port (loopback and LAN address) under rootless podman and pasta? | `curl` from inside a `web-terminal` container on a `--test 1 --fast` stack (then `./dojo stop`) |
| CP-S3 | Is `./dojo <w>`'s non-TTY output readable as a live log, start to finish, including a failure? | Run start and stop with stdout redirected to a file; read it |
| CP-S4 | Does a `setsid` child keep running and keep the lock when the console restarts, and does SIGTERM to the group leave the stack consistent? | Kill the console mid-start; cancel a start mid-way; check `status` and the lock |
| CP-S5 | Static Marp render without a stack: reuse the presentation image offline, or vendored marp-cli? | One deck rendered to HTML and screenshotted with the Playwright image |

## 12. Testing

- **Unit** (`console/tests`, stdlib `unittest`, `python3 -B`):
  - the command allow-list and argument building;
  - local sign-in: password hashing and checks, password rules, lockout, no username disclosure, forced change on
    first sign-in, TOTP (drift window, reused code refused, recovery codes used once), the `totp` policies;
  - method switches: each method off really refuses its endpoints, the start-up refusals;
  - SSO sign-in against a fake provider: wrong or reused `state`, wrong `nonce`, `iss` or `aud`, expired token,
    unverified email, no matching rule, role precedence, the GitHub adapter;
  - session expiry, sign-out, a new session id after each step, sessions ended by a password change;
  - `trusted_header`: ignored when off, from an untrusted address, or without the secret;
  - the start-up refusals (no auth on a LAN address, http without `allow_insecure_http`);
  - forged `X-Auth-User` and `X-Forwarded-*` headers from an untrusted address are ignored;
  - the CSRF and `Origin` checks;
  - path confinement for file endpoints;
  - the job state machine (queue, busy refusal, cancel, reattach);
  - the role mapping.
- **Live, locally** **[stack]**: C2's "done when", driven by `curl` against the API and then by Playwright (the
  `mcr.microsoft.com/playwright/python:v1.55.0-noble` image, `--network host`) for screenshots of each screen. The
  stack is torn down with a console Stop, then `./dojo status` confirms it is gone.
- **Security:**
  - no session → redirect to sign-in (pages) or 401 (API);
  - a forged cross-site `POST` (no custom header, wrong `Origin`) → 403;
  - a viewer's `POST` → 403;
  - `..` and symlink paths → 404;
  - from a student terminal, the console port is unreachable (CP-S2).
- **[you]:** on the LAN and over the VPN, sign in with a password and TOTP on your phone, and run one class rehearsal
  end to end from the console. Once C3b is built: Google, and an Entra ID sign-in against a real tenant, ideally from
  an Azure VM.

## 13. Risks

| Risk | Mitigation |
|---|---|
| The console is root-equivalent for the checkout's user | Section 8: no rules means nobody gets in, secure-default start checks, operator role for every change, audit everything. Each hosting guide says plainly what exposure means |
| We own the sign-in code (CP-D5) | A small, well-tested surface: stdlib scrypt and HMAC for passwords and TOTP; code flow and PKCE only for SSO, no implicit flow, no token storage. Each preset tested against a fake provider and once against the real one. An outside security review before calling the console ready for others to host |
| A host leaves only `admin` with a weak setup on a public address | The generated first password, the forced change, the start-up checks, and a warning on the Home screen for admins while TOTP is off for operators on a non-loopback address |
| A host misconfigures a provider (e.g. Entra multi-tenant, an "everyone" rule) | Single tenant by default; `check-config` warns on wide rules (a whole consumer domain such as `gmail.com`, a generic rule with no condition) |
| Someone at a terminal runs `./dojo` while the console runs a job | The CLI lock refuses one of them; the console shows the lock holder |
| A console restart or crash during a start | `setsid` children and reattach (CP-S4) |
| Polling cost during a class (every student polls the portal every ~3 s) | One cached `status --json` call shared by every console viewer; log followers capped |
| WSL2 without systemd | `console/run` works in the foreground; the systemd unit is for the home-lab server |
| Drift between CLI flags and the console's allow-list | Unit test that builds every allowed command and checks its flags against `./dojo <cmd> --help` |
| Branding | The console is "Topiary Console": no provider logos beyond the provider's own sign-in page |

## 14. Decisions taken and what is still needed **[you]**

Answered 2026-12-11:
- Sign-in methods are pluggable and each can be turned off; username and password is the default, with optional TOTP
  and opt-in SSO (CP-D5).
- SSO presets: Google for home labs, Entra ID with groups or app roles for enterprise, plus GitHub and generic OIDC
  (CP-D6).
- No limits on how a host exposes the console; LAN plus VPN for the reference deployment (CP-D7).
- C1 to C3 in order (CP-D13).
- "Topiary Console" in `console/` (CP-D11).
- A first-run `admin` with a generated password (CP-D12).

Confirmed 2026-12-11:
- a third role, **admin**, alongside viewer and operator (CP-D8);
- SSO in phase C3b, after lifecycle;
- `trusted_header` as an opt-in method;
- passkeys later (C4).

Still needed: before C3b, test app registrations for CP-S1: a Google OAuth client, an Entra app with three app roles
and a GitHub OAuth app.
