## Lazarus 4.8 初步实现直接使用 Wayland 接口，其核心优势在于绕过了 GTK2/3 这一中间层，从而避免了它们与 Wayland 原生协议之间的“翻译损耗”和兼容性包袱。  
---
## **既然 gtk3、qt5 已经支持 Wayland，为什么还要做？因为那两个后端会把整套工具链拖进来，而这里 要解决的恰好是相反的场景：只有合成器、没装 GTK 的精简 Wayland 系统。在开发这套东西的 机器上，gtk2 后端在纯 Wayland 会话里根本起不来。所以目标不是"支持 Wayland"， 而是零工具包依赖——这是任何链接 GTK 的后端在结构上给不了的。**  
---
## 测试环境：
- lazarus 4.8
- fpc trunk(3.3.1)
- ubuntu 26.4
- cpu: aarch64/x86_64

## 使用：
编译器选项-->“自定义选项”填以下参数：
```pascal
-dCD_Wayland -Fi$(LazarusDir)/lcl/include
```
<img width="1204" height="797" alt="QQ_2026-11-30_17-22-47" src="https://github.com/user-attachments/assets/2ddfd974-f541-448e-87bf-e6cb43820930" />

<img width="1920" height="1080" alt="image" src="https://github.com/user-attachments/assets/d27f489a-8bc9-47db-8e36-27ebfd5721a2" />
<img width="1153" height="937" alt="image" src="https://github.com/user-attachments/assets/efefc209-5d60-4536-96bd-0354e62634ac" />

---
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

---
Wayland Widgetset 源码来源与致谢声明

声明日期：2026-12-01
适用源码：C:\111\lazarus\lcl\interfaces\wayland（含 demo/、docs/）
英文版本：04-Source-Provenance-and-Acknowledgment.md

────────────────────────────────────────────────

一、声明要点

1. 本 Wayland Widgetset 的原生 Wayland 后端实现使用了 Danny Milosavljevic 先生贡献的源码。该贡献通过 Lazarus 上游合并请求 MR !651 进入 Lazarus 主分支。
2. 本地工作是在该上游实现基础上进行复制、路径迁移（lcl/interfaces/customdrawn/ → lcl/interfaces/wayland/）、平台适配、缺陷修复与功能扩充，并未声称这些源码为本地从零自研。
3. 衍生代码沿用上游许可与版权声明；本声明不替代各源文件头部的版权/许可声明，二者不一致时以文件头部为准。
4. 除 Danny Milosavljevic 的贡献外，本目录还包含 Lazarus 官方 CustomDrawn 原样拷贝、Android 后端第三方绑定、以及本地自研的协议绑定、演示程序与文档。以下逐类列明。

────────────────────────────────────────────────

二、来源信息（完整引用）

┌──────────────────────┬──────────────────────────────────────────────────┐
│ 项目                 │ 内容                                             │
├──────────────────────┼──────────────────────────────────────────────────┤
│ 作者                 │ Danny Milosavljevic（GitLab 用户名 daym）        │
│ 来源合并请求         │ Lazarus GitLab MR !651 — customdrawn: Implement  │
│                      │ Wayland; implement more controls                 │
│                      │ (https://gitlab.com/freepascal.org/lazarus/lazar │
│                      │ us/-/merge_requests/651)                         │
│ 源分支               │ daym/lazarus:cd-fixes-wayland →                  │
│                      │ freepascal/lazarus:main                          │
│ 变更提交（head SHA） │ b3726fb27c990170b0c95f97e34843ccbbdf65a1         │
│ 合并提交             │ b2c901022c2c5a8f532e66a5246f83dbfc6755cb         │
│ 创建 / 合并时间      │ 2026-05-01 / 2026-05-07（合并人 Maxim Ganetsky） │
│ 许可                 │ Lazarus / LCL 许可：LGPL                         │
│                      │ 并附静态链接例外（以各文件头及                   │
│                      │ COPYING.modifiedLGPL.txt 为准）                  │
│ 上游 MR 变更规模     │ 35 个文件，其中新增                              │
│                      │ waylandwire.pas、waylandcore.pas、xdgshell.pas、 │
│                      │ textinputv3.pas、wldatadevice.pas、xdgactivation │
│                      │ .pas、cursorshape.pas、customdrawn_waylandproc.p │
│                      │ as 等                                            │
└──────────────────────┴──────────────────────────────────────────────────┘

