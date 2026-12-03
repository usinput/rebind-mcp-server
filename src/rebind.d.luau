-- Rebind SDK type definitions for the Luau language server: autocomplete,
-- hover docs and type checking for every SDK function.
-- Reference this file in your .luaurc: { "languageMode": "strict", "paths": ["types"] }

-- handle types

export type TaskHandle = {
  stop: (self: TaskHandle) -> (),
  is_running: (self: TaskHandle) -> boolean,
}

export type TimerHandle = {
  stop: (self: TimerHandle) -> (),
  pause: (self: TimerHandle) -> (),
  resume: (self: TimerHandle) -> (),
  is_running: (self: TimerHandle) -> boolean,
}

export type MacroHandle = {
  stop: (self: MacroHandle) -> (),
  pause: (self: MacroHandle) -> (),
  resume: (self: MacroHandle) -> (),
  is_playing: (self: MacroHandle) -> boolean,
  get_progress: (self: MacroHandle) -> number,
  -- coroutine-only: waits until the macro finishes
  wait: (self: MacroHandle) -> (),
}

export type BindHandle = {
  unbind: (self: BindHandle) -> (),
  stop: (self: BindHandle) -> (),
  disable: (self: BindHandle) -> (),
  enable: (self: BindHandle) -> (),
  enabled: boolean,
}

-- returned by rb.on; stop removes the handler
export type EventHandle = {
  stop: (self: EventHandle) -> (),
}

export type ServerHandle = {
  port: number,
  stop: (self: ServerHandle) -> (),
}

-- UDP: socket handle returned by rb.net.udp_listen. send_to sends from the bound
-- address and returns false when the send fails or the socket is stopped.
export type UdpHandle = {
  port: number,
  send_to: (self: UdpHandle, ip: string, port: number, bytes: string) -> boolean,
  stop: (self: UdpHandle) -> (),
}

-- WebSocket: server-side per-connection handle passed to on_connect/on_message/on_close.
-- `id` is a monotonic identifier unique to this connection.
export type WsClient = {
  id: number,
  send: (self: WsClient, text: string) -> (),
  send_binary: (self: WsClient, bytes: string) -> (),
  close: (self: WsClient) -> (),
}

-- WebSocket: server handle returned by rb.net.ws_listen.
export type WsServerHandle = {
  port: number,
  broadcast: (self: WsServerHandle, text: string) -> (),
  broadcast_binary: (self: WsServerHandle, bytes: string) -> (),
  client_count: (self: WsServerHandle) -> number,
  stop: (self: WsServerHandle) -> (),
}

-- WebSocket: outbound-connection handle returned by rb.net.ws_connect.
export type WsConnectHandle = {
  send: (self: WsConnectHandle, text: string) -> (),
  send_binary: (self: WsConnectHandle, bytes: string) -> (),
  close: (self: WsConnectHandle) -> (),
}

-- WebSocket: server event-handler table passed to rb.net.ws_listen.
-- All fields are optional; handlers that are absent are never called.
export type WsListenHandlers = {
  on_connect: ((client: WsClient) -> ())?,
  on_message: ((client: WsClient, payload: string, is_binary: boolean) -> ())?,
  on_close: ((client: WsClient) -> ())?,
}

-- WebSocket: client event-handler table passed to rb.net.ws_connect.
export type WsConnectHandlers = {
  on_open: (() -> ())?,
  on_message: ((payload: string, is_binary: boolean) -> ())?,
  on_close: (() -> ())?,
}

export type PipeHandle = {
  name: string,
  size: number,
  capacity: number,
  read: (self: PipeHandle) -> string?,
  write: (self: PipeHandle, data: string) -> (),
  close: (self: PipeHandle) -> (),
}

export type SoundHandle = {
  stop: (self: SoundHandle) -> (),
  pause: (self: SoundHandle) -> (),
  resume: (self: SoundHandle) -> (),
  is_playing: (self: SoundHandle) -> boolean,
  set_volume: (self: SoundHandle, vol: number) -> (),
  get_volume: (self: SoundHandle) -> number,
}

-- data types

export type WindowInfo = {
  title: string,
  process: string,
  x: number,
  y: number,
  width: number,
  height: number,
}

export type WindowEntry = {
  handle: number,
  title: string,
  process: string,
  x: number,
  y: number,
  width: number,
  height: number,
}

export type WindowPos = {
  x: number,
  y: number,
  width: number,
  height: number,
}

-- the input device a key, button, move or scroll came from. hooks get nil
-- where the source cannot tell devices apart (Windows and macOS software mode)
export type InputDevice = {
  id: string,
  name: string,
  nickname: string?,
  kind: "keyboard" | "mouse" | "gamepad" | "joystick" | "other",
  vid: string,
  pid: string,
  source: "vm",
  exact: boolean,
}

export type MousePos = {
  x: number,
  y: number,
}

export type ModifierState = {
  ctrl: boolean,
  shift: boolean,
  alt: boolean,
  win: boolean,
}

-- `body` holds the response bytes exactly, binary included (since 3.18.0).
-- header names are lowercase: resp.headers["content-type"]. A header the
-- server sent more than once keeps its last value.
export type HttpResponse = {
  status: number,
  body: string,
  headers: { [string]: string },
}

-- `body` may contain arbitrary bytes (Luau strings are byte strings).
export type HttpRequest = {
  method: string,
  path: string,
  body: string,
  headers: { [string]: string },
}

-- `body` may contain arbitrary bytes; set a Content-Type header for binary.
export type HttpResponseSpec = {
  status: number?,
  body: string?,
  headers: { [string]: string }?,
}

export type HttpRequestOptions = {
  method: string,
  url: string,
  body: string?,
  headers: { [string]: string }?,
  timeout: number?,
}

export type ExecOptions = {
  -- milliseconds; default 5000. The process is killed on expiry and rb.system.exec errors.
  timeout: number?,
  -- working directory for the command; default: the host process's cwd.
  cwd: string?,
}

export type ExecResult = {
  exit: number,
  stdout: string,
  stderr: string,
}

-- a joypad state; every field is optional and defaults to neutral. buttons
-- lists pressed buttons 1-32, hat is 0 (up) to 7 clockwise (nil = centered),
-- x/y/z/rz are -1..1 (0 = center), slider and dial are 0..1.
export type JoypadState = {
  buttons: { number }?,
  hat: number?,
  x: number?,
  y: number?,
  z: number?,
  rz: number?,
  slider: number?,
  dial: number?,
}

export type ProcessEntry = {
  pid: number,
  name: string,
}

export type PixelMatch = {
  x: number,
  y: number,
}

export type MonitorEntry = {
  index: number,
  x: number,
  y: number,
  width: number,
  height: number,
  primary: boolean,
}

