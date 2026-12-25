{%MainUnit customdrawnint.pas}
{ Local modifications by Qiufeng, Wayland Widgetset Maintainer (QQ: 315795176),
  2026-12-01. Upstream original copyright stays with its respective authors.
  See docs/04-Source-Provenance-and-Acknowledgment.md. }

{ All TCDWidgetSet methods specific to the Wayland backend.

  Modelled on the Cocoa backend (smallest existing host). The Wayland
  protocol grunt-work lives in waylandwire / waylandcore / xdgshell. }

{ TCDWidgetSet }

procedure TCDWidgetSet.WLHandleGlobal(Name: LongWord;
  const Iface: AnsiString; Version: LongWord);
var
  V: LongWord;
begin
  if Iface = 'wl_compositor' then
  begin
    if Version > 4 then V := 4 else V := Version;
    FWlCompositor := TWaylandCompositor(
      FWlRegistry.BindRaw(Name, Iface, V, TWaylandCompositor));
  end
  else if Iface = 'wl_shm' then
  begin
    FWlShm := TWaylandShm(
      FWlRegistry.BindRaw(Name, Iface, 1, TWaylandShm));
  end
  else if (Iface = 'xdg_wm_base') or (Iface = 'zxdg_shell_v6') then
  begin
    { zxdg_shell_v6 (unstable v6) and stable xdg_wm_base have an
      identical wire layout -- same request/event opcodes in the same
      order (verified against xdg-shell-unstable-v6.xml and
      xdg-shell.xml). Only the global interface name differs. Older
      compositors such as weston 5.0 advertise only zxdg_shell_v6, so
      bind it into the same TXdgWmBase wrapper. The objects created
      from it (get_xdg_surface / get_toplevel / create_positioner)
      also share opcodes, so the rest of the widgetset is unchanged.
      Cap the version at 3 for v6 (its highest), 5 for stable. }
    if Iface = 'zxdg_shell_v6' then
    begin
      if Version > 3 then V := 3 else V := Version;
    end
    else
    begin
      if Version > 5 then V := 5 else V := Version;
    end;
    FXdgWmBase := TXdgWmBase(
      FWlRegistry.BindRaw(Name, Iface, V, TXdgWmBase));
    FXdgWmBase.OnPing := @WLHandlePing;
  end
  else if Iface = 'zxdg_decoration_manager_v1' then
  begin
    { Ask the compositor for server-side decorations (title bar and
      minimize / maximize / close buttons). GNOME/mutter advertises
      this global; compositors that do not simply leave the flag nil. }
    FXdgDecorationMgr := TXdgDecorationManagerV1(
      FWlRegistry.BindRaw(Name, Iface, 1, TXdgDecorationManagerV1));
  end
  else if Iface = 'xdg_activation_v1' then
  begin
    FXdgActivation := TXdgActivationV1(
      FWlRegistry.BindRaw(Name, Iface, 1, TXdgActivationV1));
  end
  else if Iface = 'wl_seat' then
  begin
    { v1 is enough for non-frame'd pointer + key + modifiers events.
      v5+ adds frame/axis_source/etc. that we currently ignore. }
    FWlSeat := TWaylandSeat(
      FWlRegistry.BindRaw(Name, Iface, 1, TWaylandSeat));
    FWlSeat.OnCapabilities := @WLHandleSeatCaps;
  end
  else if Iface = 'wp_cursor_shape_manager_v1' then
  begin
    FWpCursorShapeMgr := TWpCursorShapeManagerV1(
      FWlRegistry.BindRaw(Name, Iface, 1, TWpCursorShapeManagerV1));
  end
  else if Iface = 'wl_data_device_manager' then
  begin
    { v3 has set_actions / dnd_drop_performed / dnd_finished / action,
      a destroy request, and source_actions / action on offers. v1 is
      enough for selection (clipboard); we cap at 3 to take whatever
      the compositor offers up to that. }
    if Version > 3 then V := 3 else V := Version;
    FWlDataDeviceManager := TWlDataDeviceManager(
      FWlRegistry.BindRaw(Name, Iface, V, TWlDataDeviceManager));
  end
  else if Iface = 'wl_output' then
  begin
    { Bind v2 minimum so we get the scale event (HiDPI). v3 adds release;
      v4 adds name / description (informational). The compositor can
      advertise more than one wl_output (one per monitor); each shows up
      as its own global so this branch fires per monitor. }
    if Version > 4 then V := 4
    else if Version < 2 then V := Version  { older compositors -- no scale }
    else V := Version;
    if FWlOutputs = nil then FWlOutputs := TFPList.Create;
    FWlOutputs.Add(FWlRegistry.BindRaw(Name, Iface, V, TWaylandOutput));
  end
  else if Iface = 'zwp_text_input_manager_v3' then
  begin
    { Wayland IME path used by ibus / fcitx5 + KDE / sway / hyprland.
      GNOME (mutter) does NOT advertise this -- their IME goes through
      a separate GTK bridge protocol, so on GNOME-Wayland this branch
      never fires and FZwpTextInputMgr stays nil. v1 is the only
      version of v3. }
    FZwpTextInputMgr := TZwpTextInputManagerV3(
      FWlRegistry.BindRaw(Name, Iface, 1, TZwpTextInputManagerV3));
  end;
end;

procedure TCDWidgetSet.WLHandlePing(Serial: LongWord);
begin
  if Assigned(FXdgWmBase) then
    FXdgWmBase.Pong(Serial);
end;

procedure TCDWidgetSet.WLHandleSeatCaps(Sender: TWaylandSeat; Caps: LongWord);
begin
  if ((Caps and WL_SEAT_CAPABILITY_POINTER) <> 0) then
  begin
    FWlHasPointerCap := True;
    if FWlPointer = nil then
    begin
      FWlPointer := Sender.GetPointer;
      FWlPointer.OnEnter  := @WLHandlePointerEnter;
      FWlPointer.OnLeave  := @WLHandlePointerLeave;
      FWlPointer.OnMotion := @WLHandlePointerMotion;
      FWlPointer.OnButton := @WLHandlePointerButton;
      FWlPointer.OnAxis   := @WLHandlePointerAxis;
      if (FWpCursorShapeMgr <> nil) and (FWpCursorShapeDev = nil) then
        FWpCursorShapeDev := FWpCursorShapeMgr.GetPointer(FWlPointer);
    end;
  end
  else if FWlHasPointerCap then
  begin
    { Mouse unplugged: ask the compositor to hide the cursor and stop
      pushing shapes.  A touchscreen-only seat never gets here (the
      capability was never set), and a later hot-plug raises it again. }
    FWlHasPointerCap := False;
    if (FWlPointer <> nil) and (FWlPointerEnterSerial <> 0) then
      FWlPointer.SetCursor(FWlPointerEnterSerial, nil, 0, 0);
    { Force the next SetShape to be sent even if the shape is unchanged. }
    FWlCursorShape := $FFFFFFFF;
  end;
  if ((Caps and WL_SEAT_CAPABILITY_KEYBOARD) <> 0)
     and (FWlKeyboard = nil) then
  begin
    FWlKeyboard := Sender.GetKeyboard;
    FWlKeyboard.OnKeymap    := @WLHandleKeymap;
    FWlKeyboard.OnEnter     := @WLHandleKeyboardEnter;
    FWlKeyboard.OnLeave     := @WLHandleKeyboardLeave;
    FWlKeyboard.OnKey       := @WLHandleKey;
    FWlKeyboard.OnModifiers := @WLHandleKeyMods;
  end;
  if ((Caps and WL_SEAT_CAPABILITY_TOUCH) <> 0)
     and (FWlTouch = nil) then
  begin
    FWlTouch := Sender.GetTouch;
    FWlTouch.OnDown   := @WLHandleTouchDown;
    FWlTouch.OnUp     := @WLHandleTouchUp;
    FWlTouch.OnMotion := @WLHandleTouchMotion;
  end;
end;

function TCDWidgetSet.WLFindWindowBySurface(Surface: TWaylandSurface): TWaylandWindowInfo;
var
  i: Integer;
  WI: TWaylandWindowInfo;
begin
  Result := nil;
  if (FWlWindowList = nil) or (Surface = nil) then Exit;
  for i := 0 to FWlWindowList.Count - 1 do
  begin
    WI := TWaylandWindowInfo(FWlWindowList[i]);
    if (WI <> nil) and (WI.Surface = Surface) then Exit(WI);
  end;
end;
{ ------------------------------------------------------------------
  Input handling. Mouse + keyboard both arrive on a single wl_seat
  bound at registry-time. We never reach LCL with raw scancodes --
  we translate evdev codes to VK_* and (for printable keys) a
  hardcoded US-QWERTY layout. FIXME: a real implementation should
  mmap the wl_keyboard.keymap fd and feed it to xkbcommon for
  correct character translation under non-US layouts.
  ------------------------------------------------------------------ }

function TCDWidgetSet.WLCurrentShiftState: TShiftState;
begin
  Result := [];
  if FWlShiftHeld then Include(Result, ssShift);
  if FWlCtrlHeld  then Include(Result, ssCtrl);
  if FWlAltHeld   then Include(Result, ssAlt);
end;

{ Width of the grab band along each window edge. The surface has no visible
  border (the CSD is just a title strip), so this band is invisible; it only
  decides where a press turns into a resize grab. }
const
  WLResizeBorder = 5;

{ Surface size of a toplevel. PoolWidth/PoolHeight are the dimensions of the
  last committed buffer, i.e. exactly the coordinate space the pointer
  events arrive in; the LCL form size is only a fallback for the very first
  press, before anything has been painted. }
{ Size of the *window* part of a toplevel surface: PoolWidth/PoolHeight
  describe the whole surface, which for a decorated window includes the
  shadow ring. Every coordinate the input code works with is window-local,
  so the ring is subtracted here. }
procedure WLSurfaceSize(WI: TWaylandWindowInfo; out W, H: LongInt);
begin
  W := WI.PoolWidth;
  H := WI.PoolHeight;
  if (W <= 0) and (WI.LCLForm <> nil) then
    W := WI.LCLForm.Width + WI.ShadowMargin + WI.ShadowMarginRB;
  if (H <= 0) and (WI.LCLForm <> nil) then
    H := WI.LCLForm.Height + WI.DecorHeight + WI.MenuHeight
      + WI.ShadowMargin + WI.ShadowMarginRB;
  Dec(W, WI.ShadowMargin + WI.ShadowMarginRB);
  Dec(H, WI.ShadowMargin + WI.ShadowMarginRB);
end;

function TCDWidgetSet.WLResizeEdgesAt(WI: TWaylandWindowInfo;
  X, Y: LongInt): LongWord;
var
  W, H: LongInt;
  OnLeft, OnRight, OnTop, OnBottom: Boolean;
begin
  Result := XDG_TOPLEVEL_RESIZE_EDGE_NONE;
  { Only a toplevel can be resized; popups are positioned by the compositor
    from their anchor rect and have no user-grabbable edge. }
  if (WI = nil) or (WI.Toplevel = nil) then Exit;
  WLSurfaceSize(WI, W, H);
  if (W <= 0) or (H <= 0) then Exit;
  if (X < 0) or (X >= W) or (Y < 0) or (Y >= H) then Exit;
  OnLeft   := X < WLResizeBorder;
  OnRight  := X >= W - WLResizeBorder;
  OnTop    := Y < WLResizeBorder;
  OnBottom := Y >= H - WLResizeBorder;
  if OnTop and OnLeft then
    Result := XDG_TOPLEVEL_RESIZE_EDGE_TOP_LEFT
  else if OnTop and OnRight then
    Result := XDG_TOPLEVEL_RESIZE_EDGE_TOP_RIGHT
  else if OnBottom and OnLeft then
    Result := XDG_TOPLEVEL_RESIZE_EDGE_BOTTOM_LEFT
  else if OnBottom and OnRight then
    Result := XDG_TOPLEVEL_RESIZE_EDGE_BOTTOM_RIGHT
  else if OnTop then
    Result := XDG_TOPLEVEL_RESIZE_EDGE_TOP
  else if OnBottom then
    Result := XDG_TOPLEVEL_RESIZE_EDGE_BOTTOM
  else if OnLeft then
    Result := XDG_TOPLEVEL_RESIZE_EDGE_LEFT
  else if OnRight then
    Result := XDG_TOPLEVEL_RESIZE_EDGE_RIGHT;
