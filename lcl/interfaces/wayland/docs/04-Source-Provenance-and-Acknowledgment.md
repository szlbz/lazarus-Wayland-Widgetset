# Source Provenance and Acknowledgment Statement for the Wayland Widgetset

**Statement date**: 2026-12-01
**Scope**: `C:\111\lazarus\lcl\interfaces\wayland` (including `demo/` and `docs/`)
**Chinese version**: [04-源码来源与致谢声明.md](04-源码来源与致谢声明.md)

---

## 1. Statement of Record

1. The native Wayland backend of this Wayland Widgetset **incorporates source code contributed by Mr. Danny Milosavljevic**. His contribution entered the Lazarus main branch through upstream merge request !651.
2. The local work consists of copying, path migration (`lcl/interfaces/customdrawn/` → `lcl/interfaces/wayland/`), platform adaptation, bug fixes and feature extensions on top of that upstream implementation. **It is not represented as having been written from scratch locally.**
3. Derivative code retains the upstream license and copyright notices. This statement does not replace the copyright/license headers in individual source files; in case of conflict, the file headers prevail.
4. Besides the contribution by Danny Milosavljevic, this directory also contains verbatim copies from Lazarus CustomDrawn, third-party Android bindings, and locally developed protocol bindings, demo application and documentation. These are itemized below.

---

## 2. Source Reference (Full Citation)

