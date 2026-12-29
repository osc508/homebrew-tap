// Prints the licences of everything that's in our build of OpenCode: OpenCode,
// Bun, ripgrep, and each package that OpenCode's command line program depends
// on. It lists packages by following package.json files, so it can include a
// few that the bundler left out.
//
// Usage: bun opencode-licenses.mjs OPENCODE_CHECKOUT TARGET BUN_LICENSE
// TARGET is an operating system and a processor, such as darwin-arm64.
import { existsSync, readdirSync, readFileSync, realpathSync } from "node:fs"
import path from "node:path"

const [root, target, bunLicense] = process.argv.slice(2)
const [os, arch] = target.split("-")
const read = (file) => readFileSync(file, "utf8").trim()
const heading = (text) => `\n\n----- ${text} -----\n\n`
const seen = new Map()

function resolve(name, from) {
  for (let dir = from; ; dir = path.dirname(dir)) {
    const found = path.join(dir, "node_modules", name)
    if (existsSync(path.join(found, "package.json"))) return realpathSync(found)
    if (dir === path.dirname(dir)) return
  }
}

// Is this a build for another system, such as @parcel/watcher-linux-x64-musl?
const fits = (pkg) =>
  (!pkg.os || pkg.os.includes(os)) && (!pkg.cpu || pkg.cpu.includes(arch)) && !(pkg.libc && !pkg.libc.includes("glibc"))

function visit(dir) {
  if (seen.has(dir)) return
  const pkg = JSON.parse(read(path.join(dir, "package.json")))
  if (!fits(pkg)) return
  seen.set(dir, pkg)
  const optional = { ...pkg.optionalDependencies, ...pkg.peerDependencies }
  for (const name of Object.keys({ ...pkg.dependencies, ...optional })) {
    const found = resolve(name, dir)
    if (found) visit(found)
    else if (!(name in optional)) throw new Error(`${pkg.name} needs ${name}, which isn't installed`)
  }
}
const cli = path.join(root, "packages/cli")
visit(cli)
// Its native packages are listed for every system, as development dependencies.
for (const name of Object.keys(JSON.parse(read(path.join(cli, "package.json"))).devDependencies)) {
  if (name.includes(target)) visit(resolve(name, cli))
}

const ours = realpathSync(path.join(root, "packages")) + path.sep
const packages = [...seen]
  .filter(([dir]) => !dir.startsWith(ours) || dir.includes("node_modules"))
  .map(([dir, pkg]) => ({ dir, pkg, title: `${pkg.name} ${pkg.version}` }))
  .sort((a, b) => a.title.localeCompare(b.title, "en"))

let out = `OpenCode\n\n${read(path.join(root, "LICENSE"))}`
out += heading("Bun") + read(bunLicense)
const cache = path.join(cli, ".cache/ripgrep")
const rg = path.join(cache, readdirSync(cache)[0])
const rgDir = path.join(rg, readdirSync(rg)[0])
out += heading("ripgrep") + ["COPYING", "LICENSE-MIT", "UNLICENSE"].map((f) => read(path.join(rgDir, f))).join("\n\n")
const missing = []
const done = new Set()
for (const { dir, pkg, title } of packages) {
  if (done.has(title)) continue
  done.add(title)
  const files = readdirSync(dir)
    .filter((f) => /^(licen[sc]e|copying|notice|unlicense|ffmpeg-source|third.?party)/i.test(f) && /(^[^.]*|\.(md|txt|mit|bsd|apache2?))$/i.test(f))
    .sort()
  const author = typeof pkg.author === "string" ? pkg.author : pkg.author?.name
  const repository = typeof pkg.repository === "string" ? pkg.repository : pkg.repository?.url
  if (!files.length) missing.push(`${title}: ${pkg.license}`)
  out += heading(title) + (files.length
    ? files.map((f) => read(path.join(dir, f))).join("\n\n")
    : [`Licence: ${pkg.license ?? "not stated"}`, author && `By ${author}`, repository].filter(Boolean).join("\n"))
}
console.log(out)
console.error(`${target}: ${done.size} packages, ${missing.length} without a licence file\n  ${missing.join("\n  ")}`)