end;

function WLCursorShapeForEdges(Edges: LongWord): LongWord;
begin
  case Edges of
    XDG_TOPLEVEL_RESIZE_EDGE_TOP:          Result := WP_CURSOR_SHAPE_N_RESIZE;
    XDG_TOPLEVEL_RESIZE_EDGE_BOTTOM:       Result := WP_CURSOR_SHAPE_S_RESIZE;
    XDG_TOPLEVEL_RESIZE_EDGE_LEFT:         Result := WP_CURSOR_SHAPE_W_RESIZE;
    XDG_TOPLEVEL_RESIZE_EDGE_RIGHT:        Result := WP_CURSOR_SHAPE_E_RESIZE;
    XDG_TOPLEVEL_RESIZE_EDGE_TOP_LEFT:     Result := WP_CURSOR_SHAPE_NW_RESIZE;
    XDG_TOPLEVEL_RESIZE_EDGE_TOP_RIGHT:    Result := WP_CURSOR_SHAPE_NE_RESIZE;
    XDG_TOPLEVEL_RESIZE_EDGE_BOTTOM_LEFT:  Result := WP_CURSOR_SHAPE_SW_RESIZE;
    XDG_TOPLEVEL_RESIZE_EDGE_BOTTOM_RIGHT: Result := WP_CURSOR_SHAPE_SE_RESIZE;
  else
    Result := WP_CURSOR_SHAPE_DEFAULT;
  end;
end;

procedure TCDWidgetSet.WLSetCursorShape(Serial, Shape: LongWord);
begin
  if (not FWlHasPointerCap) or (FWpCursorShapeDev = nil) or
     (Shape = FWlCursorShape) then Exit;
  { wp_cursor_shape requires a serial from an enter event of this seat.
    Before the first one arrives there is nothing valid to send. }
  if Serial = 0 then Exit;
  FWpCursorShapeDev.SetShape(Serial, Shape);
  FWlCursorShape := Shape;
end;

{ Which caption button (if any) is under the window-local point (X,Y):
  0 minimise, 1 maximise, 2 close, -1 none.  The rects are rebuilt on every
  paint; a zero rect never matches. }
function WLTitleBtnAt(WI: TWaylandWindowInfo; X, Y: LongInt): Integer;
begin
  Result := -1;
  if (WI = nil) or (WI.DecorHeight <= 0) or (Y < 0) or (Y >= WI.DecorHeight) then
    Exit;
  if PtInRect(WI.MinBtnRect, Point(X, Y)) then
    Result := 0
  else if PtInRect(WI.MaxBtnRect, Point(X, Y)) then
    Result := 1
  else if PtInRect(WI.CloseBtnRect, Point(X, Y)) then
    Result := 2;
end;

procedure WLUpdateTitleHover(WI: TWaylandWindowInfo; X, Y: LongInt);
var
  NewHover: Integer;
begin
  if WI = nil then Exit;
  NewHover := WLTitleBtnAt(WI, X, Y);
  if NewHover <> WI.HoverBtn then
  begin
    WI.HoverBtn := NewHover;
    WI.PendingDraw := True;
  end;
end;

procedure TCDWidgetSet.WLHandlePointerEnter(Sender: TWaylandPointer;
  Serial: LongWord; Surface: TWaylandSurface; X, Y: LongInt);
var
  Edges: LongWord;
begin
  if WaylandTrace then Trace(' input',
    Format('pointer enter surface=%p at (%d,%d)', [Pointer(Surface), X, Y]));
  { Wayland requires the client to set the cursor on every pointer enter
    event; without it the cursor shape stays at whatever the previous
    surface owner left it on (manifests as wrong/sticky cursor inside
    our window). Use wp_cursor_shape_v1 if the compositor offers it
    (server provides a themed cursor) -- nothing to fall back to without
    a wl_shm cursor bitmap, and we don't ship one.
    The enter serial doubles as the serial every later set_shape call
    needs, so keep it: without a stored serial the cursor could not
    switch to a resize arrow while moving along an edge, before any
    button press happened. }
  if Serial <> 0 then
  begin
    FWlLastInputSerial := Serial;
    FWlPointerEnterSerial := Serial;
  end;
  FWlPointerFocus := WLFindWindowBySurface(Surface);
  { Surface coordinates are relative to the whole buffer, which starts at
    the shadow ring. Everything below this line (resize edges, CSD hit
    tests, LCL mouse messages) works window-relative. }
  if FWlPointerFocus <> nil then
  begin
    Dec(X, FWlPointerFocus.ShadowMargin);
    Dec(Y, FWlPointerFocus.ShadowMargin);
  end;
  FWlPointerX := X;
  FWlPointerY := Y;
  WLUpdateTitleHover(FWlPointerFocus, X, Y);
  { Entering straight onto an edge (a corner, typically) should already
    show the resize arrow instead of the default cursor. }
  Edges := WLResizeEdgesAt(FWlPointerFocus, X, Y);
  if FWlHasPointerCap and (FWpCursorShapeDev <> nil) then
    FWpCursorShapeDev.SetShape(Serial, WLCursorShapeForEdges(Edges));
  FWlCursorShape := WLCursorShapeForEdges(Edges);
  if (FWlPointerFocus <> nil) and (Y >= FWlPointerFocus.DecorHeight) then
    CallbackMouseMove(FWlPointerFocus, X, Y - FWlPointerFocus.DecorHeight,
      WLCurrentShiftState);
end;

procedure TCDWidgetSet.WLHandlePointerLeave(Sender: TWaylandPointer;
  Serial: LongWord; Surface: TWaylandSurface);
begin
  if (FWlPointerFocus <> nil) and (FWlPointerFocus.HoverBtn >= 0) then
  begin
    FWlPointerFocus.HoverBtn := -1;
    FWlPointerFocus.PendingDraw := True;
  end;
  FWlPointerFocus := nil;
end;

procedure TCDWidgetSet.WLProcessMotion(WI: TWaylandWindowInfo; X, Y: LongInt);
var
  i, NewHover: Integer;
begin
  if WI = nil then Exit;
  WLUpdateTitleHover(WI, X, Y);

  { Self-drawn menu bar: track which top-level entry the pointer is over so
    the strip can highlight it. Only the owner form is redrawn when the
    entry actually changes, so ordinary motion costs nothing. }
  if (WI.MenuHeight > 0) and (Y >= WI.DecorHeight)
     and (Y < WI.DecorHeight + WI.MenuHeight) then
  begin
    NewHover := -1;
    for i := 0 to High(WI.MenuRects) do
      if PtInRect(WI.MenuRects[i], Point(X, Y)) then
      begin
        NewHover := i;
        Break;
      end;
  end
  else
    NewHover := -1;
  if NewHover <> WI.HoverMenuIndex then
  begin
    WI.HoverMenuIndex := NewHover;
    WI.PendingDraw := True;
  end;

  if Y >= WI.DecorHeight then
    CallbackMouseMove(WI, X, Y - WI.DecorHeight, WLCurrentShiftState);
end;

procedure TCDWidgetSet.WLHandlePointerMotion(Sender: TWaylandPointer;
  TimeMs: LongWord; X, Y: LongInt);
var
  WI: TWaylandWindowInfo;
begin
  WI := FWlPointerFocus;
  if WI = nil then Exit;
  { Buffer coordinates -> window coordinates (drop the shadow ring). }
  Dec(X, WI.ShadowMargin);
  Dec(Y, WI.ShadowMargin);
  FWlPointerX := X;
  FWlPointerY := Y;

  { Edge bands get the matching resize arrow instead of whatever the
    control under the pointer asked for. }
  WLSetCursorShape(FWlLastInputSerial,
    WLCursorShapeForEdges(WLResizeEdgesAt(WI, X, Y)));

  WLProcessMotion(WI, X, Y);
end;

{ Pop up the drop-down of one top-level main-menu entry. The popup is a
  throw-away TPopupMenu whose entries clone the original items' captions
  and handlers, because TCDWSPopupMenu.Popup only knows how to render a
  TPopupMenu. The previous popup is freed on the next invocation -- it
  must outlive the click that selects an entry. }
var
  FWLPendingMenuPopup: TPopupMenu = nil;

procedure WLShowMainMenuItem(WI: TWaylandWindowInfo; SX, SY: LongInt);
var
  i, Idx: Integer;
  Item, Clone: TMenuItem;
  PM: TPopupMenu;