MR 原文对其贡献的描述为：以纯 Pascal 直接对接 Wayland 协议（无 C 库依赖），包含窗口创建、wl_shm 绘制、指针/键盘输入、剪贴板、output 指标、popup、tooltip、模态输入门控及 zwp_text_input_v3 IME 支持。

────────────────────────────────────────────────

三、文件级归属清单

比对基准：MR head commit b3726fb2 的原始文件内容，与本地工作区逐文件做字节比对与行级相似度计算（difflib.SequenceMatcher）。相似度 1.000 表示字节相同；≥0.750 表示基于该版本修改；<0.750 表示源自该版本但已大幅改写。

3.1 与 Danny 版本字节相同（13 个）

以下文件与 MR !651 提交版本逐字节一致，直接引用其源码：

• customdrawnlclintf_wayland.inc
• customdrawntrayicon_wayland.inc
• customdrawnwinapih.inc
• customdrawnwsbuttons.pas
• customdrawnwschecklst.pas
• customdrawnwscomctrls.pas
• customdrawnwscontrols.pp
• customdrawnwsfactory.pas
• customdrawnwslazdeviceapis.pas
• customdrawnwsspin.pas
• textinputv3.pas
• wldatadevice.pas
• xdgactivation.pas

│ 注：其中 customdrawnwinapih.inc、customdrawnwsbuttons.pas 等文件本身源自 Lazarus 官方 CustomDrawn，Danny 的 MR 在其上加入了 Wayland 分支；本地引用的是含其修改的版本。

3.2 基于 Danny 版本修改（18 个）

┌───────────────────────────────┬──────────────────┬───────────────────────────────────────┐
│ 文件                          │ 与 MR 版本相似度 │ 说明                                  │
├───────────────────────────────┼──────────────────┼───────────────────────────────────────┤
│ cursorshape.pas               │            0.947 │ 上游新增文件，本地少量改动            │
│ customdrawn_common.pas        │            0.880 │ 本地新增调色板、字体回退与绘制修复    │
│ customdrawncontrols.pas       │            0.974 │ 少量适配                              │
│ customdrawndefines.inc        │            0.929 │ Wayland 宏与后端选择调整              │
│ customdrawndrawers.pas        │            0.925 │ 新增文本/字体回调声明                 │
│ customdrawnint.pas            │            0.962 │ 初始化与字体回调接线                  │
│ customdrawnobject.inc         │            0.996 │ 少量适配                              │
│ customdrawnobject_wayland.inc │            0.843 │ 事件循环、IME/popup 本地修复          │
│ customdrawnprivate.pas        │            0.986 │ 少量适配                              │
│ customdrawnproc.pas           │            0.939 │ 绘制流程适配                          │
│ customdrawnthemes.pas         │            0.999 │ 几乎未变                              │
│ customdrawnwinapi.inc         │            0.986 │ 少量适配                              │
│ customdrawnwsextctrls.pas     │            0.871 │ RadioGroup / CheckGroup 相关适配      │
│ customdrawnwsmenus.pas        │            0.854 │ 菜单相关适配                          │
│ customdrawnwsstdctrls.pas     │            0.986 │ 少量适配                              │
│ waylandcore.pas               │            0.992 │ 协议核心少量修复                      │
│ waylandwire.pas               │            0.933 │ 线协议层，含 WAYLAND_DEBUG 等本地改动 │
│ xdgshell.pas                  │            0.956 │ shell 协议少量修复                    │
└───────────────────────────────┴──────────────────┴───────────────────────────────────────┘

3.3 源自 Danny 版本但大幅改写（4 个）

