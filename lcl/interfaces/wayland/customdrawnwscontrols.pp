{
 *****************************************************************************
 *                         CustomDrawnWSControls.pp                          *
 *                              ---------------                              * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CustomDrawnWSControls;

{$mode objfpc}{$H+}

{$I customdrawndefines.inc}

interface

uses
  // LCL
  SysUtils, Classes, Types,
  //
  Controls, LCLType, LCLProc, Forms, Graphics, StdCtrls,
  lazcanvas, lazregions,
  // Widgetset
  InterfaceBase, WSProc, WSControls, WSLCLClasses, customdrawnint,
  customdrawnproc;

type

  { TCDWSDragImageListResolution }

  TCDWSDragImageListResolution = class(TWSDragImageListResolution)
  published
{    class function BeginDrag(const ADragImageList: TDragImageListResolution; Window: HWND; AIndex, X, Y: Integer): Boolean; override;
    class function DragMove(const ADragImageList: TDragImageListResolution; X, Y: Integer): Boolean; override;
    class procedure EndDrag(const ADragImageList: TDragImageListResolution); override;
    class function HideDragImage(const ADragImageList: TDragImageListResolution;
      ALockedWindow: HWND; DoUnLock: Boolean): Boolean; override;
    class function ShowDragImage(const ADragImageList: TDragImageListResolution;
      ALockedWindow: HWND; X, Y: Integer; DoLock: Boolean): Boolean; override;}
  end;

  { TCDWSLazAccessibleObject }

  TCDWSLazAccessibleObject = class(TWSLazAccessibleObject)
  public
    class function CreateHandle(const AObject: TLazAccessibleObject): HWND; override;
    class procedure DestroyHandle(const AObject: TLazAccessibleObject); override;
    class procedure SetAccessibleDescription(const AObject: TLazAccessibleObject; const ADescription: string); override;
    class procedure SetAccessibleValue(const AObject: TLazAccessibleObject; const AValue: string); override;
    class procedure SetAccessibleRole(const AObject: TLazAccessibleObject; const ARole: TLazAccessibilityRole); override;
  end;

  { TCDWSControl }

  TCDWSControl = class(TWSControl)
  published
  end;

  { TCDWSWinControl }

  TCDWSWinControl = class(TWSWinControl)
  published
    //class procedure AddControl(const AControl: TControl); override;

    class function  GetText(const AWinControl: TWinControl; var AText: String): Boolean; override;

    class procedure SetBounds(const AWinControl: TWinControl; const ALeft, ATop, AWidth, AHeight: Integer); override;
    class procedure SetBorderStyle(const AWinControl: TWinControl; const ABorderStyle: TBorderStyle); override;
    class procedure SetChildZPosition(const AWinControl, AChild: TWinControl;
                                      const AOldPos, ANewPos: Integer;
                                      const AChildren: TFPList); override;
    class procedure SetColor(const AWinControl: TWinControl); override;
    class procedure SetFont(const AWinControl: TWinControl; const AFont: TFont); override;
    class procedure SetText(const AWinControl: TWinControl; const AText: string); override;

    class procedure ConstraintsChange(const AWinControl: TWinControl); override;
    class function  CreateHandle(const AWinControl: TWinControl;
          const AParams: TCreateParams): HWND; override;
    class procedure DestroyHandle(const AWinControl: TWinControl); override;
    class procedure Invalidate(const AWinControl: TWinControl); override;
    class procedure ScrollBy(const AWinControl: TWinControl;
      DeltaX, DeltaY: Integer); override;
    class procedure GetPreferredSize(const AWinControl: TWinControl;
      var PreferredWidth, PreferredHeight: integer; WithThemeSpace: Boolean); override;
    class procedure ShowHide(const AWinControl: TWinControl); override;

{    class function  CanFocus(const AWinControl: TWinControl): Boolean; override;
    class function  CreateHandle(const AWinControl: TWinControl;
          const AParams: TCreateParams): TLCLHandle; override;
    class procedure DestroyHandle(const AWinControl: TWinControl); override;
    class procedure Invalidate(const AWinControl: TWinControl); override;
    class procedure AddControl(const AControl: TControl); override;
    class function  GetClientBounds(const AWincontrol: TWinControl; var ARect: TRect): Boolean; override;
    class function  GetClientRect(const AWincontrol: TWinControl; var ARect: TRect): Boolean; override;
    class function GetDesignInteractive(const AWinControl: TWinControl; AClientPos: TPoint): Boolean; override;

    class procedure SetBiDiMode(const AWinControl: TWinControl; UseRightToLeftAlign, UseRightToLeftReading, UseRightToLeftScrollBar : Boolean); override;
    class procedure SetBounds(const AWinControl: TWinControl; const ALeft, ATop, AWidth, AHeight: Integer); override;
    class procedure SetBorderStyle(const AWinControl: TWinControl; const ABorderStyle: TBorderStyle); override;
    class procedure SetPos(const AWinControl: TWinControl; const ALeft, ATop: Integer); override;
    class procedure SetSize(const AWinControl: TWinControl; const AWidth, AHeight: Integer); override;
    class procedure ShowHide(const AWinControl: TWinControl); override; //TODO: rename to SetVisible(control, visible)
    class procedure SetColor(const AWinControl: TWinControl); override;
    class procedure SetCursor(const AWinControl: TWinControl; const ACursor: HCURSOR); override;
    class procedure SetFont(const AWinControl: TWinControl; const AFont: TFont); override;
    class procedure SetShape(const AWinControl: TWinControl; const AShape: HBITMAP); override;

    class procedure GetPreferredSize(const AWinControl: TWinControl;
      var PreferredWidth, PreferredHeight: integer; WithThemeSpace: Boolean); override;

    class function  GetText(const AWinControl: TWinControl; var AText: String): Boolean; override;
    class procedure SetText(const AWinControl: TWinControl; const AText: string); override;

    class procedure SetChildZPosition(const AWinControl, AChild: TWinControl;
                                      const AOldPos, ANewPos: Integer;
                                      const AChildren: TFPList); override;

    class procedure ConstraintsChange(const AWinControl: TWinControl); override;
    class procedure PaintTo(const AWinControl: TWinControl; ADC: HDC; X, Y: Integer); override;}
  end;

  { TCDWSGraphicControl }

  TCDWSGraphicControl = class(TWSGraphicControl)
  published
  end;

  { TCDWSCustomControl }

  TCDWSCustomControl = class(TWSCustomControl)
  published
//    class function CreateHandle(const AWinControl: TWinControl;
//          const AParams: TCreateParams): TLCLHandle; override;
  end;

  { TCDWSImageList }

  TCDWSImageList = class(TWSImageList)
  published
  end;

implementation

uses
  customdrawnwsforms;

{ TCDWSLazAccessibleObject }

class function TCDWSLazAccessibleObject.CreateHandle(
  const AObject: TLazAccessibleObject): HWND;
begin
  Result := 0;
end;

class procedure TCDWSLazAccessibleObject.DestroyHandle(
  const AObject: TLazAccessibleObject);
begin
end;

class procedure TCDWSLazAccessibleObject.SetAccessibleDescription(
  const AObject: TLazAccessibleObject; const ADescription: string);
begin

end;

class procedure TCDWSLazAccessibleObject.SetAccessibleValue(
  const AObject: TLazAccessibleObject; const AValue: string);
begin

end;

class procedure TCDWSLazAccessibleObject.SetAccessibleRole(
  const AObject: TLazAccessibleObject; const ARole: TLazAccessibilityRole);
begin

end;

class function  TCDWSWinControl.GetText(const AWinControl: TWinControl; var AText: String): Boolean;
begin
  AText := '';
  Result := false;
end;

class procedure TCDWSWinControl.SetBorderStyle(const AWinControl: TWinControl; const ABorderStyle: TBorderStyle);
begin
  RecreateWnd(AWinControl);
end;

class procedure TCDWSWinControl.SetChildZPosition(
  const AWinControl, AChild: TWinControl; const AOldPos, ANewPos: Integer;
  const AChildren: TFPList);
begin
  if not WSCheckHandleAllocated(AWincontrol, 'SetChildZPosition')
  then Exit;
  if not WSCheckHandleAllocated(AChild, 'SetChildZPosition (child)')
  then Exit;

{  if ANewPos = 0 // bottom
  then AfterWnd := HWND_BOTTOM
  else if ANewPos >= AChildren.Count - 1
  then AfterWnd := HWND_TOP
  else begin
    // Search for the first child above us with a handle
    // the child list is reversed form the windows order.
    // So the first window is the top window and is the last child
    // if we don't find a allocated handle then we are effectively not moved
    AfterWnd := 0;
    if AOldPos > ANewPos
    then StopPos := AOldPos              // The child is moved to the bottom, oldpos is on top of it
    else StopPos := AChildren.Count - 1; // the child is moved to the top

    for n := ANewPos + 1 to StopPos do
    begin
      Child := TWinControl(AChildren[n]);
      if Child.HandleAllocated
      then begin
        AfterWnd := Child.Handle;
        Break;
      end;
    end;

    if AfterWnd = 0 then Exit; // nothing to do
  end;
  Windows.SetWindowPos(AChild.Handle, AfterWnd, 0, 0, 0, 0,
    SWP_NOACTIVATE or SWP_NOMOVE or SWP_NOOWNERZORDER or
    SWP_NOSIZE or SWP_NOSENDCHANGING);}
end;

{------------------------------------------------------------------------------
  Method:  SetBounds
  Params:  AWinControl                  - the object which invoked this function
           ALeft, ATop, AWidth, AHeight - new dimensions for the control
  Pre:     AWinControl.HandleAllocated
  Returns: Nothing

  Resize a window
 ------------------------------------------------------------------------------}
class procedure TCDWSWinControl.SetBounds(const AWinControl: TWinControl;
  const ALeft, ATop, AWidth, AHeight: Integer);
var
  lCDWinControl: TCDWinControl;
  lFormPos: TPoint;
  lBars: TCDScrollBars;
begin
  //WriteLn(Format('[TCDWSWinControl.SetBounds Control=%s:%s x=%d y=%d w=%d h=%d',
  //  [AWinControl.Name, AWinControl.ClassName, ALeft, ATop, AWidth, AHeight]));
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  { Region must be in form-relative coords because that is the space
    FindControlWhichReceivedEvent / Region.IsPointInRegion use, and the
    space CreateHandle initialised the region in (via
    FindControlPositionRelativeToTheForm). ALeft/ATop here are
    parent-relative; using them directly puts the region in the wrong
    space and breaks hit-testing for any control whose parent is not
    the form. }
  lFormPos := FindControlPositionRelativeToTheForm(AWinControl);
  lCDWinControl.Region.SetAsSimpleRectRegion(Bounds(lFormPos.X, lFormPos.Y, AWidth, AHeight));
  { Hosted scrollbars are alNone, pinned to the physical client rect by
    TCDScrollBars. Re-pin them whenever their owner is resized. }
  lBars := FindScrollBars(AWinControl.Handle);
  if lBars <> nil then lBars.UpdateBarBounds;
  Invalidate(AWinControl);
end;

class procedure TCDWSWinControl.SetColor(const AWinControl: TWinControl);
begin
end;

class procedure TCDWSWinControl.SetFont(const AWinControl: TWinControl; const AFont: TFont);
begin
end;

class procedure TCDWSWinControl.SetText(const AWinControl: TWinControl; const AText: string);
begin
end;

class procedure TCDWSWinControl.ConstraintsChange(const AWinControl: TWinControl);
begin
end;

class function TCDWSWinControl.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): HWND;
var
  lCDWinControl, lCDParent: TCDWinControl;
  lControlPosInForm: TPoint;