begin
  if (WI = nil) or (WI.LCLForm = nil) or (WI.LCLForm.Menu = nil) then Exit;
  Idx := -1;
  for i := 0 to High(WI.MenuRects) do
    if PtInRect(WI.MenuRects[i], Point(SX, SY)) then
    begin
      Idx := i;
      Break;
    end;
  if (Idx < 0) or (Idx >= WI.LCLForm.Menu.Items.Count) then Exit;
  Item := WI.LCLForm.Menu.Items[Idx];
  if Item.Count = 0 then
  begin
    Item.Click;
    Exit;
  end;

  if FWLPendingMenuPopup <> nil then
  begin
    FWLPendingMenuPopup.Free;
    FWLPendingMenuPopup := nil;
  end;

  PM := TPopupMenu.Create(nil);
  for i := 0 to Item.Count - 1 do
  begin
    Clone := TMenuItem.Create(PM);
    Clone.Caption := Item.Items[i].Caption;
    Clone.Enabled := Item.Items[i].Enabled;
    Clone.OnClick := Item.Items[i].OnClick;
    PM.Items.Add(Clone);
  end;
  FWLPendingMenuPopup := PM;
  { Anchor the drop-down on the clicked menu entry: its left edge and its
    bottom edge, widened to the entry. Wayland coordinates are the parent
    surface's, which is what the menu strip is drawn in. }
  CDWidgetset.FWlNextPopupAnchor := Bounds(WI.MenuRects[Idx].Left,
    WI.DecorHeight + WI.MenuHeight,
    WI.MenuRects[Idx].Right - WI.MenuRects[Idx].Left, 1);
  CDWidgetset.FWlHasNextPopupAnchor := True;
  PM.PopUp(WI.MenuRects[Idx].Left, 0);
end;

procedure TCDWidgetSet.WLHandlePointerButton(Sender: TWaylandPointer;
  Serial, TimeMs, Button, State: LongWord);
var
  WI: TWaylandWindowInfo;
begin
  { Stash the serial so wl_data_device.set_selection (clipboard
    ownership) can use it -- the compositor requires the serial of a
    recent input event from this seat. Track the press serial
    separately for xdg_popup.grab, which only accepts a press-flavoured
    serial as a valid grab trigger. }
  FWlLastInputSerial := Serial;
  if State = WL_POINTER_BUTTON_PRESSED then
    FWlLastPressSerial := Serial;
  if WaylandTrace then Trace(' input',
    Format('pointer button=$%x state=%d at (%d,%d) focus=%p',
      [Button, State, FWlPointerX, FWlPointerY, Pointer(FWlPointerFocus)]));
  WI := FWlPointerFocus;
  WLProcessButton(WI, Serial, Button, State, FWlPointerX, FWlPointerY);
end;

procedure TCDWidgetSet.WLProcessButton(WI: TWaylandWindowInfo; Serial, Button,
  State: LongWord; X, Y: LongInt);
var
  PopWI: TWaylandWindowInfo;
  Btn: TMouseButton;
  Known: Boolean;
  i: Integer;
  Edges: LongWord;
begin
  if (WI = nil) or (WI.LCLForm = nil) then Exit;
  Known := True;
  case Button of
    BTN_LEFT:   Btn := mbLeft;
    BTN_RIGHT:  Btn := mbRight;
    BTN_MIDDLE: Btn := mbMiddle;
  else
    Known := False;  { FIXME: side/extra/forward/back buttons not mapped. }
  end;
  if not Known then Exit;

  { wlroots' xdg_popup grab does NOT auto-dismiss on within-app
    outside-clicks: when the focus moves to a same-client parent
    surface, xdg_pointer_grab_button delivers the button event
    normally and keeps the grab active (see wlroots
    types/xdg_shell/wlr_xdg_popup.c -- xdg_pointer_grab_enter
    routes same-client surface focus through wlr_seat_pointer_enter,
    and xdg_pointer_grab_button only ends the grab when send_button
    returns 0, which only happens after focus has been cleared for
    a cross-client surface). The compositor only sends popup_done
    for cross-client outside-clicks. We dismiss any active popup on
    every press whose target surface isn't the popup itself, matching
    the GTK / Qt convention of client-side outside-click handling.
    Iterate backwards because Hide -> ShowHide -> WLTeardownPopup
    flips state during the loop. }
  if State = WL_POINTER_BUTTON_PRESSED then
  begin
    for i := FWlWindowList.Count - 1 downto 0 do
    begin
      PopWI := TWaylandWindowInfo(FWlWindowList[i]);
      if (PopWI = nil) or (PopWI = WI) then Continue;
      if (PopWI.Popup <> nil) and (PopWI.LCLForm <> nil) then
        PopWI.LCLForm.Hide;
    end;
  end;

  { Interactive resize. Mutter advertises no zxdg_decoration_manager_v1, so
    the server draws no frame: there is nothing to grab but our own border
    band, and until this was wired a press on the window edge did nothing at
    all -- the window could only be resized via the maximize button.
    xdg_toplevel.resize hands the drag to the compositor, which then drives
    the size through xdg_toplevel.configure, the same path maximize already
    uses. Checked before the title strip so the top edge / corners win over
    drag-to-move. }
  if (Button = BTN_LEFT) and (State = WL_POINTER_BUTTON_PRESSED)
     and (WI.Toplevel <> nil) then
  begin
    Edges := WLResizeEdgesAt(WI, X, Y);
    if Edges <> XDG_TOPLEVEL_RESIZE_EDGE_NONE then
    begin
      if WaylandTrace then
        Trace(' input', Format('resize start edges=%d at (%d,%d) surface=%dx%d',
          [Edges, X, Y, WI.PoolWidth, WI.PoolHeight]));
      if FWlSeat <> nil then
        WI.Toplevel.Resize(FWlSeat, Serial, Edges);
      Exit;
    end;
  end;

  { Client-side decoration strip: buttons and drag-to-move are handled
    here instead of being forwarded to LCL child controls. }
  if (WI.DecorHeight > 0) and (Y < WI.DecorHeight) then
  begin
    if (Button = BTN_LEFT) and (State = WL_POINTER_BUTTON_PRESSED) then
    begin
      if PtInRect(WI.CloseBtnRect, Point(X, Y)) then
      begin
        WI.ShouldClose := True;
        if WI.LCLForm <> nil then LCLSendCloseQueryMsg(WI.LCLForm);
      end
      else if PtInRect(WI.MaxBtnRect, Point(X, Y)) then
      begin
        if WI.Toplevel <> nil then
        begin
          WI.Maximized := not WI.Maximized;
          if WI.Maximized then WI.Toplevel.SetMaximized
          else WI.Toplevel.UnsetMaximized;
          WI.PendingDraw := True;
        end;
      end
      else if PtInRect(WI.MinBtnRect, Point(X, Y)) then
      begin
        if WI.Toplevel <> nil then WI.Toplevel.SetMinimized;
      end
      else if (WI.Toplevel <> nil) and (FWlSeat <> nil) then
        WI.Toplevel.Move(FWlSeat, Serial);
    end;
    Exit;
  end;

  { Self-drawn main menu strip: open the clicked entry's drop-down and
    keep the event away from the LCL controls, which know nothing about
    this strip (their coordinates start below it). }
  if (WI.MenuHeight > 0) and (Y >= WI.DecorHeight)
     and (Y < WI.DecorHeight + WI.MenuHeight) then
  begin
    if (Button = BTN_LEFT) and (State = WL_POINTER_BUTTON_PRESSED) then
      WLShowMainMenuItem(WI, X, Y);
    Exit;
  end;

  if State = WL_POINTER_BUTTON_PRESSED then
    CallbackMouseDown(WI, X,
      Y - WI.DecorHeight - WI.MenuHeight, Btn, WLCurrentShiftState)
  else
    CallbackMouseUp(WI, X,
      Y - WI.DecorHeight - WI.MenuHeight, Btn, WLCurrentShiftState);
end;

procedure TCDWidgetSet.WLHandleTouchDown(Sender: TWaylandTouch;
  Serial, TimeMs: LongWord; Surface: TWaylandSurface; Id, X, Y: LongInt);
var
  WI: TWaylandWindowInfo;
begin
  if WaylandTrace then Trace(' input',
    Format('touch down id=%d at (%d,%d) surface=%p',
      [Id, X, Y, Pointer(Surface)]));
  { Single primary contact: the LCL models one mouse, so further fingers
    placed while one is down are ignored until that point lifts. }
  if FWlTouchActive then Exit;
  WI := WLFindWindowBySurface(Surface);
  if (WI = nil) or (WI.LCLForm = nil) then Exit;
  FWlTouchActive := True;
  FWlTouchId := Id;
  FWlTouchFocus := WI;
  { Touch serials are valid for clipboard selection and popup grabs just
    like pointer press serials. }
  FWlLastInputSerial := Serial;
  FWlLastPressSerial := Serial;
  { Surface coordinates include the shadow ring, same as wl_pointer. }
  Dec(X, WI.ShadowMargin);
  Dec(Y, WI.ShadowMargin);
  FWlTouchX := X;
  FWlTouchY := Y;
  { A real pointer receives enter/motion before its press; do the same so
    the LCL has the control under the finger hot before the click. }
  if Y >= WI.DecorHeight then
    CallbackMouseMove(WI, X, Y - WI.DecorHeight, WLCurrentShiftState);
  WLProcessButton(WI, Serial, BTN_LEFT, WL_POINTER_BUTTON_PRESSED, X, Y);
end;

procedure TCDWidgetSet.WLHandleTouchMotion(Sender: TWaylandTouch;
  TimeMs: LongWord; Id, X, Y: LongInt);
var
  WI: TWaylandWindowInfo;
begin
  if (not FWlTouchActive) or (Id <> FWlTouchId) then Exit;
  WI := FWlTouchFocus;
  if WI = nil then Exit;
  Dec(X, WI.ShadowMargin);
  Dec(Y, WI.ShadowMargin);
  FWlTouchX := X;
  FWlTouchY := Y;
  WLProcessMotion(WI, X, Y);
end;

procedure TCDWidgetSet.WLHandleTouchUp(Sender: TWaylandTouch;
  Serial, TimeMs: LongWord; Id: LongInt);
var
  WI: TWaylandWindowInfo;
begin
  if (not FWlTouchActive) or (Id <> FWlTouchId) then Exit;
  if WaylandTrace then Trace(' input',
    Format('touch up id=%d at (%d,%d)', [Id, FWlTouchX, FWlTouchY]));
  WI := FWlTouchFocus;
  if Serial <> 0 then
    FWlLastInputSerial := Serial;
  if WI <> nil then
    WLProcessButton(WI, Serial, BTN_LEFT, WL_POINTER_BUTTON_RELEASED,
      FWlTouchX, FWlTouchY);
  if (WI <> nil) and (WI.HoverBtn >= 0) then
  begin
    WI.HoverBtn := -1;
    WI.PendingDraw := True;
  end;
  FWlTouchFocus := nil;
  FWlTouchActive := False;
end;

function TCDWidgetSet.WLSendWheelMsg(ATarget: TControl; X, Y, Delta: Integer;
  Horizontal: Boolean): Boolean;
var
  Mess: TLMMouseEvent;
begin
  Result := False;
  if ATarget = nil then Exit;
  { LCLMessageGlue only offers the vertical message, and its coordinate
    arguments are SmallInt. Both messages are built here so the horizontal
    axis (touchpads, Shift+wheel) goes through the same path: TControl
    handles LM_MOUSEHWHEEL in WMMouseHWheel -> DoMouseWheelHorz. }
  FillChar(Mess, SizeOf(Mess), 0);
  if Horizontal then Mess.Msg := LM_MOUSEHWHEEL else Mess.Msg := LM_MOUSEWHEEL;
  Mess.X := X;
  Mess.Y := Y;
  Mess.WheelDelta := Delta;
  Mess.State := WLCurrentShiftState;
  { DeliverMessage returns Message.Result, which TControl.WMMouseWheel sets
    to 1 only when the control (or its OnMouseWheel handler) took it. }
  Result := DeliverMessage(ATarget, Mess) <> 0;
end;

function TCDWidgetSet.WLDeliverWheel(WI: TWaylandWindowInfo;
  X, Y, Delta: Integer; Horizontal: Boolean): Boolean;
var
  Target: TWinControl;
  C: TControl;
  Scrolled: TScrollingWinControl;
  P: TPoint;
  Step: Integer;
begin
  Result := False;
  if (WI = nil) or (WI.LCLForm = nil) then Exit;

  { A plain mouse has one wheel; Shift is the portable way to ask for the
    other axis (same convention as GTK/Qt). Only touchpads report a real
    horizontal axis, which arrives here already flagged. }
  if (not Horizontal) and (ssShift in WLCurrentShiftState) then
    Horizontal := True;

  { Route to the control under the cursor -- sending it to the form instead
    would leave the LCL default, which scrolls the *focused* control and does
    the wrong thing when the cursor is over a different one. }
  Target := FindControlWhichReceivedEvent(WI.LCLForm, WI.Children, X, Y);
  if Target = nil then Target := WI.LCLForm;
  P := FormPosToControlPos(Target, X, Y);
  if WLSendWheelMsg(Target, P.X, P.Y, Delta, Horizontal) then
  begin
    Result := True;
    Exit;
  end;

  { Nothing consumed it. TControl.WMMouseWheel calls `inherited` when
    DoMouseWheel returns False, and the chain stops at TWinControl: the LCL
    does not bubble the wheel to the parent. Native widgetsets do not need
    one -- GTK/Qt scroll the viewport inside their own widget -- but
    CustomDrawn has no native viewport, so a wheel over a TScrollBox item (or
    over the hosted scrollbar itself, which has no wheel handling either)
    would be dropped and the box would never scroll. Walk up to the nearest
    scrolling container and move its bar instead. }
  C := Target;
  while (C <> nil) and (not (C is TScrollingWinControl)) do
    C := C.Parent;
  if C = nil then Exit;
  Scrolled := TScrollingWinControl(C);

  Step := Mouse.WheelScrollLines;
  if Step <= 0 then Step := 3;
  Step := Step * 16;  { ~WheelScrollLines text lines per notch at 96 dpi }
  if Delta > 0 then Step := -Step;  { wheel up = content moves back }
  if Horizontal then
    Scrolled.HorzScrollBar.Position := Scrolled.HorzScrollBar.Position + Step
  else
    Scrolled.VertScrollBar.Position := Scrolled.VertScrollBar.Position + Step;
  Result := True;
end;

procedure TCDWidgetSet.WLHandlePointerAxis(Sender: TWaylandPointer;
  TimeMs, Axis: LongWord; Value: TWlFixed);
var
  WI: TWaylandWindowInfo;
  Delta: SmallInt;
  Horizontal: Boolean;
begin
  WI := FWlPointerFocus;
  if (WI = nil) or (WI.LCLForm = nil) then Exit;
  if Value = 0 then Exit;
  case Axis of
    WL_POINTER_AXIS_VERTICAL_SCROLL:   Horizontal := False;
    WL_POINTER_AXIS_HORIZONTAL_SCROLL: Horizontal := True;
  else
    Exit;
  end;
  { Wayland axis value is wl_fixed in surface units (roughly pixel rows
    scrolled). Wayland convention: positive = scroll down; LCL/Win
    convention: positive = scroll up; hence the negation. Every axis event is
    rounded to one notch -- LCL's WHEEL_DELTA convention -- which keeps a
    touchpad's fine-grained stream from turning into a runaway scroll. }
  if Value > 0 then Delta := -120 else Delta := 120;
  { The strip above the client area (title bar / menu) is chrome: a wheel
    there has nowhere to go. }
  if FWlPointerY < WI.DecorHeight + WI.MenuHeight then Exit;
  WLDeliverWheel(WI, FWlPointerX, FWlPointerY - WI.DecorHeight - WI.MenuHeight,
    Delta, Horizontal);
end;

procedure TCDWidgetSet.WLHandleKeymap(Sender: TWaylandKeyboard;
  Format: LongWord; Fd: cint; Size: LongWord);
begin
  { FIXME: We close the fd without using the keymap. A real
    implementation would mmap it (Format=1 means xkb_v1) and feed
    the bytes to xkbcommon for layout-correct character translation
    and modifier state. For now we use a hardcoded US-QWERTY map. }
  if Fd >= 0 then FpClose(Fd);
end;

procedure TCDWidgetSet.WLHandleKeyboardEnter(Sender: TWaylandKeyboard;
  Serial: LongWord; Surface: TWaylandSurface);
var
  FocusedForm: TCustomForm;
begin
  FWlKeyboardFocus := WLFindWindowBySurface(Surface);
  if WaylandTrace then Trace(' input',
    Format('keyboard ENTER surface=%p focus=%p',
      [Pointer(Surface), Pointer(FWlKeyboardFocus)]));
  { The compositor gave our toplevel keyboard focus. Tell the LCL:
    1. LM_ACTIVATE/WA_ACTIVE keeps TCustomForm.FActive in sync and
       raises Application.OnActivate.
    2. LM_SETFOCUS lets TCustomForm.WndProc route focus to its
       ActiveControl, which runs SetFocusedControl ->
       Screen.SetFocusedForm -> CM_ACTIVATE -> FormActivate.
       Without this the LCL form never becomes active. }
  if (FWlKeyboardFocus <> nil) and (FWlKeyboardFocus.LCLForm <> nil) then
  begin
    FocusedForm := FWlKeyboardFocus.LCLForm;
    LCLSendActivateMsg(FocusedForm, WA_ACTIVE, False);
    FocusedForm.Perform(LM_SETFOCUS, 0, 0);
  end;
end;

procedure TCDWidgetSet.WLHandleKeyboardLeave(Sender: TWaylandKeyboard;
  Serial: LongWord; Surface: TWaylandSurface);
var
  FocusedForm: TCustomForm;
begin
  { Deactivate before dropping the focus reference. }
  if (FWlKeyboardFocus <> nil) and (FWlKeyboardFocus.LCLForm <> nil) then
  begin
    FocusedForm := FWlKeyboardFocus.LCLForm;
    LCLSendActivateMsg(FocusedForm, WA_INACTIVE, False);
    FocusedForm.Perform(LM_KILLFOCUS, 0, 0);
  end;
  FWlKeyboardFocus := nil;
  { Drop any held modifier state so we don't leak into the next focus. }
  FWlShiftHeld := False;
  FWlCtrlHeld  := False;
  FWlAltHeld   := False;
end;

{ Linux evdev keycode -> Windows VK_*. Covers the common keys for a
  US-QWERTY layout. FIXME: not exhaustive; numpad, media keys, and
  most non-US keys are missing. }
function WLEvdevToVK(Code: LongWord): Word;
begin
  case Code of
    1:   Result := VK_ESCAPE;
    2..10: Result := VK_1 + (Code - 2);                  { 1..9 }
    11:  Result := VK_0;
    12:  Result := VK_OEM_MINUS;
    13:  Result := VK_OEM_PLUS;
    14:  Result := VK_BACK;
    15:  Result := VK_TAB;
    16:  Result := VK_Q;  17: Result := VK_W;  18: Result := VK_E;
    19:  Result := VK_R;  20: Result := VK_T;  21: Result := VK_Y;
    22:  Result := VK_U;  23: Result := VK_I;  24: Result := VK_O;
    25:  Result := VK_P;
    26:  Result := VK_OEM_4;   { [ }
    27:  Result := VK_OEM_6;   { ] }
    28:  Result := VK_RETURN;
    29:  Result := VK_LCONTROL;
    30:  Result := VK_A;  31: Result := VK_S;  32: Result := VK_D;
    33:  Result := VK_F;  34: Result := VK_G;  35: Result := VK_H;
    36:  Result := VK_J;  37: Result := VK_K;  38: Result := VK_L;
    39:  Result := VK_OEM_1;   { ; }
    40:  Result := VK_OEM_7;   { ' }
    41:  Result := VK_OEM_3;   { ` }
    42:  Result := VK_LSHIFT;
    43:  Result := VK_OEM_5;   { \ }
    44:  Result := VK_Z;  45: Result := VK_X;  46: Result := VK_C;
    47:  Result := VK_V;  48: Result := VK_B;  49: Result := VK_N;
    50:  Result := VK_M;
    51:  Result := VK_OEM_COMMA;
    52:  Result := VK_OEM_PERIOD;
    53:  Result := VK_OEM_2;   { / }
    54:  Result := VK_RSHIFT;
    56:  Result := VK_LMENU;   { Left Alt }
    57:  Result := VK_SPACE;
    58:  Result := VK_CAPITAL;
    59..68: Result := VK_F1 + (Code - 59);   { F1..F10 }
    87:  Result := VK_F11;
    88:  Result := VK_F12;
    97:  Result := VK_RCONTROL;
    100: Result := VK_RMENU;   { Right Alt }
    102: Result := VK_HOME;
    103: Result := VK_UP;
    104: Result := VK_PRIOR;   { PageUp }
    105: Result := VK_LEFT;
    106: Result := VK_RIGHT;
    107: Result := VK_END;
    108: Result := VK_DOWN;
    109: Result := VK_NEXT;    { PageDown }
    110: Result := VK_INSERT;
    111: Result := VK_DELETE;
    125: Result := VK_LWIN;
    126: Result := VK_RWIN;
  else
    Result := 0;
  end;
end;

{ Convert evdev keycode to a printable ASCII character given current
  modifiers. US-QWERTY hardcoded. Returns 0 for non-printable keys.
  FIXME: ignores capslock; non-US layouts need keymap support. }
function WLEvdevToChar(Code: LongWord; Shifted: Boolean): Char;
const
  Lower: array[0..127] of Char = (
    {0..15}    #0, #27, '1','2','3','4','5','6','7','8','9','0','-','=', #8, #9,
    {16..31}   'q','w','e','r','t','y','u','i','o','p','[',']', #13, #0, 'a','s',
    {32..47}   'd','f','g','h','j','k','l',';',#39, '`', #0, '\','z','x','c','v',
    {48..63}   'b','n','m',',','.','/', #0, '*', #0,' ', #0, #0, #0, #0, #0, #0,
    {64..79}   #0, #0, #0, #0, #0, #0, #0, '7','8','9','-','4','5','6','+','1',
    {80..95}   '2','3','0','.', #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0,
    {96..111}  #13, #0, '/', #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0,
    {112..127} #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0
  );
  Upper: array[0..127] of Char = (
    {0..15}    #0, #27, '!','@','#','$','%','^','&','*','(',')','_','+', #8, #9,
    {16..31}   'Q','W','E','R','T','Y','U','I','O','P','{','}', #13, #0, 'A','S',
    {32..47}   'D','F','G','H','J','K','L',':','"','~', #0, '|','Z','X','C','V',
    {48..63}   'B','N','M','<','>','?', #0, '*', #0,' ', #0, #0, #0, #0, #0, #0,
    {64..79}   #0, #0, #0, #0, #0, #0, #0, '7','8','9','-','4','5','6','+','1',
    {80..95}   '2','3','0','.', #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0,
    {96..111}  #13, #0, '/', #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0,
    {112..127} #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0, #0
  );
begin
  if Code > 127 then Exit(#0);
  if Shifted then Result := Upper[Code]
  else            Result := Lower[Code];
end;

procedure TCDWidgetSet.WLHandleKey(Sender: TWaylandKeyboard;
  Serial, TimeMs, Key, State: LongWord);
var
  WI: TWaylandWindowInfo;
  VK: Word;
  Ch: Char;
begin
  { Stash the serial; see comment in WLHandlePointerButton. }
  FWlLastInputSerial := Serial;
  if WaylandTrace then Trace(' input',
    Format('keyboard key evdev=%d state=%d focus=%p',
      [Key, State, Pointer(FWlKeyboardFocus)]));
  WI := FWlKeyboardFocus;
  if (WI = nil) or (WI.LCLForm = nil) then Exit;

  VK := WLEvdevToVK(Key);
  if VK = 0 then Exit;

  if State = WL_KEYBOARD_KEY_PRESSED then
  begin
    CallbackKeyDown(WI, VK);
    { Our hardcoded US-QWERTY keymap is modifier-agnostic: it returns
      the printable letter even with Ctrl/Alt held, which would land
      'c' / 'v' / 'x' in the edit on a clipboard chord. Skip the
      char delivery when Ctrl or Alt is held -- the chord still
      reaches OnKeyDown via CallbackKeyDown above. }
    if not (FWlCtrlHeld or FWlAltHeld) then
    begin
      Ch := WLEvdevToChar(Key, FWlShiftHeld);
      if Ch <> #0 then
        CallbackKeyChar(WI, 0, Ch);
    end;
  end
  else
    CallbackKeyUp(WI, VK);
end;

procedure TCDWidgetSet.WLHandleKeyMods(Sender: TWaylandKeyboard;
  Serial, ModsDepressed, ModsLatched, ModsLocked, Group: LongWord);
const
  { Standard XKB modifier-mask bit positions: Shift / Lock / Control /
    Mod1..Mod5 are the X11 modifier indices that XKB inherits and
    Wayland forwards verbatim in wl_keyboard.modifiers. }
  XKB_MOD_SHIFT = 1 shl 0;
  XKB_MOD_LOCK  = 1 shl 1;     { caps lock (X11 'Lock' index) }
  XKB_MOD_CTRL  = 1 shl 2;
  { Mod1..Mod5 are virtual indices the keymap re-binds; the names
    below are the bindings used by typical desktop keymaps (US, GB, DE, FR,
    dvorak, ...), but a custom xkb_compatibility section
    could put Num Lock on any of Mod2..Mod5 in principle. }
  XKB_MOD_MOD1  = 1 shl 3;     { almost always Alt }
  XKB_MOD_MOD2  = 1 shl 4;     { almost always Num Lock }
var
  Active: LongWord;
begin
  { Active modifiers = depressed (held physically) | latched (one-shot
    that fires on the next key, e.g. sticky-keys). Locked is the
    sticky toggle state (caps lock / num lock) and lives separately
    so it doesn't appear as ssShift / ssAlt during typing. }
  Active := ModsDepressed or ModsLatched;
  FWlShiftHeld  := (Active and XKB_MOD_SHIFT) <> 0;
  FWlCtrlHeld   := (Active and XKB_MOD_CTRL)  <> 0;
  FWlAltHeld    := (Active and XKB_MOD_MOD1)  <> 0;
  FWlCapsLocked := (ModsLocked and XKB_MOD_LOCK) <> 0;
  FWlNumLocked  := (ModsLocked and XKB_MOD_MOD2) <> 0;
end;

{ ------------------------------------------------------------------
  zwp_text_input_v3 (IME / kanji / virtual keyboard / speech-to-text)

  Enter / leave bracket the surface that has text-input focus. The
  preedit / commit / delete events are double-buffered per the spec
  and applied atomically on the next done, in this order:
    1. clear old preedit
    2. delete_surrounding_text(before, after)
    3. insert commit_string at cursor
    4. (caller re-sends set_surrounding_text)
    5. set new preedit at cursor
    6. place cursor inside preedit
  ------------------------------------------------------------------ }

{ Helper: resolve the LCL TCDEdit (the injected drawer-rendered edit)
  living behind an LCL TCustomEdit's handle. Returns nil if the LCL
  control has no handle yet, or if the handle's CDControl isn't a
  TCDEdit (TCDIntfEdit / TCDIntfSpinEdit / TCDIntfComboBox all derive
  from TCDEdit so the cast is safe for any of those). }
function CDIntfEditFromLCL(LCLEdit: TWinControl): TCDEdit;
var
  WSCtrl: TCDWinControl;
begin
  Result := nil;
  if (LCLEdit = nil) or (LCLEdit.Handle = 0) then Exit;
  WSCtrl := TCDWinControl(LCLEdit.Handle);
  if (WSCtrl = nil) or (WSCtrl.CDControl = nil) then Exit;
  if WSCtrl.CDControl is TCDEdit then
    Result := TCDEdit(WSCtrl.CDControl);
end;

{ Helper: walk parent chain from an LCL control to its TCustomForm
  and return the form's TWaylandWindowInfo, nil if not on a Wayland-
  hosted form. Mirrors TWinControl.GetParentForm but stops at the
  first ancestor whose Handle is a registered WI (which is, for our
  backend, exactly TCustomForm-class controls). }
function TCDWidgetSet.WLFindFormWindowInfo(LCLCtrl: TWinControl): TWaylandWindowInfo;
var
  P: TWinControl;
  i: Integer;
begin
  Result := nil;
  P := LCLCtrl;
  while P <> nil do
  begin
    if P.HandleAllocated then
      for i := 0 to FWlWindowList.Count - 1 do
        if TWaylandWindowInfo(FWlWindowList[i]).LCLForm = P then
          Exit(TWaylandWindowInfo(FWlWindowList[i]));
    P := P.Parent;
  end;
end;

procedure TCDWidgetSet.WLHandleTextInputEnter(Sender: TZwpTextInputV3;
  Surface: TWaylandSurface);
begin
  FTextInputFocus := WLFindWindowBySurface(Surface);
  { Per spec, enter invalidates all prior state. Drop any pending
    composition we hadn't applied yet. }
  FTIPendingPreedit := False; FTIPendingPreeditText := '';
  FTIPendingCommit  := False; FTIPendingCommitText  := '';
  FTIPendingDelete  := False;
  FTextInputEnabled := False;
  { Now that the surface is focused, send the enable + state +
    commit the spec wants. We deferred this when the LCL set focus
    on a control that wants IME because at the time the surface
    wasn't focused yet (auto-focus on form show fires the LCL focus
    change before the compositor delivers keyboard focus), and per
    spec "the focused surface must commit ... enable" -- behaviour
    when committing on a non-focused surface is unspecified, and in
    practice sway never activates the IME bridge in that case. }
  if (FImeDesiredEdit <> nil) and (FZwpTextInput <> nil) then
    WLPushTextInputEnable;
end;

procedure TCDWidgetSet.WLHandleTextInputLeave(Sender: TZwpTextInputV3;
  Surface: TWaylandSurface);
begin
  if FTextInputFocus = WLFindWindowBySurface(Surface) then
    FTextInputFocus := nil;
  FTextInputEnabled := False;
  FTIPendingPreedit := False;
  FTIPendingCommit  := False;
  FTIPendingDelete  := False;
end;

procedure TCDWidgetSet.WLHandleTextInputPreedit(Sender: TZwpTextInputV3;
  const Text: AnsiString; CursorBegin, CursorEnd: LongInt);
begin
  FTIPendingPreedit := True;
  FTIPendingPreeditText := Text;
  FTIPendingPreeditB := CursorBegin;
  FTIPendingPreeditE := CursorEnd;
end;

procedure TCDWidgetSet.WLHandleTextInputCommit(Sender: TZwpTextInputV3;
  const Text: AnsiString);
begin
  FTIPendingCommit := True;
  FTIPendingCommitText := Text;
end;

procedure TCDWidgetSet.WLHandleTextInputDelete(Sender: TZwpTextInputV3;
  BeforeLength, AfterLength: LongWord);
begin
  FTIPendingDelete := True;
  FTIPendingDeleteB := BeforeLength;
  FTIPendingDeleteA := AfterLength;
end;

procedure TCDWidgetSet.WLHandleTextInputDone(Sender: TZwpTextInputV3;
  Serial: LongWord);
var
  LCLForm: TCustomForm;
  LCLEdit: TWinControl;
  Edit: TCDEdit;
  Line, Left, Right, Inserted: AnsiString;
  CaretByte, NewCaretByte, BeforeBytes, AfterBytes, LineByteLen: Integer;
  WSCtrl: TCDWinControl;
  ListBox: TCDListBox;
begin
  { Apply pending state atomically per the spec's six-step order.
    All offsets in the protocol are in BYTES; UTF8Copy / Length etc.
    are byte-based on AnsiString in FPC, which lines up. }
  if FTextInputFocus = nil then Exit;
  { Modal gating: TCDWidgetSet.EnableWindow flips InputDisabled on a
    form when Screen.DisableForms walks past it during ShowModal.
    Mouse / key callbacks already short-circuit on that flag; do the
    same here so pending text input cannot modify controls on the
    disabled parent form while a modal dialog is active. Drop pending
    state too so the next done after re-enabling starts clean. }
  if FTextInputFocus.InputDisabled then
  begin
    FTIPendingPreedit := False;
    FTIPendingCommit  := False;
    FTIPendingDelete  := False;
    Exit;
  end;
  LCLForm := FTextInputFocus.LCLForm;
  if (LCLForm = nil) or (LCLForm.ActiveControl = nil) then Exit;
  LCLEdit := LCLForm.ActiveControl;
  { Form.ActiveControl is the injected inner TCDIntfEdit, not the
    LCL-side TCustomEdit; walk up so the type checks below match.
    Mirrors WLEnableTextInputForEdit. }
  if IsIntfControl(LCLEdit) and (LCLEdit.Parent <> nil) then
    LCLEdit := LCLEdit.Parent;

  { Non-Edit branch: TCustomListBox uses commit_string for type-ahead
    search. Pre-edit isn't drawn (no caret to draw it at), and
    delete_surrounding_text doesn't apply. Feed the committed text to
    the listbox's TypeAheadAdvance. Other non-Edit, non-ListBox
    focus targets ignore IME entirely. }
  if not (LCLEdit is TCustomEdit) then
  begin
    if LCLEdit is TCustomListBox then
    begin
      WSCtrl := TCDWinControl(LCLEdit.Handle);
      if (WSCtrl <> nil) and (WSCtrl.CDControl is TCDListBox) then
      begin
        ListBox := TCDListBox(WSCtrl.CDControl);
        if FTIPendingCommit and (FTIPendingCommitText <> '') then
        begin
          ListBox.TypeAheadAdvance(FTIPendingCommitText);
          FWlLastImeCommit := FTIPendingCommitText;
        end;
      end;
    end;
    if FTIPendingPreedit then
      FWlLastImePreedit := FTIPendingPreeditText;
    FTIPendingPreedit := False; FTIPendingPreeditText := '';
    FTIPendingCommit  := False; FTIPendingCommitText  := '';
    FTIPendingDelete  := False;
    Exit;
  end;

  Edit := CDIntfEditFromLCL(LCLEdit);
  if Edit = nil then Exit;

  { Step 1: clear old preedit. Replace it with the normal caret. }
  Edit.SetPreedit('', -1, -1);

  { preedit_string and commit_string replace any existing selection
    before applying new text. Keep delete_surrounding_text on the same
    path because it also mutates the edit buffer; clearing selection
    first keeps SelStart / SelLength consistent with the shortened
    line used by the caret recompute below. }
  if Edit.IsSomethingSelected and
     ((FTIPendingPreedit and (FTIPendingPreeditText <> ''))
      or (FTIPendingCommit and (FTIPendingCommitText <> ''))
      or FTIPendingDelete) then
    Edit.DoDeleteSelection;

  { Steps 2 + 3 operate on Edit's current line. CaretByte is the byte
    offset of the caret within the line (single-line edits — multi-
    line preedit is out of scope). For simple ASCII the byte offset
    equals the UTF-8 char index times 1; for multibyte chars the
    edit's internal CaretPos is in UTF-8 chars, so we have to convert
    via UTF8Copy. }
  Line := Edit.GetCurrentLine;
  CaretByte := Length(UTF8Copy(Line, 1, Edit.CaretPos.X));
  NewCaretByte := CaretByte;

  if FTIPendingDelete then
  begin
    LineByteLen := Length(Line);
    BeforeBytes := FTIPendingDeleteB;
    AfterBytes  := FTIPendingDeleteA;
    if BeforeBytes > CaretByte then BeforeBytes := CaretByte;
    if AfterBytes  > LineByteLen - CaretByte then
      AfterBytes := LineByteLen - CaretByte;
    Left  := Copy(Line, 1, CaretByte - BeforeBytes);
    Right := Copy(Line, CaretByte + AfterBytes + 1, MaxInt);
    Line := Left + Right;
    NewCaretByte := CaretByte - BeforeBytes;
  end;

  if FTIPendingCommit and (FTIPendingCommitText <> '') then
  begin
    Inserted := FTIPendingCommitText;
    Left  := Copy(Line, 1, NewCaretByte);
    Right := Copy(Line, NewCaretByte + 1, MaxInt);
    Line := Left + Inserted + Right;
    NewCaretByte := NewCaretByte + Length(Inserted);
    FWlLastImeCommit := Inserted;
  end;

  if FTIPendingDelete or (FTIPendingCommit and (FTIPendingCommitText <> '')) then
  begin
    Edit.SetCurrentLine(Line);
    { Convert byte offset back to UTF-8 char index. }
    Edit.CaretPos := Point(UTF8Length(Copy(Line, 1, NewCaretByte)),
                           Edit.CaretPos.Y);
    { The edit buffer changed; keep the empty selection anchored at
      the recomputed caret so later selection reads use valid offsets. }
    Edit.SetSelStartX(Edit.CaretPos.X);
    Edit.SetSelLength(0);
  end;

  { Step 5: set new preedit. Empty preedit clears -- already done
    in step 1, so only re-set if non-empty. }
  if FTIPendingPreedit then
  begin
    if FTIPendingPreeditText <> '' then
      Edit.SetPreedit(FTIPendingPreeditText,
                      FTIPendingPreeditB, FTIPendingPreeditE);
    FWlLastImePreedit := FTIPendingPreeditText;
  end;

  { Pending state consumed. }
  FTIPendingPreedit := False; FTIPendingPreeditText := '';
  FTIPendingCommit  := False; FTIPendingCommitText  := '';
  FTIPendingDelete  := False;

  { Re-send surrounding text + cursor rectangle so the IME knows
    where the field is now. Per spec step 4. }
  if FTextInputEnabled then
    WLPushTextInputContext(LCLEdit);
end;

{ Wire-side enable. Sends enable + state + commit on the v3 object
  for FImeDesiredEdit. Caller must have ensured FImeDesiredEdit is
  set, FZwpTextInput is bound, and -- critically -- the surface is
  focused (FTextInputFocus <> nil), since v3 spec says "the focused
  surface must commit zwp_text_input_v3.enable" and sway refuses to
  activate the input-method bridge for an enable that
  arrived before its enter event. }
procedure TCDWidgetSet.WLPushTextInputEnable;
begin
  FZwpTextInput.Enable;
  FZwpTextInput.SetContentType([], tipNormal);
  WLPushTextInputContext(FImeDesiredEdit);
  FZwpTextInput.Commit;
  FTextInputEnabled := True;
  FWlDisplay.Connection.Flush;
end;

{ LCL focus moved TO a keyboard-input control. Stash the intent;
  only push enable on the wire if the surface is already focused
  (text_input.enter has fired). Otherwise WLHandleTextInputEnter
  picks up the deferred enable when focus arrives. }
procedure TCDWidgetSet.WLEnableTextInputForEdit(LCLEdit: TWinControl);
begin
  if FZwpTextInput = nil then Exit;        { compositor has no v3 (e.g. mutter) }
  if LCLEdit = nil then Exit;
  { Screen.ActiveControl is the injected inner TCDIntfEdit, not the
    user-facing TEdit; walk up so the type checks below see the LCL
    control. Mirrors the walk in WLHandleTextInputDone. }
  if IsIntfControl(LCLEdit) and (LCLEdit.Parent <> nil) then
    LCLEdit := LCLEdit.Parent;
  { Accept TCustomEdit (full IME with preedit) and TCustomListBox
    (commit_string drives type-ahead search). Other control types are
    skipped because they do not consume text-input commits. }
  if not ((LCLEdit is TCustomEdit) or (LCLEdit is TCustomListBox)) then Exit;
  FImeDesiredEdit := LCLEdit;
  if FTextInputFocus <> nil then
    WLPushTextInputEnable;
end;

procedure TCDWidgetSet.WLDisableTextInput;
begin
  FImeDesiredEdit := nil;
  if FZwpTextInput = nil then Exit;
  if not FTextInputEnabled then Exit;        { nothing to disable on the wire }
  FZwpTextInput.Disable;
  FZwpTextInput.Commit;
  FWlDisplay.Connection.Flush;
  FTextInputEnabled := False;
end;

procedure TCDWidgetSet.WLPushTextInputContext(LCLEdit: TWinControl);
var
  Edit: TCDEdit;
  WI:   TWaylandWindowInfo;
  Surrounding: AnsiString;
  CaretByte: Integer;
  R: TRect;
  CtlOriginInForm: TPoint;
begin
  if FZwpTextInput = nil then Exit;
  if LCLEdit = nil then Exit;

  { Edit-style targets: report surrounding text + caret rectangle. }
  Edit := CDIntfEditFromLCL(LCLEdit);
  if Edit <> nil then
  begin
    Surrounding := Edit.GetCurrentLine;
    CaretByte := Length(UTF8Copy(Surrounding, 1, Edit.CaretPos.X));
    FZwpTextInput.SetSurroundingText(Surrounding, CaretByte, CaretByte);
    FZwpTextInput.SetTextChangeCause(ticOther);

    { Cursor rectangle in surface-local coords. The injected control's
      pixel rect is in client coords; translate to the form's surface. }
    R := Edit.GetCaretPixelRect;
    CtlOriginInForm := Point(0, 0);
    WI := WLFindFormWindowInfo(LCLEdit);
    if WI <> nil then
      CtlOriginInForm := LCLEdit.ClientToParent(Point(0, 0), WI.LCLForm);
    FZwpTextInput.SetCursorRectangle(
      CtlOriginInForm.X + R.Left,
      CtlOriginInForm.Y + R.Top,
      R.Right - R.Left,
      R.Bottom - R.Top);
    Exit;
  end;

  { ListBox: no caret, no per-line text. Send the listbox's bounding
    rect as the cursor rectangle so an OSK / candidate window pops up
    near it. Surrounding text is empty (no per-row context to report). }
  if LCLEdit is TCustomListBox then
  begin
    FZwpTextInput.SetSurroundingText('', 0, 0);
    FZwpTextInput.SetTextChangeCause(ticOther);
    CtlOriginInForm := Point(0, 0);
    WI := WLFindFormWindowInfo(LCLEdit);
    if WI <> nil then
      CtlOriginInForm := LCLEdit.ClientToParent(Point(0, 0), WI.LCLForm);
    FZwpTextInput.SetCursorRectangle(
      CtlOriginInForm.X, CtlOriginInForm.Y,
      LCLEdit.Width, LCLEdit.Height);
  end;
end;

function TCDWidgetSet.GetAppHandle: TLCLHandle;
begin
  Result := TLCLHandle(FWlDisplay);
end;

procedure TCDWidgetSet.BackendCreate;
begin
  if Application.ApplicationType = atDefault then
    Application.ApplicationType := atDesktop;
  if Application.LayoutAdjustmentPolicy = lapDefault then
    Application.LayoutAdjustmentPolicy := lapFixedLayout;

  { Connect to the Wayland compositor }
  FWlDisplay := TWaylandDisplay.Create;
  FWlDisplay.Connection.Connect(WaylandSocketPath);

  FWlRegistry := FWlDisplay.GetRegistry;
  FWlRegistry.OnGlobal := @WLHandleGlobal;

  { Two roundtrips: the first delivers globals, the second ensures
    binds are processed by the compositor. }
  FWlDisplay.Roundtrip;
  FWlDisplay.Roundtrip;

  if FWlCompositor = nil then
    raise Exception.Create('Wayland: compositor does not advertise wl_compositor');
  if FWlShm = nil then
    raise Exception.Create('Wayland: compositor does not advertise wl_shm');
  if FXdgWmBase = nil then
    raise Exception.Create('Wayland: compositor does not advertise xdg_wm_base');

  { Open the per-seat data device for clipboard ops. Both globals are
    already bound by the registry roundtrip above; if either is missing
    the compositor doesn't support the clipboard protocol and we leave
    FWlDataDevice nil (clipboard ops will return False / no-op). }
  if (FWlDataDeviceManager <> nil) and (FWlSeat <> nil) then
    FWlDataDevice := FWlDataDeviceManager.GetDataDevice(FWlSeat);

  { Open the per-seat zwp_text_input_v3 for IME ops (kanji input via
    ibus, virtual keyboard, speech-to-text, dead-key composition).
    As with the data device above, leave FZwpTextInput nil if the
    compositor doesn't advertise the protocol (most notably
    GNOME/mutter); Show/HideVirtualKeyboard then becomes a no-op. }
  if (FZwpTextInputMgr <> nil) and (FWlSeat <> nil) then
  begin
    FZwpTextInput := FZwpTextInputMgr.GetTextInput(FWlSeat);
    FZwpTextInput.OnEnter                 := @WLHandleTextInputEnter;
    FZwpTextInput.OnLeave                 := @WLHandleTextInputLeave;
    FZwpTextInput.OnPreeditString         := @WLHandleTextInputPreedit;
    FZwpTextInput.OnCommitString          := @WLHandleTextInputCommit;
    FZwpTextInput.OnDeleteSurroundingText := @WLHandleTextInputDelete;
    FZwpTextInput.OnDone                  := @WLHandleTextInputDone;
  end;

  FWlWindowList := TFPList.Create;
  FWlTimerList  := TFPList.Create;

  { ScreenDC scratch surface. Wayland gives us no concept of "the screen
    DC", so we use a 1x1 placeholder; per-form drawing happens on the
    form's own canvas. }
  ScreenBitmapWidth := 1;
  ScreenBitmapHeight := 1;
  ScreenBitmapRawImage.Description.Init_BPP32_A8R8G8B8_BIO_TTB(ScreenBitmapWidth, ScreenBitmapHeight);
  ScreenBitmapRawImage.CreateData(True);
  ScreenImage := TLazIntfImage.Create(ScreenBitmapRawImage, True);
  ScreenDC := TLazCanvas.Create(ScreenImage);
  ScreenFormat := clfBGRA32;
end;

procedure TCDWidgetSet.BackendDestroy;
var
  i: Integer;
begin
  if WaylandTrace then Trace('  loop', 'BackendDestroy enter');
  if Assigned(ScreenDC) then ScreenDC.Free;
  if Assigned(ScreenImage) then ScreenImage.Free;
  if Assigned(FWlTimerList) then
  begin
    for i := 0 to FWlTimerList.Count - 1 do
      TWLTimer(FWlTimerList[i]).Free;
    FWlTimerList.Free;
  end;
  if Assigned(FWlWindowList) then FWlWindowList.Free;
  if Assigned(FWlDisplay) then FWlDisplay.Free;
  FWlDisplay := nil;
  FWlCompositor := nil;
  FWlShm := nil;
  FXdgWmBase := nil;
  FXdgActivation := nil;
  FWlRegistry := nil;
end;

procedure TCDWidgetSet.AppInit(var ScreenInfo: TScreenInfo);
begin
  { Thread that runs the LCL; SendMessage delivers directly when called here. }
  FLCLThreadID := GetCurrentThreadID;
  ScreenInfo.PixelsPerInchX := 96;
  ScreenInfo.PixelsPerInchY := 96;
  ScreenInfo.ColorDepth     := 32;
  GenericAppInit;
end;

procedure TCDWidgetSet.AppRun(const ALoop: TApplicationMainLoop);
begin
  if WaylandTrace then Trace('  loop',
    Format('AppRun enter (Terminated=%d, FTerminating=%d)',
      [Ord(Application.Terminated), Ord(FTerminating)]));
  while not (FTerminating or Application.Terminated) do
  begin
    AppProcessMessages;
    if FTerminating or Application.Terminated then Break;
    AppWaitMessage;
  end;
  if WaylandTrace then Trace('  loop', 'AppRun exit');
end;

procedure TCDWidgetSet.AppProcessMessages;
begin
  { Execute methods queued by TThread.Synchronize() on the main thread.
    Keep this before the display guard: Synchronize() must not be starved
    while the compositor connection is unavailable. }
  CheckSynchronize();
  { Deliver PostMessage / cross-thread SendMessage requests. }
  CDDrainWindowMessages;
  if FWlDisplay = nil then Exit;
  if WaylandTrace then Trace('  loop', 'AppProcessMessages enter');
  FWlDisplay.Connection.Flush;
  if WaylandTrace then Trace('  loop', 'AppProcessMessages flushed');
  { DispatchOne(False) returns True iff it pulled a message off the
    in-memory buffer (or the socket, opportunistically). Loop until
    drained -- crucial because a single recvmsg() often returns
    several messages, and waking on poll alone would leave the
    rest buffered until the next compositor write. }
  while (not FTerminating) and FWlDisplay.DispatchOne(False) do
    ;
  if WaylandTrace then Trace('  loop', 'AppProcessMessages -> paint');
  WLPaintAllPending;
  if WaylandTrace then Trace('  loop', 'AppProcessMessages exit');
end;

procedure TCDWidgetSet.AppWaitMessage;
var
  PFds: array of TFDSet;  { unused }
  Fds: array of pollfd;
  Fire: array of TWLTimer;
  i, R: Integer;
  Timer: TWLTimer;
  Buf: QWord;             { timerfd read returns 8 bytes = expiration count }
begin
  if FWlDisplay = nil then Exit;
  if WaylandTrace then Trace('  loop', 'AppWaitMessage enter');
  FWlDisplay.Connection.Flush;

  { Build the poll set: wayland socket first, then every active timer fd. }
  SetLength(Fds, 1 + FWlTimerList.Count);
  Fds[0].fd      := FWlDisplay.Connection.SocketFd;
  Fds[0].events  := POLLIN;
  Fds[0].revents := 0;
  for i := 0 to FWlTimerList.Count - 1 do
  begin
    Fds[1 + i].fd      := TWLTimer(FWlTimerList[i]).Fd;
    Fds[1 + i].events  := POLLIN;
    Fds[1 + i].revents := 0;
  end;

  R := FpPoll(@Fds[0], Length(Fds), -1);  { -1 = block forever }
  if R <= 0 then Exit;

  { Drain any expired timers first; their callbacks may queue Wayland
    requests we'd want flushed before we go back to waiting.

    Collect the ready timers before firing any of them: an LCL TTimer
    commonly disables itself (or is freed) from inside its OnTimer, and
    that removes it from FWlTimerList. Iterating the live list while a
    callback shortens it made the next index read fall off the end
    (EListError: List index (N) out of bounds). }
  SetLength(Fire, 0);
  for i := 0 to FWlTimerList.Count - 1 do
  begin
    if (Fds[1 + i].revents and POLLIN) = 0 then continue;
    Timer := TWLTimer(FWlTimerList[i]);
    { Read the expiration count to clear the readable state. We
      ignore how many times it expired -- the LCL only wants one
      callback per wakeup. }
    FpRead(Timer.Fd, Buf, SizeOf(Buf));
    SetLength(Fire, Length(Fire) + 1);
    Fire[High(Fire)] := Timer;
  end;
  for i := 0 to High(Fire) do
  begin
    { A previous callback may have destroyed this timer; DestroyTimer
      unlinks it first, so a negative IndexOf means "do not touch". }
    if FWlTimerList.IndexOf(Fire[i]) < 0 then continue;
    if Assigned(Fire[i].Func) then Fire[i].Func();
  end;

  { Then drain any compositor events. }
  if (Fds[0].revents and POLLIN) <> 0 then
    FWlDisplay.DispatchOne(True);

  WLPaintAllPending;
end;

procedure TCDWidgetSet.AppTerminate;
begin
  if FTerminating then Exit;
  FTerminating := True;
end;

procedure TCDWidgetSet.AppMinimize;
begin
  { FIXME: stub. Should call xdg_toplevel.set_minimized on each form. }
end;

procedure TCDWidgetSet.AppRestore;
begin
  { xdg-shell has no generic "restore from minimized" request. A client
    can unset maximized / fullscreen state, but de-minimizing and focus
    decisions belong to the compositor. }
end;

procedure TCDWidgetSet.AppBringToFront;
begin
  { TODO: wire xdg_activation_v1 if/when the LCL can provide an
    activation token from recent user input. Arbitrary focus stealing is
    intentionally not available on Wayland. }
end;

procedure TCDWidgetSet.AppSetIcon(const Small, Big: HICON);
begin
  { Wayland has no per-window icon request in xdg-shell. Shells look up
    icons through app_id / desktop-entry metadata instead. }
end;

procedure TCDWidgetSet.AppSetTitle(const ATitle: string);
var
  i: Integer;
  WI: TWaylandWindowInfo;
begin
  if FWlWindowList = nil then Exit;
  for i := 0 to FWlWindowList.Count - 1 do
  begin
    WI := TWaylandWindowInfo(FWlWindowList[i]);
    if (WI <> nil) and Assigned(WI.Toplevel) then
    begin
      WI.Title := ATitle;
      WI.Toplevel.SetTitle(ATitle);
    end;
  end;
end;

procedure TCDWidgetSet.AppSetVisible(const AVisible: Boolean);
begin
  { App-level visibility is not an xdg-shell client setting; per-form
    visibility is represented by creating/destroying or attaching buffers
    for the form's surface. }
end;

function TCDWidgetSet.AppRemoveStayOnTopFlags(const ASystemTopAlso: Boolean = False): Boolean;
begin
  { xdg-shell has no normal-window stay-on-top request. Layer-shell is
    for desktop components such as panels/overlays, not a drop-in
    replacement for application toplevels. }
  Result := False;
end;

function TCDWidgetSet.AppRestoreStayOnTopFlags(const ASystemTopAlso: Boolean = False): Boolean;
begin
  { See AppRemoveStayOnTopFlags. }
  Result := False;
end;

procedure TCDWidgetSet.AppSetMainFormOnTaskBar(const DoSet: Boolean);
begin
  { Taskbar visibility is compositor/shell policy, usually keyed from
    app_id / desktop-entry metadata; xdg-shell has no client knob for
    this. }
end;

function TCDWidgetSet.CreateTimer(Interval: integer; TimerFunc: TWSTimerProc): TLCLHandle;
var
  Fd: cint;
  Spec: TWLTimerSpec;
  Timer: TWLTimer;
begin
  { Linux timerfd. The fd is added to AppWaitMessage's poll set; when
    the kernel fires the timer the fd becomes readable, AppWaitMessage
    drains 8 bytes from it (the kernel-supplied expiration count) and
    invokes TimerFunc. CLOCK_MONOTONIC=1, CLOCK_REALTIME=0; we want
    monotonic so DST/clock-jumps don't shift LCL timers. }
  Fd := WLTimerfdCreate(1, TFD_CLOEXEC);
  if Fd < 0 then
  begin
    Result := 0;
    Exit;
  end;
  Spec.it_value_sec     :=  Interval div 1000;
  Spec.it_value_nsec    := (Interval mod 1000) * 1000000;
  Spec.it_interval_sec  :=  Spec.it_value_sec;
  Spec.it_interval_nsec :=  Spec.it_value_nsec;
  if WLTimerfdSettime(Fd, 0, Spec, nil) <> 0 then
  begin
    FpClose(Fd);
    Result := 0;
    Exit;
  end;
  Timer := TWLTimer.Create(Fd, Interval, TimerFunc);
  FWlTimerList.Add(Timer);
  Result := TLCLHandle(Timer);
end;

function TCDWidgetSet.DestroyTimer(TimerHandle: TLCLHandle): boolean;
var
  Timer: TWLTimer;
  Idx: Integer;
begin
  Result := False;
  if TimerHandle = 0 then Exit;
  Timer := TWLTimer(TimerHandle);
  Idx := FWlTimerList.IndexOf(Timer);
  if Idx >= 0 then
  begin
    FWlTimerList.Delete(Idx);
    Timer.Free;     { closes fd in destructor }
    Result := True;
  end;
end;

{ Internal helper: walk the form list, allocate/resize each pending
  window's wl_shm buffer, paint the form into it, and commit. }

procedure TCDWidgetSet.WLFrameDone(CallbackData: LongWord);
var
  i: Integer;
  WI: TWaylandWindowInfo;
begin
  { Called from inside the callback's own Dispatch, so the object itself is
    not freed here -- WLPaintForm releases it on the next pass. All this has
    to do is lift the in-flight marker and re-arm the paint that was
    deferred while the compositor was still displaying the previous frame. }
  if FWlWindowList = nil then Exit;
  for i := 0 to FWlWindowList.Count - 1 do
  begin
    WI := TWaylandWindowInfo(FWlWindowList[i]);
    if (WI <> nil) and (WI.FrameCb <> nil) and WI.FrameCb.Done then
    begin
      WI.FramePending := False;
      WI.PendingDraw := True;
      Break;
    end;
  end;
end;

procedure TCDWidgetSet.WLPaintAllPending;
var
  i: Integer;
  WI: TWaylandWindowInfo;
begin
  if FWlWindowList = nil then
  begin
    if WaylandTrace then Trace('  paint', 'WLPaintAllPending: window list nil');
    Exit;
  end;
  if WaylandTrace then Trace('  paint',
    Format('WLPaintAllPending enter, count=%d', [FWlWindowList.Count]));
  for i := 0 to FWlWindowList.Count - 1 do
  begin
    WI := TWaylandWindowInfo(FWlWindowList[i]);
    if WaylandTrace then Trace('  paint',
      Format('  window %d: HasConfigure=%d PendingDraw=%d',
        [i, Ord((WI <> nil) and WI.HasConfigure),
            Ord((WI <> nil) and WI.PendingDraw)]));
    if (WI = nil) or (not WI.HasConfigure) or (not WI.PendingDraw) then continue;
    { Clear before painting: a paint that cannot present right now (both
      buffers still held by the compositor) re-arms the flag, and clearing it
      afterwards would silently drop that request. }
    WI.PendingDraw := False;
    WLDrawWindow(WI);
  end;
  if Assigned(FWlDisplay) then FWlDisplay.Connection.Flush;
  if WaylandTrace then Trace('  paint', 'WLPaintAllPending exit');
end;

procedure TCDWidgetSet.WLDrawWindow(WI: TWaylandWindowInfo);
begin
  TCDWSCustomForm.WLPaintForm(WI);
end;

{ Per-window xdg_surface / xdg_toplevel callbacks. These walk
  FWlWindowList to find the per-form WindowInfo whose xdg_surface or
  xdg_toplevel matches Sender, then update its state. }

procedure TCDWidgetSet.WLHandleSurfaceConfigure(Sender: TXdgSurface;
  Serial: LongWord);
var
  i: Integer;
  WI: TWaylandWindowInfo;
begin
  Sender.AckConfigure(Serial);
  for i := 0 to FWlWindowList.Count - 1 do
  begin
    WI := TWaylandWindowInfo(FWlWindowList[i]);
    if (WI <> nil) and (WI.XdgSurf = Sender) then
    begin
      WI.HasConfigure := True;
      WI.PendingDraw := True;
      Exit;
    end;
  end;
end;

procedure TCDWidgetSet.WLHandleToplevelConfigure(Sender: TXdgToplevel;
  W, H: LongInt; const States: array of LongWord);
var
  i, j: Integer;
  WI: TWaylandWindowInfo;
  IsFullscreen: Boolean;
const
  { xdg_shell: 1=maximized, 2=fullscreen, 3=resizing, 4=activated. }
  XDG_TOPLEVEL_STATE_FULLSCREEN = 2;
begin
  if (W <= 0) or (H <= 0) then Exit;
  if WaylandTrace then
    Trace(' resz', Format('toplevel configure %dx%d', [W, H]));
  for i := 0 to FWlWindowList.Count - 1 do
  begin
    WI := TWaylandWindowInfo(FWlWindowList[i]);
    if (WI <> nil) and (WI.Toplevel = Sender) then
    begin
      IsFullscreen := False;
      for j := 0 to Length(States) - 1 do
        if States[j] = XDG_TOPLEVEL_STATE_FULLSCREEN then
        begin
          IsFullscreen := True;
          Break;
        end;
      { Track the fullscreen state: while the compositor reports FULLSCREEN
        the CSD title strip is suppressed, exactly like the maximized case,
        so the configured surface height maps fully to the client area. }
      if IsFullscreen and not WI.Fullscreen then
      begin
        WI.Fullscreen := True;
        WI.SavedDecorHeight := WI.DecorHeight;
        WI.DecorHeight := 0;
        WI.PendingDraw := True;
      end
      else if not IsFullscreen and WI.Fullscreen then
      begin
        WI.Fullscreen := False;
        WI.DecorHeight := WI.SavedDecorHeight;
        WI.PendingDraw := True;
      end;
      if WI.LCLForm <> nil then
      begin
        Dec(H, WI.DecorHeight + WI.MenuHeight);
        if H < 1 then H := 1;
        if (WI.LCLForm.Width <> W) or (WI.LCLForm.Height <> H) then
        begin
          WI.LCLForm.SetBounds(WI.LCLForm.Left, WI.LCLForm.Top, W, H);
          WI.PendingDraw := True;
        end;
      end;
      Exit;
    end;
  end;
end;

procedure TCDWidgetSet.WLHandleToplevelClose(Sender: TXdgToplevel);
var
  i: Integer;
  WI: TWaylandWindowInfo;
begin
  for i := 0 to FWlWindowList.Count - 1 do
  begin
    WI := TWaylandWindowInfo(FWlWindowList[i]);
    if (WI <> nil) and (WI.Toplevel = Sender) then
    begin
      WI.ShouldClose := True;
      if WI.LCLForm <> nil then
        LCLSendCloseQueryMsg(WI.LCLForm);
      Exit;
    end;
  end;
end;

{ ------------------------------------------------------------------
  xdg_popup support: dropdowns, menus, tooltips. The popup must be
  parented under another mapped xdg_surface; the compositor handles
  click-outside / Escape dismiss via xdg_popup.grab + popup_done, and
  positions the popup relative to an anchor rectangle in parent-
  surface-local coordinates so it never falls off-screen.
  ------------------------------------------------------------------ }

function TCDWidgetSet.WLChoosePopupParent(LCLForm: TCustomForm): TWaylandWindowInfo;
var
  i: Integer;
  Cand: TWaylandWindowInfo;
begin
  Result := nil;
  if FWlWindowList = nil then Exit;

  { 1. Honour LCL's PopupParent if the user set one explicitly. }
  if (LCLForm <> nil) and (LCLForm.PopupParent <> nil)
     and (LCLForm.PopupParent.Handle <> 0) then
  begin
    Cand := TWaylandWindowInfo(LCLForm.PopupParent.Handle);
    if (Cand <> nil) and (Cand.LCLForm <> LCLForm) then
      Exit(Cand);
  end;

  { 2. Pointer focus -- a click-triggered popup almost always wants
       this as its anchor surface. }
  if FWlPointerFocus <> nil then
    Exit(FWlPointerFocus);

  { 3. Keyboard focus -- keyboard-triggered popups (menu key, accel). }
  if FWlKeyboardFocus <> nil then
    Exit(FWlKeyboardFocus);

  { 4. Last resort: first non-popup, non-self window in the list. }
  for i := 0 to FWlWindowList.Count - 1 do
  begin
    Cand := TWaylandWindowInfo(FWlWindowList[i]);
    if (Cand = nil) or (Cand.LCLForm = LCLForm) then Continue;
    if Cand.Toplevel <> nil then Exit(Cand);
  end;
end;

function TCDWidgetSet.WLComputePopupAnchorRect(LCLForm: TCustomForm;
  ParentWI: TWaylandWindowInfo; out R: TRect): Boolean;
var
  SurfW, SurfH: LongInt;
begin
  { The anchor rect is expressed in the parent *surface's* coordinates,
    while the LCL gives us parent-client coordinates. Two corrections:

    1. Add the CSD title bar + menu strip height to Y -- that is the
       exact inverse of the mapping mouse events use when they hand
       parent-client coordinates to the LCL.
    2. Prefer the live pointer position when the parent owns the
       pointer. The LCL computes the popup position in a "screen"
       coordinate space that CustomDrawn on Wayland does not have
       (the compositor never tells a client where its surface sits),
       so the value it hands us can land outside the window -- a
       negative X, for example. Anchoring on the click point is both
       what the user expects and always inside the parent.

    Finally clamp into the parent surface: xdg-shell rejects an anchor
    rectangle that is not inside the parent surface. }
  Result := False;
  if (LCLForm = nil) or (ParentWI = nil) or (ParentWI.LCLForm = nil) then Exit;
  SurfW := ParentWI.LCLForm.Width;
  SurfH := ParentWI.LCLForm.Height + ParentWI.DecorHeight + ParentWI.MenuHeight;

  if FWlHasNextPopupAnchor then
  begin
    { The caller knows the owner rectangle (menu entry / combobox), so use
      it directly. One-shot: a later popup that doesn't set it must not
      inherit this anchor. }
    R := FWlNextPopupAnchor;
    FWlHasNextPopupAnchor := False;
  end
  else
  begin
    { Fallback: LCL popup coordinates are parent-CLIENT coordinates, so add
      the CSD title bar + menu strip (the inverse of the mapping mouse
      events use before handing coordinates to the LCL). }
    R.Left := LCLForm.Left;
    R.Top  := LCLForm.Top + ParentWI.DecorHeight + ParentWI.MenuHeight;
    R.Right  := R.Left + 1;
    R.Bottom := R.Top + 1;
  end;

  if R.Left < 0 then R.Left := 0 else if R.Left > SurfW - 1 then R.Left := SurfW - 1;
  if R.Top  < 0 then R.Top  := 0 else if R.Top  > SurfH - 1 then R.Top  := SurfH - 1;
  if R.Right <= R.Left then R.Right := R.Left + 1;
  if R.Bottom <= R.Top then R.Bottom := R.Top + 1;
  { Everything above is window-relative; the positioner wants parent
    *surface* coordinates, and the surface starts at the shadow ring. }
  if ParentWI.ShadowMargin > 0 then
  begin
    Inc(R.Left, ParentWI.ShadowMargin);
    Inc(R.Right, ParentWI.ShadowMargin);
    Inc(R.Top, ParentWI.ShadowMargin);
    Inc(R.Bottom, ParentWI.ShadowMargin);
  end;
  Result := True;
end;

procedure TCDWidgetSet.WLCreatePopupForWindow(WI, ParentWI: TWaylandWindowInfo;
  const Anchor: TRect);
var
  Pos: TXdgPositioner;
  IsTooltip: Boolean;
begin
  if (WI = nil) or (ParentWI = nil) or (FXdgWmBase = nil) then Exit;

  { A drop-down that is narrower than the control it belongs to looks
    broken; the anchor rect carries that control's width. Widen the popup
    form before the positioner snapshots its size. }
  if (WI.LCLForm <> nil) and ((Anchor.Right - Anchor.Left) > WI.LCLForm.Width) then
    WI.LCLForm.Width := Anchor.Right - Anchor.Left;

  IsTooltip := (WI.LCLForm <> nil) and (WI.LCLForm is THintWindow);

  { Tooltip-safety invariant (rule (1)): a tooltip is always a leaf in
    the popup chain. Before opening any non-tooltip popup, dismiss the
    currently-active tooltip so the new popup never becomes its
    sibling -- xdg_shell would later return a "destroy popup with
    children" protocol error if the tooltip outlived its original
    parent. The .Hide call routes through ShowHide -> WLTeardownPopup
    which clears FWlActiveTooltip. }
  if (not IsTooltip) and (FWlActiveTooltip <> nil) then
  begin
    if FWlActiveTooltip.LCLForm <> nil then
      FWlActiveTooltip.LCLForm.Hide;
    FWlActiveTooltip := nil;
  end;

  Pos := FXdgWmBase.CreatePositioner;
  Pos.SetSize(Max(1, WI.LCLForm.Width), Max(1, WI.LCLForm.Height));
  { The popup surface carries a transparent shadow ring (see WLPaintForm),
    and the compositor places the SURFACE at the anchor -- the window
    geometry only participates in its on-screen constraints. Shift the
    surface up and left by the ring so the visible menu, which starts one
    ring width inside the surface, lands exactly on the anchor. }
  Pos.SetOffset(-WL_CSD_POPUP_SHADOW_LT, -WL_CSD_POPUP_SHADOW_LT);
  Pos.SetAnchorRect(Anchor.Left, Anchor.Top,
                    Max(1, Anchor.Right - Anchor.Left),
                    Max(1, Anchor.Bottom - Anchor.Top));
  Pos.SetAnchor (XDG_POSITIONER_ANCHOR_BOTTOM_LEFT);
  Pos.SetGravity(XDG_POSITIONER_GRAVITY_BOTTOM_RIGHT);
  Pos.SetConstraintAdjustment(
    XDG_POSITIONER_CONSTRAINT_FLIP_Y or
    XDG_POSITIONER_CONSTRAINT_SLIDE_X);

  WI.Popup := WI.XdgSurf.GetPopup(ParentWI.XdgSurf, Pos);
  WI.Popup.OnConfigure := @WLHandlePopupConfigure;
  WI.Popup.OnDone      := @WLHandlePopupDone;

  if WaylandTrace then Trace(' popup',
    Format('create popup=%p parent=%p anchor=(%d,%d) size=%dx%d',
      [Pointer(WI.Popup), Pointer(ParentWI.XdgSurf),
       Anchor.Left, Anchor.Top, WI.LCLForm.Width, WI.LCLForm.Height]));

  { No xdg_popup.grab. The LCL opens dropdowns and menus from the
    pointer-button RELEASE handler, and mutter only accepts a grab while
    the button that produced the serial is still held
    (meta_wayland_seat_can_popup). Handing it a press serial after that
    press ended makes mutter drop the grab and dismiss the popup a few
    milliseconds after it maps -- the dropdown visibly flickers in and
    out and can never be clicked. Outside-clicks are dismissed
    client-side in WLHandlePointerButton instead, which also covers
    clicks on our own windows (mutter only sends popup_done for
    cross-client clicks). }
  if (not IsTooltip) and (FWlSeat <> nil) and (FWlLastPressSerial <> 0)
     and (GetEnvironmentVariable('WL_POPUP_GRAB') = '1') then
  begin
    if WaylandTrace then Trace(' popup',
      Format('grab seat=%p serial=%u', [Pointer(FWlSeat), FWlLastPressSerial]));
    WI.Popup.Grab(FWlSeat, FWlLastPressSerial);
  end;

  if IsTooltip then
    FWlActiveTooltip := WI;

  { Compositor took its own snapshot of the positioner state at
    GetPopup; we don't need our handle anymore. }
  Pos.DestroyRequest;
end;

procedure TCDWidgetSet.WLHandlePopupConfigure(Sender: TXdgPopup;
  X, Y, W, H: LongInt);
var
  i: Integer;
  WI: TWaylandWindowInfo;
begin
  if FWlWindowList = nil then Exit;
  if WaylandTrace then Trace(' popup', Format('configure x=%d y=%d w=%d h=%d', [X, Y, W, H]));
  for i := 0 to FWlWindowList.Count - 1 do
  begin
    WI := TWaylandWindowInfo(FWlWindowList[i]);
    if (WI <> nil) and (WI.Popup = Sender) then
    begin
      { A popup has no separate xdg_surface.configure-paint gate: the
        xdg_popup.configure IS the map event, so mark it ready here.
        Without this the paint loop skips the popup forever. }
      WI.HasConfigure := True;
      { If the compositor chose a different size (shouldn't happen
        without resize_x|y in our constraint mask, but defensive),
        push it to the LCL form so the layout follows. }
      if (W > 0) and (H > 0) and (WI.LCLForm <> nil)
         and ((WI.LCLForm.Width <> W) or (WI.LCLForm.Height <> H)) then
        WI.LCLForm.SetBounds(WI.LCLForm.Left, WI.LCLForm.Top, W, H);
      WI.PendingDraw := True;
      Exit;
    end;
  end;
end;

procedure TCDWidgetSet.WLHandlePopupDone(Sender: TXdgPopup);
var
  i: Integer;
  WI: TWaylandWindowInfo;
begin
  if FWlWindowList = nil then Exit;
  if WaylandTrace then Trace(' popup', 'popup_done (dismissed by compositor)');
  for i := 0 to FWlWindowList.Count - 1 do
  begin
    WI := TWaylandWindowInfo(FWlWindowList[i]);
    if (WI <> nil) and (WI.Popup = Sender) then
    begin
      WI.ShouldClose := True;
      { Hide rather than LCLSendCloseQueryMsg: CloseQuery only asks "may
        I close?", it doesn't actually act. Hide flips Visible to False
        which routes through ShowHide(visible=False) into
        WLTeardownPopup -- the same path Self.Close from
        HandleItemClick uses. }
      if WI.LCLForm <> nil then WI.LCLForm.Hide;
      Exit;
    end;
  end;
end;
