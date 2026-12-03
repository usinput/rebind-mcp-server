// the observe_* tools call Remote Control's observe.* commands and say
// plainly when Remote Control refuses for a reason the user fixes. This
// drives the real server over stdio against a fake relay.

import { afterEach, expect, test } from "bun:test";
import { Client } from "@modelcontextprotocol/sdk/client/index.js";
import { StdioClientTransport } from "@modelcontextprotocol/sdk/client/stdio.js";
import { ServerError } from "@rebind.gg/client-ts";
import sharp from "sharp";
import { observeRefusal } from "../src/observe.ts";
import { OBSERVE_NEXT } from "../src/prompts.ts";
import { readDocs } from "./docs.ts";

let stop: (() => Promise<void>) | undefined;

afterEach(async () => {
  await stop?.();
  stop = undefined;
});

type Request = Record<string, unknown> & { t: string; id?: number };
/** a reply's fields, an error to send, or null to close the connection */
type Answer =
  | Record<string, unknown>
  | { error: { code: string; message: string } }
  | null;

/** a server connected to a relay that answers observe.* with `answer`; every
 *  observe.* request it saw lands in `seen` */
async function connect(
  answer: (req: Request) => Answer | Promise<Answer>,
): Promise<{ client: Client; seen: Request[] }> {
  const seen: Request[] = [];
  const relay = Bun.serve({
    port: 0,
    fetch(req, server) {
      return server.upgrade(req)
        ? undefined
        : new Response("", { status: 400 });
    },
    websocket: {
      async message(ws, raw) {
        const msg = JSON.parse(String(raw)) as Request;
        if (msg.id === undefined) return;
        if (!msg.t.startsWith("observe.")) {
          ws.send(JSON.stringify({ id: msg.id, result: "" }));
          return;
        }
        seen.push(msg);
        const reply = await answer(msg);
        if (reply === null) ws.close();
        else ws.send(JSON.stringify({ id: msg.id, ...reply }));
      },
    },
  });
  const client = new Client({ name: "observe", version: "0" });
  stop = async () => {
    await client.close();
    relay.stop(true);
  };
  await client.connect(
    new StdioClientTransport({
      command: process.execPath,
      args: [new URL("../src/index.ts", import.meta.url).pathname],
      env: {
        ...(process.env as Record<string, string>),
        REBIND_URL: `ws://127.0.0.1:${relay.port}`,
        REBIND_TOKEN: "",
      },
    }),
  );
  await readDocs(client);
  return { client, seen };
}

type Result = {
  content: { type: string; text?: string; data?: string; mimeType?: string }[];
  isError?: boolean;
};

const call = async (client: Client, name: string, args = {}) =>
  (await client.callTool({ name, arguments: args })) as Result;

const status = {
  id: "20261030-120000-0001",
  dir: "/obs/20261030-120000-0001",
  owner: "remote-control",
  owner_kind: "script",
  seconds: 60,
};

test("the seven tools are offered and the agent is told to ask first", async () => {
  const { client } = await connect(() => ({}));
  const tools = (await client.listTools()).tools.map((t) => t.name);
  for (const name of [
    "observe_start",
    "observe_wait",
    "observe_mark",
    "observe_stop",
    "observe_list",
    "observe_events",
    "observe_frame",
  ])
    expect(tools).toContain(name);
  const instructions = client.getInstructions() ?? "";
  expect(instructions).toContain(
    "Never start one on your own: ask once per session",
  );
  expect(instructions).toContain("passwords included");
}, 20_000);

test("start, mark and stop pass their arguments through", async () => {
  const { client, seen } = await connect((req) => {
    if (req.t === "observe.mark") return { queued: true };
    return {
      session: {
        ...status,
        reason: req.t === "observe.stop" ? "stopped" : undefined,
      },
    };
  });
  const started = await call(client, "observe_start", {
    seconds: 60,
    stop_key: "F8",
    goal: "one round",
    frame_ms: 0,
    frame_edge: 512,
  });
  expect(JSON.parse(started.content[0]!.text!).id).toBe(status.id);
  const marked = await call(client, "observe_mark", {
    kind: "success",
    label: "won",
    data: { score: 3 },
  });
  expect(marked.content[0]!.text).toBe("marked");
  const stopped = await call(client, "observe_stop");
  expect(JSON.parse(stopped.content[0]!.text!).reason).toBe("stopped");
  expect(stopped.content[1]!.text).toBe(OBSERVE_NEXT);
  const strip = ({ id: _, ...rest }: Request) => rest;
  expect(seen.map(strip)).toEqual([
    {
      t: "observe.start",
      seconds: 60,
      stop_key: "F8",
      goal: "one round",
      frame_ms: 0,
      frame_edge: 512,
    },
    { t: "observe.mark", kind: "success", label: "won", data: { score: 3 } },
    { t: "observe.stop" },
  ]);
}, 20_000);

