#!/usr/bin/env bash
set -euo pipefail
version=${TAG#v}
[[ "$T3CODE_DESKTOP_UPDATE_REPOSITORY" == fuzakebito/t3code ]]
node scripts/update-release-package-versions.ts "$version"
if [[ $PLATFORM == linux && $ARCH == x64 ]]; then
  (cd apps/server && vp test run src/mcp/toolkits/core.test.ts src/mcp/toolkits/project/handlers.test.ts \
    src/orchestration-v2/{Orchestrator.control-reads,ProviderSessionManager}.test.ts \
    src/orchestration-v2/Adapters/{Antigravity,Codex}Adapter.test.ts src/cli/thread.test.ts --maxWorkers=2)
fi
vp run dist:desktop:artifact --platform "$PLATFORM" --arch "$ARCH" --target "$TARGET" \
  --build-version "$version" --output-dir release --verbose
mkdir out
shopt -s nullglob
for file in release/*.{yml,exe,zip,blockmap,dmg,deb,AppImage}; do
  [[ "$file" == release/builder-debug* ]] || cp "$file" out/
done
case "$PLATFORM" in
  win) mv out/latest.yml "out/latest-win-$ARCH.yml" ;;
  mac) if [[ $ARCH == x64 ]]; then mv out/latest-mac.yml out/latest-mac-x64.yml; fi ;;
  linux) if [[ $ARCH == x64 ]]; then test -s out/latest-linux.yml; else test -s out/latest-linux-arm64.yml; fi ;;
esac
# As upstream, ship CLI archives for native runners only.
if [[ $PLATFORM != mac || $ARCH != x64 ]]; then
  node apps/server/scripts/cli.ts build-exe --verbose
  case "$PLATFORM" in
    mac) key=darwin ;;
    win) key=win32 ;;
    linux) key=linux ;;
  esac
  mkdir -p "cli-monitor/$key-$ARCH"
  helper=t3-resource-monitor
  if [[ $PLATFORM == win ]]; then helper+=.exe; fi
  cp "native/resource-monitor/target/$RUST_TARGET/release/$helper" "cli-monitor/$key-$ARCH/"
  node scripts/build-cli-archive.ts --platform "$PLATFORM" --arch "$ARCH" --version "$version" \
    --resource-monitor-dir cli-monitor --output-dir release-cli
  node scripts/smoke-cli-archive.ts --archive release-cli/* --expect-version "$version"
  cp release-cli/* out/
fi
