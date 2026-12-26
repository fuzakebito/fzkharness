<img src="./.fork/icons/192.png" width="80" height="80" alt="F&gt;_" />

# fzkharness

An unofficial fork of [T3 Code](https://github.com/pingdotgg/t3code) with persistent instructions for individual agent threads. This project is independent of T3 Tools, Inc. and is not endorsed or maintained by it.

[Releases](https://github.com/fuzakebito/fzkharness/releases) · [Builds and compatibility](./.fork/README.md) · [Upstream documentation](https://github.com/pingdotgg/t3code/tree/main/docs)

## Install and update

Install the Windows x64 or Linux x64 desktop build or standalone CLI from this repository's Releases. Builds are unsigned. Stable updates come from this fork. Installing the upstream app or an upstream package-manager build will keep you on its update channel.

The CLI command, MCP tools, URL schemes and profile paths are unchanged. The desktop app shares its profile with the upstream app. Close one before starting the other. T3 Connect uses the upstream public client configuration.

## Thread instructions

Use persistent instructions for ongoing work and the initial message for one-time setup. Instructions are scoped to one thread. Codex receives additional context and Antigravity uses system prompt append when supported.

```sh
id=$(t3 thread start . "Review the current diff" --instructions "Report findings only. Do not edit files.")
t3 thread configure "$id" --instructions "Focus on concurrency issues."
t3 thread configure "$id" --instructions ""
```

Over MCP, set `instructions` on `t3_thread_launch` or each entry in `create_threads.threads`. Use `t3_thread_configure` to read, replace or clear instructions. An agent can change its own instructions. Changes apply on the next turn and leave earlier messages intact.

See [CLI and MCP examples](./docs/user/outside-agents.md#persistent-thread-instructions) and the [MIT license](./LICENSE).