| Item | Value |
|---|---|
| Author | Danny Milosavljevic (GitLab user `daym`) |
| Originating merge request | [Lazarus GitLab MR !651 — customdrawn: Implement Wayland; implement more controls](https://gitlab.com/freepascal.org/lazarus/lazarus/-/merge_requests/651) |
| Source branch | `daym/lazarus:cd-fixes-wayland` → `freepascal/lazarus:main` |
| Head commit SHA | `b3726fb27c990170b0c95f97e34843ccbbdf65a1` |
| Merge commit | `b2c901022c2c5a8f532e66a5246f83dbfc6755cb` |
| Created / merged | 2026-05-01 / 2026-05-07 (merged by Maxim Ganetsky) |
| License | Lazarus / LCL license: LGPL with static linking exception (see individual file headers and `COPYING.modifiedLGPL.txt`) |
| Scope of upstream MR | 35 changed files, adding `waylandwire.pas`, `waylandcore.pas`, `xdgshell.pas`, `textinputv3.pas`, `wldatadevice.pas`, `xdgactivation.pas`, `cursorshape.pas`, `customdrawn_waylandproc.pas`, and others |

The upstream MR describes its contribution as: direct Wayland protocol access from pure Pascal with no C library dependency, including window creation, wl_shm painting, pointer/keyboard input, clipboard support, output metrics, popups, tooltips, modal input gating, and IME support via `zwp_text_input_v3`.

---

## 3. File-Level Provenance Inventory

Baseline: raw file contents at MR head commit `b3726fb2`, compared byte-wise and by line-level similarity (`difflib.SequenceMatcher`) against every local file. A similarity of 1.000 means byte-identical; ≥0.750 means modified from that version; <0.750 means substantially rewritten but still derived from it.

### 3.1 Byte-identical to the Danny version (13 files)

These files are byte-for-byte identical to the MR !651 commit version and directly incorporate his source code:

- `customdrawnlclintf_wayland.inc`
- `customdrawntrayicon_wayland.inc`
- `customdrawnwinapih.inc`
- `customdrawnwsbuttons.pas`
- `customdrawnwschecklst.pas`
- `customdrawnwscomctrls.pas`
- `customdrawnwscontrols.pp`
- `customdrawnwsfactory.pas`
- `customdrawnwslazdeviceapis.pas`
- `customdrawnwsspin.pas`
- `textinputv3.pas`
- `wldatadevice.pas`
- `xdgactivation.pas`

> Note: files such as `customdrawnwinapih.inc` and `customdrawnwsbuttons.pas` originate from the official Lazarus CustomDrawn code, and Danny's MR added Wayland branches to them. The local copies are the versions containing his modifications.

### 3.2 Modified from the Danny version (18 files)

| File | Similarity to MR | Notes |
|---|---:|---|
| `cursorshape.pas` | 0.947 | Upstream-added file, minor local changes |
| `customdrawn_common.pas` | 0.880 | Local palette, font fallback and drawing fixes |
| `customdrawncontrols.pas` | 0.974 | Minor adaptation |
| `customdrawndefines.inc` | 0.929 | Wayland macros and backend selection |
| `customdrawndrawers.pas` | 0.925 | Added text/font callback declarations |
| `customdrawnint.pas` | 0.962 | Initialization and font callback wiring |
| `customdrawnobject.inc` | 0.996 | Minor adaptation |
| `customdrawnobject_wayland.inc` | 0.843 | Event loop, IME/popup local fixes |
| `customdrawnprivate.pas` | 0.986 | Minor adaptation |
| `customdrawnproc.pas` | 0.939 | Painting pipeline adaptation |
| `customdrawnthemes.pas` | 0.999 | Nearly unchanged |
| `customdrawnwinapi.inc` | 0.986 | Minor adaptation |
| `customdrawnwsextctrls.pas` | 0.871 | RadioGroup / CheckGroup adaptation |
| `customdrawnwsmenus.pas` | 0.854 | Menu-related adaptation |
| `customdrawnwsstdctrls.pas` | 0.986 | Minor adaptation |
| `waylandcore.pas` | 0.992 | Minor fixes to protocol core |
| `waylandwire.pas` | 0.933 | Wire protocol, including local `WAYLAND_DEBUG` changes |
| `xdgshell.pas` | 0.956 | Minor shell protocol fixes |

### 3.3 Derived from the Danny version but substantially rewritten (4 files)

| File | Similarity | Notes |
|---|---:|---|
| `customdrawn_waylandproc.pas` | 0.686 | Window-info object and timerfd logic substantially extended |
| `customdrawnwinapi_wayland.inc` | 0.720 | Font lookup, dual-font splitting and baseline conversion rewritten |
| `customdrawnwsforms.pp` | 0.654 | Form rendering pipeline substantially reworked |
| `customdrawnwsforms_wayland.inc` | 0.560 | CSD, double buffering, dirty rectangles and WLSHOT capture largely added locally |

The underlying architecture of these four files still comes from the upstream MR, but local changes exceed half of the original content.

### 3.4 Verbatim copies from Lazarus CustomDrawn (32 files, unrelated to the MR)

`cocoagdiobjects.pas`, `cocoautils.pas`, `customdrawn_androidproc.pas`, `customdrawn_cocoaproc.pas`, `customdrawn_winextra.pas`, `customdrawn_winproc.pas`, `customdrawn_x11proc.pas`, `customdrawnlclintf_android.inc`, `customdrawnlclintf_cocoa.inc`, `customdrawnlclintf_win.inc`, `customdrawnlclintf_x11.inc`, `customdrawnlclintfh.inc`, `customdrawnobject_android.inc`, `customdrawnobject_cocoa.inc`, `customdrawnobject_win.inc`, `customdrawnobject_x11.inc`, `customdrawntrayicon_android.inc`, `customdrawntrayicon_cocoa.inc`, `customdrawntrayicon_win.inc`, `customdrawntrayicon_x11.inc`, `customdrawnwinapi_android.inc`, `customdrawnwinapi_cocoa.inc`, `customdrawnwinapi_win.inc`, `customdrawnwinapi_x11.inc`, `customdrawnwsdialogs.pas`, `customdrawnwsforms_android.inc`, `customdrawnwsforms_cocoa.inc`, `customdrawnwsforms_win.inc`, `customdrawnwsforms_x11.inc`, `customdrawnwsmenus_cocoa.inc`, `interfaces.pas`, `wincallback.inc`.

These are byte-identical to the corresponding files in `lcl/interfaces/customdrawn/` of the Lazarus snapshot in use; they are redundant copies from a whole-directory copy and are excluded at compile time by `{$IFDEF}`.

### 3.5 Modified from official Lazarus files (2 files)

- `alllclintfunits.pas`
- `customdrawnlclintf.inc`

Both have counterparts in the official CustomDrawn directory and were modified locally; they are not part of Danny's new contributions.

### 3.6 Locally developed / added (not present in MR !651)

**Source files**:

- `xdgdecoration.pas` — server-side decoration binding; present in neither the upstream MR nor official CustomDrawn; added locally.
- `demo/wl_gui_demo.lpr`, `demo/wlgui_main.pas`, `demo/wlgui_main.lfm`, `demo/wl_gui_demo.lpi`, `demo/wl_gui_demo.lps` — local demo application and project configuration.

**Documentation**:

- `docs/README.md`, `docs/01-技术路径.md`, `docs/02-关键问题与修复.md`, `docs/03-文档与代码来源说明.md`, `docs/适配点与补丁说明.md`, this statement and its Chinese version — written locally.
- Exception: `demo/Wayland.md` was authored by the maintainer Qiufeng (秋风). It is word-for-word identical to the blog post "我在Lazarus 4.8中实现了Wayland Widgetset" (秋·风, 2026-11-28) on cnblogs.com and to a WeChat article; it is the text of that public release rather than an in-repository original. See `03-文档与代码来源说明.md`.

**Build configuration**: `Makefile.fpc` was modified locally and `Makefile` was generated by fpcmake. Registration changes outside the LCL tree are documented in `适配点与补丁说明.md`.

### 3.7 Android backend bindings (21 files, third-party copyrights)

The `android/` directory contains `android_native_app_glue.pas`, `android_sockets.pas`, `asset_manager.pas`, `bitmap.pas`, `configuration.pas`, `egl.pas`, `gles.pas`, `input.pas`, `jni.pas`, `keycodes.pas`, `log.pas`, `looper.pas`, `native_activity.pas`, `native_window.pas`, `rect.pas` and six `sockets_*.inc` files. They come from the Lazarus Android interface and are not locally authored. Their headers retain Android Open Source Project (Apache-2.0) and Khronos Group (MIT) copyright notices.

---

## 4. Verification Method

1. Upstream change list:
   `https://gitlab.com/api/v4/projects/freepascal.org%2Flazarus%2Flazarus/merge_requests/651/changes`
2. Raw upstream file (example):
   `https://gitlab.com/api/v4/projects/28419588/repository/files/lcl%2Finterfaces%2Fcustomdrawn%2Fwaylandwire.pas/raw?ref=b3726fb27c990170b0c95f97e34843ccbbdf65a1`
3. Local comparison: each local file is matched by filename to the MR change set, checked for byte equality, then scored by line-level similarity; the same is repeated against the official `lcl/interfaces/customdrawn/` counterparts.
4. Similarity thresholds are used only for provenance classification and are not legal conclusions. Copyright headers and actual code content remain authoritative.

---

## 5. License and Redistribution Obligations

- Code derived from MR !651 is distributed under the Lazarus / LCL LGPL license with the static linking exception; derivative works should remain under the same license.
- Redistribution, republication or patch distribution must retain the copyright and license notices of Danny Milosavljevic and the Lazarus project, together with this statement and the source URL.
- Android binding files remain under their respective Apache-2.0 / MIT licenses.
- This statement is descriptive of provenance only and asserts no rights over the upstream code.

---

## 6. Attribution Marking Rules (Source and Documentation)

Attribution is applied by provenance class; upstream and third-party works are never marked as locally authored:

| Object | Marking | Scope |
|---|---|---|
| Locally authored source | Full author block at file head (author, QQ, date, link to this statement) | `xdgdecoration.pas`, `demo/wl_gui_demo.lpr`, `demo/wlgui_main.pas` |
| Source locally modified from upstream/official code | One-line modification note at file head: local modifier + date, with original copyright left to the original authors | 24 files in sections 3.2, 3.3 and 3.5 |
| Locally written documentation | Attribution line below the title | `docs/README.md`, `01`, `02`, `03`, `适配点与补丁说明.md` |
| These statements | "Declared by" footer | This statement and its Chinese version |
| Byte-identical upstream/official source | No marking; original copyright headers retained | 45 files in sections 3.1 and 3.4 |
| Android third-party bindings | No marking; Apache-2.0 / MIT headers retained | 21 files in section 3.7 |
| `demo/Wayland.md` | No marking; verbatim text preserved | External publication, see section 3.6 |
| Project configuration files | No marking | `.lfm`, `.lpi`, `.lps` (format-sensitive, not source or document body) |

Source-file markings use ASCII text only (`Qiufeng, Wayland Widgetset Maintainer, QQ: 315795176`) to avoid FPC source-character-set issues. Markings are attribution labels only: they do not alter the file-level classification in section 3 and do not replace existing copyright headers.

---

## 7. Acknowledgments

We thank Danny Milosavljevic for implementing and contributing the native Wayland backend for Lazarus, which allows LCL applications to communicate directly with a Wayland compositor without going through GTK/XWayland, and the Lazarus team for merging and maintaining the contribution. The local adaptation and fixes are built upon that foundation.

---

**Declared by**: Wayland Widgetset Maintainer Qiufeng (秋风), QQ: 315795176
**Date**: 2026-12-01
