// index.html lists every module that the app loads at start, so the browser asks for all of them at once. Without the
// list it finds them level by level, and each level costs one round trip to the server.
// This test fails when the list and the imports differ. It needs nothing outside this repository.
//
//   node test/preload.mjs           check
//   node test/preload.mjs --write   write the list to index.html
import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = path.join(path.dirname(fileURLToPath(import.meta.url)), "../public");
const read = file => fs.readFileSync(path.join(root, file), "utf8");
const want = new Set();
function add(file) {
  if (want.has(file)) return;
  want.add(file);
  for (const m of read(file).matchAll(/^(?:import|export|\}) ?.*?["'](\.{1,2}\/[^"']+)["'];/gm)) add(path.posix.join(path.posix.dirname(file), m[1]));
}
add("app/main.js");
const pages = read("app/main.js").match(/const PAGES = \[([^\]]+)\]/)[1].match(/\w+/g);
for (const p of pages) add(`app/pages/${p}.js`);

const LINK = /<link rel="modulepreload" href="([^"]+)">\n/g;
const html = read("index.html");
if (process.argv.includes("--write")) {
  const links = [...want].map(f => `<link rel="modulepreload" href="${f}">\n`).join("");
  fs.writeFileSync(path.join(root, "index.html"), html.replace(LINK, "").replace("</head>", `${links}</head>`));
  console.log(`wrote ${want.size} modules`);
} else {
  const have = [...html.matchAll(LINK)].map(m => m[1]);
  assert.deepEqual(have.toSorted(), [...want].toSorted(), "index.html does not list the modules of the app. Run: node test/preload.mjs --write");
  console.log(`ok - index.html preloads the ${have.length} modules of the app`);
}
