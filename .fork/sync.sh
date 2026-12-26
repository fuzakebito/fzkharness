#!/usr/bin/env bash
# Run from the fork's main checkout. Never run a script from the incoming release
# with repository write access.
set -euo pipefail
tag=${1:?expected stable tag}
[[ $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]
base=e54af8940fd98fd908fa83bc144f2af7280eb118
git cat-file -e "$base^{commit}" 2>/dev/null || git fetch --no-tags --depth=1 origin "$base"
if [[ ${LOCAL_CHECK:-} == 1 ]]; then
  stable=$(git rev-parse "$tag^{commit}")
else
  git fetch --no-tags --depth=1 https://github.com/pingdotgg/t3code.git "refs/tags/$tag"
  stable=$(git rev-parse 'FETCH_HEAD^{commit}')
fi
# Keep workflow definitions and release tooling under the fork owner's control.
git restore --source="$stable" --staged --worktree -- . ':!.github/workflows' ':!.fork' ':!README.md'
paths=(apps/server/src packages/contracts/src packages/provider-core/src docs/user/outside-agents.md)
# 0.1.18 predates the --local test that the CLI flag test extends.
if ! grep -q 'start --local asks' apps/server/src/cli/thread.test.ts; then
  paths+=(':!apps/server/src/cli/thread.test.ts')
fi
git diff --full-index "$base" HEAD -- "${paths[@]}" | git apply --3way --index
sed -i "s|pingdotgg/t3code|fuzakebito/fzkharness|g" packages/shared/src/cliRelease.ts apps/server/src/cli/update.ts apps/desktop/src/app/DesktopStartupRecovery.ts scripts/install.sh scripts/install.ps1 scripts/npm-launcher/t3.mjs
sed -i 's/feed.owner === "pingdotgg"/feed.owner === "fuzakebito"/;s/feed.repo === "t3code"/feed.repo === "fzkharness"/' apps/desktop/src/updates/DesktopUpdates.ts
sed -i 's|https://t3.codes/download\(?channel=nightly\)\?|https://github.com/fuzakebito/fzkharness/releases/latest|g' packages/shared/src/cliRelease.ts scripts/install.sh scripts/install.ps1
grep -Fq 'feed.owner === "fuzakebito" && feed.repo === "fzkharness"' apps/desktop/src/updates/DesktopUpdates.ts
grep -Fq 'fuzakebito/fzkharness' packages/shared/src/cliRelease.ts
node .fork/name.mjs
# Only the owner-approved icon pack enables distribution.
if [[ -f .fork/brand.mjs ]]; then
  node .fork/brand.mjs
  for icon in assets/prod/{black-macos-1024.png,black-universal-1024.png,t3-black-windows.ico,t3-black-web-favicon.ico} apps/web/src/components/t3WordmarkPath.ts; do
    test -s "$icon"
    if git diff --quiet "$stable" -- "$icon"; then echo "Unchanged upstream artwork: $icon"; exit 1; fi
  done
fi
git add -u
git diff --cached --check -- apps/server/src/cli/thread.ts
echo "Upstream $tag at $stable"
if [[ ${LOCAL_CHECK:-} == 1 ]]; then exit 0; fi
parents=(-p HEAD)
if git ls-remote --exit-code origin refs/heads/fork-stable >/dev/null; then
  git fetch --no-tags --depth=1 origin refs/heads/fork-stable
  parents+=(-p FETCH_HEAD)
fi
git config user.name 'github-actions[bot]'
git config user.email '41898282+github-actions[bot]@users.noreply.github.com'
sha=$(git commit-tree "$(git write-tree)" "${parents[@]}" -m "Build fork from pingdotgg/t3code $tag ($stable)")
git push origin "$sha:refs/heads/fork-stable"
echo "sha=$sha" >> "$GITHUB_OUTPUT"
echo "upstream=$stable" >> "$GITHUB_OUTPUT"
