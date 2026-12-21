# HELIX Quickstart Demo

A reproducible, scripted demo showing the full HELIX development cycle on a
tiny Node.js temperature converter CLI.

## What It Shows

1. **Setup** — init repo, beads tracker, DDx plugin
2. **Planning Stack** — PRD, user story with acceptance criteria, technical
   design, test plan with failing tests (Red phase)
3. **Execution** — create a bead, implement to pass the tests (Green phase),
   close the bead with traceability
4. **Alignment** — HELIX check to assess queue health

## Prerequisites

- Docker
- A way to authenticate Claude Code inside the container (see
  [Authentication](#authentication)). Host Claude config directories are
  deliberately not mounted into the image.

## Build

```bash
cd docs/demos/helix-quickstart
docker build -t helix-demo .
```

## Run

Record an asciinema session:

```bash
docker run --rm \
  -e ANTHROPIC_API_KEY \
  -v "$(git rev-parse --show-toplevel)":/ddx-library:ro \
  -v "$(pwd)/recordings":/recordings \
  helix-demo
```

The `.cast` file is written to `recordings/`.

Run without recording (interactive):

```bash
docker run --rm -it \
  -e ANTHROPIC_API_KEY \
  -v "$(git rev-parse --show-toplevel)":/ddx-library:ro \
  helix-demo
```

## Authentication

The demo runs `claude -p` non-interactively, so supply credentials at runtime
rather than baking them into the image or mounting host config:

- **API key (simplest)**: pass `-e ANTHROPIC_API_KEY` with the variable set in
  your shell. The value travels with the container only; nothing is stored in
  the image.
- **Ephemeral login**: start a shell instead of the demo. The image entrypoint
  runs the demo, so override it with `--entrypoint`; mount the repo because
  the demo reads it from `/ddx-library`:

  ```bash
  docker run --rm -it \
    --entrypoint /bin/bash \
    -v "$(git rev-parse --show-toplevel)":/ddx-library:ro \
    helix-demo
  ```

  Then run `claude` to log in and execute `/usr/local/bin/demo.sh` inside the
  shell. Credentials live only in the container's writable layer and are
  removed with `--rm`.

Treat these credentials like any other secret: never commit them, never print
them into recordings or logs, and never bind-mount host `~/.claude*` config
or credential directories into the container.

## Playback

```bash
asciinema play recordings/helix-quickstart-*.cast
```

Or upload to asciinema.org:

```bash
asciinema upload recordings/helix-quickstart-*.cast
```

## Troubleshooting

**Claude authentication fails**: Pass `-e ANTHROPIC_API_KEY` at runtime (with
the variable exported in your shell), or log in interactively inside the
container as described under Authentication. Host Claude config directories
are intentionally not mounted, so authentication errors mean the runtime
credential is missing or invalid — not that host files are absent.

**br not found**: The install script downloads a pre-built binary from the
pinned release. If it fails in your environment, install the same pinned tag
manually with
`cargo install --git https://github.com/Dicklesworthstone/beads_rust.git --tag v0.7.6`.

**Tests don't fail in Red phase**: The demo script creates tests before
implementation. If a previous run left artifacts in the workspace, rebuild
the container or use `docker run --rm` to ensure a clean workspace.