export type CaptureOptions = {
  -- 1-based display index; default: the display under the cursor.
  display: number?,
  -- display-local logical coords; default: the whole display.
  region: { x: number, y: number, w: number, h: number }?,
  -- downscale so the long edge is at most this; default and 0: native.
  max_edge: number?,
}

export type CaptureResult = {
  image: string, -- base64 PNG
  width: number,
  height: number,
  display: MonitorEntry,
  cursor: { x: number, y: number },
}

export type FindImageOptions = {
  display: number?,
  region: { x: number, y: number, w: number, h: number }?,
  -- 0.0 exact .. 1.0, per-channel fraction of 255 (same scale as rb.screen.search_color).
  tolerance: number?,
  -- ratios to resample the needle by before scanning, tried in order; default { 1 }.
  scales: { number }?,
}

export type ImageMatch = {
  x: number,
  y: number,
  width: number,
  height: number,
}

-- one control from the accessibility tree. role is the platform's own string
-- ("AXButton", "Button"); id is the subrole on macOS and the AutomationId on
-- Windows, "" when the control has none. the rectangle is in logical screen
-- pixels.
export type ScreenElement = {
  name: string,
  role: string,
  id: string,
  x: number,
  y: number,
  width: number,
  height: number,
  -- only with query.hit_test: true when the system does not report this
  -- element at its own center. usually another window covers it; a hit-test
  -- that failed reads the same.
  covered: boolean?,
}

-- name matches any part of an element's name, ignoring case; with exact, the
-- whole name, case and all. id matches the whole id. hit_test asks the system
-- what is at each match's center and sets covered on it.
export type ElementQuery = {
  name: string?,
  exact: boolean?,
  id: string?,
  hit_test: boolean?,
}

-- text reading, from Rebind 3.22.5 (min_sdk=3.22.5). The text is read on this
-- computer; nothing is sent anywhere.
export type ReadOptions = {
  -- the area to read: a window by title, a rectangle in screen coordinates,
  -- or a display by its rb.screen.list() index. Pass at most one. Default: the
  -- display under the cursor (the target window under screen:target).
  window: string?,
  region: { x: number, y: number, w: number, h: number }?,
  display: number?,
  -- false reads the whole area as one line of text, with no search for where
  -- the text is. Use it for a single letter or a short number in a tight box.
  -- Word positions are then estimates, and a lone word's box is the area.
  detect: boolean?,
  -- enlarge the area 2, 3 or 4 times before reading; default 1. A large area
  -- is enlarged less.
  scale: number?,
  -- drop words scoring below this, 0 to 1; default 0.5.
  min_confidence: number?,
}

-- one word, in screen coordinates. cx, cy is its centre, ready for rb.hid.move_to.
-- line numbers the row it sits on, from 1, top to bottom.
export type TextWord = {
  text: string,
  x: number,
  y: number,
  w: number,
  h: number,
  cx: number,
  cy: number,
  confidence: number,
  line: number,
}

export type FindTextOptions = {
  -- match the whole word or words instead of any part
  exact: boolean?,
  -- treat the text as a Luau pattern for one word; case then matters
  pattern: boolean?,
  -- only rows below this word
  below: TextWord?,
}

-- what rb.screen.read returns
export type TextPage = {
  -- every word read, in reading order
  words: { TextWord },
  -- how long the read took
  ms: number,
  -- first match, or nil. Case is ignored; several words match across one row.
  find: (self: TextPage, text: string, options: FindTextOptions?) -> TextWord?,
  find_all: (self: TextPage, text: string, options: FindTextOptions?) -> { TextWord },
  -- the words after this one on its row, left to right
  right_of: (self: TextPage, word: TextWord) -> { TextWord },
  -- the words as text, one row per line; region keeps words centred inside it
  text: (self: TextPage, options: { region: { x: number, y: number, w: number, h: number }? }?) -> string,
  -- the number after a label on its row: "Gold: 1,802" gives 1802
  number_after: (self: TextPage, label: string) -> number?,
}

-- ReadOptions and FindTextOptions together; wait_text also takes timeout
export type FindTextCallOptions = ReadOptions & FindTextOptions & { timeout: number? }

export type AppInfo = {
  name: string,
  pid: number,
}

export type PlayOptions = {
  volume: number?,
  loop: boolean?,
}

export type DialogMessageOptions = {
  title: string?,
  level: string?,
}

export type DialogFileFilter = {
  name: string,
  extensions: { string },
}

export type DialogFileOptions = {
  title: string?,
  location: string?,
  filters: { DialogFileFilter }?,
}

export type RegexMatch = {
  match: string,
  captures: { string },
  start: number,
  finish: number,
}

-- macro action types

export type MacroMoveAction = {
  x: number,
  y: number,
  delay: number,
}

-- recorded macros write holdMs; hold_ms is the same field
export type MacroExplicitAction = {
  action: string,
  code: string?,
  dx: number?,
  dy: number?,
  x: number?,
  y: number?,
  text: string?,
  amount: number?,
  holdMs: number?,
  hold_ms: number?,
  delay: number,
}

export type MacroAction = MacroMoveAction | MacroExplicitAction

-- options for rb.math.humanize. profile: a 1 kHz recording whose first 256 ms
-- of unbroken mouse movement set the Renderer's starting state (default: the
-- bundled ABCurves sample).
-- seed: a whole number; the same profile and seed repeat on one platform.
export type HumanizeOptions = {
  profile: { MacroAction }?,
  seed: number?,
}

-- options for rb.math.glide. seed: a whole number that picks the recorded
-- speed profiles; the same seed repeats.
export type GlideOptions = {
  seed: number?,
}

-- ui widget option types

export type WidgetOpts = {
  label: string?,
  tooltip: string?,
  group: string?,
  tab: string?,
  show_if: string?,
  -- false hides it from surfaces other than the Options tab, which still
  -- shows it. No surface in this release reads it
  phone: boolean?,
}

export type ToggleOpts = WidgetOpts

export type SliderOpts = WidgetOpts & {
  min: number?,
  max: number?,
  step: number?,
  suffix: string?,
}

-- a keybind setting holds a key name or a chord ("LAlt+1"), or
-- "<key>@<device id>" once the user restricts it to the device that pressed it; rb.bind,
-- rb.bind.toggle and rb.bind.remap read the suffix as their device filter. A default is a plain key.
export type KeybindOpts = WidgetOpts

export type SelectOpts = WidgetOpts

export type TextOpts = WidgetOpts & {
  placeholder: string?,
  max_length: number?,
}

export type ColorOpts = WidgetOpts

export type ListOpts = WidgetOpts & {
  placeholder: string?,
  max_length: number?,
}

