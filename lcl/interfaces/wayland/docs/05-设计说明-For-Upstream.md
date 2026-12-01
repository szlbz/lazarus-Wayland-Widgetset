# Wayland Widgetset — Design Note for Upstream Review

> Author: Wayland Widgetset maintainer 秋风 (QQ: 315795176)
> Date: 2026-12-01
> Scope: `lcl/interfaces/wayland` + the four registration points listed in `适配点与补丁说明.md`
> 中文版答复见 [§9.2](#92-中文版)。

This note exists because the first question any LCL developer asks about this backend is
*"Wayland does not have a widget set of its own — what are you actually adding?"*
The short answer: **a new LCL interface backend (`lpWayland`) whose drawing stack is
CustomDrawn and whose presentation stack is a hand-written Wayland client** — not a new
widget library, and not a binding to an existing one.

---

## 1. Three questions, three answers

| Question | Answer |
|---|---|
| "Wayland has no widget set of its own" | Correct. Wayland is a protocol for surfaces, buffers and input. It ships no controls, no theme engine, no layout. That is precisely why the controls in the screenshot are custom drawn. |
| "Are you making a new widget set that only works with Wayland?" | Yes — a new LCL *widgetset* (in LCL terminology: an interface backend registered through `interfaces.pas`), Linux-only, Wayland-session-only. It sits beside `gtk2`, `gtk3`, `qt5`, `win32`, `cocoa`. |
| "Are the controls in your screen dump custom drawn?" | All of them. Form frame, title bar, buttons, tabs, radio buttons, combo box, edits, menu bar — painted by `TCustomDrawer`/`TCDDrawerCommon` into a memory bitmap. No GTK, Qt or X11 widget participates. |

The rest of this document is the reasoning behind those three answers.

---

## 2. Terminology first: "widgetset" in LCL is a backend, not a toolkit

The word is overloaded, and the confusion in the review thread comes from that.

In LCL, a *widgetset* is the implementation of the `TWSCustom*` interface family plus the
`TWidgetSet` descendant created here:

```pascal
{ lcl/interfaces/interfaces.pas }
case LCLPlatform of
  lpGtk2:      Result := CreateWidgetset(TGtk2WidgetSet);
  lpQt5:       Result := CreateWidgetset(TQt5WidgetSet);
  lpWayland:   Result := CreateWidgetset(TCDWidgetSet);   { new }
  ...
```

So `lpWayland` is a *backend role*, exactly the same role `lpGtk2` plays. It does not
introduce a control library; the controls stay `TButton`, `TEdit`, `TForm` from
`lcl/controls` and `lcl/forms` — the application source does not change by one line.

The difference from every existing backend is *what is underneath*:

| Backend | What actually draws | External GUI dependency |
|---|---|---|
| `gtk2` / `gtk3` | GTK widgets | libgtk-2.0 / libgtk-3.0 |
| `qt5` / `qt6` | Qt widgets | libQt5Widgets / libQt6Widgets |
| `win32` | Win32 GDI | — (OS) |
| `cocoa` | AppKit | — (OS) |
| `customdrawn` (existing) | CustomDrawn drawers | **delegates presentation to X11** |
| **`wayland` (this one)** | CustomDrawn drawers | **none — writes the protocol itself** |

The pre-existing `customdrawn` widgetset already had the drawing half (`TCustomDrawer`,
`TCDDrawerCommon`, the `customdrawnws*` WS implementations). What it did not have was a
presentation path that works on a Wayland session — it uses the X11 unit. This backend
replaces that presentation path.

---

## 3. Layering

Each layer is a normal LCL/CustomDrawn layer except the bottom two, which are new.

```mermaid
flowchart TD
    A["Application code (unchanged)<br/>TForm · TButton · TEdit · TMainMenu"]
    B["LCL widgetset interface<br/>interfaces.pas → CreateWidgetset(TCDWidgetSet)<br/>new platform: lpWayland"]
    C["CustomDrawn drawing stack (shared, unmodified)<br/>customdrawnproc · customdrawncontrols · drawers"]
    D["wayland glue (new)<br/>CSD painting · double buffer · dirty rect · frame pacing"]
    E["protocol layer (new, pure Pascal)<br/>waylandwire · waylandcore · xdg-shell · text-input-v3"]
    F["compositor<br/>mutter · kwin · sway"]

    A -->|"WS* calls (DoPaint, RenderForm)"| B
    B -->|"render request"| C
    C -->|"finished pixels (TLazIntfImage)"| D
    D -->|"wl_shm buffer: attach + damage + commit"| E
    E -->|"AF_UNIX socket"| F
```

The same picture as plain ASCII, for readers without Mermaid:

```
[1] application code            TForm / TButton / TEdit / TMainMenu      (unchanged)
             |
             |  WS* interface calls: DoPaint, RenderForm, RenderChildWinControls
             v
[2] LCL widgetset interface      interfaces.pas -> CreateWidgetset(TCDWidgetSet)
             |                   new platform value: lpWayland
             v
[3] CustomDrawn drawing stack    customdrawnproc.pas      off-screen render, tree walk
    (shared with the other       customdrawncontrols.pas  TCDEdit / TCDComboBox / ...
     CustomDrawn targets,        customdrawn_common.pas   drawer primitives + palette
     not modified)               customdrawnws*.pas       WS implementations
             |
             |  one composited RGBA bitmap per toplevel (client area + CSD + menu bar)
             v
[4] Wayland glue                 customdrawnwsforms_wayland.inc   surface, CSD, buffers
    (lcl/interfaces/wayland)     customdrawnobject_wayland.inc    event loop, input, IME
                                 customdrawnwinapi_wayland.inc    font lookup, invalidate
                                 customdrawn_waylandproc.pas      TWaylandWindowInfo, timerfd
             |
             |  wl_shm buffer, attach / damage_buffer / commit, frame callback
             v
[5] protocol layer               waylandwire.pas    AF_UNIX, 8-byte header, SCM_RIGHTS, memfd
    (pure Pascal, new)           waylandcore.pas    display/registry/compositor/surface/shm/seat
                                 xdgshell.pas       xdg_wm_base/surface/toplevel/positioner/popup
                                 textinputv3.pas    zwp_text_input_v3 (IME)
                                 wldatadevice.pas   clipboard
                                 cursorshape.pas    wp_cursor_shape_v1
                                 xdgdecoration.pas  server-side decorations (bound, not wired)
                                 xdgactivation.pas  focus-stealing tokens
             |
             |  AF_UNIX socket
             v
[6] compositor                   mutter (GNOME) / kwin (KDE) / sway
```

Layer [3] is the point that answers the review question: **the controls are drawn by the
same code that already draws them on the Android, Cocoa and X11 CustomDrawn targets.** There
is no new control implementation in this backend.

---

## 4. "One surface per window, and the window is a picture"

GTK and Qt create a native surface per widget, so the compositor does the compositing of
each control. This backend does the opposite, and that is why the screen dump looks
"flat" — every pixel of the window is one bitmap produced by LCL.

Presentation pipeline, per toplevel:

1. A control calls `Invalidate`; the region is added to the pending dirty list of the
   window (`TWaylandWindowInfo`).
2. On the next frame tick the whole form hierarchy is rendered into the window's
   `TLazIntfImage`; child controls are blitted in z-order.
3. The changed rectangle is copied into the current `wl_shm` pool buffer (double
   buffering, `PoolBuffers[0..1]`).
4. `wl_surface.damage_buffer` + `wl_surface.attach` + `wl_surface.commit`.
5. The compositor returns a `wl_callback.done` frame event; only then is the next frame
   allowed to start (`FramePending` / `PendingDraw` / `PoolSkipCount` throttle it).

Text is rasterised by EasyLazFreeType (pure Pascal TrueType), with the face located
through fontconfig (`fc-match`) plus a directory scan scored by style suffix, so no
`libfreetype` shared object is required at all — the glyph bitmaps are blended into the
same RGBA bitmap as everything else.

---

## 5. What is deliberately *not* linked

This is the whole motivation, so it is worth stating as a checklist. `ldd` on the built
demo shows libc plus the FPC RTL and nothing else in the GUI direction.

| Not used | Consequence |
|---|---|
| `libwayland-client` | wire protocol marshalled by hand in `waylandwire.pas` (8-byte header, `SCM_RIGHTS` fd passing via `sendmsg`/`recvmsg`, `memfd_create`) |
| `libwayland-egl`, EGL, GL | presentation is `wl_shm` only |
| GTK / Qt / wxWidgets | no toolkit at all |
| Cairo / pixman / Skia | rasterisation is the CustomDrawn drawer primitive set |
| `libfreetype` | EasyLazFreeType reads the TTF bytes itself |
| X11 / XWayland | never opens a display connection |
| `libxkbcommon` | keyboard is a hard-coded US-QWERTY table (see §7) |

Benefit: a single self-contained executable, cross-compilable to any Linux architecture
(verified for `x86_64-linux` and `aarch64-linux`), runnable on a minimal image that has a
compositor but no GUI toolkit installed.
Cost: every protocol extension has to be bound by hand, and text shaping/layout are ours.

---

## 6. Why not just fix gtk2/gtk3/qt5?

Because the goal is not "Wayland support" — gtk3 and qt5 already have that upstream.
The goal is **zero toolkit dependency**, which those backends cannot offer by construction.

Concretely, on the system this was developed against, `gtk2` cannot start at all in a pure
Wayland session (no X11, no XWayland), which is the original symptom that started this
work: the demo exited silently. A backend that links GTK cannot fix a machine that has no
GTK.

This is also stated as a non-goal: it is **not** proposed as a replacement for gtk2/gtk3/qt.
It is an additional interface, selected by `--ws=wayland` or `-dCD_Wayland`, and the other
backends are untouched.

---

## 7. Status and known limits (alpha)

Stated up front so nobody has to discover them:

| Item | Status |
|---|---|
| Window CSD (title bar, close/min/max, drag, resize edges) | implemented, drawn by us |
| Menu bar, drop-down menus, popup positioning | implemented via `xdg_popup` |
| Buttons, edits, memo, combo box, list box, check/radio, tabs, trackbar | implemented (CustomDrawn) |
| Clipboard | implemented (`wl_data_device`) |
| IME | `zwp_text_input_v3` implemented; availability depends on the compositor (GNOME does not expose it) |
| Server-side decorations | `zxdg_decoration_manager_v1` bound, per-toplevel `set_mode` not wired — CSD is used unconditionally (see D17 in `02-关键问题与修复.md`: undeclared preference can yield a doubled title bar on KWin) |
| Fractional scaling | not implemented; `set_buffer_scale` wrapped but not driven by `wl_output.scale` |
| Keyboard layouts | hard-coded US-QWERTY; the `wl_keyboard.keymap` fd is received and mmapped but not yet handed to a keymap consumer |
| Tray icon | stub (needs DBus StatusNotifierItem, out of scope) |
| `Form.Left/Top` absolute positioning | no-op by protocol design |
| Global hotkeys / screen capture / reading other windows | not possible by protocol design |
| Theme | CustomDrawn's built-in Win2000-style palette; does not follow the desktop theme |

Build, for reference:

```bash
lazbuild -B -r --cpu=x86_64 --os=linux --ws=wayland demo/wl_gui_demo.lpi
lazbuild -B -r --cpu=aarch64 --os=linux --ws=wayland demo/wl_gui_demo.lpi
```

Both produce working binaries (ELF `e_machine` 62 and 183 respectively).

---

## 8. Provenance

The protocol layer and the Wayland glue originate from Danny Milosavljevic's upstream
merge request **!651** (*customdrawn: Implement Wayland; implement more controls*, head
`b3726fb2`, merged as `b2c90102`), moved from `lcl/interfaces/customdrawn/` to
`lcl/interfaces/wayland/` and then adapted, fixed and extended locally. File-level
attribution — which files are his verbatim, which are modified, which are local — is in
[04-源码来源与致谢声明.md](04-源码来源与致谢声明.md) and
[04-Source-Provenance-and-Acknowledgment.md](04-Source-Provenance-and-Acknowledgment.md).
Copyright headers in the individual files take precedence over both documents.

---

## 9. Ready-to-paste replies

Both replies are written as plain paragraphs with a top-level Mermaid block, so the diagram
renders in GitLab comments and in mail clients that support Mermaid. If a target renders
neither, paste the ASCII version from §3 instead. Copy from the first line of the reply to
the last; the `---` separators are not part of either reply.

---

### 9.1 English

Thanks — my wording was confusing. Let me be precise.

"Widgetset" in LCL means an **interface backend** (what `interfaces.pas` registers via
`CreateWidgetset`), not a widget library. So yes: this is a new LCL widgetset named
`wayland`, it only runs on Wayland sessions on Linux, and it sits beside gtk2/gtk3/qt5
rather than replacing any of them.

You are right that Wayland has no widget set of its own — which is exactly why the controls
are custom drawn. This backend is the **CustomDrawn drawing stack with a hand-written
Wayland client underneath**, instead of the X11 presentation path that the existing
`customdrawn` widgetset uses.

The layering:

```mermaid
flowchart TD
    A["[1] Application code — unchanged<br/>TForm · TButton · TEdit · TMainMenu"]
    B["[2] LCL widgetset interface<br/>interfaces.pas → CreateWidgetset(TCDWidgetSet)<br/>new platform value: lpWayland"]
    C["[3] CustomDrawn drawing stack — shared, unmodified<br/>drawers → one RGBA bitmap per toplevel"]
    D["[4] Wayland glue — new<br/>CSD · double buffer · dirty rect · frame pacing"]
    E["[5] Protocol layer — new, pure Pascal<br/>waylandwire · waylandcore · xdg-shell · text-input-v3"]
    F["[6] Compositor<br/>mutter · kwin · sway"]
    A -->|"WS* calls: DoPaint, RenderForm"| B
    B -->|"render request"| C
    C -->|"finished pixels"| D
    D -->|"wl_shm buffer: attach + commit"| E
    E -->|"AF_UNIX socket"| F
```

Concretely, in that screen dump:

- every control — form frame, title bar, buttons, tabs, radio buttons, combo box, edits,
  menu bar — is painted by `TCustomDrawer` / `TCDDrawerCommon` into a memory bitmap. No GTK
  or Qt widget is involved, and there is no per-widget native surface: one `wl_surface` per
  toplevel, the whole window is one image.
- text is rasterised by EasyLazFreeType (pure Pascal TrueType), faces located through
  fontconfig, so there is no `libfreetype` dependency either.
- the finished pixels go into a `wl_shm` buffer, then `damage_buffer` + `attach` + `commit`,
  paced by frame callbacks.
- window management (xdg-shell), input (`wl_seat`, pointer, keyboard), clipboard
  (`wl_data_device`) and `zwp_text_input_v3` are implemented against the wire protocol
  directly in `waylandwire.pas` / `waylandcore.pas` — no `libwayland-client`, no Cairo, no
  X11/XWayland.

Why bother when gtk3 and qt5 already speak Wayland? Because those pull in an entire
toolkit, and the target is the opposite case: a minimal Wayland-only system with a
compositor but no GTK. On the machine this was developed on, the gtk2 backend cannot start
at all in a pure Wayland session — that was the original symptom. So the goal here is not
"Wayland support", it is **zero toolkit dependency**, which a GTK-linking backend cannot
provide by construction.

To set expectations, this is **experimental / alpha**, and I am not proposing it as a
replacement for gtk2/gtk3/qt — just an additional interface, compiled behind
`-dCD_Wayland` (`--ws=wayland`), so it does not disturb the other backends. Known gaps are
listed in `lcl/interfaces/wayland/docs/05-设计说明-For-Upstream.md`: no server-side
decorations yet (CSD is unconditional), no fractional scaling, keyboard layout is a
hard-coded US-QWERTY table (no xkbcommon), tray icon is a stub, and the theme is
CustomDrawn's own rather than the desktop's. Provenance of the protocol layer is Danny
Milosavljevic's MR !651, credited file by file in `docs/04-*`.

---

### 9.2 中文版

谢谢，是我表述不清楚，我说准确一点。

LCL 里的 "widgetset" 指的是**接口后端**（即 `interfaces.pas` 里由 `CreateWidgetset`
注册的那个东西），不是控件库。所以：是的，这是一个新的 LCL widgetset，名字叫
`wayland`，只在 Linux 的 Wayland 会话下工作，它与 gtk2/gtk3/qt5 并列，不是替代其中任何一个。

你说 Wayland 没有自己的控件集，这完全正确——正因如此这些控件才是自绘的。这个后端的实质是
**CustomDrawn 绘制栈 + 手写的 Wayland 客户端**，用来替掉原有 `customdrawn` widgetset 所依赖的
X11 呈现路径。

分层是这样：

```mermaid
flowchart TD
    A["[1] 应用代码 —— 一行不改<br/>TForm · TButton · TEdit · TMainMenu"]
    B["[2] LCL widgetset 接口<br/>interfaces.pas → CreateWidgetset(TCDWidgetSet)<br/>新增平台枚举值 lpWayland"]
    C["[3] CustomDrawn 绘制栈 —— 共享层，未改动<br/>抽屉原语 → 每个 toplevel 一张 RGBA 位图"]
    D["[4] Wayland 胶水层 —— 新增<br/>自绘 CSD · 双缓冲 · 脏矩形 · 帧节流"]
    E["[5] 协议层 —— 新增，纯 Pascal，不链接 libwayland<br/>waylandwire · waylandcore · xdg-shell · text-input-v3"]
    F["[6] 合成器<br/>mutter · kwin · sway"]
    A -->|"WS* 调用：DoPaint、RenderForm"| B
    B -->|"渲染请求"| C
    C -->|"整窗像素"| D
    D -->|"wl_shm 缓冲：attach + commit"| E
    E -->|"AF_UNIX socket"| F
```

具体到那张截图：

- 所有控件——窗体边框、标题栏、按钮、标签页、单选框、下拉框、输入框、菜单条——都由
  `TCustomDrawer` / `TCDDrawerCommon` 画进内存位图。没有任何 GTK 或 Qt 控件参与，也没有
  "每个控件一个原生 surface"：**一个 toplevel 只有一个 `wl_surface`，整个窗口就是一张图**。
- 文字由 EasyLazFreeType（纯 Pascal 的 TrueType 实现）光栅化，字面通过 fontconfig 定位，
  所以连 `libfreetype` 也不依赖。
- 画完的像素写进 `wl_shm` 缓冲，再 `damage_buffer` + `attach` + `commit`，由 frame 回调节流。
- 窗口管理（xdg-shell）、输入（`wl_seat`、指针、键盘）、剪贴板（`wl_data_device`）和
  `zwp_text_input_v3` 都是在 `waylandwire.pas` / `waylandcore.pas` 里直接对着线协议实现的——
  不依赖 `libwayland-client`，不依赖 Cairo，不依赖 X11/XWayland。

既然 gtk3、qt5 已经支持 Wayland，为什么还要做？因为那两个后端会把整套工具链拖进来，而这里
要解决的恰好是相反的场景：**只有合成器、没装 GTK 的精简 Wayland 系统**。在开发这套东西的
机器上，gtk2 后端在纯 Wayland 会话里根本起不来，这才是最初的问题。所以目标不是"支持 Wayland"，
而是**零工具包依赖**——这是任何链接 GTK 的后端在结构上给不了的。

也先把预期说清楚：这是**实验性 / alpha**，我不打算用它替代 gtk2/gtk3/qt，只是多一个接口，
走 `-dCD_Wayland`（`--ws=wayland`）编译，不影响其他后端。已知缺口写在
`lcl/interfaces/wayland/docs/05-设计说明-For-Upstream.md`：暂不支持服务端装饰（一律 CSD）、
未实现分数缩放、键盘布局是硬编码的 US-QWERTY（未接 xkbcommon）、托盘图标只是 stub、
主题是 CustomDrawn 自带而不是桌面主题。协议层来源是 Danny Milosavljevic 的 MR !651，
逐文件署名在 `docs/04-*` 里。

---

### 9.3 Two follow-ups to expect

**"Why not fix the gtk3/qt backend instead?"**
Those already support Wayland upstream, so there is nothing to fix — the requirement here is
zero toolkit dependency, not Wayland support. See §6.

**"So the look is not native, then?"**
Correct. It uses CustomDrawn's built-in palette and does not follow the desktop theme. That
is the inherent cost of the self-drawn path and is listed in §7 rather than left for the
reviewer to find.
