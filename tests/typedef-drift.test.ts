import { expect, test } from "bun:test";

const typedefUrl = new URL(
  "../../lua-sdk/types/rebind.d.luau",
  import.meta.url,
);
const sourceUrl = new URL("../../lua-sdk/src/", import.meta.url);
const repoRoot = new URL("../../../", import.meta.url).pathname;

function braceBody(source: string, open: number): string {
  let depth = 0;
  for (let i = open; i < source.length; i++) {
    if (source[i] === "{") depth++;
    if (source[i] !== "}") continue;
    if (--depth === 0) return source.slice(open + 1, i);
  }
  throw new Error("unclosed typedef body");
}

/** The `declare rb` block: its depth-1 names, `module.member` for every
 *  member of a table-typed name, and the names that are callable tables. */
function rbSurface(source: string): {
  top: Set<string>;
  members: Set<string>;
  callable: Set<string>;
} {
  const open = source.indexOf("{", source.indexOf("declare rb:"));
  const top = new Set<string>();
  const members = new Set<string>();
  const callable = new Set<string>();
  const stack: string[] = [];
  let current = "";
  for (const line of braceBody(source, open).split("\n")) {
    const code = line.replace(/--.*/, "");
    for (const m of code.matchAll(/([A-Za-z_]\w*)\s*:(?!:)|[{([]|[})\]]/g)) {
      const name = m[1];
      if (!name) {
        if ("{([".includes(m[0])) stack.push(m[0]);
        else stack.pop();
      } else if (stack.length === 0) {
        current = name;
        top.add(name);
      } else if (name === "__call") {
        callable.add(current);
      } else if (
        stack.at(-1) === "{" &&
        !stack.slice(stack.indexOf("{")).includes("(")
      ) {
        // a member, not a parameter or a field of an inline option table
        members.add(`${current}.${name}`);
      }
    }
  }
  return { top, members, callable };
}

/** the string members of an `export type Name = { ... }` */
function typeFields(source: string, name: string): Set<string> {
  const at = source.indexOf(`export type ${name} = {`);
  if (at < 0) throw new Error(`export type ${name} not found`);
  const body = braceBody(source, source.indexOf("{", at));
  return new Set(
    [...body.matchAll(/^\s*([A-Za-z_]\w*)\s*:/gm)].map((m) => m[1]!),
  );
}

async function allHooks(): Promise<string[]> {
  const validate = await Bun.file(new URL("validate.rs", sourceUrl)).text();
  return (
    validate
      .match(/pub const ALL_HOOKS:[\s\S]*?\];/)?.[0]
      .match(/"(On\w+)"/g)
      ?.map((s) => s.slice(1, -1)) || []
  );
}

/** `OnInputDown` -> `input_down`, the rule rb.on uses */
const eventName = (hook: string) =>
  hook
    .slice(2)
    .replace(/(?<!^)([A-Z])/g, "_$1")
    .toLowerCase();