-- a button's declared look and its handlers; from Rebind 3.19.0. A handler
-- runs as a coroutine, like rb.run, so it may sleep and wait.
export type ButtonOpts = WidgetOpts & {
  -- kept in the schema; not drawn
  icon: string?,
  -- a path by the script's file rules ("live.png", "@data/live.png") to a
  -- file a surface that draws buttons may show: a png, jpg, jpeg, webp, gif
  -- or svg file of at most 512 KiB. Anything else gives no image, and a
  -- script with no file has none. No part of this release draws it
  image: string?,
  color: string?,
  on_press: (() -> ())?,
  on_double: (() -> ())?,
  on_long: (() -> ())?,
  -- run when the button is held down and when it is let go; on_up runs
  -- after on_down returns. A button is held or tapped: declaring on_down or
  -- on_up beside on_press, on_double or on_long is an error. No part of
  -- this release sends a down or an up
  on_down: (() -> ())?,
  on_up: (() -> ())?,
}

-- a line in the Options tab, from Rebind 3.22.3. It goes in rb.ui.schema
-- without a key, as a list item: rb.ui.schema({ a = ..., rb.ui.divider(), b = ... }),
-- placed in the order rb.ui.divider is called. It is not a setting. Its id is
-- "divider:<n>", n counting the script's dividers in order; keys starting with
-- "divider:" are reserved. Phones are not sent it
export type DividerOpts = {
  group: string?,
  tab: string?,
  show_if: string?,
}

-- what a script assigns to a button to change its look while it runs:
-- cfg.live = { text = "LIVE", active = true }. cfg.live = nil puts the
-- declared look back.
export type ButtonLook = {
  text: string?,
  icon: string?,
  -- replaces the declared image, by the same rules
  image: string?,
  color: string?,
  active: boolean?,
  -- a reason (a string that is not empty), or true, marks the button
  -- unusable for now. No part of this release reads it
  disabled: (string | boolean)?,
}

export type RecordOpts = {
  ignore_mouse: boolean?,
  ignore_keyboard: boolean?,
}

-- ui proxy: returned by rb.ui.schema, supports dynamic field access
-- cfg.key reads the current value, cfg.key = value writes it
export type UiProxy = { [string]: any }

-- runtime identity table
export type RebindInfo = {
  min_sdk: string,
  tick_rate: number,
  version: string,
  name: string,
  runtime_uuid: string,
  instance: string,
  -- host operating system: "windows" | "macos"
  platform: string,
}

-- options of the rb calls that take one options table

export type RbHttpOptions = {
  headers: { [string]: string }?,
  timeout: number?,
}

export type RbPlayOptions = {
  -- playback speed multiplier
  speed: number?,
  -- "parallel" (default, plays alongside running macros) | "replace"
  -- (stops all running macros first)
  mode: string?,
}

export type RbExecDetachedOptions = {
  args: { string }?,
  cwd: string?,
}

-- fields left out keep their current value
export type RbWindowRect = {
  x: number?,
  y: number?,
  width: number?,
  height: number?,
}

export type RbBindOptions = {
  -- false lets the key through to the system; default: the key is taken
  swallow: boolean?,
  -- checked on each press; false skips the bind for that press
  when: ((device: InputDevice?) -> boolean)?,
  -- runs when the key is released
  release: ((device: InputDevice?) -> ())?,
  -- nickname or id: the bind answers only to that device; replaces a pin in
  -- the key ("<key>@<device id>", saved by a keybind setting)
  device: string?,
}

-- rb.ai and rb.phone are Rebind Pro (a 7-day trial starts on first use).
-- Each rb.ai call waits for the model, so call it inside rb.run; its cost
-- counts against the monthly AI allowance. A script that declares
-- permissions needs ai, or ai:decide, ai:find or ai:read. A window option
-- names a window by title (or app name on macOS); the call reads the screen
-- pixels inside that window's rectangle, through the screen: permission.

export type AiDecideOptions = {
  choices: { string },
  -- what the script already knows, as text or a table (sent as JSON), so the
  -- question holds only the rule. Alone it sends no screenshot. Since 3.22.0.
  state: any?,
  -- what a choice means, by choice. Since 3.22.0.
  descriptions: { [string]: string }?,
  -- send the display under the cursor (the target window under screen:target)
  screen: boolean?,
  -- send this window instead
  window: string?,
  -- send only this rectangle of the screen. Since 3.22.0.
  region: AiRegion?,
  -- with screen or window: send only around this point
  at: AiPoint?,
}

-- screen coordinates
export type AiRegion = {
  x: number,
  y: number,
  w: number,
  h: number,
}

-- what the model was charged for and how long it took
export type AiUsage = {
  input_tokens: number?,
  -- what the call counted against the AI allowance
  cost_usd: number,
  request_id: string?,
  upstream_ms: number,
  model: string?,
}

-- the whole answer of rb.ai.decide
export type AiDetail = {
  -- each choice's probability
  probabilities: { [string]: number }?,
  -- nil when the provider reported no cost
  usage: AiUsage?,
  -- milliseconds the call took from this computer
  ms: number,
}

