# Managed workspace mixin for Docker Sandbox kit v3

Use this descriptor with Docker's v3 Codex kit. Docker Sandbox 0.54.1 rejects a v2 mixin composed with the stock v3 Codex kit. The v3 mixin reuses the existing [Managed workspace payload](../jam-managed-workspace/) without changing the skill, bridge, network allowlist, or optional proxy-managed GitHub credential.

From the repository root, stage a new build directory and validate the kit before publishing:

```sh
mixins/jam-managed-workspace-v3/stage.sh /path/to/new/jam-managed-workspace
sbx kit validate /path/to/new/jam-managed-workspace
sbx kit inspect /path/to/new/jam-managed-workspace --json
```

Build for `linux/arm64` and `linux/amd64` with the v3 YAML as the Buildx input file. Publish under a new version tag. Inspect the published digest and record the source revision and immutable registry reference before updating Band's pin. Do not reuse a v2 release tag.
