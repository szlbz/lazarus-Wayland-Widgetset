{%MainUnit customdrawnwsforms.pp}
{ Local modifications by Qiufeng, Wayland Widgetset Maintainer (QQ: 315795176),
  2026-12-01. Upstream original copyright stays with its respective authors.
  See docs/04-Source-Provenance-and-Acknowledgment.md. }

{ TCDWSCustomForm -- Wayland host implementation. }

{ Remove a NAME=VALUE entry from the process env. Walks BaseUnix.envp
  (which is the kernel-provided env array, exposed by FPC's RTL via
  the symbol operatingsystem_parameter_envp -- no libc) and unlinks
  the matching slot by shifting later entries down. }
procedure WLUnsetEnv(const Name: AnsiString);
var
  i, j, NameLen: Integer;
  Entry: PAnsiChar;
  Match: Boolean;
begin
  if envp = nil then Exit;
  NameLen := Length(Name);
  i := 0;
  while envp[i] <> nil do
  begin
    Entry := envp[i];
    Match := True;
    for j := 1 to NameLen do
      if Entry[j - 1] <> Name[j] then
      begin
        Match := False;
        Break;
      end;
    if Match and (Entry[NameLen] = '=') then
    begin
      { Shift later entries down by one slot, including the trailing nil. }
      j := i;
      while envp[j] <> nil do
      begin
        envp[j] := envp[j + 1];
        Inc(j);
      end;
      Exit;
    end;
    Inc(i);
  end;
end;

{ Allocate (or re-allocate) a wl_shm pool of size W*H*4. Idempotent for
  unchanged size. Releases the previous mapping/buffer if the size
  changes. The buffer's pixel format is ARGB8888: the surface carries a
  transparent shadow ring around the window, and XRGB would render that
  ring as an opaque black frame. Alpha is forced to opaque over the window
  itself (see WLBlitOpaque), so nothing else changes visually. }

class procedure TCDWSCustomForm.WLEnsurePool(WI: TWaylandWindowInfo;
  AWidth, AHeight: LongInt);
var
  Stride: LongInt;
  SlotSize, TotalSize: PtrInt;
  Fd: cint;
  Data: Pointer;
  i: Integer;
begin
  if (AWidth <= 0) or (AHeight <= 0) then Exit;
  if (WI.PoolBuffers[0] <> nil) and
     (WI.PoolWidth = AWidth) and (WI.PoolHeight = AHeight) then
    Exit;

  if WI.PoolData <> nil then
  begin
    FpMUnMap(WI.PoolData, WI.PoolSize);
    WI.PoolData := nil;
  end;
  for i := Low(WI.PoolBuffers) to High(WI.PoolBuffers) do
    if WI.PoolBuffers[i] <> nil then
    begin
      WI.PoolBuffers[i].DestroyRequest;
      WI.PoolBuffers[i] := nil;
    end;
  if WI.Pool <> nil then
  begin
    WI.Pool.DestroyRequest;
    WI.Pool := nil;
  end;

  Stride := AWidth * 4;
  SlotSize := PtrInt(Stride) * PtrInt(AHeight);
  { Two slots in one mapping: wl_shm allows several buffers to be created
    from one pool at different offsets, so a single fd/one mmap is enough
    for double buffering. }
  TotalSize := 2 * SlotSize;
  Fd := AllocateAnonymousFile(TotalSize);
  Data := FpMMap(nil, TotalSize, PROT_READ or PROT_WRITE, MAP_SHARED, Fd, 0);
  if PtrUInt(Data) = High(PtrUInt) then
  begin
    FpClose(Fd);
    raise Exception.CreateFmt('mmap failed (errno=%d)', [fpgeterrno]);
  end;

  WI.Pool := CDWidgetset.FWlShm.CreatePool(Fd, TotalSize);
  for i := Low(WI.PoolBuffers) to High(WI.PoolBuffers) do
  begin
    WI.PoolBuffers[i] := WI.Pool.CreateBuffer(i * SlotSize, AWidth, AHeight,
      Stride, WL_SHM_FORMAT_ARGB8888);
    WI.PoolFree[i] := True;
    { Track release so a slot is only rewritten once the compositor is done
      with it; without this, three quick frames would still collide. }
    if WI.PoolBuffers[i] <> nil then
      WI.PoolBuffers[i].OnRelease := @WI.WLPoolBufferReleased;
  end;
  CDWidgetset.FWlDisplay.Connection.Flush;
  FpClose(Fd);

  WI.PoolData     := Data;
  WI.PoolSlotSize := SlotSize;
  WI.PoolSize     := TotalSize;
  WI.PoolWidth    := AWidth;
  WI.PoolHeight   := AHeight;
  WI.PoolStride   := Stride;
  WI.PoolSlot     := -1;
  WI.PoolSkipCount := 0;
  { Newly created slots hold undefined pixels, so the frame snapshot from the
    old mapping must not be diffed against them: force a full-surface damage
    on the next paint even when the geometry happens to be unchanged. }
  WI.PrevFrameSize := 0;
end;

{ Fill the margin of the composed surface with the drop-shadow ring.

  The pixels are written straight into the BGRA image instead of going
  through TLazCanvas: the ring must carry nothing but black plus an alpha
  level, and a canvas fill would blend into whatever the freshly created
  image happens to hold. Alpha ramps from the outermost pixel (almost
  transparent) towards the window edge (darkest), which is what makes the
  ring read as a shadow rather than a frame. }
procedure WLFillShadowRing(Img: TLazIntfImage; SW, SH, ML, MR, AMaxAlpha: LongInt);
const
  ShadowMinAlpha = 4;
var
  X, Y, DX, DY, D, M, T, A: LongInt;
  P: PLongWord;
begin
  if (Img = nil) or ((ML <= 0) and (MR <= 0)) then Exit;
  if (SW <= ML + MR) or (SH <= ML + MR) then Exit;
  for Y := 0 to SH - 1 do
  begin
    P := PLongWord(Img.GetDataLineStart(Y));
    for X := 0 to SW - 1 do
    begin
      if X < ML then
        DX := ML - X
      else if X >= SW - MR then
        DX := X - (SW - MR) + 1
      else
        DX := 0;
      if Y < ML then
        DY := ML - Y
      else if Y >= SH - MR then
        DY := Y - (SH - MR) + 1
      else
        DY := 0;
      if (DX = 0) and (DY = 0) then Continue;
      if DY > DX then D := DY else D := DX;
      { D is 1 for the pixel touching the window and equals the local margin
        at the outer edge. Which margin is local depends on the side: the
        ring is asymmetric, so the ramp is normalised against ML on the
        left/top and against MR on the right/bottom. }
      if (X >= SW - MR) or (Y >= SH - MR) then M := MR else M := ML;
      if M <= 0 then Continue;
      T := (M - D + 1) * 256 div M;
      if T < 0 then T := 0;
      if T > 256 then T := 256;
      { The ramp is quadratic on purpose: a linear one reads as a hard
        1px line followed by a barely visible haze, while the squared
        falloff mimics a blurred edge and keeps the window outline crisp
        against a light desktop. }
      A := ShadowMinAlpha + ((AMaxAlpha - ShadowMinAlpha) * T * T) div (256 * 256);
      if A < ShadowMinAlpha then A := ShadowMinAlpha;
      if A > 255 then A := 255;
      P[X] := LongWord(A) shl 24;
    end;
  end;
end;