begin
  lCDWinControl := TCDWinControl.Create;
  lCDWinControl.WinControl := AWinControl;
  lCDWinControl.Region := TLazRegionWithChilds.Create;
  lCDWinControl.Region.UserData := AWinControl;
  lControlPosInForm := FindControlPositionRelativeToTheForm(AWinControl);
  lCDWinControl.Region.SetAsSimpleRectRegion(Bounds(lControlPosInForm.X, lControlPosInForm.Y, AParams.Width, AParams.Height));

  Result := HWND(lCDWinControl);

  // Adding on a form
  if AWinControl.Parent is TCustomForm then
  begin
    AddCDWinControlToForm(TCustomForm(AWinControl.Parent), lCDWinControl);
  end
  // Adding on another control
  else if AWinControl.Parent is TWinControl then
  begin
    lCDParent := TCDWinControl(AWinControl.Parent.Handle);
    if lCDParent.Children = nil then lCDParent.Children := TFPList.Create;
    lCDParent.Children.Add(lCDWinControl);
    lCDParent.Region.Childs.Add(lCDWinControl.Region);
  end;
end;

class procedure TCDWSWinControl.DestroyHandle(const AWinControl: TWinControl);
begin
end;

class procedure TCDWSWinControl.GetPreferredSize(const AWinControl: TWinControl;
  var PreferredWidth, PreferredHeight: integer; WithThemeSpace: Boolean);
{ TScrollingWinControl computes its scroll range from the LCL child
  positions (CalculateAutoRanges -> GetPreferredSize ->
  TAutoSizeCtrlData.ComputePreferredClientArea). ScrollBy above moves those
  children for real, so after scrolling by N pixels they sit N pixels closer
  to the origin and the measured content extent comes out N pixels too
  small. The range then shrinks with every scroll step and the clamp in
  TControlScrollBar.SetPosition drags the position back -- a scrollbox can be
  dragged only a fraction of the way and never reaches its last child.

  LCL takes the maximum of this widgetset value and its own child-based
  measurement (TWinControl.CalculatePreferredSize), so reporting the content
  extent here -- children bounds plus the scroll offset already applied to
  them -- keeps Range stable while leaving the physical-move implementation
  and the LCL core untouched. The hosted scrollbars are skipped: they are
  overlays pinned to the client edges, not content.

  The reported extent is exactly the content, with no extra trailing room:
  the leading margin a layout uses (Left=10, Top=8) must NOT be repeated at
  the far end. Adding it back made the range larger than the content, which
  showed up as two unrelated bugs -- the box could be pulled down past its
  last child into an empty strip, and an axis whose content fit the client
  area exactly still grew a scrollbar because content + margin was reported
  as overflowing. At maximum position the last child's right/bottom edge
  landing flush against the bar is the correct, native-looking geometry:
  that edge is where the content ends. }
