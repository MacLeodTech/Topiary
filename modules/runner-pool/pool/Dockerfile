# The runner pool (VAULT-FUNDAMENTALS-PLAN.md §6.2 A): the upstream runner,
# what the supervisor needs to give each runner its own user and namespaces,
# and the tools jobs call. Jobs run in this container (the `host` label), so a
# workflow can only use what is installed here.
#
# JOB_TOOLS names extra tools (e.g. "bao sops") to copy from TOOLS_IMAGE's
# /usr/local/bin; compose.yml sets TOOLS_IMAGE to the terminal image dojo
# has just built, so jobs run the very binaries the students have, pinned and
# checked once, in the terminal's Dockerfiles. They must be static binaries:
# this image is Alpine (musl), the terminal is not.
ARG TOOLS_IMAGE=topiary/web-terminal:base
# Global ARGs must come before the first FROM to be usable in later FROM lines.
ARG NODE_IMAGE=scratch
FROM ${TOOLS_IMAGE} AS tools

# Optional Node runtime (default: empty, nothing is copied). A workshop whose jobs
# need Node sets NODE_IMAGE to a digest-pinned node:*-alpine3.NN image whose Alpine
# release matches the runner base below (same musl), and CALM_CLI=1 to also install
# the locked FINOS CALM CLI from calm/ (see calm/README.md).
FROM ${NODE_IMAGE} AS node

FROM data.forgejo.org/forgejo/runner:13.2.0@sha256:ca3d5eea46004789a175d1369eec6829d3ea9bfbe2011a06625b4bdaa55f7552

USER root
# util-linux: unshare, prlimit. shadow: useradd/userdel. python3: the
# supervisor. tini: PID 1, so the processes of a killed runner that end up
# re-parented to it are reaped. bash: a workflow's default shell. curl, jq,
# git: what most steps call. py3-flask: baked (never fetched, CTF-D24) so a
# workflow can run a target's own app.py in-process for a gate (e.g.
# modules/ctf-range/targets/customer-portal's defend-pr.yml, per its own
# comment on why this needs to be baked here) -- additive, no other
# workshop's jobs reference it.
RUN apk add --no-cache util-linux shadow python3 py3-flask tini bash curl jq git ca-certificates

ARG JOB_TOOLS=""
RUN --mount=type=bind,from=tools,source=/usr/local/bin,target=/tools \
    set -eu; \
    for t in ${JOB_TOOLS}; do \
      install -m 0755 "/tools/${t}" "/usr/local/bin/${t}"; \
      rc=0; "/usr/local/bin/${t}" --help >/dev/null 2>&1 || rc=$?; \
      if [ "$rc" -eq 126 ] || [ "$rc" -eq 127 ]; then \
        echo "JOB_TOOLS: ${t} doesn't run on Alpine (not a static binary?)" >&2; exit 1; \
      fi; \
    done

# Off unless the overlay sets CALM_CLI=1: Node comes from the NODE_IMAGE stage, the
# CLI from the lockfile (npm ci verifies every integrity hash; the build has
# internet, jobs do not). `calm` is then on PATH for every job.
ARG CALM_CLI=""
COPY calm /tmp/calm-src
RUN --mount=type=bind,from=node,source=/,target=/node \
    set -eu; \
    if [ -n "${CALM_CLI}" ]; then \
      [ -x /node/usr/local/bin/node ] || { echo "CALM_CLI needs NODE_IMAGE (a node:*-alpine image)" >&2; exit 1; }; \
      apk add --no-cache libstdc++ libatomic; \
      mkdir -p /opt/node /opt/calm; \
      cp -a /node/usr/local/bin/node /opt/node/node; \
      cp -a /node/usr/local/lib/node_modules /opt/node/node_modules; \
      ln -s /opt/node/node /usr/local/bin/node; \
      ln -s /opt/node/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm; \
      cp /tmp/calm-src/package.json /tmp/calm-src/package-lock.json /opt/calm/; \
      (cd /opt/calm && npm ci --omit=dev --ignore-scripts --no-audit --no-fund); \
      ln -s /opt/calm/node_modules/.bin/calm /usr/local/bin/calm; \
      calm --version; \
    fi; \
    rm -rf /tmp/calm-src /root/.npm

COPY supervise.py /usr/local/bin/supervise.py
WORKDIR /data
ENTRYPOINT ["/sbin/tini", "--", "python3", "-B", "-u", "/usr/local/bin/supervise.py"]
