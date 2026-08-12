# str_tools_docker

Docker image bundling two Illumina STR-calling tools with binaries directly on `PATH`:

- [ExpansionHunter v5.0.0](https://github.com/Illumina/ExpansionHunter/releases/tag/v5.0.0) — `ExpansionHunter`
- [ExpansionHunterDenovo v0.9.0](https://github.com/Illumina/ExpansionHunterDenovo/releases/tag/v0.9.0) — `ExpansionHunterDenovo`

Both are the official prebuilt `linux_x86_64` release binaries, sha256-pinned in the `Dockerfile`, stripped of debug symbols. Final image is `linux/amd64` only (the target is Google Batch VMs on the All of Us Verily Workbench) and lands at ~99MB.

No custom `ENTRYPOINT`/`CMD` is set — Cromwell/Google Batch runs its own generated script inside the container, so the image just needs bash and both tools on `PATH`, which it has.

## Docker Hub

Published by `.github/workflows/docker-publish.yml` on every push to `main` that touches the `Dockerfile`, or manually via `workflow_dispatch`:

- `stuartlee/expansionhunter-tools:latest`
- `stuartlee/expansionhunter-tools:eh5.0.0-ehdn0.9.0`

Use in a Cromwell/WDL task:

```wdl
runtime {
  docker: "stuartlee/expansionhunter-tools:latest"
}
```

### One-time repo setup (do this yourself, not via chat)

The workflow needs Docker Hub credentials as repo secrets. Run these directly in a terminal so the token never appears in any chat transcript:

```sh
gh secret set DOCKERHUB_USERNAME --body stuartlee
gh secret set DOCKERHUB_TOKEN    # paste your Docker Hub access token when prompted
```

## Local build/test (podman)

This machine has podman, not Docker — the Dockerfile is plain multi-stage syntax with no Docker-only features, so podman builds it identically:

```sh
podman build --platform linux/amd64 -t expansionhunter-tools:local .
podman run --rm --platform linux/amd64 expansionhunter-tools:local ExpansionHunter --version
podman run --rm --platform linux/amd64 expansionhunter-tools:local ExpansionHunterDenovo --version
```

## Bumping versions

Update `ARG EH_VERSION` / `ARG EHDN_VERSION` and the matching `ARG EH_SHA256` / `ARG EHDN_SHA256` in the `Dockerfile` (get the new sha256 from the GitHub release assets), then push to `main`. The GitHub Action reads the version `ARG`s straight from the `Dockerfile` to tag the image, so there's nothing else to keep in sync.
