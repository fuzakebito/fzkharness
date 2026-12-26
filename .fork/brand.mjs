// Install pre-rendered assets before dependency setup, keeping upstream asset paths.
import { copyFileSync, writeFileSync } from "node:fs";

const prod = "assets/prod";
const icons = {
  "1024.png": ["black-macos-1024.png", "black-universal-1024.png", "black-ios-1024.png"],
  "windows.ico": ["t3-black-windows.ico"],
  "favicon.ico": ["t3-black-web-favicon.ico"],
  "180.png": ["t3-black-web-apple-touch-180.png"],
};
for (const size of [16, 32, 192, 512]) {
  const kind = size < 180 ? "favicon" : "icon";
  icons[`${size}.png`] = [`t3-black-web-${kind}-${size}x${size}.png`];
}
for (const [source, targets] of Object.entries(icons)) {
  for (const target of targets) copyFileSync(`.fork/icons/${source}`, `${prod}/${target}`);
}

// Monochrome F>_ for the sidebar, canvas renderers and macOS Icon Composer.
const mark = "M16 44H50V54H28V61H48V71H28V85H16Z M54 50L77 63V69L54 85V75L66 66L54 60Z M80 76H110V85H80Z";
const svg = (body) => `<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">${body}<path fill="white" d="${mark}"/></svg>\n`;
writeFileSync(`${prod}/logo.svg`, svg('<rect width="128" height="128" rx="28"/>'));
writeFileSync(`${prod}/app-icon.icon/Assets/text.svg`, svg(""));
writeFileSync("apps/web/src/components/t3WordmarkPath.ts", `export const T3_WORDMARK_VIEWBOX = {
  x: 15.5309,
  y: 37,
  width: 94.3941,
  height: 56.96,
} as const;

export const T3_WORDMARK_PATH = "${mark}";
`);
