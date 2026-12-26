# fzkharness

Unofficial fork of [T3 Code](https://github.com/pingdotgg/t3code). It is not affiliated with T3 Tools.

## Stable builds

[The workflow](https://github.com/fuzakebito/fzkharness/actions/workflows/fork-stable.yml) checks the upstream latest release every six hours. Only plain `vMAJOR.MINOR.PATCH` stable tags qualify. A tag already published here is skipped. Run it manually from Actions to retry a build.

Keep fork changes on `main`. Each build starts from the stable tag, applies the thread instruction changes relative to the original fork point and keeps the fork workflow files. A merge conflict stops the build. The generated `fork-stable` branch records the upstream commit in its commit message. Never edit it directly.

The desktop build embeds `fuzakebito/fzkharness` in the GitHub update provider. The standalone CLI uses this repository for release metadata and downloads. An official installation still follows its own feed. Install a [fork build](https://github.com/fuzakebito/fzkharness/releases/latest) first and select the stable channel. Package-manager installations remain under their package manager's control. The workflow does not publish to npm.

## Production artwork

The approved F>_ artwork lives in `.fork/icons`. The sync step installs it and the monochrome wordmark through `.fork/brand.mjs` before packaging. Removing that script pauses distribution.

The fork calls the unmodified upstream `release-desktop.yml` with GitHub-hosted runners. It cross-builds Windows installers on Linux with the matching WSL CLI archive and verifies them on Windows. GitHub supplies the update repository through `GITHUB_REPOSITORY`. T3 Connect uses the four public client settings from the stable tag’s `.env.example`. No server or signing secrets are required. The workflow combines architecture-specific update manifests and publishes the matching installers, blockmaps, CLI archives and SHA256SUMS. No publisher certificates are configured. Do not assume macOS in-app installation will work without signing.

## Compatibility

Keep the CLI name, MCP tool names, app ID, URL schemes, profile folders and Linux executable name stable. The fork and official desktop app share state and URL registrations. Do not launch both on the same profile at once. Shortcuts or integrations that hard-code the old executable path may need changes.