{ Copy the client image over the shadow image and make it fully opaque.

  The source is the LCL's own form image: pixels the LCL never painted keep
  whatever alpha the freshly allocated image had (zero, in practice), and
  with an ARGB buffer those would punch transparent holes into the window.
  Forcing alpha to $FF while copying is one pass over the frame, and it also
  is the copy itself -- no separate fix-up loop. }
procedure WLBlitOpaque(Src, Dst: TLazIntfImage; DX, DY, W, H: LongInt);
var
  X, Y: LongInt;
  SRow, DRow: PLongWord;
begin
  if (Src = nil) or (Dst = nil) then Exit;
  for Y := 0 to H - 1 do
  begin
    SRow := PLongWord(Src.GetDataLineStart(Y));
    DRow := PLongWord(Dst.GetDataLineStart(Y + DY));
    Inc(DRow, DX);
    for X := 0 to W - 1 do
      DRow[X] := SRow[X] or $FF000000;
  end;
end;


{ Push the window rectangle as the surface's input region, so pointer
  events never land on the shadow ring. Cached: every update costs a
  wl_region object plus three requests, and the geometry only changes when
  the window is resized or the ring appears/disappears. }
procedure WLUpdateInputRegion(WI: TWaylandWindowInfo; M, W, H: LongInt);
var
  Reg: TWaylandRegion;
begin
  if (WI = nil) or (WI.Surface = nil) then Exit;
  if WI.InputRegionSet and (WI.InputRegionM = M)
     and (WI.InputRegionW = W) and (WI.InputRegionH = H) then Exit;
  Reg := CDWidgetSet.FWlCompositor.CreateRegion;
  if Reg = nil then Exit;
  Reg.Add(M, M, W, H);
  WI.Surface.SetInputRegion(Reg);
  Reg.DestroyRequest;
  WI.InputRegionSet := True;
  WI.InputRegionM := M;
  WI.InputRegionW := W;
  WI.InputRegionH := H;
end;

{ Paint the form into the shm buffer, then attach + damage + commit.
  The composed surface is the window plus, for decorated toplevels, a
  transparent shadow ring around it. }