┌────────────────────────────────┬────────┬──────────────────────────────────────────────┐
│ 文件                           │ 相似度 │ 说明                                         │
├────────────────────────────────┼────────┼──────────────────────────────────────────────┤
│ customdrawn_waylandproc.pas    │  0.686 │ 窗口信息对象与 timerfd 逻辑大幅扩充          │
│ customdrawnwinapi_wayland.inc  │  0.720 │ 字体查找、双字体分流、基线转换重写           │
│ customdrawnwsforms.pp          │  0.654 │ 窗体渲染流程大幅改造                         │
│ customdrawnwsforms_wayland.inc │  0.560 │ CSD、双缓冲、脏矩形、WLSHOT 截图机制大幅新增 │
└────────────────────────────────┴────────┴──────────────────────────────────────────────┘

这 4 个文件的基础架构仍来自上游 MR，但本地改动量已超过原始内容的一半。

3.4 Lazarus 官方 CustomDrawn 原样拷贝（32 个，与 Danny 无关）

cocoagdiobjects.pas、cocoautils.pas、customdrawn_androidproc.pas、customdrawn_cocoaproc.pas、customdrawn_winextra.pas、customdrawn_winproc.pas、customdrawn_x11proc.pas、customdrawnlclintf_android.inc、customdrawnlclintf_cocoa.inc、customdrawnlclintf_win.inc、customdrawnlclintf_x11.inc、customdrawnlclintfh.inc、customdrawnobject_android.inc、customdrawnobject_cocoa.inc、customdrawnobject_win.inc、customdrawnobject_x11.inc、customdrawntrayicon_android.inc、customdrawntrayicon_cocoa.inc、customdrawntrayicon_win.inc、customdrawntrayicon_x11.inc、customdrawnwinapi_android.inc、customdrawnwinapi_cocoa.inc、customdrawnwinapi_win.inc、customdrawnwinapi_x11.inc、customdrawnwsdialogs.pas、customdrawnwsforms_android.inc、customdrawnwsforms_cocoa.inc、customdrawnwsforms_win.inc、customdrawnwsforms_x11.inc、customdrawnwsmenus_cocoa.inc、interfaces.pas、wincallback.inc。

这些文件与所用 Lazarus 快照的 lcl/interfaces/customdrawn/ 对应文件逐字节相同，属整目录复制带来的冗余，编译期由 {$IFDEF} 排除。

3.5 基于 Lazarus 官方文件修改（2 个）

• alllclintfunits.pas
• customdrawnlclintf.inc

二者可在官方 CustomDrawn 目录找到对应版本，本地做了修改；不属于 Danny 的新增贡献。

3.6 本地自研 / 新增（不在 MR !651 中）

源码：

• xdgdecoration.pas — 服务端装饰绑定，上游 MR 与官方 CustomDrawn 均无此文件，为本地新增。
• demo/wl_gui_demo.lpr、demo/wlgui_main.pas、demo/wlgui_main.lfm、demo/wl_gui_demo.lpi、demo/wl_gui_demo.lps — 本地演示程序及其工程配置。

文档：

• docs/README.md、docs/01-技术路径.md、docs/02-关键问题与修复.md、docs/03-文档与代码来源说明.md、docs/适配点与补丁说明.md、本声明及其英文版 — 本地撰写。
• demo/Wayland.md 除外：该文件由维护者秋风撰写，与博客园《我在Lazarus 4.8中实现了Wayland Widgetset》（秋·风，2026-11-28）及公众号文章逐字一致，属对外发布稿原文，详见 03-文档与代码来源说明.md。

构建配置：Makefile.fpc 为本地修改，Makefile 由 fpcmake 生成；LCL 树外的注册点改动见 适配点与补丁说明.md。

3.7 Android 后端绑定（21 个，第三方版权）

android/ 目录下的 android_native_app_glue.pas、android_sockets.pas、asset_manager.pas、bitmap.pas、configuration.pas、egl.pas、gles.pas、input.pas、jni.pas、keycodes.pas、log.pas、looper.pas、native_activity.pas、native_window.pas、rect.pas 及 6 个 sockets_*.inc，来自 Lazarus Android 接口，并非自研。其头部保留 Android Open Source Project（Apache-2.0）与 Khronos Group（MIT）版权声明。