-- a description that is one name in straight double quotes and at most a
-- kind word, '"Continue"' or 'the "Continue" button', is first looked up in
-- the accessibility tree of the front window (or the window option): one
-- exact, uncovered control answers with no picture and no allowance used.
-- the kind words are a fixed English list (button, link, checkbox, radio
-- button, tab, menu, menu item, item, field, text field, input, dropdown,
-- popup, combo box). any other wording ('the field under "Username"')
-- takes the picture.
export type AiFindOptions = {
  -- look in this window; default: the display under the cursor
  window: string?,
  -- look only around this point (screen coordinates, such as an earlier
  -- rb.ai.find's): a second look that places a small target exactly. with
  -- at, find always takes the picture.
  at: AiPoint?,
}

export type AiReadOptions = {
  window: string?,
  -- read only around this point (screen coordinates, such as rb.ai.find's)
  at: AiPoint?,
}

-- screen coordinates, for rb.hid.move_to
export type AiPoint = {
  x: number,
  y: number,
}

export type RbAi = {
  -- picks one of opts.choices; returns it, the model's confidence (0 to 1)
  -- and, since 3.22.0, the whole answer
  decide: (question: string, opts: AiDecideOptions) -> (string, number, AiDetail),
  -- the centre of what is described, or nil when it is not visible
  find: (what: string, opts: AiFindOptions?) -> AiPoint?,
  -- the text described, as it appears on screen
  read: (what: string, opts: AiReadOptions?) -> string,
}

export type PhoneResult = {
  delivered: boolean,
  reason: string?,
}

export type RbPhone = {
  -- no phone app yet: returns { delivered = false, reason = "no phone connected" }
  notify: (text: string, title: string?) -> PhoneResult,
}

-- a colour is "#rrggbb" or "#rrggbbaa"; in widget text it may also be a theme
-- role: "text", "dim", "faint", "accent", "positive", "warning" or "danger"
export type OverlaySpan = string | { any }

-- a string (a newline starts a line) or one line of spans
export type OverlayText = string | { OverlaySpan }

-- one draw operation in a surface, in logical units from its top-left corner
export type OverlayOp = {
  kind: "rect" | "text" | "image",
  x: number?,
  y: number?,
  -- rect and image; an image defaults to its size in pixels
  w: number?,
  h: number?,
  fill: string?,
  border: string?,
  border_width: number?,
  radius: number?,
  -- true (50% black), false, or the shadow's opacity from 0 to 1
  shadow: (boolean | number)?,
  -- text: one line, as text plus color and bold, or as spans
  text: string?,
  spans: { OverlaySpan }?,
  color: string?,
  bold: boolean?,
  size: number?,
  -- image (3.14.0): the bytes of a PNG file, such as
  -- rb.file.read_bytes("icon.png")
  png: string?,
}

-- where a surface goes: x and y in rb.screen coordinates, or an anchor
-- ("top-left", "top", "top-right", "left", "center", "right", "bottom-left",
-- "bottom", "bottom-right") on a display ("active": the foreground window's
-- monitor, "primary", "mouse"), moved offset_x and offset_y inward
export type OverlayPlacement = {
  x: number?,
  y: number?,
  anchor: string?,
  display: ("active" | "primary" | "mouse")?,
  offset_x: number?,
  offset_y: number?,
}

export type OverlaySurfaceOptions = OverlayPlacement & {
  width: number,
  height: number,
  opacity: number?,
  -- true shows the surface in screenshots and recordings (3.14.0)
  capturable: boolean?,
  ops: { OverlayOp }?,
}

export type OverlaySurface = {
  -- merges fields into the surface; x/y and anchor/display replace each other
  set: (self: OverlaySurface, fields: { [string]: any }) -> OverlaySurface,
  draw: (self: OverlaySurface, ops: { OverlayOp }) -> OverlaySurface,
  remove: (self: OverlaySurface) -> (),
}

-- shared by the widgets; theme is a name from rb.overlay.themes or a table
-- of the same roles
export type OverlayWidgetOptions = OverlayPlacement & {
  theme: (string | { [string]: any })?,
  size: number?,
  -- true shows the widget in screenshots and recordings (3.14.0)
  capturable: boolean?,
}

export type OverlayToastOptions = OverlayWidgetOptions & {
  title: string?,
  meta: string?,
  -- ms on screen (default 4000)
  duration: number?,
  -- ms to wait for hidden overlays to show before giving up (default 60000)
  expires: number?,
  max_width: number?,
}

export type OverlayToast = {
  close: () -> (),
}

export type OverlayMenuItem = string | {
  label: string,
  hint: string?,
  action: ((index: number, item: any) -> ())?,
}

export type OverlayMenuOptions = OverlayWidgetOptions & {
  title: string?,
  subtitle: string?,
  width: number?,
  keep_open: boolean?,
  on_select: ((index: number, item: any) -> ())?,
  on_close: (() -> ())?,
}

export type OverlayMenu = {
  selected: number,
  select: (index: number) -> (),
  close: () -> (),
}

export type OverlayPromptOptions = OverlayWidgetOptions & {
  title: string?,
  -- the text to start with
  value: string?,
  -- shown faint while the field is empty
  placeholder: string?,
  -- characters, 1 to 1024 (default 128; above 256 needs min_sdk=3.22.5)
  max_length: number?,
  width: number?,
  on_submit: ((text: string) -> ())?,
  on_cancel: (() -> ())?,
  on_close: (() -> ())?,
}

export type OverlayPrompt = {
  text: string,
  set: (text: string) -> (),
  close: () -> (),
}

export type OverlayStatus = {
  set: (text: OverlayText) -> OverlayStatus,
  remove: () -> (),
}

export type OverlayProgressOptions = OverlayWidgetOptions & {
  -- logical units (default 320)
  width: number?,
}

export type OverlayProgress = {
  set: (fraction: number?, label: string?) -> OverlayProgress,
  remove: () -> (),
}

export type RbOverlay = {
  -- a surface you draw yourself; at most 16 per script covering at most
  -- 2,000,000 square units together, removed when the script stops
  surface: (options: OverlaySurfaceOptions) -> OverlaySurface,
  -- width and height of one line of text in the bundled monospace face
  measure: (text: string, size: number?, bold: boolean?) -> (number, number),
  -- false only when the OS is known to hide overlays (Windows: an exclusive
  -- full-screen Direct3D game; macOS: the overlays on screen covered for 2
  -- seconds, so with none on screen it is true)
  visible: () -> boolean,
  -- removes every surface of this script
  clear: () -> (),
  -- "rebind", "rebind-light", "catppuccin", "tokyo-night", "contrast"
  themes: { [string]: { [string]: any } },
  -- a timed notification; toasts at one anchor stack, and one asked for while
  -- overlays are hidden waits until they show or it expires. A waiting toast
  -- that then cannot show is dropped with a warning in the script's log.
  toast: (text: OverlayText, options: OverlayToastOptions?) -> OverlayToast,
  -- a keyboard menu: while open it takes Up, Down, Enter, Escape and 1 to 9 and
  -- swallows them. A pick closes it (unless keep_open), then runs the item's
  -- action and on_select. Losing focus or the OS hiding overlays also closes
  -- it; on_close runs for every close except rb.overlay.clear() and stopping.
  -- nil and a reason when overlays are hidden, the script is unfocused, or a
  -- menu or prompt is already open, in this script or another.
  menu: (items: { OverlayMenuItem }, options: OverlayMenuOptions?) -> (OverlayMenu?, string?),
  -- (3.15.0) a one-line text field typed through swallowing binds, so it needs no focus.
  -- Enter closes it and runs on_submit(text); Escape, close(), losing focus or
  -- the OS hiding overlays close it and run on_cancel; on_close then runs for
  -- either. Each key types its US-layout character, Shift picks the shifted
  -- one, Backspace deletes, Ctrl+V (Cmd+V on macOS) pastes (a script that
  -- declares permissions needs clipboard:read). Ctrl, Alt and Win chords reach
  -- the app. Holding a key acts once. It holds the same keyboard
  -- as menu, so it returns the same reasons as menu.
  prompt: (label: string, options: OverlayPromptOptions?) -> (OverlayPrompt?, string?),
  -- a one-line strip that stays until removed
  status: (text: OverlayText, options: OverlayWidgetOptions?) -> OverlayStatus,
  -- a labelled bar, fraction 0 to 1
  progress: (label: string, fraction: number?, options: OverlayProgressOptions?) -> OverlayProgress,
}

-- rb.observe (3.15.0) records what the user does, as `rebind observe` does:
-- every key and button with its hold time, mouse movement, the active window
-- and screenshots, in a session folder the script reads back. From 3.23.0
-- (observation format 3) it also logs what Rebind itself sends, as `out`
-- lines with their own screenshots, and the names and positions of the front
-- window's controls, as `elements` lines. It needs the
-- observe permission, which a script holds only when it declares it, with
-- min_sdk=3.15.0 or later. A script marks and stops only the session it
-- started, and renames or deletes only recordings a script made under its
-- name (owner_kind "script"); it reads every recording.
-- start, stop, list, events, frame, read, rename and delete wait for an
-- answer, so call them inside rb.run; mark and status answer at once.

export type ObserveStartOptions = {
  -- 1 to 14400 (default 120)
  seconds: number?,
  -- a keyboard key that ends the session early, such as "F8"
  stop_key: string?,
  -- what the recording is for, up to 500 characters
  goal: string?,
  -- ms between idle screenshots, 0 to 30000; 0 turns them off (default 1000)
  frame_ms: number?,
  -- the long edge of screenshots, 256 to 2048 pixels (default 1024)
  frame_edge: number?,
}

export type ObserveStatus = {
  id: string,
  -- the session folder, holding metadata.json, events.jsonl and images/
  dir: string,
  elapsed_ms: number,
  seconds: number,
  -- the user's input lines
  events: number,
  -- out lines: what Rebind itself sent (3.23.0)
  outputs: number,
  frames: number,
  crops: number,
  marks: number,
  drops: number,
  bytes: number,
  -- the script's name, or the app or CLI that started it
  owner: string,
  -- "script" for a session rb.observe started, "client" for the app or CLI
  owner_kind: string,
  goal: string?,
  -- why no screenshots are taken, when they are not
  frames_off: string?,
  -- the key that ends it, when one was set and Rebind sees keys (3.21.0)
  stop_key: string?,
  -- why it ended, once it has
  reason: string?,
}

export type ObserveSummary = {
  id: string,
  name: string?,
  goal: string?,
  owner: string,
  -- "script" or "client", as on ObserveStatus
  owner_kind: string,
  -- epoch ms
  started_at: number,
  ended_at: number?,
  seconds: number,
  events: number,
  -- out lines: what Rebind itself sent (3.23.0); 0 for an older recording
  outputs: number,
  frames: number,
  crops: number,
  marks: number,
  drops: number,
  dropped_marks: number,
  bytes: number,
  frames_off: string?,
  reason: string?,
  -- true while it records
  running: boolean?,
}

export type ObserveEvents = {
  -- events.jsonl lines, each a table with seq, t and kind
  lines: { { [string]: any } },
  -- the seq to ask for next
  next: number,
}

export type ObserveImage = {
  mime: string,
  width: number,
  height: number,
  -- the PNG, base64
  data: string,
}

export type ObserveReadOptions = {
  -- the part to read, in screen coordinates; the whole image when absent.
  -- For an elements file, keeps the controls inside it
  region: { x: number, y: number, w: number, h: number }?,
  -- screen points to return the color at, up to 64
  points: { { x: number, y: number } }?,
  -- words scoring below this are left out, 0 to 1 (default 0.5)
  min_confidence: number?,
  -- false reads the part as one line of text (default true)
  detect: boolean?,
  -- enlarge the part 1 to 4 times before reading (default 1)
  scale: number?,
  -- the seq of the frame or crop line to place the image by. An image equal
  -- to an earlier one shares its file, wherever on screen it was taken; the
  -- first line naming the file is used when absent
  seq: number?,
}

export type ObserveRead = {
  -- an image: words at or above min_confidence in screen coordinates, in
  -- reading order, as rb.screen.read returns them
  words: { TextWord }?,
  -- an image: the color at each point as "rrggbb", nil for a point outside
  colors: { { x: number, y: number, px: string? } }?,
  -- an image: false when it was stored scaled down, so its colors are
  -- resampled. Window images on action frames and click crops are exact
  exact: boolean?,
  -- an image: true when the words came from an earlier read of the same
  -- file, region, scale and detect
  cached: boolean?,
  -- an image: the line it was placed by, and the screen rectangle it shows
  seq: number?,
  rect: { x: number, y: number, w: number, h: number }?,
  ms: number?,
  -- an elements file: the front window's controls
  elements: { { name: string, role: string, id: string, x: number, y: number, width: number, height: number } }?,
  -- an elements file: "truncated" when the list was cut short
  status: string?,
}

export type RbObserve = {
  -- starts a session this script owns; one session runs at a time
  start: (options: ObserveStartOptions?) -> ObserveStatus,
  -- ends the session this script started; its final counts and reason
  stop: () -> ObserveStatus,
  -- a note in this script's running session: label up to 200 characters,
  -- data up to 8 KB as JSON and 32 tables deep. false when this script has
  -- no session running or the note could not be queued
  mark: (kind: "mark" | "success" | "failure" | "ai" | "own", label: string?, data: any?) -> boolean,
  -- the running session, whoever started it, or nil
  status: () -> ObserveStatus?,
  -- every recording, newest first
  list: () -> { ObserveSummary },
  -- lines from from_seq through to_seq, stopping before max_bytes of them
  -- (default 262144, at most 4194304) but returning at least one
  events: (id: string, from_seq: number?, to_seq: number?, max_bytes: number?) -> ObserveEvents,
  -- a file an event line names, such as "images/000001250-frame.png",
  -- "images/000001250-patch-000000750.png" (returned as the full screenshot
  -- it stands for), "images/000001250-window.png" or
  -- "images/000001250-crop-41.png", scaled down to max_edge
  frame: (id: string, file: string, max_edge: number?) -> ObserveImage,
  -- a recorded file as data, with no picture (3.23.0, min_sdk=3.23.0): the
  -- words and colors of an image a frame or crop line names, read on this
  -- computer the first time and kept, or the controls of the
  -- "elements/000001250.json" an elements line names. Not bound by frame's
  -- reply size
  read: (id: string, file: string, options: ObserveReadOptions?) -> ObserveRead,
  -- names a finished recording; "" clears the name
  rename: (id: string, name: string) -> ObserveSummary,
  -- removes a finished recording's folder; returns its id
  delete: (id: string) -> string,
}

-- events for rb.on, with the arguments each
-- handler receives. For down, up, scroll and axis, a handler that returns
-- false swallows the input; for move only with mouse_block=true.
export type Event =
  | "start" -- ()
  | "stop" -- ()
  | "focus" -- (window: WindowInfo)
  | "blur" -- (window: WindowInfo)
  | "tick" -- (dt_ms: number)
  | "error" -- (message: string) never dispatched
  | "reload" -- () never dispatched
  | "down" -- (key: string, device: InputDevice?)
  | "up" -- (key: string, duration_ms: number, device: InputDevice?)
  | "move" -- (dx: number, dy: number, device: InputDevice?) hardware mode only
  | "scroll" -- (delta: number, device: InputDevice?)
  | "scroll_h" -- (delta: number) never dispatched
  | "axis" -- (axis: string, value: number, device: InputDevice?) hardware mode only
  | "input_down" -- (key: string, device: InputDevice?)
  | "input_up" -- (key: string, duration_ms: number, device: InputDevice?)
  | "input_move" -- (dx: number, dy: number, device: InputDevice?)
  | "input_scroll" -- (delta: number, device: InputDevice?)

-- valid key names for input events and binds:
--
-- letters:     A-Z
-- numbers:     0-9
-- function:    F1-F12
-- mouse:       Mouse1 (left), Mouse2 (right), Mouse3 (middle), Mouse4, Mouse5
-- wheel:       WheelUp, WheelDown (bind triggers only: one press and release per wheel step)
-- modifiers:   LCtrl, RCtrl, LShift, RShift, LAlt, RAlt, LWin, RWin
-- navigation:  Up, Down, Left, Right, Home, End, PageUp, PageDown, Insert, Delete
-- editing:     Backspace, Tab, Enter, Space, Escape
-- punctuation: Minus, Equal, LeftBrace, RightBrace, Backslash, Semicolon,
--              Apostrophe, Grave, Comma, Period, Slash
-- locks:       CapsLock, ScrollLock, NumLock
-- system:      PrintScreen, Pause
-- numpad:      Kp0-Kp9, KpPlus, KpMinus, KpMultiply, KpDivide, KpEnter, KpDot
--
-- delivered as input only in hardware mode:
-- function:    F13-F24
-- system:      Menu
-- media:       MediaNext, MediaPrev, MediaStop, MediaPlay, VolumeUp, VolumeDown, VolumeMute
--
-- game controllers, hardware mode only (named by position, Xbox letters):
-- buttons:     PadA (bottom), PadB (right), PadX (left), PadY (top), PadLB,
--              PadRB, PadLT, PadRT, PadView, PadMenu, PadHome, PadLS, PadRS,
--              PadUp, PadDown, PadLeft, PadRight, PadP1-PadP4 (paddles)
-- other pads:  Joy1-Joy32, in the order the controller reports them
-- axes:        LeftX, LeftY, RightX, RightY (-1..1, up and left negative),
--              LT, RT (0..1); the "axis" event and input.axis use these
--
-- HID output and bind chord modifiers only:
-- aliases:     Numpad0-9, NP0-9, NPAdd, NPSubtract, NPMultiply, NPDivide, NPEnter,
--              NPDecimal, Ctrl, Shift, Alt, Win, Meta, Del, PgUp, PgDn, etc.

-- globals

declare function print(...: any): ()
declare function require(module: string): any
-- writes at info level, like print
declare function log(...: any): ()
-- exit and die are rb.script.exit under shorter names
declare function exit(reason: string?): ()
declare function die(reason: string?): ()

-- rb
-- The scripting surface, for scripts that declare min_sdk=3.9.0 or later.
-- Hooks are rb.on(event, fn) and key names passed to rb ignore case.

declare rb: {
  -- runtime identity: script name, versions, platform
  info: RebindInfo,
  -- runs fn as a coroutine, where rb.sleep and other coroutine-only calls work
  run: (fn: () -> ()) -> TaskHandle,
  -- coroutine-only: call inside rb.run
  sleep: (ms: number) -> (),
  after: (ms: number, fn: () -> ()) -> TaskHandle,
  -- wraps fn so it runs on the coroutine scheduler; when auto-spawned the call
  -- returns false instead of fn's results.
  async: (fn: (...any) -> ...any) -> (...any) -> ...any,
  -- adds a handler for an event; handlers run in the order they were added.
  -- returns a handle whose stop removes the handler.
  on: (event: Event, fn: (...any) -> boolean?) -> EventHandle,
  -- rb.bind(key, fn, options) takes the key unless options.swallow is false.
  -- the callback's return value is ignored.
  bind: typeof(setmetatable({} :: {
    toggle: (key: string, ui_id: string) -> BindHandle,
    remap: (from: string, to: string) -> BindHandle,
  }, {} :: {
    __call: (self: any, key: string, fn: ((device: InputDevice?) -> ...any)?, options: RbBindOptions?) -> BindHandle,
  })),
  -- each level takes any number of values, joined like print
  log: {
    info: (...any) -> (),
    warn: (...any) -> (),
    error: (...any) -> (),
    debug: (...any) -> (),
  },
  system: {
    time: () -> number,
    mouse: () -> (number, number),
    screen: () -> (number, number),
    window: () -> WindowInfo,
    -- runs cmd through the shell (sh -c / cmd.exe), output capped at 64KB per
    -- stream. Requires the 'exec' permission. Inside rb.run it runs off the
    -- tick thread; elsewhere it blocks the tick thread and warns once.
    exec: (cmd: string, options: ExecOptions?) -> ExecResult,
    -- fire-and-forget spawn (no shell, argv array); returns the pid.
    exec_detached: (cmd: string, options: RbExecDetachedOptions?) -> number,
    -- types text through the host OS (Unicode aware), never through the HID
    -- transport. raises when the OS refuses the injection.
    type_text: (text: string) -> (),
    -- true keeps the display on and the computer out of idle sleep until
    -- false or the script ends. raises on platforms other than Windows and macOS.
    keep_awake: (on: boolean) -> (),
  },
  hid: {
    -- a key name, Mouse1 to Mouse5, a controller button, usage:N, a lone symbol
    -- such as "*", or a chord joined with +. a name that is none of these raises.
    down: (code: string) -> (),
    up: (code: string) -> (),
    -- coroutine-only (sleeps for hold_ms): call inside rb.run. From a plain
    -- chunk use down and up, or combo.
    press: (code: string, hold_ms: number?) -> (),
    -- fires a chord in one synchronous call (press left to right, release
    -- right to left). modifier tokens accept macOS aliases: "cmd",
    -- "opt"/"option", plus "ctrl"/"shift"/"alt"/"win".
    combo: (code: string) -> (),
    -- instant whole-string insertion; typewriter types one character at a
    -- time and is coroutine-only.
    type: (text: string) -> (),
    typewriter: (text: string, delay_ms: number?) -> (),
    move: (dx: number, dy: number) -> (),
    -- exact in Windows and macOS software mode; on a Rebind Link it moves,
    -- rereads the cursor and corrects until within 2 px (about 150 ms at
    -- most), waiting with sleep in rb.run and blocking elsewhere. With ms
    -- it glides there over ms on a recorded speed profile (rb.math.glide's);
    -- a duration needs rb.run or rb.async.
    move_to: (x: number, y: number, ms: number?) -> (),
    scroll: (amount: number) -> (),
    -- deprecated: the mode is stored but no longer changes move_to
    set_mouse_mode: (mode: string) -> (),
    get_mouse_mode: () -> string,
    -- keyboard HID usage for a key name, or nil (media keys return nil). down,
    -- up, press and combo also accept "usage:N" (decimal or 0x hex, 0x04-0xE7).
    usage: (name: string) -> number?,
    -- sets the whole joypad state (last write wins across scripts). Needs a
    -- Rebind Link whose USB profile has a joypad or the Xbox controller;
    -- raises otherwise. down, up, press and combo also press controller
    -- buttons ("PadA").
    joypad: (state: JoypadState?) -> (),
    -- holds one controller axis (LeftX..RightY -1..1, LT/RT 0..1) until set
    -- again or reset; it wins over a captured controller's value
    axis: (name: string, value: number) -> (),
    -- drops what scripts set, keeping what a captured controller holds; the
    -- relay also does this when a script stops or errors
    joypad_reset: () -> (),
  },
  input: {
    is_down: (code: string) -> boolean,
    -- a controller axis by name, 0 at rest
    axis: (name: string) -> number,
    -- the devices Rebind has identified (3.12.0); empty in software mode
    devices: () -> { InputDevice },
    duration: (code: string) -> number,
    keys: () -> { string },
    mouse_pos: () -> MousePos,
    modifiers: () -> ModifierState,
  },
  ui: {
    schema: (descriptors: { [string | number]: any }) -> UiProxy,
    toggle: (default: boolean, opts: ToggleOpts?) -> any,
    slider: (default: number, opts: SliderOpts?) -> any,
    keybind: (default: string, opts: KeybindOpts?) -> any,
    select: (default: string, choices: { string }, opts: SelectOpts?) -> any,
    text: (default: string, opts: TextOpts?) -> any,
    color: (default: string, opts: ColorOpts?) -> any,
    list: (default: { string }, opts: ListOpts?) -> any,
    button: (label: string, opts: ButtonOpts?) -> any,
    divider: (opts: DividerOpts?) -> any,
    get: (id: string) -> any,
    set: (id: string, value: any) -> (),
    get_all: () -> { [string]: any },
    get_schema: () -> { any },
    notify: (text: string, variant: string?) -> (),
  },
  timer: {
    after: (ms: number, callback: () -> ()) -> TimerHandle,
    every: (ms: number, callback: () -> ()) -> TimerHandle,
    stop_all: () -> (),
  },
  macro: {
    play: (macro: { MacroAction }, options: RbPlayOptions?) -> MacroHandle,
    stop_all: () -> (),
    record: (options: RecordOpts?) -> (),
    finish: () -> { MacroAction },
    -- the saved-macro format: a `macro=true` modeline, then `return` of the
    -- actions. require() of a saved macro returns the actions.
    to_script: (macro: { MacroAction }, name: string) -> string,
    stream: (macro: { MacroAction }) -> (),
    abort: () -> (),
  },
  math: {
    random: (min: number, max: number) -> number,
    gaussian: (mean: number, std_dev: number) -> number,
    scale: (macro: { MacroAction }, x_factor: number, y_factor: number) -> { MacroAction },
    spline: (macro: { MacroAction }, tension: number) -> { MacroAction },
    resample: (macro: { MacroAction }, interval_ms: number) -> { MacroAction },
    time_comp: (macro: { MacroAction }, target_ms: number) -> { MacroAction },
    -- mode: "linear" | anything else = positional curve (default).
    interpolate: (macro: { MacroAction }, interval_ms: number, mode: string?) -> { MacroAction },
    -- integer 1 ms reports in the ABCurves Renderer's texture; apply last, play at speed 1
    humanize: (macro: { MacroAction }, options: HumanizeOptions?) -> { MacroAction },
    -- speed that changes smoothly through every move's end point, never past it
    glide: (macro: { MacroAction }, options: GlideOptions?) -> { MacroAction },
  },
  json: {
    parse: (s: string) -> any,
    stringify: (value: any) -> string,
  },
  process: {
    exists: (name: string) -> number?,
    list: (name: string?) -> { ProcessEntry },
    kill: (pid: number) -> boolean,
  },
  -- a script that declares permissions needs screen or screen:target for pixel
  -- reads and for elements
  screen: {
    pixel_hex: (x: number?, y: number?) -> string,
    -- reads the published frame. regions up to 200k physical pixels answer on
    -- the calling thread; larger ones yield inside rb.run and are refused
    -- outside it.
    search_color: (region: { number }, color: string, tolerance: number?) -> PixelMatch?,
    list: () -> { MonitorEntry },
    -- yields inside rb.run; refused outside a coroutine.
    capture: (options: CaptureOptions?) -> CaptureResult,
    -- needle is a PNG path relative to the script directory. yields inside
    -- rb.run; refused outside a coroutine.
    find_image: (needle: string, options: FindImageOptions?) -> ImageMatch?,
    -- (3.22.5) the words in a window, a region or a display, read on this
    -- computer. yields inside rb.run; refused outside a coroutine.
    read: (options: ReadOptions?) -> TextPage,
    -- (3.22.5) the centre of the first match of text, or nil
    find_text: (text: string, options: FindTextCallOptions?) -> PixelMatch?,
    -- (3.22.5) find_text again until the text shows or timeout ms pass
    -- (default 3000); nil when it never showed
    wait_text: (text: string, options: FindTextCallOptions?) -> PixelMatch?,
    -- usable desktop of the display containing the point (cursor when omitted).
    -- Windows only; raises elsewhere.
    work_area: (x: number?, y: number?) -> WindowPos,
    -- (3.22.5) the accessibility tree's elements that match: the front app's menu
    -- titles and windows plus the Dock on macOS, the taskbar plus the
    -- foreground window on Windows. the second result is nil, or
    -- "not_responding", "timed_out", "truncated" or "busy" when the list may
    -- be short.
    -- yields inside rb.run; refused outside a coroutine.
    elements: (query: ElementQuery?) -> ({ ScreenElement }, string?),
  },
  window: {
    find: (title: string) -> number?,
    list: (title: string?) -> { WindowEntry },
    get_title: (handle: number?) -> string,
    get_class: (handle: number?) -> string,
    get_pos: (handle: number?) -> WindowPos,
    get_pid: (handle: number?) -> number,
    -- raises when the OS refuses focus.
    activate: (handle: number) -> (),
    move: (handle: number?, rect: RbWindowRect?) -> (),
    set_always_on_top: (handle: number, enabled: boolean) -> (),
    set_transparency: (handle: number, alpha: number) -> (),
    set_title: (handle: number, title: string) -> (),
    minimize: (handle: number?) -> (),
    maximize: (handle: number?) -> (),
    restore: (handle: number?) -> (),
    hide: (handle: number?) -> (),
    show: (handle: number?) -> (),
    close: (handle: number?) -> (),
    kill: (handle: number?) -> (),
    is_visible: (handle: number) -> boolean,
    is_active: (handle: number?) -> boolean,
    get_foreground: () -> number?,
    from_point: (x: number, y: number) -> number?,
    -- "minimized" | "maximized" | "normal". Windows only; raises elsewhere.
    get_state: (handle: number?) -> string,
    wait: (title: string, timeout: number?) -> number?,
    wait_active: (title: string, timeout: number?) -> boolean,
    wait_close: (title: string, timeout: number?) -> boolean,
  },
  -- application control. macOS matches app display or bundle names ignoring
  -- case; Windows matches executable names (".exe" optional) and cannot hide.
  -- activate focuses a running app only (it needs Accessibility on macOS)
  -- and raises when the OS refuses focus; start one with
  -- rb.system.exec_detached (permission: exec).
  app: {
    front: () -> AppInfo?,
    is_front: (name: string) -> boolean,
    is_running: (name: string) -> boolean,
    is_hidden: (name: string) -> boolean,
    activate: (name: string) -> (),
    hide: (name: string) -> (),
    quit: (name: string) -> (),
  },
  -- permission: net, or net:<host> for the client calls and ws_connect
  net: {
    get: (url: string, options: RbHttpOptions?) -> HttpResponse,
    post: (url: string, body: string, options: RbHttpOptions?) -> HttpResponse,
    put: (url: string, body: string, options: RbHttpOptions?) -> HttpResponse,
    patch: (url: string, body: string, options: RbHttpOptions?) -> HttpResponse,
    delete: (url: string, options: RbHttpOptions?) -> HttpResponse,
    head: (url: string, options: RbHttpOptions?) -> HttpResponse,
    request: (options: HttpRequestOptions) -> HttpResponse,
    listen: (port: number, handler: (request: HttpRequest) -> HttpResponseSpec | string, options: { host: string? }?) -> ServerHandle,
    -- options.host binds one IP ("127.0.0.1" keeps it on this computer); default all interfaces
    ws_listen: (port: number, handlers: WsListenHandlers, options: { host: string? }?) -> WsServerHandle,
    ws_connect: (url: string, handlers: WsConnectHandlers) -> WsConnectHandle,
    -- binds a UDP socket; handler receives each datagram's raw bytes and sender.
    udp_listen: (bind_ip: string, port: number, handler: (data: string, ip: string, port: number) -> ()) -> UdpHandle,
    -- this computer's IPv4 address on its default route, or nil when there is none.
    local_ip: () -> string?,
  },
  -- permission: exec; Windows only
  pipe: {
    open: (name: string, options: { size: number? }?) -> PipeHandle,
  },
  -- paths are relative to the script directory; absolute paths are rejected.
  -- "@data/..." paths (3.13.0) reach the script's data folder instead, kept
  -- outside the scripts tree across updates and deleted with the script.
  file: {
    read: (path: string) -> string,
    read_bytes: (path: string) -> string,
    write: (path: string, content: string) -> (),
    append: (path: string, content: string) -> (),
    exists: (path: string) -> boolean,
    delete: (path: string) -> boolean,
    -- nil path lists the script's own directory
    list: (path: string?) -> { string },
    mkdir: (path: string) -> boolean,
    -- recursive; raises when the directory does not exist or cannot be removed.
    rmdir: (path: string) -> boolean,
    copy: (src: string, dst: string) -> (),
    move: (src: string, dst: string) -> (),
    read_json: (path: string) -> any,
    write_json: (path: string, value: any) -> (),
    script_dir: () -> string,
    -- absolute path of the script's data folder (3.13.0); raises for a
    -- script with no file
    data_dir: () -> string,
    size: (path: string) -> number,
    time: (path: string) -> number,
    is_dir: (path: string) -> boolean,
    is_file: (path: string) -> boolean,
  },
  audio: {
    beep: () -> (),
    play: (path: string, options: PlayOptions?) -> SoundHandle,
    stop_all: () -> (),
    set_master_volume: (vol: number) -> (),
    get_master_volume: () -> number,
  },
  -- every dialog call is coroutine-only: it yields until the dialog closes
  -- and errors outside rb.run. the pickers return nil on cancel. Windows
  -- only: elsewhere a call raises.
  dialog: {
    message: (text: string, options: DialogMessageOptions?) -> (),
    confirm: (text: string, options: DialogMessageOptions?) -> boolean,
    open_file: (options: DialogFileOptions?) -> string?,
    open_dir: (options: DialogFileOptions?) -> string?,
    save_file: (options: DialogFileOptions?) -> string?,
  },
  -- a script that declares permissions needs clipboard:read for get, clipboard:write for set
  clipboard: {
    get: () -> string?,
    set: (text: string) -> (),
  },
  script: {
    exit: (reason: string?) -> (),
    reload: () -> (),
  },
  regex: {
    is_match: (text: string, pattern: string) -> boolean,
    find: (text: string, pattern: string) -> RegexMatch?,
    find_all: (text: string, pattern: string) -> { RegexMatch },
    replace: (text: string, pattern: string, replacement: string) -> string,
    replace_all: (text: string, pattern: string, replacement: string) -> string,
    split: (text: string, pattern: string) -> { string },
  },
  config: {
    parse_toml: (text: string) -> { [string]: any },
    to_toml: (value: { [string]: any }) -> string,
    read_toml: (path: string) -> { [string]: any },
    write_toml: (path: string, value: { [string]: any }) -> (),
  },
  hash: {
    md5: (data: string) -> string,
    sha1: (data: string) -> string,
    sha256: (data: string) -> string,
    sha512: (data: string) -> string,
    crc32: (data: string) -> number,
    hmac: (algo: string, key: string, data: string) -> string,
  },
  codec: {
    base64: (data: string) -> string,
    base64_decode: (str: string) -> string,
    hex: (data: string) -> string,
    hex_decode: (str: string) -> string,
  },
  env: {
    get: (name: string) -> string?,
    -- Requires the 'exec' permission.
    set: (name: string, value: string) -> (),
    home: () -> string?,
    config: () -> string?,
    data: () -> string?,
    desktop: () -> string?,
    documents: () -> string?,
    downloads: () -> string?,
    appdata: () -> string?,
    temp: () -> string?,
  },
  -- Windows only
  registry: {
    read: (key_path: string, value_name: string) -> string | number,
    write: (key_path: string, type: string, value_name: string, value: any) -> (),
    delete_value: (key_path: string, value_name: string) -> (),
    delete_key: (key_path: string) -> (),
    create_key: (key_path: string) -> (),
  },
  -- Rebind Pro; require("@rebind/pro") returns rb. rb.ai needs min_sdk=3.10.0
  ai: RbAi,
  phone: RbPhone,
  -- drawing on screen over every app, games included (Windows and macOS)
  overlay: RbOverlay,
  -- recording input, Rebind's own output, windows, controls and screenshots
  -- (3.15.0); permission: observe
  observe: RbObserve,
}
