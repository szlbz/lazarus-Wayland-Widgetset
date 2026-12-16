{ Local modifications by Qiufeng, Wayland Widgetset Maintainer (QQ: 315795176),
  2026-12-01. Upstream original copyright stays with its respective authors.
  See docs/04-Source-Provenance-and-Acknowledgment.md. }
unit customdrawn_waylandproc;

{ Helper unit for the LCL CustomDrawn Wayland host: defines per-window
  state and a few utilities. Mirrors customdrawn_x11proc. }

{$mode objfpc}{$H+}

{$I customdrawndefines.inc}

{$ifndef LINUX}
  {$error customdrawn_waylandproc targets Linux: it uses Linux-specific timerfd syscalls and the kernel itimerspec ABI.}
{$endif}

{ Pin C alignment for TWLTimerSpec below -- the layout has to match the
  Linux kernel's struct itimerspec exactly because we hand it to
  timerfd_settime via Do_SysCall. }
{$packrecords c}

interface

uses
  Types, Classes, SysUtils, ctypes,
  BaseUnix, Unix, Linux, Syscall,
  fpimage, fpcanvas,
  IntfGraphics, lazcanvas,
  GraphType, Controls, LCLMessageGlue, WSControls, LCLType, LCLProc,
  customdrawnproc,
  waylandwire, waylandcore, xdgshell, xdgdecoration;

const
  { wl_seat capabilities bitmask. }
  WL_SEAT_CAPABILITY_POINTER  = 1;
  WL_SEAT_CAPABILITY_KEYBOARD = 2;
  WL_SEAT_CAPABILITY_TOUCH    = 4;

  { Linux evdev pointer button codes (linux/input-event-codes.h). }
  BTN_LEFT   = $110;
  BTN_RIGHT  = $111;
  BTN_MIDDLE = $112;

  { wl_pointer button state. }
  WL_POINTER_BUTTON_RELEASED = 0;
  WL_POINTER_BUTTON_PRESSED  = 1;

  { Client-side decoration height in surface pixels. Wayland compositors
    without zxdg_decoration_manager_v1 (notably GNOME/mutter) expect the
    client to draw its own title bar and window buttons. }
  WL_CSD_HEIGHT = 32;

  { Width of the transparent shadow ring drawn around a decorated toplevel.
    A Wayland client can only paint inside its own surface, so the ring is
    part of the surface and xdg_surface.set_window_geometry tells the
    compositor which sub-rectangle is the real window (see WLPaintForm).
    Without it a light form on a light desktop has no visible edge.
    The ring is not symmetric: the light comes from the top-left, so the
    shadow spills twice as far to the right and to the bottom as it does to
    the left and to the top. A symmetric halo makes a popup look pasted onto
    the desktop; the offset one reads as actually raised above it.
    ShadowMargin carries the left/top value (it is also the offset of the
    window inside its surface), ShadowMarginRB the right/bottom one. }
  WL_CSD_SHADOW_LT = 3;
  WL_CSD_SHADOW_RB = 6;
  WL_CSD_POPUP_SHADOW_LT = 2;
  WL_CSD_POPUP_SHADOW_RB = 4;

  { Ring darkness: alpha of the pixel touching the window edge, fading to
    (almost) nothing at the outer edge. }
  WL_SHADOW_ALPHA_WINDOW = 104;
  WL_SHADOW_ALPHA_POPUP  = 60;

  { wl_keyboard key state. }
  WL_KEYBOARD_KEY_RELEASED = 0;
  WL_KEYBOARD_KEY_PRESSED  = 1;

  { wl_pointer.axis. }
  WL_POINTER_AXIS_VERTICAL_SCROLL   = 0;
  WL_POINTER_AXIS_HORIZONTAL_SCROLL = 1;

  { timerfd_create / timerfd_settime flag constants. The syscall
    numbers themselves are CPU-gated below; FPC's RTL declares them
    for some CPUs and not others, so we declare locally for every CPU
    we build on so the call site stays uniform. }
  TFD_CLOEXEC                  = $80000;

