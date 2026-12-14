# Wayland 后端文档
> 署名：Wayland Widgetset 维护者秋风（QQ：315795176）

LCL CustomDrawn 的原生 Wayland 后端（`lpWayland`）实现文档。

## 文档

| 文件 | 内容 |
|---|---|
| [01-技术路径.md](01-技术路径.md) | 总体架构、分层与模块职责、启动与事件循环、窗口生命周期、呈现管线、输入、CSD、popup、IME、构建方式、能力边界 |
| [02-关键问题与修复.md](02-关键问题与修复.md) | 开发过程中真实踩到的问题：现象、根因、修复位置（闪烁、坐标、配色、事件、工具链） |
| [03-文档与代码来源说明.md](03-文档与代码来源说明.md) | 目录内各文档的来源判定、外部文章出处、源码与上游 MR 的关系、版权与核验方法 |
| [适配点与补丁说明.md](适配点与补丁说明.md) | 与开发前官方快照的逐文件差异、树外注册点、补丁生成与验证、升级合并注意事项 |
| [04-源码来源与致谢声明.md](04-源码来源与致谢声明.md) | 中文声明：逐文件列出 Danny Milosavljevic（MR !651）来源、上游拷贝与本地自研代码，并说明许可义务 |
| [04-Source-Provenance-and-Acknowledgment.md](04-Source-Provenance-and-Acknowledgment.md) | English statement: file-level provenance of Danny Milosavljevic's MR !651 code, upstream copies, local work, and license obligations |
| [05-设计说明-For-Upstream.md](05-设计说明-For-Upstream.md) | 面向上游评审的设计说明（英文正文）：`widgetset` 术语澄清、分层图、单 surface 呈现管线、零工具包依赖的理由、alpha 边界，附 MR 英文/中文答复原文 |

## 一句话概括

**CustomDrawn 把界面画成内存位图，Wayland 后端把位图按合成器的节奏送上去。**
一个 toplevel 对应一个 `wl_surface`，所有控件都画在这一个 surface 上。

## 快速开始

```bash
# 编译（本机 Linux）
fpc -Tlinux -MObjFPC -Sh -gl -dCD_Wayland \
    -Fu<lcl>/interfaces/wayland -Fu<lcl> -Fu<lcl>/nonwin32 \
    -Fu<lcl>/forms -Fu<lcl>/widgetset \
    -Fu<lazarus>/components/lazutils/lib/x86_64-linux \
    -Fu<lazarus>/components/freetype/lib/x86_64-linux \
    -Fi<lcl>/include -Fi<lcl>/interfaces/wayland \
    demo/wl_gui_demo.lpr

# 运行
WAYLAND_DISPLAY=wayland-0 XDG_RUNTIME_DIR=/run/user/1000 ./wl_gui_demo

# 协议日志
WAYLAND_DEBUG=client ./wl_gui_demo
```

`-dCD_Wayland` 不能省：`customdrawndefines.inc` 在 Linux 上默认选 `CD_X11`。

## 代码地图

| 层 | 单元 | 行数 | 职责 |
|---|---|---|---|
| 线协议 | `waylandwire.pas` | 711 | AF_UNIX、消息帧、`SCM_RIGHTS`、memfd、trace |
| 核心协议 | `waylandcore.pas` | 978 | display/registry/compositor/surface/shm/seat/pointer/keyboard/output |
| 扩展协议 | `xdgshell.pas` | 457 | wm_base / surface / toplevel / positioner / popup |
| | `textinputv3.pas` | 335 | IME（`zwp_text_input_v3`） |
| | `wldatadevice.pas` | 316 | 剪贴板 |
| | `xdgdecoration.pas` | 93 | 服务端装饰绑定（未接线，实际用自绘 CSD） |
| | `xdgactivation.pas` | 136 | 焦点激活令牌 |
| | `cursorshape.pas` | 80 | `wp_cursor_shape_v1` |
| 胶水层 | `customdrawnobject_wayland.inc` | 1648 | 事件循环、指针/键盘/IME 分发、主菜单弹出 |
| | `customdrawnwsforms_wayland.inc` | 962 | 窗体创建、CSD 绘制、双缓冲、脏矩形、帧节流 |
| | `customdrawnwinapi_wayland.inc` | 735 | 字体查找（fc-match）、Invalidate 路由 |
| | `customdrawn_waylandproc.pas` | 208 | `TWaylandWindowInfo`、timerfd |
| 演示 | `demo/wl_gui_demo.lpr` + `wlgui_main.*` | — | 综合控件演示 |