test("a mark with no recording running says so", async () => {
  const { client, seen } = await connect(() => ({ queued: false }));
  const r = await call(client, "observe_mark");
  expect(r.content[0]!.text).toContain("not marked");
  // kind defaults to mark
  expect(seen[0]!.kind).toBe("mark");
}, 20_000);

test("observe_wait returns the summary once the recording ends, without stopping it", async () => {
  let polls = 0;
  const summary = { id: status.id, reason: "stop_key", events: 42 };
  const { client, seen } = await connect((req) => {
    if (req.t === "observe.start") return { session: status };
    if (req.t === "observe.status")
      return ++polls < 2
        ? { running: true, session: status }
        : { running: false };
    return { recordings: [{ id: "other" }, summary] };
  });
  await call(client, "observe_start");
  const r = await call(client, "observe_wait");
  expect(JSON.parse(r.content[0]!.text!)).toEqual(summary);
  expect(r.content[1]!.text).toBe(OBSERVE_NEXT);
  expect(seen.map((m) => m.t)).toEqual([
    "observe.start",
    "observe.status",
    "observe.status",
    "observe.list",
  ]);
  // a later wait answers with the same summary and asks nothing
  const again = await call(client, "observe_wait");
  expect(JSON.parse(again.content[0]!.text!)).toEqual(summary);
  expect(seen).toHaveLength(4);
}, 20_000);

test("observe_wait with no recording of this server's says so", async () => {
  const { client, seen } = await connect(() => ({}));
  const r = await call(client, "observe_wait");
  expect(r.content[0]!.text).toContain("no recording started by this server");
  expect(seen).toHaveLength(0);
}, 20_000);

test("observe_wait says still recording at its deadline, and other tools run meanwhile", async () => {
  const { client } = await connect((req) =>
    req.t === "observe.start"
      ? { session: status }
      : { running: true, session: status },
  );
  await call(client, "observe_start");
  const order: string[] = [];
  const waiting = call(client, "observe_wait", { seconds: 2 }).then((r) => {
    order.push("observe_wait");
    return r;
  });
  await call(client, "wait", { ms: 1 });
  order.push("wait");
  const r = await waiting;
  expect(r.content[0]!.text).toContain(`still recording ${status.id}`);
  expect(order).toEqual(["wait", "observe_wait"]);
}, 20_000);

test("observe_wait reports the end when the connection closes", async () => {
  const { client } = await connect((req) =>
    req.t === "observe.start" ? { session: status } : null,
  );
  await call(client, "observe_start");
  const r = await call(client, "observe_wait");
  expect(r.isError).toBeFalsy();
  expect(r.content[0]!.text).toContain(`recording ${status.id} ended`);
}, 20_000);

test("list and events read back, with the id sent as session", async () => {
  const { client, seen } = await connect((req) =>
    req.t === "observe.list"
      ? {
          recordings: [
            { id: status.id, owner: "desktop", owner_kind: "client" },
          ],
        }
      : { lines: [{ seq: 4, t: 120, kind: "down", key: "A" }], next: 5 },
  );
  const list = await call(client, "observe_list");
  expect(JSON.parse(list.content[0]!.text!)[0].owner).toBe("desktop");
  const events = await call(client, "observe_events", {
    id: status.id,
    from_seq: 4,
  });
  expect(JSON.parse(events.content[0]!.text!)).toEqual({
    lines: [{ seq: 4, t: 120, kind: "down", key: "A" }],
    next: 5,
  });
  // `id` on the wire is the correlation id, so the recording travels as
  // session; max_bytes defaults to 64 KB, and the relay reads 8 times that
  // so the page still fills once move lines are dropped
  expect(seen[1]).toMatchObject({
    t: "observe.events",
    session: status.id,
    from_seq: 4,
    max_bytes: 524288,
  });
  expect(seen[1]!.id).not.toBe(status.id);
  expect(seen[1]).not.toHaveProperty("moves");
}, 20_000);

test("events drop move lines, keep at least one line, and read on from the first cut", async () => {
  const lines = [
    { seq: 1, kind: "move", dx: 1 },
    { seq: 2, kind: "down", key: "A" },
    { seq: 3, kind: "move", dx: 2 },
    { seq: 4, kind: "up", key: "A" },
  ];
  let n = 0;
  const { client } = await connect(
    () =>
      [
        { lines, next: 5 },
        { lines: [lines[0]], next: 9 },
        { lines: [], next: 9 },
      ][n++]!,
  );
  const page = await call(client, "observe_events", {
    id: status.id,
    max_bytes: 1,
  });
  expect(JSON.parse(page.content[0]!.text!)).toEqual({
    lines: [lines[1]],
    next: 4,
  });
  const empty = JSON.parse(
    (await call(client, "observe_events", { id: status.id })).content[0]!.text!,
  );
  expect([empty.lines, empty.next]).toEqual([[], 9]);
  expect(empty.note).toContain("no lines but moves");
  const end = JSON.parse(
    (await call(client, "observe_events", { id: status.id, from_seq: 9 }))
      .content[0]!.text!,
  );
  expect(end).toEqual({ lines: [], next: 9 });
}, 20_000);