var
  i, iW, iH, PosX, PosY: Integer;
  C: TControl;
  Scrolled: TScrollingWinControl;
begin
  inherited GetPreferredSize(AWinControl, PreferredWidth, PreferredHeight, WithThemeSpace);
  if not (AWinControl is TScrollingWinControl) then Exit;
  Scrolled := TScrollingWinControl(AWinControl);
  if (Scrolled.VertScrollBar = nil) or (Scrolled.HorzScrollBar = nil) then Exit;
  PosX := Scrolled.HorzScrollBar.Position;
  PosY := Scrolled.VertScrollBar.Position;
  if (PosX = 0) and (PosY = 0) then
    Exit; // nothing was moved yet, the LCL measurement is correct

  iW := 0;
  iH := 0;
  for i := 0 to AWinControl.ControlCount - 1 do
  begin
    C := AWinControl.Controls[i];
    if not (C is TWinControl) then Continue;
    if not C.IsControlVisible then Continue;
    if IsHostScrollBarOf(TWinControl(C), AWinControl) then Continue;
    if C.Left + C.Width > iW then iW := C.Left + C.Width;
    if C.Top + C.Height > iH then iH := C.Top + C.Height;
  end;
  { children were moved by ScrollBy, so the offset brings the extent back to
    what it was at position 0 -- the value is the same at every position,
    which is the whole point: Range stops shrinking as the box scrolls. }
  Inc(iW, PosX);
  Inc(iH, PosY);

  if (PreferredWidth = 0) or (iW > PreferredWidth) then
    PreferredWidth := iW;
  if (PreferredHeight = 0) or (iH > PreferredHeight) then
    PreferredHeight := iH;
