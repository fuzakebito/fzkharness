import {readFileSync, writeFileSync} from "node:fs";
function edit(path, ...pairs) {
  let text = readFileSync(path, "utf8");
  for (const [from,to] of pairs) {
    if (!text.includes(from)) throw new Error(`Review upstream change in ${path}: missing ${from}`);
    text = text.replaceAll(from, to);
  }
  writeFileSync(path, text);
}
const name = "fzkharness";
const label = ["T3 Code", name];
edit("apps/desktop/package.json", ['"productName": "T3 Code (Beta)"', '"productName": "fzkharness"']);
edit("apps/desktop/src/app/DesktopEnvironment.ts", label, ['displayName: `${APP_BASE_NAME} (${stageLabel})`', 'displayName: APP_BASE_NAME']);
edit("apps/desktop/resources/installer.nsh",
  ["-in 'T3 Code (Alpha)'", "-in 'fzkharness', 'T3 Code (Alpha)'"],
  ['${If} $1 == "T3 Code (Alpha)"', '${If} $1 == "fzkharness"\n      ${OrIf} $1 == "T3 Code (Alpha)"']);
edit("scripts/build-desktop-artifact.ts",label,["T3-Code-", "fzkharness-"]);
edit("apps/web/index.html",label);
edit("apps/web/src/components/sidebar/SidebarChrome.tsx", label, ['aria-label="T3"', 'aria-label="fzkharness"'], ['{"Code"}','{"fzkharness"}']);
edit("apps/web/src/components/ui/standalone-page.tsx",label,[">Code</span>",">fzkharness</span>"]);
edit("apps/desktop/resources/linux/com.t3tools.t3code.metainfo.xml",label);

// Upstream cross-builds Windows on Linux, so its afterPack hook skips this
// cache. On native Windows it adds hundreds of files to a 90-file installer.
edit("scripts/prepare-server-compile-cache.cjs",
  ['if (!["darwin", "win32", "linux"].includes(electronPlatformName)) {',
   'if (electronPlatformName === "win32") return;\n  if (!["darwin", "win32", "linux"].includes(electronPlatformName)) {']);