class procedure TCDWSCustomForm.WLPaintForm(WI: TWaylandWindowInfo);
var
  W, HClient, HTotal, Y, BtnSize, BtnTop: LongInt;
  M, MRB, SW, SH, ShadowAlpha: LongInt;
  MenuFontPx: LongInt;
  MenuAscent: LongInt;
  FpcMenuFont: EasyLazFreeType.TFreeTypeFont;
  SrcImage: TLazIntfImage;
  ShotPath: String;
  ShotTemp: String;
  OuterCanvas: TLazCanvas;
  RowBytes: LongInt;
  FrameBytes: PtrInt;
  SrcRow, DstRow, DstBase, PrevRow: PByte;
  Slot: Integer;
  NeedFull: Boolean;
  HasPrev: Boolean;
  DmgL, DmgT, DmgR, DmgB, L, R, PL, PR: LongInt;
  FullImage: TLazIntfImage;
  FullCanvas: TLazCanvas;
  LF: TLogFont;
  FontPath: string;
  BtnRect: TRect;
  TitleBG: TFPColor;
  MenuTop, MenuX, MenuIdx, MenuW, MenuTextTop, MenuTextH: LongInt;
  lPal: TCDColorPalette;
  lBack, lLine, lHot, lText: TFPColor;
  lTitleBG, lTitleText: TFPColor;
  lRGB: LongWord;
  MenuCap: string;
  lFocusPos: TPoint;
  {$IFDEF WLDIAG_TEXTSHAKE}
  DiagPaintBefore: LongInt;
  DiagTextBefore: LongInt;
  DiagInkBefore: LongInt;
  {$ENDIF}

  { Flat caption button: no grey box, a 10x10 one-pixel glyph centred in
    the 22x22 hit rect (6px margins each side).  Hovering washes the face
    (darker on a light strip, lighter on a dark one) and turns close red,
    the same language the drmkms backend uses. }
  procedure DrawTitleButton(const ARect: TRect; AKind: Integer);
  var
    GX, GY: LongInt;
    Hovered: Boolean;
    Face, Glyph: TFPColor;
  begin
    if ARect.Right <= ARect.Left then Exit;
    Hovered := WI.HoverBtn = AKind;
    Face := lTitleBG;
    if Hovered then
    begin
      if AKind = 2 then
      begin
        Face := TColorToFPColor(RGBToColor(232, 17, 35));
        Glyph := TColorToFPColor(RGBToColor(255, 255, 255));
      end
      else
      begin
        if LongInt(lTitleBG.Red) + LongInt(lTitleBG.Green) +
           LongInt(lTitleBG.Blue) > 3 * 32768 then
          Face := FPColor(Word(LongInt(lTitleBG.Red) * 86 div 100),
            Word(LongInt(lTitleBG.Green) * 86 div 100),
            Word(LongInt(lTitleBG.Blue) * 86 div 100), lTitleBG.Alpha)
        else
          Face := FPColor(
            Word(LongInt(lTitleBG.Red) +
              (65535 - LongInt(lTitleBG.Red)) * 18 div 100),
            Word(LongInt(lTitleBG.Green) +
              (65535 - LongInt(lTitleBG.Green)) * 18 div 100),
            Word(LongInt(lTitleBG.Blue) +
              (65535 - LongInt(lTitleBG.Blue)) * 18 div 100),
            lTitleBG.Alpha);
        Glyph := lTitleText;
      end;
      FullCanvas.Brush.FPColor := Face;
      FullCanvas.FillRect(ARect);
    end
    else
      Glyph := lTitleText;

    FullCanvas.Pen.FPColor := Glyph;
    FullCanvas.Pen.Width := 1;
    GX := ARect.Left + 6;
    GY := ARect.Top + 6;
    case AKind of
      0: { Minimise: 10x1 rule on the glyph's middle row. }
        FullCanvas.Line(GX, GY + 5, GX + 9, GY + 5);
      1:
        if WI.Maximized then
        begin
          { Restore: back 8x8 square whose lower-right corner is covered
            by the front one; the front interior is filled with the face
            colour before its outline is drawn. }
          FullCanvas.Line(GX, GY, GX + 7, GY);
          FullCanvas.Line(GX, GY, GX, GY + 7);
          FullCanvas.Line(GX, GY + 7, GX + 7, GY + 7);
          FullCanvas.Line(GX + 7, GY, GX + 7, GY + 7);
          FullCanvas.Brush.FPColor := Face;
          FullCanvas.FillRect(Rect(GX + 3, GY + 3, GX + 9, GY + 9));
          FullCanvas.Line(GX + 2, GY + 2, GX + 9, GY + 2);
          FullCanvas.Line(GX + 2, GY + 2, GX + 2, GY + 9);
          FullCanvas.Line(GX + 2, GY + 9, GX + 9, GY + 9);
          FullCanvas.Line(GX + 9, GY + 2, GX + 9, GY + 9);
        end
        else
        begin
          { Maximise: 10x10 outlined square. }
          FullCanvas.Line(GX, GY, GX + 9, GY);
          FullCanvas.Line(GX, GY, GX, GY + 9);
          FullCanvas.Line(GX, GY + 9, GX + 9, GY + 9);
          FullCanvas.Line(GX + 9, GY, GX + 9, GY + 9);
        end;
      2: { Close: symmetric 10x10 X. }
        begin
          FullCanvas.Line(GX, GY, GX + 9, GY + 9);
          FullCanvas.Line(GX + 9, GY, GX, GY + 9);
        end;
    end;
  end;
begin
  if (WI = nil) or (WI.LCLForm = nil) then Exit;

  { Presentation pacing. wl_surface.frame asks the compositor to say when it
    can take the next frame. Committing without waiting lets a burst of
    invalidates -- a keystroke plus the caret blink, typically -- land two or
    three frames inside one compositor refresh, and the surface visibly
    alternates between them: that is the flicker. While a request is in
    flight the paint is deferred and re-armed by the done event; the timeout
    only exists so a surface that never receives done (hidden window) cannot
    freeze its content. }
  if WI.FrameCb <> nil then
  begin
    if WI.FrameCb.Done or (GetTickCount64 - WI.FrameTick >= 200) then
    begin
      CDWidgetset.FWlDisplay.Unregister(WI.FrameCb);
      FreeAndNil(WI.FrameCb);
      WI.FramePending := False;
    end
    else
    begin
      WI.PendingDraw := True;
      Exit;
    end;
  end;

  W := WI.LCLForm.Width;
  HClient := WI.LCLForm.Height;
  if (W <= 0) or (HClient <= 0) then Exit;
  { LCL treats TMainMenu as a native menu bar (TCDWSMenu.CreateHandle
    returns a non-zero handle for it), so nothing ever paints it. Give
    the form its own strip for the menu and refresh its height here, on
    every paint, so a menu assigned after the handle is created is
    picked up on the next draw. The strip is sized from the font the
    entries are drawn with -- a fixed 22 px only fits a 9 pt face and
    clips anything larger. }
  MenuFontPx := Abs(WI.LCLForm.Font.Height);
  if MenuFontPx <= 0 then MenuFontPx := 12;
  MenuAscent := 0;
  if (WI.LCLForm.Menu <> nil) and (WI.LCLForm.Menu.Items.Count > 0) then
  begin
    { Measured with the same rasterizer the entries are drawn with
      (EasyLazFreeType through WLDualTextOut). The fcl-image TFreeTypeFont
      the canvas uses exposes no ascent, and mixing the two renderers is
      what made the chrome and the controls disagree on other machines. }
    FpcMenuFont := EasyLazFreeType.TFreeTypeFont.Create;
    try
      FillChar(LF, SizeOf(LF), 0);
      LF.lfHeight := -MenuFontPx;
      StrPCopy(LF.lfFaceName, 'default');
      FpcMenuFont.Name := CDWidgetSet.BackendGetFontPath(LF, '');
      FpcMenuFont.Hinted := False;
      FpcMenuFont.ClearType := False;
      FpcMenuFont.Quality := grqHighQuality;
      FpcMenuFont.SizeInPoints := MulDiv(MenuFontPx, 72, 96);
      MenuTextH := Round(FpcMenuFont.TextHeight('Wg'));
      MenuAscent := Round(FpcMenuFont.Ascent);
    finally
      FpcMenuFont.Free;
    end;
    WI.MenuHeight := MenuTextH + 8;
  end
  else
  begin
    WI.MenuHeight := 0;
    MenuTextH := 0;
  end;
  HTotal := HClient + WI.DecorHeight + WI.MenuHeight;

  { Shadow ring width for this frame. A decorated toplevel gets the wide
    ring; every popup (dropdowns, menus, tooltips) gets a narrow, lighter
    one -- a menu floating over a window needs an outline to read as a
    separate surface, but its ring sits between the anchor and the content,
    so it must not look like a gap. bsNone forms have no frame by
    definition, and a maximized window must sit flush against the screen
    edges, so its ring would be cut off anyway. }
  if (WI.Popup <> nil) then
  begin
    M := WL_CSD_POPUP_SHADOW_LT;
    MRB := WL_CSD_POPUP_SHADOW_RB;
    ShadowAlpha := WL_SHADOW_ALPHA_POPUP;
  end
  else if (WI.Toplevel <> nil) and (WI.DecorHeight > 0) and (not WI.Maximized) then
  begin
    M := WL_CSD_SHADOW_LT;
    MRB := WL_CSD_SHADOW_RB;
    ShadowAlpha := WL_SHADOW_ALPHA_WINDOW;
  end
  else
  begin
    M := 0;
    MRB := 0;
    ShadowAlpha := 0;
  end;
  WI.ShadowMargin := M;
  WI.ShadowMarginRB := MRB;

  WLEnsurePool(WI, W + M + MRB, HTotal + M + MRB);

  { Allocate / resize the form's TCDForm.Image + .Canvas pair. We use
    the helper directly (not WI.UpdateImageAndCanvas) because TCDForm
    inherits .UpdateImageAndCanvas from TCDBaseControl, where it
    updates the ControlImage / ControlCanvas fields -- *not* .Image /
    .Canvas, which is what RenderForm draws into. The X11 host has the
    same arrangement; see customdrawnwsforms_x11.inc EvPaint. }
  UpdateControlLazImageAndCanvas(WI.Image, WI.Canvas, W, HClient, clfBGRA32);
  if (WI.Canvas = nil) or (WI.Image = nil) then Exit;

  { Let the LCL fill the form's offscreen canvas. }
  {$IFDEF WLDIAG_TEXTSHAKE}
  DiagPaintBefore := CDFormPaintCount;
  DiagTextBefore := CDTextOutCount;
  DiagInkBefore := WLDiagInk(WI.Image, 18, 14, 218, 38);
  {$ENDIF}
  RenderForm(WI.Image, WI.Canvas, WI.LCLForm);
  {$IFDEF WLDIAG_TEXTSHAKE}
  WriteLn(StdErr, Format('[render t=%d] formpaints=%d textout=%d inkbefore=%d labelink=%d statusink=%d total=%d/%d',
    [LongInt(GetTickCount64), CDFormPaintCount - DiagPaintBefore,
     CDTextOutCount - DiagTextBefore, DiagInkBefore,
     WLDiagInk(WI.Image, 18, 14, 218, 38),
     WLDiagInk(WI.Image, 18, 520, 718, 544),
     CDFormPaintCount, CDTextOutCount]));
  {$ENDIF}

  FullImage := nil;
  FullCanvas := nil;
  try
    { Compose the full surface: client pixels below the CSD strip. }
    UpdateControlLazImageAndCanvas(FullImage, FullCanvas, W, HTotal, clfBGRA32);
    if (FullImage = nil) or (FullCanvas = nil) then Exit;
    RowBytes := W * 4;
    for Y := 0 to HClient - 1 do
      Move(PByte(WI.Image.GetDataLineStart(Y))^,
           PByte(FullImage.GetDataLineStart(Y + WI.DecorHeight + WI.MenuHeight))^, RowBytes);

    { Client-side decorations: title bar plus minimize / maximize / close.
      GNOME/mutter does not advertise zxdg_decoration_manager_v1, so the
      compositor expects the client to draw these itself. }
    if WI.DecorHeight > 0 then
    begin
      BtnSize := 22;
      BtnTop := (WI.DecorHeight - BtnSize) div 2;
      WI.CloseBtnRect := Bounds(W - BtnSize - 4, BtnTop, BtnSize, BtnSize);
      WI.MaxBtnRect := Bounds(W - 2 * BtnSize - 6, BtnTop, BtnSize, BtnSize);
      WI.MinBtnRect := Bounds(W - 3 * BtnSize - 8, BtnTop, BtnSize, BtnSize);
      if W < 3 * BtnSize + 16 then
      begin
        WI.MinBtnRect := Rect(0, 0, 0, 0);
        WI.MaxBtnRect := Rect(0, 0, 0, 0);
        WI.CloseBtnRect := Rect(0, 0, 0, 0);
      end;

      { CSD title strip is derived from the form's own face colour, darkened
        slightly so the bar stays distinguishable from the client area, while
        still following the active palette. ActiveCaption / HeaderBg was a
        different tint and made the bar look unrelated to the window. }
      lPal := GetDefaultDrawer().FallbackPalette;
      if CDWidgetSet.FWlKeyboardFocus = WI then
        lTitleText := TColorToFPColor(TColor(ColorToRGB(lPal.CaptionText)))
      else
        lTitleText := TColorToFPColor(TColor(ColorToRGB(lPal.InactiveCaptionText)));
      lRGB := ColorToRGB(lPal.Form);
      lRGB := RGBToColor(
        Byte(Round(Red(lRGB) * 0.94)),
        Byte(Round(Green(lRGB) * 0.94)),
        Byte(Round(Blue(lRGB) * 0.94)));
      lTitleBG := TColorToFPColor(TColor(lRGB));
      FullCanvas.Brush.FPColor := lTitleBG;
      FullCanvas.FillRect(0, 0, W, WI.DecorHeight);

      { Title text is drawn by WLDualTextOut with its own EasyLazFreeType
        face; there is no TextOut here.  Resolve the font path directly and
        let WLDualTextOut rasterise it. }
      FillChar(LF, SizeOf(LF), 0);
      LF.lfHeight := -12;
      StrPCopy(LF.lfFaceName, 'default');
      FontPath := CDWidgetSet.BackendGetFontPath(LF, '');
      { TextOut's Y is the font baseline. With a 9pt face (about 12px
        tall) a baseline of 8 pushes the glyphs to the very top edge of
        the strip. Place the baseline so the glyph body is vertically
        centered in the title bar, in line with the buttons. }
      WLDualTextOut(FullCanvas, 8, (WI.DecorHeight + 10) div 2,
        WI.LCLForm.Caption, FontPath, 9, lTitleText);

      { Flat window buttons: 10x10 one-pixel glyphs centred in the 22x22
        rects, hover wash / red close handled inside DrawTitleButton. }
      DrawTitleButton(WI.MinBtnRect, 0);
      DrawTitleButton(WI.MaxBtnRect, 1);
      DrawTitleButton(WI.CloseBtnRect, 2);

      { Modal dialogs (TPromptDialog uses bsDialog) get a crisp frame
        around the client area and a separator under the title strip, so
        they read as a standard dialog instead of bare text on a form. }
      if WI.LCLForm.BorderStyle = bsDialog then
      begin
        FullCanvas.Pen.FPColor := colGray;
        FullCanvas.Pen.Width := 1;
        FullCanvas.Line(0, WI.DecorHeight - 1, W, WI.DecorHeight - 1);
        FullCanvas.Line(0, WI.DecorHeight, 0, HTotal - 1);
        FullCanvas.Line(W - 1, WI.DecorHeight, W - 1, HTotal - 1);
        FullCanvas.Line(0, HTotal - 1, W, HTotal - 1);
      end;
    end;

    { Self-drawn main menu strip, sitting directly under the CSD title
      bar. LCL never paints this bar for a widgetset that reports a
      native menu handle, so it has to be drawn and hit-tested here. }
    if WI.MenuHeight > 0 then
    begin
      MenuTop := WI.DecorHeight;
      { Palette-driven strip: fixed light-theme literals left the menu bar
        white after a runtime switch to a dark palette. }
      lPal := GetDefaultDrawer().FallbackPalette;
      lRGB := ColorToRGB(lPal.MenuBar);
      lBack := TColorToFPColor(TColor(lRGB));
      lRGB := ColorToRGB(lPal.BtnShadow);
      lLine := TColorToFPColor(TColor(lRGB));
      lRGB := ColorToRGB(lPal.MenuHighlight);
      lHot := TColorToFPColor(TColor(lRGB));
      lRGB := ColorToRGB(lPal.MenuText);
      lText := TColorToFPColor(TColor(lRGB));
      FullCanvas.Brush.FPColor := lBack;
      FullCanvas.FillRect(0, MenuTop, W, MenuTop + WI.MenuHeight);

      FillChar(LF, SizeOf(LF), 0);
      LF.lfHeight := -MenuFontPx;
      StrPCopy(LF.lfFaceName, 'default');
      FontPath := CDWidgetSet.BackendGetFontPath(LF, '');

      MenuX := 4;
      SetLength(WI.MenuRects, WI.LCLForm.Menu.Items.Count);
      for MenuIdx := 0 to WI.LCLForm.Menu.Items.Count - 1 do
      begin
        MenuCap := WI.LCLForm.Menu.Items[MenuIdx].Caption;
        DeleteAmpersands(MenuCap);
        { Text measuring on TLazCanvas is unreliable before the first
          real paint, so size each entry from its UTF-8 length. A CJK
          glyph advances one em, which is the strip's font height in
          pixels, so the same formula scales with the font. }
        MenuW := UTF8Length(MenuCap) * MenuFontPx + 20;
        WI.MenuRects[MenuIdx] := Bounds(MenuX, MenuTop, MenuW, WI.MenuHeight);
        { Highlight the entry under the pointer, the way every desktop
          menu bar reacts to hover. }
        if MenuIdx = WI.HoverMenuIndex then
        begin
          FullCanvas.Brush.FPColor := lHot;
          FullCanvas.FillRect(WI.MenuRects[MenuIdx]);
        end;
        { Baseline, not a line box: centring the ascent inside the strip
          keeps the entry optically centred whatever face the machine
          resolves 'default' to. }
        MenuTextTop := (WI.MenuHeight - MenuTextH) div 2 + MenuAscent;
        WLDualTextOut(FullCanvas, MenuX + 10, MenuTop + MenuTextTop,
          MenuCap, FontPath, MulDiv(MenuFontPx, 72, 96), lText);
        MenuX := MenuX + MenuW;
      end;

      FullCanvas.Pen.FPColor := lLine;
      FullCanvas.Pen.Width := 1;
      FullCanvas.Line(0, MenuTop + WI.MenuHeight - 1,
                      W, MenuTop + WI.MenuHeight - 1);
    end;

    { Keyboard (Tab) focus ring for a standard LCL button. Such buttons
      paint themselves, so neither the drawer nor RenderWinControl sees
      them; draw the ring onto the composited surface. }
    if CDKeyboardNavFocus and (CDFocusedButton <> nil) and
       (GetParentForm(CDFocusedButton) = WI.LCLForm) and
       CDFocusedButton.Visible and CDFocusedButton.Enabled then
    begin
      lFocusPos := FindControlPositionRelativeToTheForm(CDFocusedButton);
      FullCanvas.Clipping := False;
      FullCanvas.Pen.Style := psSolid;
      { TColor is $00BBGGRR: $000A84FF is an orange accent ring. }
      FullCanvas.Pen.FPColor := TColorToFPColor($000A84FF);
      FullCanvas.Pen.Width := 2;
      FullCanvas.Brush.Style := bsClear;
      FullCanvas.Rectangle(lFocusPos.X,
        WI.DecorHeight + WI.MenuHeight + lFocusPos.Y,
        lFocusPos.X + CDFocusedButton.Width,
        WI.DecorHeight + WI.MenuHeight + lFocusPos.Y + CDFocusedButton.Height);
      FullCanvas.Pen.Width := 1;
    end;

    { Compose the shadow ring around the client image. A Wayland client can
      only paint inside its own surface, so a drop shadow has to live in a
      margin and xdg_surface.set_window_geometry (sent just before the
      commit) declares the inner rectangle as the real window -- the
      compositor places, snaps and maximizes by it and treats the ring as
      decoration which may run past the screen edge. The ring image is
      cached: it only changes when the surface size changes, while the blit
      into it happens on every frame. }
    M := WI.ShadowMargin;
    MRB := WI.ShadowMarginRB;
    SW := W + M + MRB;
    SH := HTotal + M + MRB;
    if M > 0 then
    begin
      if (WI.OuterImage = nil) or (WI.OuterImageW <> SW)
         or (WI.OuterImageH <> SH) then
      begin
        FreeAndNil(WI.OuterImage);
        OuterCanvas := nil;
        UpdateControlLazImageAndCanvas(WI.OuterImage, OuterCanvas, SW, SH, clfBGRA32);
        if OuterCanvas <> nil then OuterCanvas.Free;
        if WI.OuterImage <> nil then
          WLFillShadowRing(WI.OuterImage, SW, SH, M, MRB, ShadowAlpha);
        WI.OuterImageW := SW;
        WI.OuterImageH := SH;
      end;
      if WI.OuterImage = nil then Exit;
      WLBlitOpaque(FullImage, WI.OuterImage, M, M, W, HTotal);
      SrcImage := WI.OuterImage;
    end
    else
    begin
      SrcImage := FullImage;
      { Drop the cached ring: it is keyed on the surface size alone, and a
        maximized window can reach the same size with a different margin
        (e.g. width+16 unmaximized vs width maximized), which would leave a
        stale ring behind on the next restore. }
      if WI.OuterImage <> nil then
      begin
        FreeAndNil(WI.OuterImage);
        WI.OuterImageW := 0;
        WI.OuterImageH := 0;
      end;
    end;
    RowBytes := SW * 4;
    FrameBytes := PtrInt(RowBytes) * PtrInt(SH);

    { Diagnostic: dump the composed surface (including the shadow ring) to a
      PNG. The test machine's screen-capture service is unreliable, and this
      is the only way to inspect the shadow and the anti-aliased text exactly
      as they are submitted. Disabled unless WLSHOT names an output file. }
    ShotPath := GetEnvironmentVariable('WLSHOT');
    if (ShotPath <> '') and (SrcImage <> nil) then
      try
        { Write next to the target and rename: the file is rewritten on every
          frame, and a reader that catches it mid-write gets a truncated PNG.
          The temporary keeps a .png extension -- the image writer is chosen
          from the extension and would reject anything else. Popups live in
          their own surfaces, so they go to a separate file instead of
          overwriting the main window. }
        if WI.Popup <> nil then
        begin
          ShotTemp := ChangeFileExt(ShotPath, '_popup.tmp.png');
          SrcImage.SaveToFile(ShotTemp);
          RenameFile(ShotTemp, ChangeFileExt(ShotPath, '_popup.png'));
        end
        else
        begin
          ShotTemp := ChangeFileExt(ShotPath, '.tmp.png');
          SrcImage.SaveToFile(ShotTemp);
          RenameFile(ShotTemp, ShotPath);
        end;
      except
      end;

    { Pick a slot the compositor has released: never write into the frame
      it may still be showing. Prefer alternating; if that slot is still
      in flight fall back to the other one, and if both are in flight (very
      rare) reuse the alternating one -- a dropped release must not stall
      painting. }
    Slot := (WI.PoolSlot + 1) and 1;
    if not WI.PoolFree[Slot] then
    begin
      if WI.PoolFree[WI.PoolSlot and 1] then
        Slot := WI.PoolSlot and 1
      else
      begin
        { Both buffers are still in the compositor's hands. Writing either
          one would overwrite the frame it is displaying and show a torn
          image -- the flicker that appears as soon as typing raises the
          frame rate. Retry after the next wl_buffer.release; the cap only
          exists so a surface that never releases (hidden window) cannot
          stall updates forever. }
        if WI.PoolSkipCount < 5 then
        begin
          Inc(WI.PoolSkipCount);
          WI.PendingDraw := True;
          {$IFDEF WLDIAG_TEXTSHAKE}
          WriteLn(StdErr, Format('[skip] both slots busy, frame dropped (n=%d)',
            [WI.PoolSkipCount]));
          {$ENDIF}
          Exit;
        end;
      end;
    end;
    WI.PoolSkipCount := 0;
    DstBase := PByte(PtrUInt(WI.PoolData) + PtrUInt(Slot) * PtrUInt(WI.PoolSlotSize));

    { Damage only what actually changed since the previous frame. The LCL
      invalidates the whole window for things as small as the caret blink
      (19 pixels here), and a full-surface damage makes the compositor
      composite and scan out the entire surface twice a second, which reads
      as a visible flash. Comparing against the previous composed frame
      gives an exact bounding box of the real change. }
    NeedFull := (WI.PrevFrame = nil) or (WI.PrevFrameSize <> FrameBytes);
    if NeedFull then
    begin
      ReAllocMem(WI.PrevFrame, FrameBytes);
      WI.PrevFrameSize := FrameBytes;
      { ReAllocMem may fail under memory pressure; the comparison is a pure
        optimisation, so fall back to a full damage instead of writing
        through a nil pointer. }
      if WI.PrevFrame = nil then
        WI.PrevFrameSize := 0;
    end;
    HasPrev := (not NeedFull) and (WI.PrevFrame <> nil);
    DmgL := MaxInt; DmgT := MaxInt; DmgR := -1; DmgB := -1;
    for Y := 0 to SH - 1 do
    begin
      SrcRow := PByte(SrcImage.GetDataLineStart(Y));
      DstRow := PByte(PtrUInt(DstBase) + PtrUInt(Y) * PtrUInt(WI.PoolStride));
      if HasPrev then
      begin
        PrevRow := PByte(PtrUInt(WI.PrevFrame) + PtrUInt(Y) * PtrUInt(RowBytes));
        if not CompareMem(SrcRow, PrevRow, RowBytes) then
        begin
          L := 0;
          while (L < RowBytes) and (SrcRow[L] = PrevRow[L]) do Inc(L);
          R := RowBytes - 1;
          while (R > L) and (SrcRow[R] = PrevRow[R]) do Dec(R);
          PL := L div 4;
          PR := R div 4;
          if PL < DmgL then DmgL := PL;
          if PR > DmgR then DmgR := PR;
          if Y < DmgT then DmgT := Y;
          DmgB := Y;
        end;
      end;
      Move(SrcRow^, DstRow^, RowBytes);
      if WI.PrevFrame <> nil then
        Move(SrcRow^, PByte(PtrUInt(WI.PrevFrame) + PtrUInt(Y) * PtrUInt(RowBytes))^,
          RowBytes);
    end;
    {$IFDEF WLDIAG_TEXTSHAKE}
    WLDumpTextShake(WI, FullImage, W, HTotal);
    {$ENDIF}
  finally
    FullCanvas.Free;
    FullImage.Free;
  end;

  { A redundant invalidate produced a byte-identical frame. Re-presenting it
    would make the compositor composite and scan out the surface again for
    no visible reason, so drop the commit altogether. PoolSlot is left
    untouched, which keeps the slot bookkeeping consistent. }
  if (not NeedFull) and HasPrev and (DmgR < 0) then Exit;

  WI.PoolSlot := Slot;
  { Request the frame callback before commit: wl_surface.frame only takes
    effect at the next commit, and the done event is what allows the paint
    after this one. }
  WI.FrameCb := WI.Surface.RequestFrame;
  if WI.FrameCb <> nil then
  begin
    WI.FrameCb.OnDone := @CDWidgetset.WLFrameDone;
    WI.FrameTick := GetTickCount64;
    WI.FramePending := True;
  end;
  { Tell the compositor which sub-rectangle of the surface is the window.
    Everything outside it (the shadow ring) is treated as decoration: it may
    hang off the screen edge, it is ignored for snapping/tiling/maximize,
    and -- with the input region set to the same rectangle -- clicks that
    land on it reach whatever is behind instead of this window. Must be sent
    before the commit that carries the buffer; the two calls are cheap and
    self-caching, so they simply go out with every frame. }
  WI.XdgSurf.SetWindowGeometry(M, M, W, HTotal);
  WLUpdateInputRegion(WI, M, W, HTotal);
  WI.Surface.Attach(WI.PoolBuffers[WI.PoolSlot], 0, 0);
  if NeedFull or (not HasPrev) then
    WI.Surface.Damage(0, 0, SW, SH)
  else
    WI.Surface.Damage(DmgL, DmgT, DmgR - DmgL + 1, DmgB - DmgT + 1);
  WI.Surface.Commit;
  WI.PoolFree[WI.PoolSlot] := False;
end;



{ Forms with these classes are mapped as xdg_popup, not xdg_toplevel:
  short-lived transient surfaces that need the compositor's grab /
  auto-dismiss / on-screen-positioning. Detection by class-name string
  is the standard Lazarus widgetset cross-cutting check (the LCL's own
  Cocoa / Qt glue uses the same idiom) and keeps customdrawnwsmenus.pas
  free of Wayland-specific imports. THintWindow is forward-looking: a
  follow-up commit will route hint windows through the same path. }
function WLIsPopupClass(F: TCustomForm): Boolean;
begin
  Result := (F <> nil)
    and ( (F.ClassName = 'TCDPopUpMenuForm')
       or (F is THintWindow) );
end;

class function TCDWSCustomForm.DoCreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
var
  WI: TWaylandWindowInfo;
  WSet: TCDWidgetSet;
  EnvToken: string;
  ParentWI: TWaylandWindowInfo;
  Anchor: TRect;
begin
  { LCL class method -- no widget-set Self. Resolve the typed view of
    the LCL global once and use it through the rest of this method, so
    callbacks bind as method pointers on a real instance. }
  WSet := CDWidgetset;

  WI := TWaylandWindowInfo.Create;
  WI.LCLForm := TCustomForm(AWinControl);
  WI.HoverMenuIndex := -1;
  WI.HoverBtn := -1;

  WI.Surface  := WSet.FWlCompositor.CreateSurface;
  WI.XdgSurf  := WSet.FXdgWmBase.GetXdgSurface(WI.Surface);
  WI.XdgSurf.OnConfigure := @WSet.WLHandleSurfaceConfigure;

  if WLIsPopupClass(WI.LCLForm) then
  begin
    { Popup branch: defer role assignment + first commit to DoShowHide.
      The LCL's TCDWSPopupMenu.Popup sets Left/Top before triggering
      handle creation (via Canvas access for TextHeight) but only sets
      Width/Height + adds child items afterwards. Calling get_popup
      with the default 320x240 bounds would lock in a wrong-size
      surface; we wait for ShowHide(visible=True), by which point all
      bounds and children are in place. }
    WI.PopupPending := True;
  end
  else
  begin
    WI.Toplevel := WI.XdgSurf.GetToplevel;
    WI.Toplevel.OnConfigure := @WSet.WLHandleToplevelConfigure;
    WI.Toplevel.OnClose     := @WSet.WLHandleToplevelClose;
    if TCustomForm(AWinControl).BorderStyle = bsNone then
      WI.DecorHeight := 0
    else
      WI.DecorHeight := WL_CSD_HEIGHT;
    { The menu strip is part of the surface, not of the LCL client area,
      so its height has to be known before the first xdg_toplevel
      configure arrives -- otherwise the client height handed to the LCL
      would be 22px too large and the bottom of the form would be cut
      off. WLPaintForm refreshes this on every paint. }
    if (TCustomForm(AWinControl).Menu <> nil)
       and (TCustomForm(AWinControl).Menu.Items.Count > 0) then
      WI.MenuHeight := 22
    else
      WI.MenuHeight := 0;
    if AWinControl.Caption <> '' then
      WI.Toplevel.SetTitle(AWinControl.Caption);
    WI.Toplevel.SetAppId('org.lazarus.customdrawn');
    if AParams.WndParent <> 0 then
    begin
      ParentWI := TWaylandWindowInfo(AParams.WndParent);
      if (ParentWI <> nil) and (ParentWI.Toplevel <> nil) then
        WI.Toplevel.SetParent(ParentWI.Toplevel);
    end;
  end;

  WI.PendingDraw := True;
  CDWidgetset.FWlWindowList.Add(WI);

  { Consume any launcher-supplied XDG_ACTIVATION_TOKEN exactly once.
    This tells the compositor that the newly launched window has arrived;
    without it many compositors keep showing
    the loading/busy cursor until a hard timeout expires. We unset
    the env var afterwards per the xdg-activation spec, so that any
    process this app spawns later doesn't inherit and re-use it.
    Toplevel-only: most compositors ignore activation tokens for popup
    surfaces. }
  if (CDWidgetset.FXdgActivation <> nil)
     and (CDWidgetset.FWlWindowList.Count = 1)
     and (WI.Toplevel <> nil) then
  begin
    EnvToken := GetEnvironmentVariable('XDG_ACTIVATION_TOKEN');
    if EnvToken <> '' then
    begin
      CDWidgetset.FXdgActivation.Activate(EnvToken, WI.Surface);
      WLUnsetEnv('XDG_ACTIVATION_TOKEN');
    end;
  end;

  { Initial commit asks the compositor for the first xdg_surface.configure.
    Skip this for popup-pending WIs: an xdg_surface with no role assigned
    is a protocol error to commit. The deferred path in DoShowHide
    commits after attaching the popup role. }
  if not WI.PopupPending then
  begin
    WI.Surface.Commit;
    CDWidgetset.FWlDisplay.Connection.Flush;
  end;

  Result := TLCLHandle(WI);
end;

class procedure TCDWSCustomForm.DoShowHide(const AWinControl: TWinControl);
begin
  { No-op: the WS layer routes show/hide through ShowHide (override),
    not this method. Wayland has no explicit hide -- visibility is
    implied by attaching / detaching a buffer. Real hide-by-detach is
    a follow-up. }
end;

class function TCDWSCustomForm.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
begin
  Result := DoCreateHandle(AWinControl, AParams);
end;

class procedure TCDWSCustomForm.DestroyHandle(const AWinControl: TWinControl);
var
  WI: TWaylandWindowInfo;
  Idx: Integer;
  i: Integer;
begin
  if AWinControl.Handle = 0 then Exit;
  WI := TWaylandWindowInfo(AWinControl.Handle);
  { Drop any focus references before we Free the WI. Wayland may not
    deliver a final keyboard.leave / pointer.leave when we destroy the
    surface ourselves (the focus loss is implicit), so without this
    the next key / motion event dereferences a freed pointer. }
  if CDWidgetset.FWlKeyboardFocus = WI then
    CDWidgetset.FWlKeyboardFocus := nil;
  if CDWidgetset.FWlPointerFocus = WI then
    CDWidgetset.FWlPointerFocus := nil;
  { TCDWidgetSet.FocusedControl / FocusedIntfControl point at LCL
    TWinControls. By the time a form's DestroyHandle runs,
    TWinControl.Destroy has already freed the form's children -- we
    can't safely walk Parent to test "does this focused control belong
    to me?". Clear unconditionally: if we don't, the next focus shift
    LCLSendKillFocusMsg's a dangling pointer. We may discard a
    legitimate focus belonging to another (still-alive) form, but the
    next focus event re-establishes it. }
  CDWidgetset.FocusedControl := nil;
  CDWidgetset.FocusedIntfControl := nil;
  Idx := CDWidgetset.FWlWindowList.IndexOf(WI);
  if Idx >= 0 then CDWidgetset.FWlWindowList.Delete(Idx);
  if WI.PoolData <> nil then FpMUnMap(WI.PoolData, WI.PoolSize);
  if WI.PrevFrame <> nil then
  begin
    FreeMem(WI.PrevFrame);
    WI.PrevFrame := nil;
    WI.PrevFrameSize := 0;
  end;
  FreeAndNil(WI.OuterImage);
  WI.OuterImageW := 0;
  WI.OuterImageH := 0;
  if WI.FrameCb <> nil then
  begin
    CDWidgetset.FWlDisplay.Unregister(WI.FrameCb);
    FreeAndNil(WI.FrameCb);
    WI.FramePending := False;
  end;
  for i := Low(WI.PoolBuffers) to High(WI.PoolBuffers) do
    if WI.PoolBuffers[i] <> nil then WI.PoolBuffers[i].DestroyRequest;
  if WI.Pool <> nil then WI.Pool.DestroyRequest;
  { xdg-shell teardown order: role object (toplevel / popup) -> xdg_surface
    -> wl_surface. Toplevel and Popup are mutually exclusive. }
  if WI.Popup    <> nil then WI.Popup.DestroyRequest;
  if WI.Toplevel <> nil then WI.Toplevel.DestroyRequest;
  if WI.XdgSurf <> nil then WI.XdgSurf.DestroyRequest;
  if WI.Surface <> nil then WI.Surface.DestroyRequest;
  WI.Free;
end;

class procedure TCDWSCustomForm.SetBounds(const AWinControl: TWinControl;
  const ALeft, ATop, AWidth, AHeight: Integer);
var
  WI: TWaylandWindowInfo;
begin
  if AWinControl.Handle = 0 then Exit;
  WI := TWaylandWindowInfo(AWinControl.Handle);
  WI.PendingDraw := True;
end;

class procedure TCDWSCustomForm.SetBorderIcons(const AForm: TCustomForm;
  const ABorderIcons: TBorderIcons);
begin
  { TODO: future decoration work. If we use client-side decorations,
    close/min/max buttons have to be drawn and handled by customdrawn. }
end;

class procedure TCDWSCustomForm.SetFormBorderStyle(const AForm: TCustomForm;
  const AFormBorderStyle: TFormBorderStyle);
var
  WI: TWaylandWindowInfo;
begin
  if AForm.Handle = 0 then Exit;
  WI := TWaylandWindowInfo(AForm.Handle);
  if WI.Toplevel = nil then Exit;
  if AFormBorderStyle = bsNone then
    WI.DecorHeight := 0
  else
    WI.DecorHeight := WL_CSD_HEIGHT;
  WI.PendingDraw := True;
end;

class procedure TCDWSCustomForm.SetIcon(const AForm: TCustomForm;
  const Small, Big: HICON);
begin
  { See TCDWidgetSet.AppSetIcon: xdg-shell has no per-window icon
    request; shells normally resolve icons from app_id / desktop-entry
    metadata. }
end;

class procedure TCDWSCustomForm.SetShowInTaskbar(const AForm: TCustomForm;
  const AValue: TShowInTaskbar);
begin
  { Taskbar visibility is compositor/shell policy rather than an
    xdg-shell client setting. }
end;

class procedure TCDWSCustomForm.SetRealPopupParent(const ACustomForm: TCustomForm;
  const APopupParent: TCustomForm);
var
  WI, ParentWI: TWaylandWindowInfo;
begin
  { Hooked from TCustomForm.SetPopupParent (and the same code path
    LCL takes when a non-modal child's PopupMode/PopupParent change).
    Forward to xdg_toplevel.set_parent: passing nil detaches. }
  if ACustomForm.Handle = 0 then Exit;
  WI := TWaylandWindowInfo(ACustomForm.Handle);
  if (WI = nil) or (WI.Toplevel = nil) then Exit;
  if (APopupParent = nil) or (APopupParent.Handle = 0) then
  begin
    WI.Toplevel.SetParent(nil);
    Exit;
  end;
  ParentWI := TWaylandWindowInfo(APopupParent.Handle);
  if (ParentWI = nil) or (ParentWI.Toplevel = nil) then Exit;
  WI.Toplevel.SetParent(ParentWI.Toplevel);
end;

class procedure TCDWSCustomForm.ShowModal(const ACustomForm: TCustomForm);
var
  WI, ParentWI: TWaylandWindowInfo;
  ParentForm: TCustomForm;
begin
  { Wayland's analogue of the win32 / gtk "set transient for" hint is
    xdg_toplevel.set_parent: tells the compositor this toplevel is a
    child of another, so it stacks above the parent, fades / dims the
    parent on capable shells, and returns focus to the parent on
    close. The LCL itself runs the modal loop in TForm.ShowModal; this
    method only wires the compositor transient-parent hint. }
  if ACustomForm.Handle = 0 then Exit;
  WI := TWaylandWindowInfo(ACustomForm.Handle);
  if (WI = nil) or (WI.Toplevel = nil) then Exit;

  ParentForm := ACustomForm.GetRealPopupParent;
  if (ParentForm = nil) or (ParentForm.Handle = 0) then Exit;
  ParentWI := TWaylandWindowInfo(ParentForm.Handle);
  if (ParentWI = nil) or (ParentWI.Toplevel = nil) then Exit;

  WI.Toplevel.SetParent(ParentWI.Toplevel);
end;

{ Tear down the Wayland-side state of a popup form so the surface
  vanishes from the screen. Used for both LCL Hide (Self.Close ->
  caHide -> SetVisible(False) -> ShowHide) and grab-dismiss via
  popup_done. The LCL TCustomForm survives so caching schemes like
  TCDWSPopupMenu.Popup's CDPopUpMenus list keep working; only the
  Wayland objects are dropped. The next Show on this same handle
  would re-allocate them, but customdrawnwsmenus.pas creates a fresh
  TCDPopUpMenuForm each time so that path doesn't actually exercise. }
class procedure TCDWSCustomForm.WLTeardownPopup(WI: TWaylandWindowInfo);
var
  i: Integer;
begin
  if WI = nil then Exit;
  if (WI.Popup = nil) and not WI.PopupPending then Exit;

  { Tooltip-safety invariant (rule (2)): if the popup we're tearing
    down is the parent of the active tooltip, dismiss the tooltip
    first. Otherwise our xdg_popup.destroy on WI would land while it
    still has a live child popup -> "destroy popup with children"
    protocol error. The .Hide call recurses through ShowHide ->
    WLTeardownPopup for the tooltip; FWlActiveTooltip is cleared at
    the bottom of that recursive call. }
  if (CDWidgetset.FWlActiveTooltip <> nil)
     and (CDWidgetset.FWlActiveTooltip <> WI)
     and (CDWidgetset.FWlActiveTooltip.ParentWI = WI) then
  begin
    if CDWidgetset.FWlActiveTooltip.LCLForm <> nil then
      CDWidgetset.FWlActiveTooltip.LCLForm.Hide;
  end;

  if CDWidgetset.FWlPointerFocus  = WI then CDWidgetset.FWlPointerFocus  := nil;
  if CDWidgetset.FWlKeyboardFocus = WI then CDWidgetset.FWlKeyboardFocus := nil;
  if WI.PoolData <> nil then
  begin
    FpMUnMap(WI.PoolData, WI.PoolSize);
    WI.PoolData := nil;
    WI.PoolSize := 0;
  end;
  for i := Low(WI.PoolBuffers) to High(WI.PoolBuffers) do
    if WI.PoolBuffers[i] <> nil then
    begin
      WI.PoolBuffers[i].DestroyRequest;
      WI.PoolBuffers[i] := nil;
    end;
  { The frame snapshot belongs to the surface that is going away; keeping it
    would compare the next show against stale pixels. }
  if WI.PrevFrame <> nil then
  begin
    FreeMem(WI.PrevFrame);
    WI.PrevFrame := nil;
    WI.PrevFrameSize := 0;
  end;
  if WI.FrameCb <> nil then
  begin
    CDWidgetset.FWlDisplay.Unregister(WI.FrameCb);
    FreeAndNil(WI.FrameCb);
    WI.FramePending := False;
  end;
  WI.PoolSlot := -1;
  if WI.Pool      <> nil then begin WI.Pool.DestroyRequest;       WI.Pool := nil; end;
  if WI.Popup     <> nil then begin WI.Popup.DestroyRequest;      WI.Popup := nil; end;
  if WI.XdgSurf   <> nil then begin WI.XdgSurf.DestroyRequest;    WI.XdgSurf := nil; end;
  if WI.Surface   <> nil then begin WI.Surface.DestroyRequest;    WI.Surface := nil; end;
  WI.HasConfigure := False;
  WI.PendingDraw  := False;
  WI.PopupPending := False;
  WI.ParentWI     := nil;
  { The input region is surface state; the surface just went away. }
  WI.InputRegionSet := False;
  if CDWidgetset.FWlActiveTooltip = WI then
    CDWidgetset.FWlActiveTooltip := nil;
  CDWidgetset.FWlDisplay.Connection.Flush;
end;

class procedure TCDWSCustomForm.ShowHide(const AWinControl: TWinControl);
var
  WI: TWaylandWindowInfo;
  WSet: TCDWidgetSet;
  ParentWI: TWaylandWindowInfo;
  Anchor: TRect;
begin
  if AWinControl.Handle = 0 then Exit;
  WI := TWaylandWindowInfo(AWinControl.Handle);
  WSet := CDWidgetset;

  if WLIsPopupClass(WI.LCLForm) and not AWinControl.Visible then
  begin
    { Hide path for popup-class forms: tear down Wayland objects so the
      surface vanishes immediately. Without this the dropdown stays on
      screen until the popup role is torn down -- Self.Close from HandleItemClick lands here
      with Visible=False, but customdrawn's default ShowHide is a
      no-op. }
    WLTeardownPopup(WI);
    Exit;
  end;

  { Re-show after a previous teardown: WLTeardownPopup destroyed the
    wl_surface / xdg_surface so the popup could vanish, but the LCL
    handle survives. THintWindow specifically gets reused across many
    hover cycles, so we have to recreate the role-less surface stack
    and mark the popup pending again -- the deferred create block
    below then attaches a fresh xdg_popup with the new bounds. }
  if WLIsPopupClass(WI.LCLForm) and AWinControl.Visible
     and (WI.Surface = nil) then
  begin
    WI.Surface := WSet.FWlCompositor.CreateSurface;
    WI.XdgSurf := WSet.FXdgWmBase.GetXdgSurface(WI.Surface);
    WI.XdgSurf.OnConfigure := @WSet.WLHandleSurfaceConfigure;
    WI.PopupPending := True;
  end;

  { Deferred xdg_popup creation. By the time TCDWSPopupMenu.Popup
    reaches here, the popup form's Left / Top / Width / Height +
    child items are all settled (DoCreateHandle ran early during
    Canvas access for TextHeight measurement, when only Left / Top
    were known). Attach the popup role with the now-correct bounds
    and issue the first commit so the compositor sends configure. }
  if WI.PopupPending and AWinControl.Visible then
  begin
    ParentWI := WSet.WLChoosePopupParent(WI.LCLForm);
    if ParentWI <> nil then
    begin
      WI.ParentWI := ParentWI;
      if not WSet.WLComputePopupAnchorRect(WI.LCLForm, ParentWI, Anchor) then
        Anchor := Bounds(0, 0, 1, 1);
      WSet.WLCreatePopupForWindow(WI, ParentWI, Anchor);
      WI.PopupPending := False;
      WI.Surface.Commit;
      WSet.FWlDisplay.Connection.Flush;
    end
    else if WaylandTrace then
      Trace('  popup', 'no parent window for popup, staying unmapped');
  end;

  WI.PendingDraw := True;
end;

class function TCDWSCustomForm.GetText(const AWinControl: TWinControl;
  var AText: String): Boolean;
var
  WI: TWaylandWindowInfo;
begin
  { Wayland has no request for reading another client's title from the
    compositor. For our own form, return the title cached by SetText;
    do not read Caption here because Caption routes back through this
    widgetset method once the handle exists. }
  if AWinControl.Handle = 0 then
    Exit(False);
  WI := TWaylandWindowInfo(AWinControl.Handle);
  AText := WI.Title;
  Result := True;
end;

class function TCDWSCustomForm.GetTextLen(const AWinControl: TWinControl;
  var ALength: Integer): Boolean;
var
  S: String;
begin
  Result := GetText(AWinControl, S);
  if Result then
    ALength := Length(S)
  else
    ALength := 0;
end;

class procedure TCDWSCustomForm.SetText(const AWinControl: TWinControl;
  const AText: String);
var
  WI: TWaylandWindowInfo;
begin
  if AWinControl.Handle = 0 then Exit;
  WI := TWaylandWindowInfo(AWinControl.Handle);
  WI.Title := AText;
  if Assigned(WI.Toplevel) then
    WI.Toplevel.SetTitle(AText);
end;

class function TCDWSCustomForm.GetClientBounds(const AWincontrol: TWinControl;
  var ARect: TRect): Boolean;
begin
  ARect := Bounds(0, 0, AWinControl.Width, AWinControl.Height);
  Result := True;
end;

class function TCDWSCustomForm.GetClientRect(const AWincontrol: TWinControl;
  var ARect: TRect): Boolean;
begin
  ARect := Bounds(0, 0, AWinControl.Width, AWinControl.Height);
  Result := True;
end;