/** the `export type Event` names, each with its argument comment */
function events(source: string): { name: string; documented: boolean }[] {
  const at = source.indexOf("export type Event =");
  const block = source.slice(at, source.indexOf("\n\n", at));
  return [...block.matchAll(/^\s*\|\s*"(\w+)"(.*)$/gm)].map((m) => ({
    name: m[1]!,
    documented: /^\s*--\s*\(/.test(m[2]!),
  }));
}

test("typedef rb block matches the rb prelude", async () => {
  const typedefs = await Bun.file(typedefUrl).text();
  const golden = await Bun.file(new URL("rb.rs", sourceUrl)).text();
  const prelude = await Bun.file(new URL("rb.luau", sourceUrl)).text();
  const goldenTable = golden.match(/const GOLDEN:[\s\S]*?\];/)?.[0] ?? "";
  const expectedMembers = [
    ...goldenTable.matchAll(/\("([a-z0-9_]+\.[a-z0-9_]+)", "\w+\.\w+"\)/g),
  ].map((m) => m[1]!);
  const namespaces =
    prelude
      .match(/local NAMESPACES = \{([\s\S]*?)\}/)?.[1]
      ?.match(/"(\w+)"/g)
      ?.map((s) => s.slice(1, -1).toLowerCase()) ?? [];
  const assigned = [...prelude.matchAll(/\brb\.(\w+)\s*=(?!=)/g)].map(
    (m) => m[1]!,
  );
  expect(expectedMembers.length).toBeGreaterThan(100);
  expect(namespaces.length).toBeGreaterThan(20);

  const declared = rbSurface(typedefs);
  expect([...declared.members].sort()).toEqual([...expectedMembers].sort());
  expect([...declared.top].sort()).toEqual(
    [...new Set([...namespaces, ...assigned])].sort(),
  );
  expect([...declared.callable]).toEqual(["bind"]);

  const declaredEvents = events(typedefs);
  expect(declaredEvents.map((e) => e.name)).toEqual(
    (await allHooks()).map(eventName),
  );
  expect(declaredEvents.filter((e) => !e.documented)).toEqual([]);

  // the rb block follows the types and runs to the end of the file
  const rb = typedefs.indexOf("\n-- rb\n");
  expect(rb).toBeGreaterThan(typedefs.lastIndexOf("\nexport type "));
  const block = typedefs.slice(rb);
  expect(block).not.toContain("declare Bind:");
  expect(block).not.toContain("-- timer namespace");
});

const docsDir = "www/docs-v2/";
const sdkDir = `${docsDir}reference/sdk/`;

/** every page of the SDK reference, joined */
async function sdkReference(): Promise<string> {
  const pages = [...new Bun.Glob(`${sdkDir}*.mdx`).scanSync({ cwd: repoRoot })];
  expect(pages.length).toBeGreaterThan(30);
  const texts = await Promise.all(
    pages.sort().map((page) => Bun.file(repoRoot + page).text()),
  );
  return texts.join("\n");
}