────────────────────────────────────────────────

四、核验方法

1. 上游变更清单：
   https://gitlab.com/api/v4/projects/freepascal.org%2Flazarus%2Flazarus/merge_requests/651/changes
2. 上游文件原文（示例）：
   https://gitlab.com/api/v4/projects/28419588/repository/files/lcl%2Finterfaces%2Fcustomdrawn%2Fwaylandwire.pas/raw?ref=b3726fb27c990170b0c95f97e34843ccbbdf65a1
3. 本地比对脚本：对每个本地文件，先按文件名匹配 MR 变更文件，比较字节一致性；不一致时计算行级相似度；再与官方 lcl/interfaces/customdrawn/ 对应文件做同样比对。
4. 相似度阈值仅用于归属判断，不构成法律结论；最终以版权声明与实际代码内容为准。

────────────────────────────────────────────────

五、许可与再分发义务

• 本 Wayland Widgetset 中源自 MR !651 的代码遵循 Lazarus / LCL 的 LGPL（含静态链接例外）许可；衍生作品应保持同许可。
• 转载、再分发或发布补丁时，须保留 Danny Milosavljevic 及 Lazarus 项目的版权与许可声明，并保留本声明与来源链接。
• Android 绑定文件按各自的 Apache-2.0 / MIT 许可处理。
• 本声明为来源说明，不对上游代码作任何权利主张。

────────────────────────────────────────────────

六、署名规则（源码与文档）

署名按归属分级，不将上游或第三方作品标为本地原创：

┌─────────────────────────┬────────────────────────────────────────────────┬──────────────────────────────────────────────────┐
│ 对象                    │ 署名形式                                       │ 范围                                             │
├─────────────────────────┼────────────────────────────────────────────────┼──────────────────────────────────────────────────┤
│ 本地自研源码            │ 文件头完整署名块（作者、QQ、日期、本声明链接） │ xdgdecoration.pas、demo/wl_gui_demo.lpr、demo/wl │
│                         │                                                │ gui_main.pas                                     │
│ 基于上游/官方修改的源码 │ 文件头单行修改注记：本地修改者 +               │ 第 3.2、3.3、3.5 节共 24 个文件                  │
│                         │ 日期，并声明原始版权归原作者                   │                                                  │
│ 本地撰写文档            │ 标题下署名行                                   │ docs/README.md、01、02、03、适配点与补丁说明.md  │
│ 声明文档自身            │ 文末"声明人"落款                               │ 本声明及英文版                                   │
│ 字节相同的上游/官方源码 │ 不加署名，保留原版权头                         │ 第 3.1、3.4 节共 45 个文件                       │
│ Android 第三方绑定      │ 不加署名，保留 Apache-2.0 / MIT 头             │ 第 3.7 节 21 个文件                              │
│ demo/Wayland.md         │ 不加署名，保留逐字原文                         │ 外部发布稿，见第 3.6 节                          │
│ 工程配置文件            │ 不加署名                                       │ .lfm、.lpi、.lps（格式敏感，非源码/文档正文）    │
└─────────────────────────┴────────────────────────────────────────────────┴──────────────────────────────────────────────────┘

源码中的署名统一使用 ASCII 文本（Qiufeng, Wayland Widgetset Maintainer, QQ: 315795176），以免触发 FPC 源码字符集处理问题。署名仅为归属标识，不改变第 3 节的文件级判定，也不替代各文件原有的版权声明。

────────────────────────────────────────────────

七、致谢

感谢 Danny Milosavljevic 实现并贡献了 Lazarus 原生 Wayland 后端，使 LCL 应用能够绕过 GTK/XWayland 直接与 Wayland 合成器交互；感谢 Lazarus 团队合并并维护该贡献。本地适配与修复工作建立在其基础之上。

────────────────────────────────────────────────

声明人：Wayland Widgetset 维护者秋风（QQ：315795176）
日期：2026-12-01
