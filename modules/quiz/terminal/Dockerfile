# quiz module's link in the terminal build chain: the `dojo quiz` command (see quiz.py).
# No ENTRYPOINT here; the chain's entrypoint is inherited unchanged.
ARG BASE=topiary/web-terminal:base
FROM ${BASE}

COPY quiz.py /usr/local/bin/dojo-quiz
RUN chmod 0755 /usr/local/bin/dojo-quiz && mkdir -p /usr/local/share/dojo/cmd.d && ln -sf /usr/local/bin/dojo-quiz /usr/local/share/dojo/cmd.d/quiz

HEALTHCHECK --interval=15s --timeout=3s --start-period=10s --retries=3 \
    CMD web-terminal-healthcheck