test("SDK reference mentions every public callable", async () => {
  const typedefs = await Bun.file(typedefUrl).text();
  const docs = await sdkReference();
  const { top, members, callable } = rbSurface(typedefs);
  const mentions = (pattern: string) =>
    new RegExp(`(^|[^A-Za-z0-9_.])${pattern}(?=\\W|$)`, "m").test(docs);
  const literal = (name: string) => name.replaceAll(".", "\\.");
  // a member may be written module-qualified (hid.down) or in full (rb.hid.down)
  const missingMembers = [...members].filter(
    (member) => !mentions(`(rb\\.)?${literal(member)}`),
  );
  // a name that is not a module of members is written in full: rb.run
  const plain = [...top]
    .filter(
      (name) =>
        callable.has(name) ||
        ![...members].some((member) => member.startsWith(`${name}.`)),
    )
    .map((name) => `rb.${name}`);
  // globals with no rb counterpart, such as require
  const globals = [...typedefs.matchAll(/^declare function (\w+)\(/gm)]
    .map((match) => match[1]!)
    .filter((name) => !top.has(name.toLowerCase()));
  const missing = [
    ...missingMembers.map((member) => `rb.${member}`),
    ...[...plain, ...globals].filter((name) => !mentions(literal(name))),
  ].sort();
  expect(missing).toEqual([]);
  expect(docs).not.toMatch(/^\|[^|\n]+\|\s*\{/m);
});

// rb.observe is typed by a named table, so the check above sees only
// rb.observe itself; its members each need a signature on the page.
test("SDK reference gives every rb.observe member its signature", async () => {
  const typedefs = await Bun.file(typedefUrl).text();
  const docs = await sdkReference();
  const members = [...typeFields(typedefs, "RbObserve")].sort();
  expect(members).toEqual([
    "delete",
    "events",
    "frame",
    "list",
    "mark",
    "read",
    "rename",
    "start",
    "status",
    "stop",
  ]);
  expect(members.filter((m) => !docs.includes(`\`rb.observe.${m}(`))).toEqual(
    [],
  );
});

async function teachingCode(): Promise<
  { path: string; line: number; code: string }[]
> {
  const scan = (pattern: string) => [
    ...new Bun.Glob(pattern).scanSync({ cwd: repoRoot }),
  ];
  const fenced = [
    ...scan("www/docs-v2/**/*.mdx"),
    ...scan("apps/api-v2/prompts/*.md"),
  ];
  const whole = [
    ...scan("packages/lua-sdk/examples/*.lua"),
    ...scan("apps/relay/src/default_scripts/*.luau"),
  ];
  const out: { path: string; line: number; code: string }[] = [];
  for (const path of whole.sort()) {
    out.push({ path, line: 1, code: await Bun.file(repoRoot + path).text() });
  }
  for (const path of fenced.sort()) {
    const lines = (await Bun.file(repoRoot + path).text()).split("\n");
    for (let i = 0; i < lines.length; i++) {
      const info = lines[i]!.match(/^\s*```(\S*)/)?.[1];
      if (info === undefined) continue;
      let end = i + 1;
      while (end < lines.length && !/^\s*```\s*$/.test(lines[end]!)) end++;
      if (info === "lua" || info === "luau")
        out.push({
          path,
          line: i + 2,
          code: lines.slice(i + 1, end).join("\n"),
        });
      i = end;
    }
  }
  return out;
}

/** A checker for teaching code: the offset and reason of every v1 name it
 *  uses, and of every rb name the typedef does not declare. */
async function gate(): Promise<(code: string) => [number, string][]> {
  const typedefs = await Bun.file(typedefUrl).text();
  const { top, members } = rbSurface(typedefs);
  // an rb member typed by a named table (ai: RbAi) has that type's fields
  for (const [, name, type] of typedefs.matchAll(
    /^ {2}(\w+): (Rb[A-Z]\w*),$/gm,
  ))
    for (const field of typeFields(typedefs, type!))
      members.add(`${name}.${field}`);
  const info = typeFields(typedefs, "RebindInfo");
  const eventNames = new Set(events(typedefs).map((e) => e.name));
  const prelude = await Bun.file(new URL("rb.luau", sourceUrl)).text();
  const namespaces = [
    ...(prelude
      .match(/local NAMESPACES = \{([\s\S]*?)\}/)?.[1]
      ?.match(/\w+/g) ?? []),
    "Log",
    "Bind",
  ];
  const hooks = await allHooks();
  const refused: [string, RegExp][] = [
    [
      "v1 namespace",
      new RegExp(`(?<![\\w.])(${namespaces.join("|")})\\.[A-Z]\\w*`, "g"),
    ],
    ["v1 global", /(?<![\w.:])(Run|Sleep|After|Async)\s*\(/g],
    ["v1 global", /\b_REBIND\b/g],
    ["v1 handle verb", /:[A-Z]\w*\(/g],
    ["v1 hook", new RegExp(`\\bfunction\\s+(${hooks.join("|")})\\s*\\(`, "g")],
    ["v1 Bind", /(?<![\w.])Bind\s*[(.]/g],
  ];
  return (code) => {
    const problems: [number, string][] = [];
    for (const [what, pattern] of refused) {
      for (const m of code.matchAll(pattern))
        problems.push([m.index, `${what}: ${m[0]}`]);
    }
    for (const m of code.matchAll(
      /(?<![\w.:])rb\.([A-Za-z_]\w*)(?:\.([A-Za-z_]\w*))?/g,
    )) {
      const name = m[1]!;
      const field = m[2];
      const known =
        top.has(name) &&
        (field === undefined ||
          (name === "info"
            ? info.has(field)
            : members.has(`${name}.${field}`)));
      if (!known) problems.push([m.index, `undeclared: ${m[0]}`]);
    }
    for (const m of code.matchAll(/(?<![\w.:])rb\.on\(\s*["'](\w+)["']/g)) {
      if (!eventNames.has(m[1]!))
        problems.push([m.index, `unknown event: ${m[1]}`]);
    }
    return problems.sort((a, b) => a[0] - b[0]);
  };
}

test("the teaching gate passes rb and refuses v1 names", async () => {
  const check = await gate();
  const reasons = (code: string) => check(code).map(([, reason]) => reason);
  expect(
    reasons(`
      local cfg = rb.ui.schema({ enabled = rb.ui.toggle(true) })
      local line = string.format("%s on %s", rb.info.name, rb.info.platform)
      local list = {}
      table.insert(list, math.floor(rb.input.mouse_pos().x))
      local h = rb.bind("F8", function() rb.hid.combo("lctrl+c") end, { swallow = false })
      local t = rb.timer.every(100, function() if cfg.enabled then h:stop() end end)
      rb.bind.toggle("F9", "enabled")
      rb.on("input_down", function(key) rb.log.info(key, ("x"):upper()) end)
      rb.run(function() rb.sleep(10) t:is_running() end)
    `),
  ).toEqual([]);
  expect(
    reasons(`
      function OnDown(key) HID.Down(key) end
      Bind("F8", function() return true end)
      Run(function() Sleep(10) end)
      local h = Timer.After(1, f) h:Cancel()
      rb.hid.Down("A") rb.info.nope() rb.nope() rb.on("OnDown", f)
      print(_REBIND.name)
    `),
  ).toEqual([
    "v1 hook: function OnDown(",
    "v1 namespace: HID.Down",
    "v1 Bind: Bind(",
    "v1 global: Run(",
    "v1 global: Sleep(",
    "v1 namespace: Timer.After",
    "v1 handle verb: :Cancel(",
    "undeclared: rb.hid.Down",
    "undeclared: rb.info.nope",
    "undeclared: rb.nope",
    "unknown event: OnDown",
    "v1 global: _REBIND",
  ]);
});

test("teaching surfaces write rb names that exist", async () => {
  const check = await gate();
  const problems: string[] = [];
  for (const { path, line, code } of await teachingCode()) {
    for (const [index, reason] of check(code)) {
      const at = line + code.slice(0, index).split("\n").length - 1;
      problems.push(`${path}:${at} ${reason}`);
    }
  }
  expect(problems).toEqual([]);
});

/** the id Mintlify gives a heading */
const headingId = (heading: string) =>
  heading
    .toLowerCase()
    .replace(/[^a-z0-9_]+/g, "-")
    .replace(/^-+|-+$/g, "");

function headingIds(page: string): string[] {
  const ids: string[] = [];
  let fenced = false;
  for (const line of page.split("\n")) {
    if (/^\s*```/.test(line)) fenced = !fenced;
    const heading = fenced ? undefined : line.match(/^#{2,4} (.+)$/)?.[1];
    if (heading) ids.push(headingId(heading));
  }
  return ids;
}

// The reference is one page per namespace, so a link to a section names its
// page. Nothing else checks that the page and the heading exist.
test("links into the SDK reference name a page and a heading that exist", async () => {
  const ids = new Map<string, string[]>();
  for (const path of new Bun.Glob(`${sdkDir}*.mdx`).scanSync({ cwd: repoRoot }))
    ids.set(
      path.slice(sdkDir.length, -".mdx".length),
      headingIds(await Bun.file(repoRoot + path).text()),
    );
  const problems: string[] = [];
  for (const [page, list] of ids) {
    const twice = list.filter((id, i) => list.indexOf(id) !== i);
    if (twice.length) problems.push(`${page}: heading id used twice: ${twice}`);
  }
  const sources = [
    ...new Bun.Glob(`${docsDir}**/*.mdx`).scanSync({ cwd: repoRoot }),
    ...new Bun.Glob("apps/api-v2/prompts/*.md").scanSync({ cwd: repoRoot }),
  ];
  for (const path of sources.sort()) {
    const text = await Bun.file(repoRoot + path).text();
    const own = path.startsWith(sdkDir)
      ? path.slice(sdkDir.length, -".mdx".length)
      : undefined;
    for (const m of text.matchAll(
      /\/reference\/sdk\/([a-z0-9_-]+)(?:#([A-Za-z0-9_-]+))?/g,
    )) {
      const list = ids.get(m[1]!);
      if (!list) problems.push(`${path}: no page ${m[0]}`);
      else if (m[2] && !list.includes(m[2]))
        problems.push(`${path}: no heading ${m[0]}`);
    }
    if (!own) continue;
    for (const m of text.matchAll(/\]\(#([A-Za-z0-9_-]+)\)/g))
      if (!ids.get(own)!.includes(m[1]!))
        problems.push(`${path}: no heading #${m[1]} on this page`);
  }
  expect(problems).toEqual([]);
});

// Each namespace page opens with an example; the pages that are lists of
// names or numbers have none.
const NOT_NAMESPACES = new Set(["handles", "limits", "keys"]);

test("every SDK namespace page has an example", async () => {
  const missing: string[] = [];
  for (const path of new Bun.Glob(`${sdkDir}*.mdx`).scanSync({
    cwd: repoRoot,
  })) {
    const page = path.slice(sdkDir.length, -".mdx".length);
    if (NOT_NAMESPACES.has(page)) continue;
    if (!/^```luau$/m.test(await Bun.file(repoRoot + path).text()))
      missing.push(page);
  }
  expect(missing.sort()).toEqual([]);
});

// A release a call needs is a requirement ("needs `min_sdk=3.15.0`"), not
// history. The modeline page states the rules about versions themselves.
test("the SDK reference states versions as requirements", async () => {
  const narrated: string[] = [];
  for (const path of new Bun.Glob(`${sdkDir}*.mdx`).scanSync({
    cwd: repoRoot,
  })) {
    if (path.endsWith("/modeline.mdx")) continue;
    const lines = (await Bun.file(repoRoot + path).text()).split("\n");
    lines.forEach((line, i) => {
      if (
        /\b(since|before|older than|as of|from)\s+`?v?\d+\.\d+(\.\d+)?/i.test(
          line,
        )
      )
        narrated.push(`${path}:${i + 1} ${line.trim()}`);
    });
  }
  expect(narrated).toEqual([]);
});

// The editor completes modeline keys from the modeline page's key table
// (apps/ui-v2/lib/lua-api.ts modelineKeys), so the table must list every key
// the parser applies, except spellings it keeps for older scripts and keys
// no author writes.
test("the modeline key table lists every key the parser reads", async () => {
  const rs = await Bun.file(new URL("modeline.rs", sourceUrl)).text();
  const start = rs.indexOf("fn apply_known_key");
  const body = rs.slice(start, rs.indexOf("_ => return Ok(false)", start));
  const parsed = [...body.matchAll(/^ {8}((?:"\w+"(?: \| )?)+) =>/gm)].flatMap(
    (m) => [...m[1]!.matchAll(/"(\w+)"/g)].map((k) => k[1]!),
  );
  const unlisted = new Set([
    "id",
    "include_window",
    "include_process",
    "platform",
    "permissions",
    "permission_reasons",
    "drm_header",
    "drm_bytecode",
    "drm_signature",
  ]);
  const page = await Bun.file(
    `${repoRoot}www/docs-v2/reference/sdk/modeline.mdx`,
  ).text();
  const documented = [
    ...page.matchAll(/^\| `(\w+)` \| [^|]+ \| [^|]+ \|.*\|$/gm),
  ].map((m) => m[1]!);
  expect(documented.sort()).toEqual(
    parsed.filter((k) => !unlisted.has(k)).sort(),
  );
});