{ timerfd syscall numbers: taken directly from FPC's RTL.

  This unit already 'uses' BaseUnix/Linux/Syscall, which expose
  syscall_nr_timerfd_create and syscall_nr_timerfd_settime on every
  supported Linux CPU (own syscall tables such as x86_64/arm/mips*
  define them; asm-generic CPUs aarch64/riscv64/loongarch64 get them
  via sysnr-gen.inc). Verified on all available cross targets, so no
  per-CPU magic numbers are required. }

type
  TWLTimerSpec = record
    it_interval_sec:  clong;
    it_interval_nsec: clong;
    it_value_sec:     clong;
    it_value_nsec:    clong;
  end;

function WLTimerfdCreate(ClockId, Flags: cint): cint;
function WLTimerfdSettime(Fd, Flags: cint;
  const NewSpec: TWLTimerSpec; OldSpec: Pointer): cint;

type

  { TWaylandWindowInfo
    One per CustomDrawn form. Owns the Wayland surface, xdg_surface,
    xdg_toplevel and the wl_shm pool/buffer used to push pixels. }

  TWaylandWindowInfo = class(TCDForm)
  public
    Surface:        TWaylandSurface;
    XdgSurf:        TXdgSurface;
    Toplevel:       TXdgToplevel;       { non-nil iff this WI is a toplevel; mutually exclusive with Popup }
    Decoration:     TXdgToplevelDecorationV1; { server-side decoration request, may be nil }
    DecorHeight:    LongInt;            { CSD title bar height; 0 for popups / bsNone }
    { Shadow ring width currently in use, in surface pixels. 0 means the
      surface is exactly the window (popups, bsNone forms, maximized
      toplevels). Every surface coordinate handed to the rest of the code --
      pointer positions, resize edges, popup anchors -- is window-relative,
      so this value is what converts between the two spaces. }
    ShadowMargin:   LongInt;
    { Right/bottom half of the shadow ring. The ring is asymmetric (light
      from the top-left), so the surface is Width + ShadowMargin +
      ShadowMarginRB wide and the window sits at (ShadowMargin, ShadowMargin). }
    ShadowMarginRB: LongInt;
    { Composed surface including the shadow ring: the client image is
      blitted into it at (ShadowMargin, ShadowMargin). Cached because the
      ring only changes when the surface size changes, while the blit
      happens on every paint. }
    OuterImage:     TLazIntfImage;
    OuterImageW:    LongInt;
    OuterImageH:    LongInt;
    { Last input region pushed to the compositor, so an unchanged one is
      not rebuilt on every frame (each update costs create_region +
      add + set_input_region + destroy_region). }
    InputRegionSet: Boolean;
    InputRegionM:   LongInt;
    InputRegionW:   LongInt;
    InputRegionH:   LongInt;
    MenuHeight:     LongInt;            { height of the self-drawn main menu strip; 0 when the form has no menu }
    MenuRects:      array of TRect;     { per top-level menu item hit rects, in surface coordinates }
    HoverMenuIndex: Integer;            { top-level menu entry under the pointer, -1 for none }
    { Caption button under the pointer: 0 minimise, 1 maximise, 2 close, -1
      none.  Kept as state because the framebuffer is only repainted when a
      pending draw is requested; the paint then reads this to wash/red the
      button. Reset on leave and when the button layout is rebuilt. }
    HoverBtn:       Integer;
    Maximized:      Boolean;
    { xdg_toplevel fullscreen state, reported by the compositor through the
      FULLSCREEN bit of the configure states. While set the CSD title strip
      is suppressed (DecorHeight zeroed) exactly like for maximized. }
    Fullscreen:     Boolean;
    SavedDecorHeight: LongInt;
    MinBtnRect:     TRect;
    MaxBtnRect:     TRect;
    CloseBtnRect:   TRect;
    Popup:          TXdgPopup;          { non-nil iff this WI is an xdg_popup }
    Title:          String;             { last title set through the widgetset; Wayland cannot query it back }
    PopupPending:   Boolean;            { popup-class form whose role assignment is deferred to DoShowHide }
    ParentWI:       TWaylandWindowInfo; { popup's anchor parent, retained for grab + position math }
    Pool:           TWaylandShmPool;
    { Two shm buffers carved out of one pool. A single buffer gets written
      while the compositor may still be displaying its previous contents,
      which tears the window as soon as two frames follow each other
      quickly -- typing does exactly that, and the symptom is text that
      appears to flicker between the old and the new frame. Paints
      therefore alternate between two slots. }
    PoolBuffers:    array[0..1] of TWaylandBuffer;
    PoolData:       Pointer;            { base of the whole mapping }
    PoolSlotSize:   PtrInt;             { bytes per slot }
    PoolSize:       PtrInt;             { total mapping size }
    PoolWidth:      LongInt;
    PoolHeight:     LongInt;
    PoolStride:     LongInt;
    PoolSlot:       Integer;            { slot used by the most recent paint }
    PoolFree:       array[0..1] of Boolean; { slot released by the compositor }
    { Previous composed frame, kept so the next paint can damage only the
      region that really changed. The LCL invalidates the entire window for
      a caret blink; damaging the whole surface twice a second makes the
      compositor re-composite everything and reads as a flash. }
    PrevFrame:      PByte;
    PrevFrameSize:  PtrInt;
    { Consecutive paints that had to be dropped because both buffers were
      still held by the compositor. }
    PoolSkipCount:  Integer;
    { Presentation pacing. Without a wl_surface.frame request the client may
      commit several frames inside one compositor refresh, and the surface
      visibly alternates between them. FramePending is set while a request is
      in flight; FrameCb is the callback object to release once it fires. }
    FrameCb:        TWaylandCallback;
    FramePending:   Boolean;
    FrameTick:      QWord;
    HasConfigure:   Boolean;
    PendingDraw:    Boolean;
    ShouldClose:    Boolean;
    LastConfigSerial: LongWord;
    { wl_buffer.release: the compositor is done reading this buffer, so it
      may be written again. }
    procedure WLPoolBufferReleased(Buffer: TWaylandBuffer);
  end;

  { Per-timer record. Backed by a Linux timerfd; the host's poll loop
    treats each one as another fd and fires Func when it becomes
    readable. }
  TWLTimerCallback = procedure of object;

  TWLTimer = class
  public
    Fd:        cint;
    IntervalMs: LongInt;
    Func:      TWLTimerCallback;
    constructor Create(AFd: cint; AIntervalMs: LongInt; AFunc: TWLTimerCallback);
    destructor Destroy; override;
  end;

implementation

procedure TWaylandWindowInfo.WLPoolBufferReleased(Buffer: TWaylandBuffer);
var
  i: Integer;
begin
  for i := Low(PoolBuffers) to High(PoolBuffers) do
    if PoolBuffers[i] = Buffer then
    begin
      PoolFree[i] := True;
      if WaylandTrace then
        Trace('  buffer', Format('slot %d released', [i]));
    end;
end;

function WLTimerfdCreate(ClockId, Flags: cint): cint;
begin
  Result := cint(do_syscall(syscall_nr_timerfd_create,
                            TSysParam(ClockId), TSysParam(Flags)));
end;

function WLTimerfdSettime(Fd, Flags: cint;
  const NewSpec: TWLTimerSpec; OldSpec: Pointer): cint;
begin
  Result := cint(do_syscall(syscall_nr_timerfd_settime,
                            TSysParam(Fd), TSysParam(Flags),
                            TSysParam(@NewSpec), TSysParam(OldSpec)));
end;

constructor TWLTimer.Create(AFd: cint; AIntervalMs: LongInt;
  AFunc: TWLTimerCallback);
begin
  inherited Create;
  Fd := AFd;
  IntervalMs := AIntervalMs;
  Func := AFunc;
end;

destructor TWLTimer.Destroy;
begin
  if Fd >= 0 then FpClose(Fd);
  inherited Destroy;
end;

end.