end;

class procedure TCDWSWinControl.Invalidate(const AWinControl: TWinControl);
begin
  // lpRect = nil updates entire client area of window
  CDWidgetset.InvalidateRect(AWinControl.Handle, nil, true);
end;

class procedure TCDWSWinControl.ScrollBy(const AWinControl: TWinControl;
  DeltaX, DeltaY: Integer);
{ TScrollingWinControl.ScrollBy (and TCustomMemo.ScrollBy) route through
  ScrollBy_WS, which lands on TWSWinControl.ScrollBy. The base class only
  invalidates: it never moves the LCL child controls, so dragging a
  TScrollBox bar repainted the unchanged layout and the contents stayed
  put. Win32 solves this with ScrollWindowEx(SW_SCROLLCHILDREN); here there
  is no blit, so move the children explicitly by the same delta LCL's
  TWinControl.ScrollBy uses (Left + DeltaX), then invalidate.

  The scrollbars themselves are LCL children of the scrolling control
  (TCDScrollBars.CreateBar sets Bar.Parent := FOwner). They must NOT be
  moved -- alBottom/alRight already keep them pinned to the edges -- so
  skip the two bars returned by FindScrollBars. }
var
  i: Integer;
  C: TControl;
  Bars: TCDScrollBars;
  HBar, VBar: TScrollBar;
