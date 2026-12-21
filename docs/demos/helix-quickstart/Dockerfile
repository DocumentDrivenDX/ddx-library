FROM ubuntu:24.04

# System dependencies + Node.js
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    ca-certificates \
    jq \
    python3 \
    pipx \
    nodejs \
    npm \
    && rm -rf /var/lib/apt/lists/*

# Install asciinema
RUN pipx install asciinema
ENV PATH="/root/.local/bin:$PATH"

# Install br (beads_rust) — lightweight SQLite-based issue tracker.
# Pinned to a tagged release; the installer verifies the binary against the
# release's published SHA256 checksum before installing. Bump deliberately
# (keep in sync with workflows/helix/BEADS.md).
ARG BR_VERSION=v0.7.6
RUN curl -fsSL "https://raw.githubusercontent.com/Dicklesworthstone/beads_rust/${BR_VERSION}/install.sh" -o /tmp/br-install.sh \
    && bash /tmp/br-install.sh --version "${BR_VERSION}" \
    && rm -f /tmp/br-install.sh
ENV PATH="/root/.local/bin:$PATH"

# Install Claude Code CLI
RUN npm install -g @anthropic-ai/claude-code

# Git identity for commits inside the container
RUN git config --global user.name "HELIX Demo" \
    && git config --global user.email "demo@helix.dev" \
    && git config --global init.defaultBranch main

# Env for asciinema recording metadata
ENV SHELL=/bin/bash TERM=xterm-256color

# Working directory for the demo project
WORKDIR /workspace

# Copy the demo script
COPY demo.sh /usr/local/bin/demo.sh
RUN chmod +x /usr/local/bin/demo.sh

# Mount points:
#   /ddx-library      — ddx-library repo (bind-mount, read-only)
#   /workspace        — demo project workspace (ephemeral)
#   /recordings       — asciinema output (bind-mount for extraction)
#
# Claude authentication is supplied at runtime (e.g. -e ANTHROPIC_API_KEY or an
# ephemeral interactive login); never bind-mount host credential/config
# directories such as ~/.claude* into this container.

ENTRYPOINT ["/usr/local/bin/demo.sh"]