test("a look waits for this server's recording, and stops asking once it has ended", async () => {
  let running: unknown = status;
  const { client, seen } = await connect((req) => {
    if (req.t === "observe.start") return { session: status };
    if (running === "error")
      return { error: { code: "handler_error", message: "x" } };
    return { running: !!running, session: running };
  });
  const region = { x: 0, y: 0, w: 10, h: 10 };
  const statuses = () => seen.filter((m) => m.t === "observe.status").length;
  await call(client, "observe_start");
  const refused = await call(client, "screenshot");
  expect(refused.isError).toBe(true);
  expect(refused.content[0]!.text).toContain(
    `Recording ${status.id} is running`,
  );
  running = undefined;
  expect((await call(client, "zoom", region)).content[0]!.text).not.toContain(
    "is running",
  );
  await call(client, "zoom", region);
  expect(statuses()).toBe(2);
  // a status that fails lets the look through
  await call(client, "observe_start");
  running = "error";
  expect((await call(client, "zoom", region)).content[0]!.text).not.toContain(
    "is running",
  );
  await call(client, "zoom", region);
  expect(statuses()).toBe(3);
}, 20_000);

test("a frame comes back as an image", async () => {
  const png = await sharp({
    create: {
      width: 64,
      height: 32,
      channels: 3,
      background: { r: 0, g: 0, b: 255 },
    },
  })
    .png()
    .toBuffer();
  const { client, seen } = await connect(() => ({
    mime: "image/png",
    width: 64,
    height: 32,
    data: png.toString("base64"),
  }));
  const r = await call(client, "observe_frame", {
    id: status.id,
    file: "frames/000001.png",
  });
  expect(r.content[0]!.text).toContain("frames/000001.png");
  const image = r.content[1]!;
  expect(image.type).toBe("image");
  expect(image.mimeType).toBe("image/webp");
  const meta = await sharp(Buffer.from(image.data!, "base64")).metadata();
  expect([meta.format, meta.width, meta.height]).toEqual(["webp", 64, 32]);
  expect(seen[0]).toMatchObject({
    t: "observe.frame",
    session: status.id,
    file: "frames/000001.png",
    max_edge: 1280,
  });
}, 20_000);

test("observe_read passes its options through and names what to update", async () => {
  let n = 0;
  const { client, seen } = await connect(() =>
    n++ === 0
      ? { words: [{ text: "Gold", x: 120, y: 58 }], colors: [], exact: false }
      : { error: { code: n === 2 ? "unknown_command" : "unavailable" } },
  );
  const args = {
    id: status.id,
    file: "images/000001250-frame.png",
    region: { x: 100, y: 50, w: 64, h: 32 },
    scale: 2,
  };
  const r = await call(client, "observe_read", args);
  expect(JSON.parse(r.content[0]!.text!).words[0].text).toBe("Gold");
  const { id, ...sent } = args;
  expect(seen[0]).toMatchObject({ t: "observe.read", session: id, ...sent });
  const old = await call(client, "observe_read", args);
  expect(old.content[0]!.text).toContain("older than 0.9.0");
  const older = await call(client, "observe_read", args);
  expect(older.content[0]!.text).toContain("older than 3.23.0");
}, 20_000);

test("a refusal the user fixes is reported plainly", async () => {
  const codes = ["disabled", "unknown_command", "unavailable"];
  let n = 0;
  const { client } = await connect(() => ({
    error: { code: codes[n++]!, message: "refused" },
  }));
  const said = [];
  for (const _ of codes) {
    const r = await call(client, "observe_list");
    expect(r.isError).toBe(true);
    said.push(r.content[0]!.text!);
  }
  expect(said[0]).toContain("Allow observation is off");
  expect(said[1]).toContain("older than 0.5.0");
  expect(said[2]).toContain("older than 3.15.0");
}, 20_000);

test("any other error keeps Remote Control's message", async () => {
  const { client } = await connect(() => ({
    error: {
      code: "handler_error",
      message: "rb.observe.start: An observation is already running",
    },
  }));
  const r = await call(client, "observe_start");
  expect(r.isError).toBe(true);
  expect(r.content[0]!.text).toContain("An observation is already running");
}, 20_000);

test("observeRefusal answers only the codes the user fixes", () => {
  expect(observeRefusal(new ServerError("disabled", "x"))).toContain(
    "Allow observation",
  );
  expect(observeRefusal(new ServerError("handler_error", "x"))).toBeNull();
  expect(observeRefusal(new Error("disabled"))).toBeNull();
});