begin
  if not AWinControl.HandleAllocated then Exit;
  if (DeltaX = 0) and (DeltaY = 0) then Exit;

  HBar := nil;
  VBar := nil;
  Bars := FindScrollBars(AWinControl.Handle);
  if Bars <> nil then
  begin
    HBar := Bars.GetBar(SB_HORZ);
    VBar := Bars.GetBar(SB_VERT);
  end;

  for i := 0 to AWinControl.ControlCount - 1 do
  begin
    C := AWinControl.Controls[i];
    if (C = HBar) or (C = VBar) then Continue;
    C.SetBounds(C.Left + DeltaX, C.Top + DeltaY, C.Width, C.Height);
  end;
  Invalidate(AWinControl);
end;

{ Maintain region-tree consistency on visibility change. The region
  tree under TCDWinControl is purely geometric (TLazRegionWithChilds in
  lazregions.pas has no concept of LCL controls or visibility), and the
  hit-test descends it in geometric Z-order. If a control becomes
  hidden but its region stays in the parent's region tree, hit-tests
  on its (now-empty) bounds shadow visible siblings underneath -- so a
  click on a now-visible control whose bounds overlap with the bounds
  of a hidden sibling can be routed to the hidden one. So:
  on show, ensure the region is present in the parent's children list;
  on hide, take it out.

  The form-parented case is excluded: a form's handle is a TCDForm, not
  a TCDWinControl (they are sibling classes under TCDBaseControl), so
  TCDWinControl(form.Handle).Region would type-pun into TCDForm.LCLForm,
  and Region.Childs would land inside TComponent.FComponents, corrupting
  the form's owned-components list. CreateHandle already
  excludes this case by routing form-parented controls through
  AddCDWinControlToForm rather than parent.Region.Childs.Add. }
class procedure TCDWSWinControl.ShowHide(const AWinControl: TWinControl);
var
  lCDWinControl, lCDParent: TCDWinControl;
  idx: Integer;
begin
  if csDestroyingHandle in AWinControl.ControlState then Exit;
  if csDestroying in AWinControl.ComponentState then Exit;
  if not AWinControl.HandleAllocated then Exit;
  if not (AWinControl.Parent is TWinControl) then Exit;
  if AWinControl.Parent is TCustomForm then Exit;
  if csDestroying in AWinControl.Parent.ComponentState then Exit;
  if not AWinControl.Parent.HandleAllocated then Exit;
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  lCDParent := TCDWinControl(AWinControl.Parent.Handle);
  if (lCDWinControl = nil) or (lCDParent = nil)
    or (lCDWinControl.Region = nil) or (lCDParent.Region = nil)
    or (lCDParent.Region.Childs = nil) then Exit;

  idx := lCDParent.Region.Childs.IndexOf(lCDWinControl.Region);
  if AWinControl.Visible then
  begin
    if idx < 0 then
      lCDParent.Region.Childs.Add(lCDWinControl.Region);
  end
  else
  begin
    if idx >= 0 then
      lCDParent.Region.Childs.Delete(idx);
  end;
end;

end.
