{ Local modifications by Qiufeng, DRM/KMS Widgetset Maintainer (QQ: 315795176),
  2026-12-01. Upstream original copyright stays with its respective authors.
  See docs/04-Source-Provenance-and-Acknowledgment.md. }
{
 *****************************************************************************
 *                         CustomDrawnWSStdCtrls.pp                          *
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
unit CustomDrawnWSStdCtrls;

{$mode delphi}

interface

{$include customdrawndefines.inc}

uses
  // RTL
  math,
  // LCL
  Classes, Types, StdCtrls, Controls, Forms, SysUtils, InterfaceBase, LCLType,
  Graphics, Clipbrd, LazUTF8,
  customdrawncontrols, LCLProc,
  // Widgetset
  WSProc, WSStdCtrls, WSLCLClasses, CustomDrawnWsControls, customdrawnproc,
  customdrawnprivate, customdrawndrawers;

{ Height of the caption band at the top of a group box, including a small
  gap.  Shared with the radio/check group CreateHandle in
  CustomDrawnWSExtCtrls, which applies it as first-child BorderSpacing.Top. }
function GroupCaptionInset(AWinControl: TWinControl): Integer;

type

  { TCDWSScrollBar }

  TCDWSScrollBar = class(TWSScrollBar)
  public
    class procedure InjectCDControl(const AWinControl: TWinControl; var ACDControlField: TCDControl);
  published
    class function  CreateHandle(const AWinControl: TWinControl;
      const AParams: TCreateParams): TLCLHandle; override;
    class procedure DestroyHandle(const AWinControl: TWinControl); override;
    class procedure SetKind(const AScrollBar: TCustomScrollBar; const AIsHorizontal: Boolean); override;
    class procedure SetParams(const AScrollBar: TCustomScrollBar); override;
    class procedure ShowHide(const AWinControl: TWinControl); override;
  end;

  { TCDWSCustomGroupBox }

  TCDWSCustomGroupBox = class(TWSCustomGroupBox) // Receives direct rendering, so no control injection
  published
    class function  CreateHandle(const AWinControl: TWinControl;
      const AParams: TCreateParams): TLCLHandle; override;
    class function GetDefaultClientRect(const AWinControl: TWinControl;
             const aLeft, aTop, aWidth, aHeight: integer; var aClientRect: TRect
             ): boolean; override;
    class procedure ShowHide(const AWinControl: TWinControl); override;
  end;

  { TCDWSGroupBox }

  TCDWSGroupBox = class(TWSGroupBox)
  published
  end;

  { TCDWSCustomComboBox }

  TCDWSCustomComboBox = class(TWSCustomComboBox)
  public
    class procedure InjectCDControl(const AWinControl: TWinControl; var ACDControlField: TCDControl);
  published
    // TWSWinControl
    class function CreateHandle(const AWinControl: TWinControl;
          const AParams: TCreateParams): HWND; override;
    class procedure DestroyHandle(const AWinControl: TWinControl); override;
    class procedure ShowHide(const AWinControl: TWinControl); override;

    // TWSCustomComboBox
{    class function GetDroppedDown(const ACustomComboBox: TCustomComboBox
       ): Boolean; override;}
    class function GetItemIndex(const ACustomComboBox: TCustomComboBox): integer; override;
    class function GetItems(const ACustomComboBox: TCustomComboBox): TStrings; override;
    class procedure FreeItems(var AItems: TStrings); override;
//    class function GetMaxLength(const ACustomComboBox: TCustomComboBox): integer; override;
    class procedure GetPreferredSize(const AWinControl: TWinControl;
      var PreferredWidth, PreferredHeight: integer; WithThemeSpace: Boolean); override;
    class function GetSelStart(const ACustomComboBox: TCustomComboBox): integer; override;
    class function GetSelLength(const ACustomComboBox: TCustomComboBox): integer; override;
    class procedure SetSelStart(const ACustomComboBox: TCustomComboBox; NewStart: integer); override;
    class procedure SetSelLength(const ACustomComboBox: TCustomComboBox; NewLength: integer); override;
    class function  GetText(const AWinControl: TWinControl; var AText: String): Boolean; override;
    class procedure SetText(const AWinControl: TWinControl; const AText: String); override;
{
    class procedure SetArrowKeysTraverseList(const ACustomComboBox: TCustomComboBox;
      NewTraverseList: boolean); override;
    class procedure SetDropDownCount(const ACustomComboBox: TCustomComboBox; NewCount: Integer); override;
    class procedure SetDroppedDown(const ACustomComboBox: TCustomComboBox;
       ADroppedDown: Boolean); override;}
    class procedure SetItemIndex(const ACustomComboBox: TCustomComboBox; NewIndex: integer); override;
    {class procedure SetMaxLength(const ACustomComboBox: TCustomComboBox; NewLength: integer); override;
    class procedure SetStyle(const ACustomComboBox: TCustomComboBox; NewStyle: TComboBoxStyle); override;
    class procedure Sort(const ACustomComboBox: TCustomComboBox; AList: TStrings; IsSorted: boolean); override;}

    class function GetItemHeight(const ACustomComboBox: TCustomComboBox): Integer; override;
    //class procedure SetItemHeight(const ACustomComboBox: TCustomComboBox; const AItemHeight: Integer); override;
  end;

  { TCDWSComboBox }

  TCDWSComboBox = class(TWSComboBox)
  published
  end;

  { TCDWSCustomListBox }

  TCDWSCustomListBox = class(TWSCustomListBox)
  public
    class procedure InjectCDControl(const AWinControl: TWinControl;
      var ACDControlField: TCDControl);
  published
    // TWSWinControl
    class function  CreateHandle(const AWinControl: TWinControl;
      const AParams: TCreateParams): TLCLHandle; override;
    class procedure DestroyHandle(const AWinControl: TWinControl); override;
    class procedure ShowHide(const AWinControl: TWinControl); override;
    class procedure GetPreferredSize(const AWinControl: TWinControl;
      var PreferredWidth, PreferredHeight: integer;
      WithThemeSpace: Boolean); override;
    // TWSCustomListBox
    class function GetIndexAtXY(const ACustomListBox: TCustomListBox; X, Y: integer): integer; override;
    class function GetItemIndex(const ACustomListBox: TCustomListBox): integer; override;
    class function GetItemRect(const ACustomListBox: TCustomListBox; Index: integer; var ARect: TRect): boolean; override;
    class function GetSelCount(const ACustomListBox: TCustomListBox): integer; override;
    class function GetSelected(const ACustomListBox: TCustomListBox; const AIndex: integer): boolean; override;
    class function GetStrings(const ACustomListBox: TCustomListBox): TStrings; override;
    class procedure FreeStrings(var AStrings: TStrings); override;
    class function GetTopIndex(const ACustomListBox: TCustomListBox): integer; override;
    class procedure SelectItem(const ACustomListBox: TCustomListBox; AIndex: integer; ASelected: boolean); override;
    class procedure SelectRange(const ACustomListBox: TCustomListBox; ALow, AHigh: integer; ASelected: boolean); override;
    class procedure SetItemIndex(const ACustomListBox: TCustomListBox; const AIndex: integer); override;
    class procedure SetSelectionMode(const ACustomListBox: TCustomListBox;
      const AExtendedSelect, AMultiSelect: boolean); override;
    class procedure SetSorted(const ACustomListBox: TCustomListBox; AList: TStrings; ASorted: boolean); override;
    class procedure SetTopIndex(const ACustomListBox: TCustomListBox; const NewTopIndex: integer); override;
  end;

  { TCDWSListBox }

  TCDWSListBox = class(TWSListBox)
  published
  end;

  { TCDWSCustomEdit }

  TCDWSCustomEdit = class(TWSCustomEdit)
  public
    class procedure InjectCDControl(const AWinControl: TWinControl; var ACDControlField: TCDControl);
  published
    // TWSWinControl
    class function CreateHandle(const AWinControl: TWinControl;
          const AParams: TCreateParams): HWND; override;
    class procedure DestroyHandle(const AWinControl: TWinControl); override;
    class procedure GetPreferredSize(const AWinControl: TWinControl;
      var PreferredWidth, PreferredHeight: integer;
      WithThemeSpace: Boolean); override;

{    //class function  CanFocus(const AWincontrol: TWinControl): Boolean; override;

  class function  GetClientBounds(const AWincontrol: TWinControl; var ARect: TRect): Boolean; override;
  class function  GetClientRect(const AWincontrol: TWinControl; var ARect: TRect): Boolean; override;
  class procedure GetPreferredSize(const AWinControl: TWinControl; var PreferredWidth, PreferredHeight: integer; WithThemeSpace: Boolean); override;
  class function  GetDefaultClientRect(const AWinControl: TWinControl; const aLeft, aTop, aWidth, aHeight: integer; var aClientRect: TRect): boolean; override;
  class function GetDesignInteractive(const AWinControl: TWinControl; AClientPos: TPoint): Boolean; override;}
    class function  GetText(const AWinControl: TWinControl; var AText: String): Boolean; override;
//  class function  GetTextLen(const AWinControl: TWinControl; var ALength: Integer): Boolean; override;

    class procedure Cut(const ACustomEdit: TCustomEdit); override;
    class procedure Copy(const ACustomEdit: TCustomEdit); override;
    class procedure Paste(const ACustomEdit: TCustomEdit); override;
    { Required for a Memo: the inherited implementation rebuilds the whole
      Text from a single offset, which for multi-line text splices at the
      wrong line (and, with the old column-based SelStart, into line 1).
      Delegate to the control, which works in line/column. }
    class procedure SetSelText(const ACustomEdit: TCustomEdit;
      const NewSelText: string); override;

{  class procedure SetBiDiMode(const AWinControl: TWinControl; UseRightToLeftAlign, UseRightToLeftReading, UseRightToLeftScrollBar : Boolean); override;
  class procedure SetBorderStyle(const AWinControl: TWinControl; const ABorderStyle: TBorderStyle); override;
  class procedure SetBounds(const AWinControl: TWinControl; const ALeft, ATop, AWidth, AHeight: Integer); override;
  class procedure SetColor(const AWinControl: TWinControl); override;
  class procedure SetChildZPosition(const AWinControl, AChild: TWinControl; const AOldPos, ANewPos: Integer; const AChildren: TFPList); override;
  class procedure SetFont(const AWinControl: TWinControl; const AFont: TFont); override;
  class procedure SetPos(const AWinControl: TWinControl; const ALeft, ATop: Integer); override;
  class procedure SetSize(const AWinControl: TWinControl; const AWidth, AHeight: Integer); override;}
  class procedure SetText(const AWinControl: TWinControl; const AText: String); override;
{  class procedure SetCursor(const AWinControl: TWinControl; const ACursor: HCursor); override;
  class procedure SetShape(const AWinControl: TWinControl; const AShape: HBITMAP); override;}

{  class procedure AdaptBounds(const AWinControl: TWinControl;
        var Left, Top, Width, Height: integer; var SuppressMove: boolean); override;

  class procedure ConstraintsChange(const AWinControl: TWinControl); override;
  class procedure DefaultWndHandler(const AWinControl: TWinControl; var AMessage); override;
  class procedure Invalidate(const AWinControl: TWinControl); override;
  class procedure PaintTo(const AWinControl: TWinControl; ADC: HDC; X, Y: Integer); override;}
  class procedure ShowHide(const AWinControl: TWinControl); override;

  // TWSCustomEdit

//    class procedure SetAlignment(const ACustomEdit: TCustomEdit; const AAlignment: TAlignment); override;
    class function GetCaretPos(const ACustomEdit: TCustomEdit): TPoint; override;
//    class function GetCanUndo(const ACustomEdit: TCustomEdit): Boolean; override;
    class procedure SetCaretPos(const ACustomEdit: TCustomEdit; const NewPos: TPoint); override;
{    class procedure SetEchoMode(const ACustomEdit: TCustomEdit; NewMode: TEchoMode); override;
    class procedure SetMaxLength(const ACustomEdit: TCustomEdit; NewLength: integer); override;}
    class procedure SetReadOnly(const ACustomEdit: TCustomEdit; NewReadOnly: boolean); override;
    class function GetSelStart(const ACustomEdit: TCustomEdit): integer; override;
    class function GetSelLength(const ACustomEdit: TCustomEdit): integer; override;
    class procedure SetSelStart(const ACustomEdit: TCustomEdit; NewStart: integer); override;
    class procedure SetSelLength(const ACustomEdit: TCustomEdit; NewLength: integer); override;

{    //class procedure SetPasswordChar(const ACustomEdit: TCustomEdit; NewChar: char); override;
    class procedure Cut(const ACustomEdit: TCustomEdit); override;
    class procedure Copy(const ACustomEdit: TCustomEdit); override;
    class procedure Paste(const ACustomEdit: TCustomEdit); override;
    class procedure Undo(const ACustomEdit: TCustomEdit); override;}
  end;

  { TCDWSCustomMemo }

  TCDWSCustomMemo = class(TWSCustomMemo)
  public
    class procedure InjectCDControl(const AWinControl: TWinControl; var ACDControlField: TCDControl);
  published
    // TWSWinControl
    class function CreateHandle(const AWinControl: TWinControl;
          const AParams: TCreateParams): HWND; override;
    class procedure DestroyHandle(const AWinControl: TWinControl); override;

    class procedure AppendText(const ACustomMemo: TCustomMemo; const AText: string); override;
    class function GetStrings(const ACustomMemo: TCustomMemo): TStrings; override;
    class procedure FreeStrings(var AStrings: TStrings); override;
    { TCustomMemo.ScrollBars is forwarded here, so the drawer knows whether a
      horizontal bar is allowed. It used to be a no-op, which is why a memo
      with text wider than its viewport never showed a horizontal bar. }
    class procedure SetScrollbars(const ACustomMemo: TCustomMemo;
      const NewScrollbars: TScrollStyle); override;
    { TWSCustomMemo descends from TWSCustomEdit, NOT from TCDWSCustomEdit,
      so the overrides above are invisible here and the base class rebuilt the
      whole Text on every paste. Forward explicitly. }
    class procedure SetSelText(const ACustomEdit: TCustomEdit;
      const NewSelText: string); override;
    { Same reason: selection and caret access have to be forwarded, otherwise
      TCustomMemo.SetCaretPos silently did nothing (base class is empty) and
      every paste landed on line 1. }
    class function GetCaretPos(const ACustomEdit: TCustomEdit): TPoint; override;
    class procedure SetCaretPos(const ACustomEdit: TCustomEdit;
      const NewPos: TPoint); override;
    class function GetSelStart(const ACustomEdit: TCustomEdit): integer; override;
    class procedure SetSelStart(const ACustomEdit: TCustomEdit;
      NewStart: integer); override;
    class function GetSelLength(const ACustomEdit: TCustomEdit): integer; override;
    class procedure SetSelLength(const ACustomEdit: TCustomEdit;
      NewLength: integer); override;
{    class procedure SetAlignment(const ACustomEdit: TCustomEdit; const AAlignment: TAlignment); override;
    class procedure SetWantReturns(const ACustomMemo: TCustomMemo; const NewWantReturns: boolean); override;
    class procedure SetWantTabs(const ACustomMemo: TCustomMemo; const NewWantTabs: boolean); override;
    class procedure SetWordWrap(const ACustomMemo: TCustomMemo; const NewWordWrap: boolean); override;}
    class procedure ShowHide(const AWinControl: TWinControl); override;
  end;

  { TCDWSEdit }

  TCDWSEdit = class(TWSEdit)
  published
  end;

  { TCDWSMemo }

  TCDWSMemo = class(TWSMemo)
  published
  end;

  { TCDWSButtonControl }

  TCDWSButtonControl = class(TWSButtonControl)
  published
  end;

  { TCDWSButton }

  TCDWSButton = class(TWSButton)
  public
    class procedure InjectCDControl(const AWinControl: TWinControl; var ACDControlField: TCDControl);
  published
    class function  CreateHandle(const AWinControl: TWinControl; const AParams: TCreateParams): TLCLHandle; override;
    class procedure DestroyHandle(const AWinControl: TWinControl); override;
//    class procedure SetDefault(const AButton: TCustomButton; ADefault: Boolean); override;
//    class procedure SetShortcut(const AButton: TCustomButton; const ShortCutK1, ShortCutK2: TShortcut); override;
    class procedure ShowHide(const AWinControl: TWinControl); override;
    class function  GetText(const AWinControl: TWinControl; var AText: String): Boolean; override;
    class procedure SetText(const AWinControl: TWinControl; const AText: String); override;
  end;

  { TCDWSCustomCheckBox }

  TCDWSCustomCheckBox = class(TWSCustomCheckBox)
  public
    class procedure InjectCDControl(const AWinControl: TWinControl; var ACDControlField: TCDControl);
  published
    class function  GetDefaultColor(const AControl: TControl;
      const ADefaultColorType: TDefaultColorType): TColor; override;
    class function  CreateHandle(const AWinControl: TWinControl;
      const AParams: TCreateParams): TLCLHandle; override;
    class procedure DestroyHandle(const AWinControl: TWinControl); override;
    class procedure ShowHide(const AWinControl: TWinControl); override;

    class procedure GetPreferredSize(const AWinControl: TWinControl; var PreferredWidth, PreferredHeight: integer; WithThemeSpace: Boolean); override;

    class procedure SetState(const ACustomCheckBox: TCustomCheckBox; const NewState: TCheckBoxState); override;
    class function RetrieveState(const ACustomCheckBox: TCustomCheckBox): TCheckBoxState; override;
  end;

  { TCDWSCheckBox }

  TCDWSCheckBox = class(TWSCheckBox)
  published
  end;

  { TCDWSToggleBox }

  TCDWSToggleBox = class(TWSToggleBox)
  public
    class procedure InjectCDControl(const AWinControl: TWinControl; var ACDControlField: TCDControl);
  published
    class function  CreateHandle(const AWinControl: TWinControl;
      const AParams: TCreateParams): TLCLHandle; override;
    class procedure DestroyHandle(const AWinControl: TWinControl); override;
    class procedure ShowHide(const AWinControl: TWinControl); override;
    class procedure GetPreferredSize(const AWinControl: TWinControl;
      var PreferredWidth, PreferredHeight: integer; WithThemeSpace: Boolean); override;
    class procedure SetState(const ACustomCheckBox: TCustomCheckBox; const NewState: TCheckBoxState); override;
    class function  RetrieveState(const ACustomCheckBox: TCustomCheckBox): TCheckBoxState; override;
  end;

  { TCDWSRadioButton }

  // Make sure to override all methods from TCDWSCustomCheckBox which call CreateCDControl
  TCDWSRadioButton = class(TWSRadioButton)
  public
    class procedure InjectCDControl(const AWinControl: TWinControl; var ACDControlField: TCDControl);
  published
    class function  GetDefaultColor(const AControl: TControl;
      const ADefaultColorType: TDefaultColorType): TColor; override;
    class function  CreateHandle(const AWinControl: TWinControl;
      const AParams: TCreateParams): TLCLHandle; override;
    class procedure DestroyHandle(const AWinControl: TWinControl); override;
    class procedure ShowHide(const AWinControl: TWinControl); override;

    class procedure GetPreferredSize(const AWinControl: TWinControl; var PreferredWidth, PreferredHeight: integer; WithThemeSpace: Boolean); override;

    class procedure SetShortCut(const ACustomCheckBox: TCustomCheckBox; const ShortCutK1, ShortCutK2: TShortCut); override;
    class procedure SetState(const ACustomCheckBox: TCustomCheckBox; const NewState: TCheckBoxState); override;
    class function RetrieveState(const ACustomCheckBox: TCustomCheckBox): TCheckBoxState; override;
  end;

  { TCDWSCustomStaticText }

  TCDWSCustomStaticText = class(TWSCustomStaticText)
  public
    class procedure InjectCDControl(const AWinControl: TWinControl; var ACDControlField: TCDControl);
  published
    class function  GetDefaultColor(const AControl: TControl;
      const ADefaultColorType: TDefaultColorType): TColor; override;
    class function  CreateHandle(const AWinControl: TWinControl;
      const AParams: TCreateParams): TLCLHandle; override;
    class procedure DestroyHandle(const AWinControl: TWinControl); override;
    class procedure ShowHide(const AWinControl: TWinControl); override;

{    class procedure SetAlignment(const ACustomStaticText: TCustomStaticText; const NewAlignment: TAlignment); override;
    class procedure SetStaticBorderStyle(const ACustomStaticText: TCustomStaticText; const NewBorderStyle: TStaticBorderStyle); override;}
  end;

  { TCDWSStaticText }

  TCDWSStaticText = class(TWSStaticText)
  published
  end;


implementation

var
  { Caption half-height cache for GetDefaultClientRect, keyed by the pixel
    height of the group box font (see TCDWSCustomGroupBox). }
  GBCaptionMiddleCacheH: Integer = -1;
  GBCaptionMiddleCacheM: Integer = 0;

{ Height of the band occupied by a group box caption.  The caption is painted
  centred on the frame's top line, so the frame begins half a glyph box below
  the control's top edge; the band itself is one whole glyph box, which puts
  the first row just under the caption's descender.
  ChildSizing starts its first row at the client origin, so a TRadioGroup /
  TCheckGroup has to reserve this band on its first child; the control's own
  Height is not changed. }
function GroupCaptionInset(AWinControl: TWinControl): Integer;
var
  lFontH, lMiddle: Integer;
begin
  lFontH := Abs(AWinControl.Font.Height);
  if lFontH = 0 then lFontH := 12;
  if GBCaptionMiddleCacheH = lFontH then
    lMiddle := GBCaptionMiddleCacheM
  else
  begin
    lMiddle := 0;
    if Assigned(CDWLCaptionMiddleProc) then
      lMiddle := CDWLCaptionMiddleProc(lFontH);
    if lMiddle = 0 then lMiddle := lFontH div 2;
    if lMiddle = 0 then lMiddle := 6;
    GBCaptionMiddleCacheH := lFontH;
    GBCaptionMiddleCacheM := lMiddle;
  end;
  Result := lMiddle * 2;
end;

{ The frame is painted down to the control's last pixel row, so the client
  area must stop short of it.  Without this inset the last row of a
  TRadioGroup / TCheckGroup is laid out right onto the bottom border and its
  text touches the line. }
const
  CDGroupFrameInset = 4;

{ A control which only paints a caption -- check box, radio button, static
  text -- must use the container's background. TWSButtonControl and
  TWSCustomStaticText answer clBtnFace in GetDefaultColor, and since forms
  and group boxes resolve clForm here, such a caption would end up inside an
  opaque rectangle whose colour differs from the form. Resolving the parent
  keeps the caption visually transparent, as on every other desktop. }
function CDContainerRGBColor(AControl: TControl): TColor;
begin
  if AControl.Parent <> nil then
    Result := AControl.Parent.GetRGBColorResolvingParent
  else
    Result := ColorToRGB(clBtnFace);
end;

{ TCDWSCustomMemo }

class procedure TCDWSCustomMemo.InjectCDControl(const AWinControl: TWinControl;
  var ACDControlField: TCDControl);
begin
  TCDIntfEdit(ACDControlField).LCLControl := TCustomEdit(AWinControl);
  TCDIntfEdit(ACDControlField).MultiLine := True;
  ACDControlField.Caption := AWinControl.Caption;
  ACDControlField.Parent := AWinControl;
  ACDControlField.Align := alClient;
  {$ifdef VerboseCDInjectedControlNames}ACDControlField.Name := 'CustomDrawnInternal_' + AWinControl.Name;{$endif}
end;

class function TCDWSCustomMemo.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): HWND;
var
  lCDWinControl: TCDWinControl;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
  lCDWinControl := TCDWinControl(Result);
  lCDWinControl.CDControl := TCDIntfEdit.Create(AWinControl);
end;

class procedure TCDWSCustomMemo.DestroyHandle(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  lCDWinControl.CDControl.Free;
  lCDWinControl.Free;
end;

class procedure TCDWSCustomMemo.AppendText(const ACustomMemo: TCustomMemo;
  const AText: string);
var
  lCDControl: TCDIntfEdit;
begin
  { TMemoStrings.Insert calls TWSCustomMemo.AppendText -- not RealSetText --
    once the handle exists, so the drawn control has to be fed here.
    Without this the line only lands in the LCL side and the memo keeps
    showing its initial text. }
  if not WSCheckHandleAllocated(ACustomMemo, 'AppendText') or (AText = '') then
    Exit;
  lCDControl := TCDIntfEdit(TCDWinControl(ACustomMemo.Handle).CDControl);
  if lCDControl = nil then Exit;
  {$ifdef WLDIAG_TEXTSHAKE}
  WriteLn(StdErr, Format('[memoappend len=%d before=%d]',
    [Length(AText), Length(lCDControl.Lines.Text)]));
  {$endif}
  lCDControl.Lines.Text := lCDControl.Lines.Text + AText;
  lCDControl.Invalidate;
end;

class function TCDWSCustomMemo.GetStrings(const ACustomMemo: TCustomMemo): TStrings;
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(ACustomMemo.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  Result := TCDIntfEdit(lCDWinControl.CDControl).Lines;
end;

class procedure TCDWSCustomMemo.FreeStrings(var AStrings: TStrings);
begin
  // Don't free it in the WS!
end;

class procedure TCDWSCustomMemo.SetScrollbars(const ACustomMemo: TCustomMemo;
  const NewScrollbars: TScrollStyle);
var
  lCDControl: TCDIntfEdit;
begin
  if not WSCheckHandleAllocated(ACustomMemo, 'SetScrollbars') then Exit;
  lCDControl := TCDIntfEdit(TCDWinControl(ACustomMemo.Handle).CDControl);
  if lCDControl = nil then Exit;
  lCDControl.SetScrollBars(NewScrollbars);
end;

class procedure TCDWSCustomMemo.SetSelText(const ACustomEdit: TCustomEdit;
  const NewSelText: string);
begin
  TCDWSCustomEdit.SetSelText(ACustomEdit, NewSelText);
end;

class function TCDWSCustomMemo.GetCaretPos(const ACustomEdit: TCustomEdit): TPoint;
begin
  Result := TCDWSCustomEdit.GetCaretPos(ACustomEdit);
end;

class procedure TCDWSCustomMemo.SetCaretPos(const ACustomEdit: TCustomEdit;
  const NewPos: TPoint);
begin
  TCDWSCustomEdit.SetCaretPos(ACustomEdit, NewPos);
end;

class function TCDWSCustomMemo.GetSelStart(const ACustomEdit: TCustomEdit): integer;
begin
  Result := TCDWSCustomEdit.GetSelStart(ACustomEdit);
end;

class procedure TCDWSCustomMemo.SetSelStart(const ACustomEdit: TCustomEdit;
  NewStart: integer);
begin
  TCDWSCustomEdit.SetSelStart(ACustomEdit, NewStart);
end;

class function TCDWSCustomMemo.GetSelLength(const ACustomEdit: TCustomEdit): integer;
begin
  Result := TCDWSCustomEdit.GetSelLength(ACustomEdit);
end;

class procedure TCDWSCustomMemo.SetSelLength(const ACustomEdit: TCustomEdit;
  NewLength: integer);
begin
  TCDWSCustomEdit.SetSelLength(ACustomEdit, NewLength);
end;

class procedure TCDWSCustomMemo.ShowHide(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);

  TCDWSWinControl.ShowHide(AWinControl);

  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(AWinControl, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;
end;

{ TCDWSScrollBar }

class procedure TCDWSScrollBar.InjectCDControl(const AWinControl: TWinControl;
  var ACDControlField: TCDControl);
var
  CDIntf: TCDIntfScrollBar;
  LCL: TCustomScrollBar;
begin
  CDIntf := TCDIntfScrollBar(ACDControlField);
  LCL := TCustomScrollBar(AWinControl);
  CDIntf.LCLControl := LCL;
  { Propagate Kind from the LCL TScrollBar -- without this, the drawer
    paints horizontally regardless of orientation (TCDScrollBar's own
    FKind defaults to sbHorizontal in its Create). }
  CDIntf.Kind := LCL.Kind;
  { Sync range / page / position / increments from the LCL side.
    Injection runs lazily on first ShowHide, well after the host
    (TCDScrollBars or LCL property setters) has populated the LCL
    fields, so the inner state would otherwise stay at TCDScrollBar's
    construction defaults (Min=0, Max=100, FSmallChange=1,
    FLargeChange=5). With grid pages of ~150 those defaults turn
    trough-clicks into 5-px nudges instead of one-page jumps. }
  CDIntf.Min := LCL.Min;
  CDIntf.Max := LCL.Max;
  CDIntf.Position := LCL.Position;
  CDIntf.PageSize := LCL.PageSize;
  CDIntf.SetIncrements(LCL.SmallChange, LCL.LargeChange);
  { Wire user-driven position changes back to the LCL TScrollBar so
    OnScroll fires and parents see LM_HSCROLL/LM_VSCROLL. The drawer
    only mutates its own FPosition otherwise; nothing reaches the LCL
    side. }
  CDIntf.OnChangeByUser := CDIntf.HandleChangeByUser;
  ACDControlField.Caption := AWinControl.Caption;
  ACDControlField.Parent := AWinControl;
  ACDControlField.Align := alClient;
  {$ifdef VerboseCDInjectedControlNames}ACDControlField.Name := 'CustomDrawnInternal_' + AWinControl.Name;{$endif}
end;

class function TCDWSScrollBar.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
var
  lCDWinControl: TCDWinControl;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
  lCDWinControl := TCDWinControl(Result);
  lCDWinControl.CDControl := TCDIntfScrollBar.Create(AWinControl);
end;

class procedure TCDWSScrollBar.DestroyHandle(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  lCDWinControl.CDControl.Free;
  lCDWinControl.Free;
end;

class procedure TCDWSScrollBar.SetKind(const AScrollBar: TCustomScrollBar;
  const AIsHorizontal: Boolean);
var
  CDIntf: TCDIntfScrollBar;
begin
  if not WSCheckHandleAllocated(AScrollBar, 'SetKind') then Exit;
  CDIntf := TCDIntfScrollBar(TCDWinControl(AScrollBar.Handle).CDControl);
  if CDIntf = nil then Exit;
  if AIsHorizontal then CDIntf.Kind := sbHorizontal
                   else CDIntf.Kind := sbVertical;
end;

class procedure TCDWSScrollBar.SetParams(const AScrollBar: TCustomScrollBar);
var
  CDIntf: TCDIntfScrollBar;
begin
  { The CustomDrawn scrollbar keeps its own Min/Max/PageSize/Position and
    draws from them; the LCL TScrollBar never pushes them by itself.  Without
    this the bar kept its constructor defaults -- a vertical, 0..100 bar --
    whatever the application asked for, and SetKind alone could not fix it
    because the LCL only calls SetKind when Kind actually changes (a
    TScrollBar is born sbHorizontal, so setting that value is a no-op). }
  if not WSCheckHandleAllocated(AScrollBar, 'SetParams') then Exit;
  CDIntf := TCDIntfScrollBar(TCDWinControl(AScrollBar.Handle).CDControl);
  if CDIntf = nil then Exit;

  CDIntf.Min := AScrollBar.Min;
  CDIntf.Max := AScrollBar.Max;
  CDIntf.PageSize := AScrollBar.PageSize;
  if AScrollBar.Position < AScrollBar.Min then
    CDIntf.Position := AScrollBar.Min
  else if AScrollBar.Position > AScrollBar.Max then
    CDIntf.Position := AScrollBar.Max
  else
    CDIntf.Position := AScrollBar.Position;
  case AScrollBar.Kind of
    sbHorizontal: CDIntf.Kind := sbHorizontal;
    sbVertical:   CDIntf.Kind := sbVertical;
  end;
  CDIntf.Invalidate;
end;

class procedure TCDWSScrollBar.ShowHide(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);

  TCDWSWinControl.ShowHide(AWinControl);

  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(AWinControl, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
    { Seed the freshly injected bar from the LCL control: properties that
      already hold their default value never trigger a SetParams call. }
    SetParams(TCustomScrollBar(AWinControl));
  end;
end;

{ TCDWSCustomGroupBox }

{------------------------------------------------------------------------------
  Method: TCDWSCustomGroupBox.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TCDWSCustomGroupBox.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
var
  lCDWinControl: TCDWinControl;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
  lCDWinControl := TCDWinControl(Result);
end;



class procedure TCDWSCustomGroupBox.ShowHide(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);

  TCDWSWinControl.ShowHide(AWinControl);

// if lCDWinControl.CDControl = nil then
//    CreateCDControl(AWinControl, lCDWinControl.CDControl);
end;

{ The group box caption straddles the top frame line -- half of the glyph
  box above it, half below -- so the caption occupies the top of the control
  rect, roughly [0 .. 2*CaptionMiddle]. The LCL lays out the radio buttons of
  a TRadioGroup over this client rect, so without an inset the first item is
  drawn straight through the caption text. Report a client area that starts
  below the caption, like the GTK2 widgetset does for GtkFrame. }
class function TCDWSCustomGroupBox.GetDefaultClientRect(
  const AWinControl: TWinControl; const aLeft, aTop, aWidth, aHeight: integer;
  var aClientRect: TRect): boolean;
begin
  { ClientRect is relative to the control: origin (0,0).  Using
    Bounds(aLeft, aTop, ...) here made Right/Bottom carry the control's
    parent-relative position, and the LCL reads ClientWidth/ClientHeight
    straight from Right/Bottom -- a TRadioGroup then handed each item the
    inflated height and pushed the last one outside the frame. }
  aClientRect := Rect(0, 0, aWidth, aHeight);
  { Glyph box of the caption.  The LCL caches ClientWidth/Height from
    Right/Bottom only, so a non-zero Top does not reach the layout engine;
    TCDWSCustomRadioGroup/CreateHandle reserves the band on the first child
    instead. }
  Inc(aClientRect.Top, GroupCaptionInset(AWinControl));
  { The frame's bottom line is painted on the control's last pixel row, so
    keep the client above it -- a Bottom inset does reach the layout engine,
    because ClientHeight is read from Bottom. }
  Dec(aClientRect.Bottom, CDGroupFrameInset);
  Result := True;
end;



{ TCDWSCustomComboBox }

class procedure TCDWSCustomComboBox.InjectCDControl(
  const AWinControl: TWinControl; var ACDControlField: TCDControl);
begin
  TCDIntfComboBox(ACDControlField).LCLControl := TCustomComboBox(AWinControl);
  ACDControlField.Caption := AWinControl.Caption;
  ACDControlField.Parent := AWinControl;
  ACDControlField.Align := alClient;
  {$ifdef VerboseCDInjectedControlNames}ACDControlField.Name := 'CustomDrawnInternal_' + AWinControl.Name;{$endif}
end;

class function TCDWSCustomComboBox.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): HWND;
var
  lCDWinControl: TCDWinControl;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
  lCDWinControl := TCDWinControl(Result);
  lCDWinControl.CDControl := TCDIntfComboBox.Create(AWinControl);
end;

class procedure TCDWSCustomComboBox.DestroyHandle(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  lCDWinControl.CDControl.Free;
  lCDWinControl.Free;
end;

class procedure TCDWSCustomComboBox.ShowHide(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);

  TCDWSWinControl.ShowHide(AWinControl);

  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(AWinControl, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;
end;

class function TCDWSCustomComboBox.GetItemIndex(
  const ACustomComboBox: TCustomComboBox): integer;
var
  lCDWinControl: TCDWinControl;
  lIntfComboBox: TCDIntfComboBox;
begin
  lCDWinControl := TCDWinControl(ACustomComboBox.Handle);
  lIntfComboBox := TCDIntfComboBox(lCDWinControl.CDControl);
  Result := lIntfComboBox.ItemIndex;
end;

class function TCDWSCustomComboBox.GetItems(
  const ACustomComboBox: TCustomComboBox): TStrings;
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(ACustomComboBox.Handle);
  Result := TCDComboBox(lCDWinControl.CDControl).Items;
end;

class procedure TCDWSCustomComboBox.FreeItems(var AItems: TStrings);
begin
  //Widgetset atomatically frees the items, so override
  //and do not call inherited.
end;

{------------------------------------------------------------------------------
  Set's the size of a TComboBox when autosized
 ------------------------------------------------------------------------------}
class procedure TCDWSCustomComboBox.GetPreferredSize(
  const AWinControl: TWinControl; var PreferredWidth, PreferredHeight: integer;
  WithThemeSpace: Boolean);
var
  lCDWinControl: TCDWinControl;
  lIntfComboBox: TCDIntfComboBox;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  lIntfComboBox := TCDIntfComboBox(lCDWinControl.CDControl);
  lIntfComboBox.LCLWSCalculatePreferredSize(PreferredWidth, PreferredHeight, WithThemeSpace, False, False);

  // The correct behavior for the LCL is not forcing any specific value for
  // TComboBox.Width, so widgetsets should set PreferredWidth to zero to
  // use the user-provided value.
  //
  // But in LCL-CustomDrawn something strange happens (probably due to control injection)
  // that requires setting PreferredWidth or else a default 50 will be used,
  // this default size 50x75 is set at TControl.GetControlClassDefaultSize
  PreferredWidth := AWinControl.Width;
end;

class procedure TCDWSCustomComboBox.SetItemIndex(
  const ACustomComboBox: TCustomComboBox; NewIndex: integer);
var
  lCDWinControl: TCDWinControl;
  lIntfComboBox: TCDIntfComboBox;
begin
  lCDWinControl := TCDWinControl(ACustomComboBox.Handle);
  lIntfComboBox := TCDIntfComboBox(lCDWinControl.CDControl);
  lIntfComboBox.ItemIndex := NewIndex;
end;

class function TCDWSCustomComboBox.GetItemHeight(
  const ACustomComboBox: TCustomComboBox): Integer;
begin
  Result := 25;
end;

{ Bridge LCL TCustomComboBox.SelStart/SelLength to the injected
  TCDIntfComboBox's edit-state. Without these the base TWSCustomComboBox
  returns -1 / 0, which collapses TCustomComboBox.SelText to '' -- so
  Ctrl+C copies nothing. (TCDComboBox IS-A TCDEdit, so the underlying
  GetSelStartX / GetSelLength methods come from TCDEdit.) }

class function TCDWSCustomComboBox.GetSelStart(const ACustomComboBox: TCustomComboBox): integer;
var
  lCDWinControl: TCDWinControl;
begin
  Result := 0;
  lCDWinControl := TCDWinControl(ACustomComboBox.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  Result := TCDIntfComboBox(lCDWinControl.CDControl).GetSelStartX();
end;

class function TCDWSCustomComboBox.GetSelLength(const ACustomComboBox: TCustomComboBox): integer;
var
  lCDWinControl: TCDWinControl;
begin
  Result := 0;
  lCDWinControl := TCDWinControl(ACustomComboBox.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  Result := TCDIntfComboBox(lCDWinControl.CDControl).GetSelLength();
  if Result < 0 then Result := -Result;
end;

class procedure TCDWSCustomComboBox.SetSelStart(const ACustomComboBox: TCustomComboBox;
  NewStart: integer);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(ACustomComboBox.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  TCDIntfComboBox(lCDWinControl.CDControl).SetSelStartX(NewStart);
end;

class procedure TCDWSCustomComboBox.SetSelLength(const ACustomComboBox: TCustomComboBox;
  NewLength: integer);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(ACustomComboBox.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  TCDIntfComboBox(lCDWinControl.CDControl).SetSelLength(NewLength);
end;

{ Bridge LCL TCustomComboBox.Text to the injected TCDIntfComboBox's
  edit text. Without these, RealSetText -> WSSetText falls to the
  base TWSWinControl.SetText (FCaption only) and the user never sees
  the update -- so Ctrl+V ends up assigning to LCL but the injected
  control's visible text doesn't change. This mirrors
  TCDWSCustomEdit.GetText / SetText. }

class function TCDWSCustomComboBox.GetText(const AWinControl: TWinControl;
  var AText: String): Boolean;
var
  lCDWinControl: TCDWinControl;
begin
  Result := False;
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  AText := TCDIntfComboBox(lCDWinControl.CDControl).Text;
  Result := True;
end;

class procedure TCDWSCustomComboBox.SetText(const AWinControl: TWinControl;
  const AText: String);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  TCDIntfComboBox(lCDWinControl.CDControl).Lines.Text := AText;
  TCDIntfComboBox(lCDWinControl.CDControl).Invalidate();
end;

(*{ TCDWSCustomListBox }

{------------------------------------------------------------------------------
  Method: TCDWSCustomListBox.CreateHandle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TCDWSCustomListBox.CreateHandle(const AWinControl: TWinControl; const AParams: TCreateParams): TLCLHandle;
var
  QtListWidget: TQtListWidget;
  SelMode: QAbstractItemViewSelectionMode;
begin
  QtListWidget := TQtListWidget.Create(AWinControl, AParams);
  
  if TCustomListBox(AWinControl).MultiSelect then
    if TCustomListBox(AWinControl).ExtendedSelect then
      SelMode := QAbstractItemViewExtendedSelection
    else
      SelMode := QAbstractItemViewMultiSelection
  else
    SelMode := QAbstractItemViewSingleSelection;

  QtListWidget.setSelectionMode(SelMode);

  //Set BorderStyle according to the provided Params
  if (AParams.ExStyle and WS_EX_CLIENTEDGE) > 0 then
    QtListWidget.setFrameShape(QFrameStyledPanel)
  else
    QtListWidget.setFrameShape(QFrameNoFrame);

  QtListWidget.AttachEvents;
  
  // create our FList helper
  QtListWidget.FList := TQtListStrings.Create(AWinControl, QtListWidget);

  QtListWidget.OwnerDrawn := TCustomListBox(AWinControl).Style in [lbOwnerDrawFixed, lbOwnerDrawVariable];

  Result := TLCLHandle(QtListWidget);
end;

class function TCDWSCustomListBox.GetIndexAtXY(
  const ACustomListBox: TCustomListBox; X, Y: integer): integer;
var
  APoint: TQtPoint;
begin
  if not WSCheckHandleAllocated(ACustomListBox, 'GetIndexAtXY') then
    Exit(-1);
  APoint := QtPoint(X, Y);
  Result := TQtListWidget(ACustomListBox.Handle).indexAt(@APoint);
end;

{------------------------------------------------------------------------------
  Method: TCDWSCustomListBox.GetSelCount
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TCDWSCustomListBox.GetSelCount(const ACustomListBox: TCustomListBox): integer;
var
  QtListWidget: TQtListWidget;
begin
  if not WSCheckHandleAllocated(ACustomListBox, 'GetSelCount') then
    Exit(0);
  QtListWidget := TQtListWidget(ACustomListBox.Handle);
  Result := QtListWidget.getSelCount;
end;

{------------------------------------------------------------------------------
  Method: TCDWSCustomListBox.GetSelected
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TCDWSCustomListBox.GetSelected(const ACustomListBox: TCustomListBox; const AIndex: integer): boolean;
var
  QtListWidget: TQtListWidget;
  ListItem: QListWidgetItemH;
begin
  if not WSCheckHandleAllocated(ACustomListBox, 'GetSelected') then
    Exit(False);
  QtListWidget := TQtListWidget(ACustomListBox.Handle);
  ListItem := QtListWidget.getItem(AIndex);
  Result := QtListWidget.getItemSelected(ListItem);
end;

{------------------------------------------------------------------------------
  Method: TCDWSCustomListBox.GetStrings
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TCDWSCustomListBox.GetStrings(const ACustomListBox: TCustomListBox): TStrings;
var
  ListWidget: TQtListWidget;
begin
  Result := nil;
  if not WSCheckHandleAllocated(ACustomListBox, 'GetStrings') then
    Exit;
  ListWidget := TQtListWidget(ACustomListBox.Handle);
  if not Assigned(ListWidget.FList) then
    ListWidget.FList := TQtListStrings.Create(ACustomListBox, ListWidget);

  Result := ListWidget.FList;
end;

{------------------------------------------------------------------------------
  Method: TCDWSCustomListBox.GetItemIndex
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TCDWSCustomListBox.GetItemIndex(const ACustomListBox: TCustomListBox): integer;
begin
  if not WSCheckHandleAllocated(ACustomListBox, 'GetItemIndex') then
    Exit(-1);
  Result := TQtListWidget(ACustomListBox.Handle).currentRow;
end;

class function TCDWSCustomListBox.GetItemRect(
  const ACustomListBox: TCustomListBox; Index: integer; var ARect: TRect
  ): boolean;
var
  QtListWidget: TQtListWidget;
  Item: QListWidgetItemH;
begin
  if not WSCheckHandleAllocated(ACustomListBox, 'GetItemRect') then
    Exit(False);
  QtListWidget := TQtListWidget(ACustomListBox.Handle);
  Item := QtListWidget.getItem(Index);
  Result := Item <> nil;
  if Result then
    ARect := QtListWidget.getVisualItemRect(Item)
  else
    ARect := Rect(-1,-1,-1,-1);
end;

class function TCDWSCustomListBox.GetScrollWidth(
  const ACustomListBox: TCustomListBox): Integer;
var
  QtListWidget: TQtListWidget;
begin
  if not WSCheckHandleAllocated(ACustomListBox, 'GetScrollWidth') then
    Exit(0);
  QtListWidget := TQtListWidget(ACustomListBox.Handle);
  Result := QtListWidget.horizontalScrollBar.getMax;
end;

{------------------------------------------------------------------------------
  Method: TCDWSCustomListBox.GetTopIndex
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TCDWSCustomListBox.GetTopIndex(const ACustomListBox: TCustomListBox): integer;
begin
  Result := 0;
end;

{------------------------------------------------------------------------------
  Method: TCDWSCustomListBox.SelectItem
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TCDWSCustomListBox.SelectItem(const ACustomListBox: TCustomListBox;
  AIndex: integer; ASelected: boolean);
var
  QtListWidget: TQtListWidget;
begin
  if not WSCheckHandleAllocated(ACustomListBox, 'SelectItem') then
    Exit;
  QtListWidget := TQtListWidget(ACustomListBox.Handle);
  QtListWidget.Selected[AIndex] := ASelected;
end;

{------------------------------------------------------------------------------
  Method: TCDWSCustomListBox.SetBorder
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TCDWSCustomListBox.SetBorder(const ACustomListBox: TCustomListBox);
begin
  if not WSCheckHandleAllocated(ACustomListBox, 'SetBorder') then
    Exit;
  TCDWSWinControl.SetBorderStyle(ACustomListBox, ACustomListBox.BorderStyle);
end;

class procedure TCDWSCustomListBox.SetColumnCount(const ACustomListBox: TCustomListBox;
  ACount: Integer);
{var
  QtListWidget: TQtListWidget;
  AModel: QAbstractItemModelH;}
begin
  {$note implement TCDWSCustomListBox.SetColumnCount}
{  QtListWidget := TQtListWidget(ACustomListBox.Handle);
  AModel := QtListWidget.getModel;

  if QAbstractItemModel_columnCount(AModel) <> ACount then
    QAbstractItemModel_insertColumns(AModel, 0, ACount);
}
end;

{------------------------------------------------------------------------------
  Method: TCDWSCustomListBox.SetItemIndex
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TCDWSCustomListBox.SetItemIndex(const ACustomListBox: TCustomListBox;
  const AIndex: integer);
begin
  if not WSCheckHandleAllocated(ACustomListBox, 'SetItemIndex') then
    Exit;
  TQtListWidget(ACustomListBox.Handle).setCurrentRow(AIndex);
end;

class procedure TCDWSCustomListBox.SetScrollWidth(const ACustomListBox: TCustomListBox; const AScrollWidth: Integer);
const
  BoolToPolicy: array[Boolean] of QtScrollBarPolicy = (QtScrollBarAlwaysOff, QtScrollBarAlwaysOn);
var
  QtListWidget: TQtListWidget;
  ClientWidth: Integer;
begin
  if not WSCheckHandleAllocated(ACustomListBox, 'SetScrollWidth') then
    Exit;
  QtListWidget := TQtListWidget(ACustomListBox.Handle);
  QtListWidget.horizontalScrollBar.setMaximum(AScrollWidth);
  with QtListWidget.getClientBounds do
    ClientWidth := Right - Left;
  QtListWidget.ScrollBarPolicy[False] := BoolToPolicy[AScrollWidth > ClientWidth];
end;

{------------------------------------------------------------------------------
  Method: TCDWSCustomListBox.SetSelectionMode
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TCDWSCustomListBox.SetSelectionMode(
  const ACustomListBox: TCustomListBox; const AExtendedSelect, AMultiSelect: boolean);
var
  QtListWidget: TQtListWidget;
  SelMode: QAbstractItemViewSelectionMode;
begin
  if not WSCheckHandleAllocated(ACustomListBox, 'SetSelectionMode') then
    Exit;
  QtListWidget := TQtListWidget(ACustomListBox.Handle);

  if AMultiSelect then
    if AExtendedSelect then
      SelMode := QAbstractItemViewExtendedSelection
    else
      SelMode := QAbstractItemViewMultiSelection
  else
    SelMode := QAbstractItemViewSingleSelection;

  QtListWidget.setSelectionMode(SelMode);
end;

{------------------------------------------------------------------------------
  Method: TCDWSCustomListBox.SetSorted
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TCDWSCustomListBox.SetSorted(const ACustomListBox: TCustomListBox;
  AList: TStrings; ASorted: boolean);
begin
  TQtListStrings(AList).Sorted := ASorted;
end;

class procedure TCDWSCustomListBox.SetStyle(const ACustomListBox: TCustomListBox);
begin
  if not WSCheckHandleAllocated(ACustomListBox, 'SetStyle') then
    Exit;
  TQtListWidget(ACustomListBox.Handle).OwnerDrawn :=
    ACustomListBox.Style in [lbOwnerDrawFixed, lbOwnerDrawVariable];
end;

{------------------------------------------------------------------------------
  Method: TCDWSCustomListBox.SetTopIndex
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TCDWSCustomListBox.SetTopIndex(const ACustomListBox: TCustomListBox;
  const NewTopIndex: integer);
begin
  if not WSCheckHandleAllocated(ACustomListBox, 'SetTopIndex') then
    Exit;
  TQtListWidget(ACustomListBox.Handle).scrollToItem(NewTopIndex,
    QAbstractItemViewPositionAtTop);
end;

{ TCDWSCustomMemo }

{------------------------------------------------------------------------------
  Method: TCDWSCustomMemo.CreateHandle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TCDWSCustomMemo.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): HWND;
var
  QtTextEdit: TQtTextEdit;
begin
  QtTextEdit := TQtTextEdit.Create(AWinControl, AParams);
  QtTextEdit.ClearText;
  QtTextEdit.setBorder(TCustomMemo(AWinControl).BorderStyle = bsSingle);
  QtTextEdit.setReadOnly(TCustomMemo(AWinControl).ReadOnly);
  QtTextEdit.setLineWrapMode(WordWrapMap[TCustomMemo(AWinControl).WordWrap]);
  // create our FList helper
  QtTextEdit.FList := TQtMemoStrings.Create(TCustomMemo(AWinControl));
  QtTextEdit.setScrollStyle(TCustomMemo(AWinControl).ScrollBars);
  QtTextEdit.setTabChangesFocus(not TCustomMemo(AWinControl).WantTabs);

  QtTextEdit.AttachEvents;

  Result := TLCLHandle(QtTextEdit);
end;

{------------------------------------------------------------------------------
  Method: TCDWSCustomMemo.AppendText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TCDWSCustomMemo.AppendText(const ACustomMemo: TCustomMemo; const AText: string);
var
  AStr: WideString;
begin
  if not WSCheckHandleAllocated(ACustomMemo, 'AppendText') or (Length(AText) = 0) then
    Exit;
  AStr := GetUtf8String(AText);
  TQtTextEdit(ACustomMemo.Handle).BeginUpdate;
  TQtTextEdit(ACustomMemo.Handle).Append(AStr);
  TQtTextEdit(ACustomMemo.Handle).EndUpdate;
end;

{------------------------------------------------------------------------------
  Method: TCDWSCustomMemo.GetStrings
  Params:  None
  Returns: Memo Contents as TStrings
 ------------------------------------------------------------------------------}
class function TCDWSCustomMemo.GetStrings(const ACustomMemo: TCustomMemo): TStrings;
begin
  if not WSCheckHandleAllocated(ACustomMemo, 'GetStrings') then
    Exit;
  if not Assigned(TQtTextEdit(ACustomMemo.Handle).FList) then
    TQtTextEdit(ACustomMemo.Handle).FList := TQtMemoStrings.Create(ACustomMemo);
  
  Result := TQtTextEdit(ACustomMemo.Handle).FList;
end;

class procedure TCDWSCustomMemo.SetAlignment(const ACustomEdit: TCustomEdit;
  const AAlignment: TAlignment);
begin
  if not WSCheckHandleAllocated(ACustomEdit, 'SetAlignment') then
    Exit;
  TQtTextEdit(ACustomEdit.Handle).setAlignment(AlignmentMap[AAlignment]);
end;

class procedure TCDWSCustomMemo.SetScrollbars(const ACustomMemo: TCustomMemo;
  const NewScrollbars: TScrollStyle);
begin
  if not WSCheckHandleAllocated(ACustomMemo, 'SetScrollBars') then
    Exit;
  TQtTextEdit(ACustomMemo.Handle).setScrollStyle(NewScrollBars);
end;

class procedure TCDWSCustomMemo.SetWantReturns(const ACustomMemo: TCustomMemo;
  const NewWantReturns: boolean);
begin
  if not WSCheckHandleAllocated(ACustomMemo, 'SetWantReturns') then
    Exit;
  with TQtTextEdit(ACustomMemo.Handle) do
  begin
    if NewWantReturns then
      KeysToEat := KeysToEat - [VK_RETURN]
    else
      KeysToEat := KeysToEat + [VK_RETURN];
  end;
end;

class procedure TCDWSCustomMemo.SetWantTabs(const ACustomMemo: TCustomMemo;
  const NewWantTabs: boolean);
begin
  if not WSCheckHandleAllocated(ACustomMemo, 'SetWantTabs') then
    Exit;
  with TQtTextEdit(ACustomMemo.Handle) do
  begin
    setTabChangesFocus(not NewWantTabs);
    if NewWantTabs then
      KeysToEat := KeysToEat - [VK_TAB]
    else
      KeysToEat := KeysToEat + [VK_TAB];
  end;
end;

{------------------------------------------------------------------------------
  Method: TCDWSCustomMemo.SetWordWrap
  Params:  NewWordWrap boolean
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TCDWSCustomMemo.SetWordWrap(const ACustomMemo: TCustomMemo; const NewWordWrap: boolean);
begin
  if not WSCheckHandleAllocated(ACustomMemo, 'SetWordWrap') then
    Exit;
  TQtTextEdit(ACustomMemo.Handle).setLineWrapMode(WordWrapMap[NewWordWrap]);
end;*)

{ TCDWSCustomEdit }

class procedure TCDWSCustomEdit.InjectCDControl(const AWinControl: TWinControl;
  var ACDControlField: TCDControl);
begin
  TCDIntfEdit(ACDControlField).LCLControl := TCustomEdit(AWinControl);
  ACDControlField.Caption := AWinControl.Caption;
  ACDControlField.Parent := AWinControl;
  ACDControlField.Align := alClient;
  {$ifdef VerboseCDInjectedControlNames}ACDControlField.Name := 'CustomDrawnInternal_' + AWinControl.Name;{$endif}
  TCDIntfEdit(ACDControlField).ReadOnly := TCustomEdit(AWinControl).ReadOnly;
end;

{------------------------------------------------------------------------------
  Method: TCDWSCustomEdit.CreateHandle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TCDWSCustomEdit.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): HWND;
var
  lCDWinControl: TCDWinControl;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
  lCDWinControl := TCDWinControl(Result);
  lCDWinControl.CDControl := TCDIntfEdit.Create(AWinControl);
end;

class procedure TCDWSCustomEdit.DestroyHandle(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  lCDWinControl.CDControl.Free;
  lCDWinControl.Free;
end;

class procedure TCDWSCustomEdit.GetPreferredSize(
  const AWinControl: TWinControl; var PreferredWidth, PreferredHeight: integer;
  WithThemeSpace: Boolean);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  if (lCDWinControl = nil) or (lCDWinControl.CDControl = nil) then Exit;
  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(AWinControl, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;
  lCDWinControl.CDControl.LCLWSCalculatePreferredSize(
    PreferredWidth, PreferredHeight, WithThemeSpace, AWinControl.AutoSize, False);
  { LCL convention for edit-style controls: don't force a width. }
  PreferredWidth := 0;
end;

class function TCDWSCustomEdit.GetText(const AWinControl: TWinControl;
  var AText: String): Boolean;
var
  lCDWinControl: TCDWinControl;
begin
  Result := False;
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  AText := TCDIntfEdit(lCDWinControl.CDControl).Text;
  //DebugLn('[TCDWSCustomEdit.GetText] AWinControl=' + AWinControl.Name + ' AText='+AText);
  Result := True;
end;

class procedure TCDWSCustomEdit.SetText(const AWinControl: TWinControl;
  const AText: String);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  TCDIntfEdit(lCDWinControl.CDControl).Lines.Text := AText;
  TCDIntfEdit(lCDWinControl.CDControl).Invalidate();
end;

class procedure TCDWSCustomEdit.ShowHide(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);

  TCDWSWinControl.ShowHide(AWinControl);

  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(AWinControl, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;
end;

(*class procedure TCDWSCustomEdit.SetAlignment(const ACustomEdit: TCustomEdit;
  const AAlignment: TAlignment);
begin
  if not WSCheckHandleAllocated(ACustomEdit, 'SetAlignment') then
    Exit;
  TQtLineEdit(ACustomEdit.Handle).setAlignment(AlignmentMap[AAlignment]);
end;*)

class function TCDWSCustomEdit.GetCaretPos(const ACustomEdit: TCustomEdit): TPoint;
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(ACustomEdit.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  Result := TCDIntfEdit(lCDWinControl.CDControl).CaretPos;
end;



class procedure TCDWSCustomEdit.SetCaretPos(const ACustomEdit: TCustomEdit;
  const NewPos: TPoint);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(ACustomEdit.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  TCDIntfEdit(lCDWinControl.CDControl).CaretPos := NewPos;
end;



{------------------------------------------------------------------------------
  Method: TCDWSCustomEdit.SetReadOnly
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TCDWSCustomEdit.SetReadOnly(const ACustomEdit: TCustomEdit; NewReadOnly: boolean);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(ACustomEdit.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  TCDIntfEdit(lCDWinControl.CDControl).ReadOnly := NewReadOnly;
end;

class function TCDWSCustomEdit.GetSelStart(const ACustomEdit: TCustomEdit): integer;
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(ACustomEdit.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  Result := TCDIntfEdit(lCDWinControl.CDControl).GetSelStartX();
end;

class function TCDWSCustomEdit.GetSelLength(const ACustomEdit: TCustomEdit): integer;
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(ACustomEdit.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  Result := TCDIntfEdit(lCDWinControl.CDControl).GetSelLength();
  if Result < 0 then Result := -1 * Result;
end;

class procedure TCDWSCustomEdit.SetSelStart(const ACustomEdit: TCustomEdit;
  NewStart: integer);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(ACustomEdit.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  TCDIntfEdit(lCDWinControl.CDControl).SetSelStartX(NewStart);
end;

class procedure TCDWSCustomEdit.SetSelLength(const ACustomEdit: TCustomEdit;
  NewLength: integer);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(ACustomEdit.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  TCDIntfEdit(lCDWinControl.CDControl).SetSelLength(NewLength);
end;

class procedure TCDWSCustomEdit.Copy(const ACustomEdit: TCustomEdit);
begin
  if ACustomEdit.SelText <> '' then
    Clipboard.AsText := ACustomEdit.SelText;
end;

class procedure TCDWSCustomEdit.Cut(const ACustomEdit: TCustomEdit);
var
  OldStart: Integer;
begin
  if ACustomEdit.ReadOnly then Exit;
  if ACustomEdit.SelText <> '' then
  begin
    OldStart := ACustomEdit.SelStart;
    Clipboard.AsText := ACustomEdit.SelText;
    ACustomEdit.SelText := '';   { replaces the selection with empty }
    ACustomEdit.SelStart := OldStart;
    ACustomEdit.SelLength := 0;
  end;
end;

class procedure TCDWSCustomEdit.Paste(const ACustomEdit: TCustomEdit);
var
  S: string;
begin
  if ACustomEdit.ReadOnly then Exit;
  S := Clipboard.AsText;
  if S = '' then Exit;
  { SelText is the only entry point that knows about selection replacement.
    The control's SetSelText (see below) puts the caret after the inserted
    text, so the old manual "SelStart := OldPos + Length(S)" is gone: it
    counted a CRLF pair as two characters while Lines stores one, which
    shifted the caret by one column per pasted line break. }
  ACustomEdit.SelText := S;
end;

class procedure TCDWSCustomEdit.SetSelText(const ACustomEdit: TCustomEdit;
  const NewSelText: string);
var
  lCDControl: TCDIntfEdit;
begin
  if not WSCheckHandleAllocated(ACustomEdit, 'SetSelText') then Exit;
  lCDControl := TCDIntfEdit(TCDWinControl(ACustomEdit.Handle).CDControl);
  if (lCDControl <> nil) and lCDControl.MultiLine then
    lCDControl.DoSetSelText(NewSelText)
  else
    inherited SetSelText(ACustomEdit, NewSelText);
end;


{ TCDWSStaticText }

{ Same reasoning as the check box: a static text only paints a caption, so
  its default background has to be the container's colour. }
class function TCDWSCustomStaticText.GetDefaultColor(const AControl: TControl;
  const ADefaultColorType: TDefaultColorType): TColor;
begin
  if ADefaultColorType = dctBrush then
    Result := CDContainerRGBColor(AControl)
  else
    Result := inherited GetDefaultColor(AControl, ADefaultColorType);
end;

class procedure TCDWSCustomStaticText.InjectCDControl(
  const AWinControl: TWinControl; var ACDControlField: TCDControl);
begin
  ACDControlField := TCDIntfStaticText.Create(AWinControl);
  TCDIntfStaticText(ACDControlField).LCLControl := TStaticText(AWinControl);
  ACDControlField.Parent := AWinControl;
  ACDControlField.Caption := AWinControl.Caption;
  ACDControlField.Align := alClient;
  {$ifdef VerboseCDInjectedControlNames}ACDControlField.Name := 'CustomDrawnInternal_' + AWinControl.Name;{$endif}
end;

{------------------------------------------------------------------------------
  Method: TCDWSCustomStaticText.CreateHandle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class function TCDWSCustomStaticText.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
var
  lCDWinControl: TCDWinControl;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
  lCDWinControl := TCDWinControl(Result);
end;

class procedure TCDWSCustomStaticText.DestroyHandle(
  const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  lCDWinControl.CDControl.Free;
  lCDWinControl.Free;
end;

class procedure TCDWSCustomStaticText.ShowHide(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);

  TCDWSWinControl.ShowHide(AWinControl);

  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(AWinControl, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;
end;

(*{------------------------------------------------------------------------------
  Method: TCDWSCustomStaticText.SetAlignment
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TCDWSCustomStaticText.SetAlignment(
  const ACustomStaticText: TCustomStaticText; const NewAlignment: TAlignment);
begin
  TQtStaticText(ACustomStaticText.Handle).setAlignment(AlignmentMap[NewAlignment]);
end;

class procedure TCDWSCustomStaticText.SetStaticBorderStyle(
  const ACustomStaticText: TCustomStaticText;
  const NewBorderStyle: TStaticBorderStyle);
begin
  TQtStaticText(ACustomStaticText.Handle).setFrameShape(StaticBorderFrameShapeMap[NewBorderStyle]);
  TQtStaticText(ACustomStaticText.Handle).setFrameShadow(StaticBorderFrameShadowMap[NewBorderStyle]);
end;*)

{ TCDWSButton }

class procedure TCDWSButton.InjectCDControl(const AWinControl: TWinControl; var ACDControlField: TCDControl);
begin
  TCDIntfButton(ACDControlField).LCLControl := TCustomButton(AWinControl);
  ACDControlField.Caption := AWinControl.Caption;
  ACDControlField.Parent := AWinControl;
  ACDControlField.Align := alClient;
  {$ifdef VerboseCDInjectedControlNames}ACDControlField.Name := 'CustomDrawnInternal_' + AWinControl.Name;{$endif}
end;

{------------------------------------------------------------------------------
  Function: TCDWSButton.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TCDWSButton.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
var
  lCDWinControl: TCDWinControl;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
  lCDWinControl := TCDWinControl(Result);
  lCDWinControl.CDControl := TCDIntfButton.Create(AWinControl);
end;

class procedure TCDWSButton.DestroyHandle(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  lCDWinControl.CDControl.Free;
  lCDWinControl.Free;
end;

class procedure TCDWSButton.ShowHide(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  TCDWSWinControl.ShowHide(AWinControl);
  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(AWinControl, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;
end;

class function TCDWSButton.GetText(const AWinControl: TWinControl;
  var AText: String): Boolean;
var
  lCDWinControl: TCDWinControl;
begin
  Result := False;
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  AText := TCDIntfButton(lCDWinControl.CDControl).Caption;
  Result := True;
end;

class procedure TCDWSButton.SetText(const AWinControl: TWinControl;
  const AText: String);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  TCDIntfButton(lCDWinControl.CDControl).Caption := AText;
end;

(*class procedure TCDWSButton.SetDefault(const AButton: TCustomButton;
  ADefault: Boolean);
var
  QtPushButton: TQtPushButton;
begin
  if not WSCheckHandleAllocated(AButton, 'SetDefault') then Exit;
  QtPushButton := TQtPushButton(AButton.Handle);
  QtPushButton.SetDefault(ADefault);
end;

class procedure TCDWSButton.SetShortcut(const AButton: TCustomButton;
  const ShortCutK1, ShortCutK2: TShortcut);
begin
  if not WSCheckHandleAllocated(AButton, 'SetShortcut') then Exit;
  
  TQtPushButton(AButton.Handle).setShortcut(ShortCutK1, ShortCutK2);
end;*)

{ TCDWSCustomCheckBox }

class function TCDWSCustomCheckBox.GetDefaultColor(const AControl: TControl;
  const ADefaultColorType: TDefaultColorType): TColor;
begin
  if ADefaultColorType = dctBrush then
    Result := CDContainerRGBColor(AControl)
  else
    Result := inherited GetDefaultColor(AControl, ADefaultColorType);
end;

class procedure TCDWSCustomCheckBox.InjectCDControl(const AWinControl: TWinControl; var ACDControlField: TCDControl);
begin
  { The injected control is normally created already in CreateHandle so
    that InitializeWnd -> ApplyChanges -> SetState can reach it. Keep the
    fallback for any path that calls InjectCDControl on a fresh field. }
  if ACDControlField = nil then
    ACDControlField := TCDIntfCheckBox.Create(AWinControl);
  TCDIntfCheckBox(ACDControlField).LCLControl := TCustomCheckBox(AWinControl);
  ACDControlField.Parent := AWinControl;
  ACDControlField.Caption := AWinControl.Caption;
  ACDControlField.Align := alClient;
  { Only copy AllowGrayed; the Checked/State value is pushed by SetState
    (InitializeWnd / Loaded / SetChecked). Reading TCustomCheckBox.State
    here would call RetrieveState and overwrite a pre-Show FState with the
    injected control's default cbUnchecked. }
  TCDIntfCheckBox(ACDControlField).AllowGrayed := TCustomCheckBox(AWinControl).AllowGrayed;
  {$ifdef VerboseCDInjectedControlNames}ACDControlField.Name := 'CustomDrawnInternal_' + AWinControl.Name;{$endif}
end;

{------------------------------------------------------------------------------
  Method: TCDWSCustomCheckBox.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TCDWSCustomCheckBox.CreateHandle(const AWinControl: TWinControl; const AParams: TCreateParams): TLCLHandle;
var
  lCDWinControl: TCDWinControl;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
  lCDWinControl := TCDWinControl(Result);
  { Create the injected control here (like TCDWSButton) so it exists before
    TCustomCheckBox.InitializeWnd calls ApplyChanges -> SetState. }
  lCDWinControl.CDControl := TCDIntfCheckBox.Create(AWinControl);
end;

class procedure TCDWSCustomCheckBox.DestroyHandle(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  lCDWinControl.CDControl.Free;
  lCDWinControl.Free;
end;

class procedure TCDWSCustomCheckBox.ShowHide(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);

  TCDWSWinControl.ShowHide(AWinControl);

  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(AWinControl, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;
end;

class procedure TCDWSCustomCheckBox.GetPreferredSize(
  const AWinControl: TWinControl; var PreferredWidth, PreferredHeight: integer;
  WithThemeSpace: Boolean);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);

  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(AWinControl, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;

  lCDWinControl.CDControl.LCLWSCalculatePreferredSize(
    PreferredWidth, PreferredHeight, WithThemeSpace, AWinControl.AutoSize, False);
  DebugLn(Format('[TCDWSCustomCheckBox.GetPreferredSize] Width=%d Height=%d', [PreferredWidth, PreferredHeight]));
end;

class procedure TCDWSCustomCheckBox.SetState(const ACustomCheckBox: TCustomCheckBox;
  const NewState: TCheckBoxState);
var
  lCDWinControl: TCDWinControl;
  lInj: TCDIntfCheckBox;
begin
  { Propagate LCL Checked/State changes to the injected checkbox. Without
    this the TCustomCheckBox.SetChecked -> ApplyChanges -> SetState chain
    is a no-op and the drawn box never reflects the LCL property. }
  if ACustomCheckBox.Handle = 0 then Exit;
  lCDWinControl := TCDWinControl(ACustomCheckBox.Handle);
  if not (lCDWinControl.CDControl is TCDIntfCheckBox) then Exit;
  lInj := TCDIntfCheckBox(lCDWinControl.CDControl);
  lInj.AllowGrayed := ACustomCheckBox.AllowGrayed;
  lInj.State := NewState;
  lInj.Invalidate;
end;

class function TCDWSCustomCheckBox.RetrieveState(
  const ACustomCheckBox: TCustomCheckBox): TCheckBoxState;
var
  lCDWinControl: TCDWinControl;
begin
  Result := cbUnchecked;
  if ACustomCheckBox.Handle = 0 then Exit;
  lCDWinControl := TCDWinControl(ACustomCheckBox.Handle);
  if not (lCDWinControl.CDControl is TCDIntfCheckBox) then Exit;
  Result := TCDIntfCheckBox(lCDWinControl.CDControl).State;
end;

{ TCDWSRadioButton }

class function TCDWSRadioButton.GetDefaultColor(const AControl: TControl;
  const ADefaultColorType: TDefaultColorType): TColor;
begin
  if ADefaultColorType = dctBrush then
    Result := CDContainerRGBColor(AControl)
  else
    Result := inherited GetDefaultColor(AControl, ADefaultColorType);
end;

class procedure TCDWSRadioButton.InjectCDControl(
  const AWinControl: TWinControl; var ACDControlField: TCDControl);
var
  lParent: TWinControl;
  i: Integer;
  Sibling: TControl;
  AnyTabbable: Boolean;
  FirstRadio: TRadioButton;
begin
  ACDControlField := TCDIntfRadioButton.Create(AWinControl);
  TCDIntfRadioButton(ACDControlField).LCLControl := TCustomCheckBox(AWinControl);
  ACDControlField.Parent := AWinControl;
  ACDControlField.Caption := AWinControl.Caption;
  ACDControlField.Align := alClient;
  {$ifdef VerboseCDInjectedControlNames}ACDControlField.Name := 'CustomDrawnInternal_' + AWinControl.Name;{$endif}

  { Sync from the LCL Checked property. TCDRadioButton.Create defaults
    every fresh radio to "first in group = checked" (against the wrong
    Parent.Controls list -- see TCDIntfRadioButton.DoButtonUp), so
    without this every newly-injected radio renders as visually checked
    regardless of what the LCL says. }
  TCDIntfRadioButton(ACDControlField).Checked :=
    TRadioButton(AWinControl).Checked;

  { Win32 LCL relies on BS_AUTORADIOBUTTON to keep the first radio of
    an all-unchecked group tab-focusable so the user can always reach
    the group via Tab. Customdrawn has no equivalent: TRadioButton.Create
    leaves TabStop=False (TCheckBox.Create sets True; TRadioButton does
    not), and TRadioButton.DoClickOnChange only flips TabStop on actual
    state change. With no radio in the group ever checked, Tab skipped
    the entire group. Promote the first TRadioButton in the parent's
    children to TabStop=True if nobody in the group already holds it.
    Picked by Controls[] order so the choice is deterministic regardless
    of ShowHide / injection order (otherwise whichever sibling's handle
    materialised first won, e.g. RadioD before RadioC). }
  lParent := AWinControl.Parent;
  if lParent <> nil then
  begin
    AnyTabbable := False;
    FirstRadio := nil;
    for i := 0 to lParent.ControlCount - 1 do
    begin
      Sibling := lParent.Controls[i];
      if Sibling is TRadioButton then
      begin
        if FirstRadio = nil then FirstRadio := TRadioButton(Sibling);
        if TRadioButton(Sibling).TabStop then
        begin
          AnyTabbable := True;
          Break;
        end;
      end;
    end;
    if (not AnyTabbable) and (FirstRadio <> nil) then
      FirstRadio.TabStop := True;
  end;
end;

{------------------------------------------------------------------------------
  Method: TCDWSRadioButton.CreateHandle
  Params:  None
  Returns: Nothing

  Allocates memory and resources for the control and shows it
 ------------------------------------------------------------------------------}
class function TCDWSRadioButton.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
var
  lCDWinControl: TCDWinControl;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
  lCDWinControl := TCDWinControl(Result);
  lCDWinControl.CDControl := nil;
end;

class procedure TCDWSRadioButton.DestroyHandle(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  lCDWinControl.CDControl.Free;
  lCDWinControl.Free;
end;

class procedure TCDWSRadioButton.ShowHide(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);

  TCDWSWinControl.ShowHide(AWinControl);

  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(AWinControl, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;
end;

class procedure TCDWSRadioButton.GetPreferredSize(
  const AWinControl: TWinControl; var PreferredWidth, PreferredHeight: integer;
  WithThemeSpace: Boolean);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);

  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(AWinControl, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;

  lCDWinControl.CDControl.LCLWSCalculatePreferredSize(
    PreferredWidth, PreferredHeight, WithThemeSpace, AWinControl.AutoSize, False);
  DebugLn(Format('[TCDWSRadioButton.GetPreferredSize] Width=%d Height=%d', [PreferredWidth, PreferredHeight]));
end;

{------------------------------------------------------------------------------
  Method: TCDWSRadioButton.RetrieveState
  Params:  None
  Returns: The state of the control
 ------------------------------------------------------------------------------}
class function TCDWSRadioButton.RetrieveState(const ACustomCheckBox: TCustomCheckBox): TCheckBoxState;
var
  lCDWinControl: TCDWinControl;
begin
  Result := cbUnchecked;
  lCDWinControl := TCDWinControl(ACustomCheckBox.Handle);
  if lCDWinControl.CDControl = nil then Exit;
  if TCDIntfRadioButton(lCDWinControl.CDControl).Checked then
    Result := cbChecked
  else
    Result := cbUnchecked;
end;

{------------------------------------------------------------------------------
  Method: TCDWSRadioButton.SetShortCut
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
class procedure TCDWSRadioButton.SetShortCut(const ACustomCheckBox: TCustomCheckBox;
  const ShortCutK1, ShortCutK2: TShortCut);
begin
//  TQtRadioButton(ACustomCheckBox.Handle).setShortcut(ShortCutK1, ShortCutK2);
end;

{------------------------------------------------------------------------------
  Method: TCDWSRadioButton.SetState
  Params:  None
  Returns: Nothing

  Sets the state of the control
 ------------------------------------------------------------------------------}
class procedure TCDWSRadioButton.SetState(const ACustomCheckBox: TCustomCheckBox;
  const NewState: TCheckBoxState);
var
  lCDWinControl: TCDWinControl;
  lInj: TCDIntfRadioButton;
begin
  { Propagate LCL Checked changes to the injected control. Without this,
    the LCL's TCustomCheckBox.SetChecked -> ApplyChanges -> SetState
    chain ends here as a no-op and the injected radio's visual state
    never tracks the LCL property. Combined with TCDRadioButton's
    constructor default of "first in group = checked" (computed against
    the wrong Parent.Controls list -- see TCDIntfRadioButton.DoButtonUp),
    that produced "both radios checked at startup". }
  if ACustomCheckBox.Handle = 0 then Exit;
  lCDWinControl := TCDWinControl(ACustomCheckBox.Handle);
  if not (lCDWinControl.CDControl is TCDIntfRadioButton) then Exit;
  lInj := TCDIntfRadioButton(lCDWinControl.CDControl);
  lInj.Checked := (NewState = cbChecked);
  lInj.Invalidate;
end;

{ TCDWSToggleBox }

class procedure TCDWSToggleBox.InjectCDControl(
  const AWinControl: TWinControl; var ACDControlField: TCDControl);
begin
  ACDControlField := TCDIntfToggleBox.Create(AWinControl);
  TCDIntfToggleBox(ACDControlField).LCLControl := TCustomCheckBox(AWinControl);
  ACDControlField.Parent := AWinControl;
  ACDControlField.Caption := AWinControl.Caption;
  ACDControlField.Align := alClient;
  { Sync the LCL Checked state up front so a design-time-set State
    actually shows on first paint. Without this the injected control
    starts with csfOff regardless of the LCL property. }
  TCDIntfToggleBox(ACDControlField).State := TCustomCheckBox(AWinControl).State;
  {$ifdef VerboseCDInjectedControlNames}
  ACDControlField.Name := 'CustomDrawnInternal_' + AWinControl.Name;
  {$endif}
end;

class function TCDWSToggleBox.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
var
  lCDWinControl: TCDWinControl;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
  lCDWinControl := TCDWinControl(Result);
end;

class procedure TCDWSToggleBox.DestroyHandle(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  lCDWinControl.CDControl.Free;
  lCDWinControl.Free;
end;

class procedure TCDWSToggleBox.ShowHide(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  TCDWSWinControl.ShowHide(AWinControl);
  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(AWinControl, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;
end;

class procedure TCDWSToggleBox.GetPreferredSize(const AWinControl: TWinControl;
  var PreferredWidth, PreferredHeight: integer; WithThemeSpace: Boolean);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(AWinControl, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;
  lCDWinControl.CDControl.LCLWSCalculatePreferredSize(
    PreferredWidth, PreferredHeight, WithThemeSpace, AWinControl.AutoSize, False);
end;

class procedure TCDWSToggleBox.SetState(const ACustomCheckBox: TCustomCheckBox;
  const NewState: TCheckBoxState);
var
  lCDWinControl: TCDWinControl;
  lInj: TCDIntfToggleBox;
begin
  if ACustomCheckBox.Handle = 0 then Exit;
  lCDWinControl := TCDWinControl(ACustomCheckBox.Handle);
  if not (lCDWinControl.CDControl is TCDIntfToggleBox) then Exit;
  lInj := TCDIntfToggleBox(lCDWinControl.CDControl);
  lInj.State := NewState;
  lInj.Invalidate;
end;

class function TCDWSToggleBox.RetrieveState(
  const ACustomCheckBox: TCustomCheckBox): TCheckBoxState;
var
  lCDWinControl: TCDWinControl;
begin
  Result := cbUnchecked;
  if ACustomCheckBox.Handle = 0 then Exit;
  lCDWinControl := TCDWinControl(ACustomCheckBox.Handle);
  if not (lCDWinControl.CDControl is TCDIntfToggleBox) then Exit;
  Result := TCDIntfToggleBox(lCDWinControl.CDControl).State;
end;

{ TCDWSCustomListBox }

class procedure TCDWSCustomListBox.InjectCDControl(const AWinControl: TWinControl;
  var ACDControlField: TCDControl);
var
  LCLLB: TCustomListBox;
  Inj:   TCDIntfListBox;
begin
  LCLLB := TCustomListBox(AWinControl);
  Inj := TCDIntfListBox(ACDControlField);
  Inj.LCLControl := LCLLB;
  Inj.Parent := AWinControl;
  Inj.Align := alClient;
  { TCustomListBox.InitializeWnd does NOT call SetSelectionMode, so
    user-set MultiSelect / ExtendedSelect / Sorted at design-time
    never reach the WS class via the normal property-setter path
    (those setters early-out if HandleAllocated is False). Copy them
    over here, right after the injected control is created. Also
    seed Items from the LCL's draft list. }
  Inj.MultiSelect    := LCLLB.MultiSelect;
  Inj.ExtendedSelect := LCLLB.ExtendedSelect;
  Inj.Sorted         := LCLLB.Sorted;
  if LCLLB.ItemIndex >= 0 then Inj.ItemIndex := LCLLB.ItemIndex;
  {$ifdef VerboseCDInjectedControlNames}
  Inj.Name := 'CustomDrawnInternal_' + AWinControl.Name;
  {$endif}
end;

class function TCDWSCustomListBox.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
var
  lCDWinControl: TCDWinControl;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
  lCDWinControl := TCDWinControl(Result);
  lCDWinControl.CDControl := TCDIntfListBox.Create(AWinControl);
end;

class procedure TCDWSCustomListBox.DestroyHandle(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  lCDWinControl.CDControl.Free;
  lCDWinControl.Free;
end;

class procedure TCDWSCustomListBox.ShowHide(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  TCDWSWinControl.ShowHide(AWinControl);
  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(AWinControl, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;
end;

class procedure TCDWSCustomListBox.GetPreferredSize(const AWinControl: TWinControl;
  var PreferredWidth, PreferredHeight: integer; WithThemeSpace: Boolean);
begin
  { Don't autosize the listbox -- otherwise it collapses to a tiny
    one-row strip. Returning zeros keeps the user's design-time bounds. }
  PreferredWidth := 0;
  PreferredHeight := 0;
end;

{ Helper: pull the injected TCDListBox out of the LCL TCustomListBox.
  Returns nil pre-handle (e.g. during property defaults loading). }
function CDListBoxFromLCL(const ACustomListBox: TCustomListBox): TCDListBox;
var
  WSCtrl: TCDWinControl;
begin
  Result := nil;
  if (ACustomListBox = nil) or (ACustomListBox.Handle = 0) then Exit;
  WSCtrl := TCDWinControl(ACustomListBox.Handle);
  if (WSCtrl = nil) or (WSCtrl.CDControl = nil) then Exit;
  if WSCtrl.CDControl is TCDListBox then
    Result := TCDListBox(WSCtrl.CDControl);
end;

class function TCDWSCustomListBox.GetIndexAtXY(
  const ACustomListBox: TCustomListBox; X, Y: integer): integer;
var
  L: TCDListBox;
begin
  Result := -1;
  L := CDListBoxFromLCL(ACustomListBox);
  if L <> nil then Result := L.ItemAtPos(X, Y);
end;

class function TCDWSCustomListBox.GetItemIndex(
  const ACustomListBox: TCustomListBox): integer;
var
  L: TCDListBox;
begin
  Result := -1;
  L := CDListBoxFromLCL(ACustomListBox);
  if L <> nil then Result := L.ItemIndex;
end;

class function TCDWSCustomListBox.GetItemRect(
  const ACustomListBox: TCustomListBox; Index: integer; var ARect: TRect): boolean;
var
  L: TCDListBox;
begin
  Result := False;
  L := CDListBoxFromLCL(ACustomListBox);
  if L = nil then Exit;
  ARect := L.ItemRect(Index);
  Result := (ARect.Right - ARect.Left) > 0;
end;

class function TCDWSCustomListBox.GetSelCount(
  const ACustomListBox: TCustomListBox): integer;
var
  L: TCDListBox;
begin
  Result := 0;
  L := CDListBoxFromLCL(ACustomListBox);
  if L <> nil then Result := L.GetSelCount;
end;

class function TCDWSCustomListBox.GetSelected(
  const ACustomListBox: TCustomListBox; const AIndex: integer): boolean;
var
  L: TCDListBox;
begin
  Result := False;
  L := CDListBoxFromLCL(ACustomListBox);
  if L <> nil then Result := L.GetSelected(AIndex);
end;

class function TCDWSCustomListBox.GetStrings(
  const ACustomListBox: TCustomListBox): TStrings;
var
  L: TCDListBox;
begin
  { LCL caches the result of this exactly once per handle, then user
    code modifies it via Items.Add/Insert/Delete/Clear. Our Items
    TStringList has OnChange wired to Invalidate (see TCDListBox.Create),
    so the visible list refreshes automatically. }
  Result := nil;
  L := CDListBoxFromLCL(ACustomListBox);
  if L <> nil then Result := L.Items;
end;

class procedure TCDWSCustomListBox.FreeStrings(var AStrings: TStrings);
begin
  { TCDListBox owns its Items; the LCL must NOT free what GetStrings
    returned. Clear the caller's reference. }
  AStrings := nil;
end;

class function TCDWSCustomListBox.GetTopIndex(
  const ACustomListBox: TCustomListBox): integer;
var
  L: TCDListBox;
begin
  Result := 0;
  L := CDListBoxFromLCL(ACustomListBox);
  if L <> nil then Result := L.TopIndex;
end;

class procedure TCDWSCustomListBox.SelectItem(
  const ACustomListBox: TCustomListBox; AIndex: integer; ASelected: boolean);
var
  L: TCDListBox;
begin
  L := CDListBoxFromLCL(ACustomListBox);
  if L <> nil then L.SetSelected(AIndex, ASelected);
end;

class procedure TCDWSCustomListBox.SelectRange(
  const ACustomListBox: TCustomListBox; ALow, AHigh: integer; ASelected: boolean);
var
  L: TCDListBox;
begin
  L := CDListBoxFromLCL(ACustomListBox);
  if L <> nil then L.SelectRange(ALow, AHigh, ASelected);
end;

class procedure TCDWSCustomListBox.SetItemIndex(
  const ACustomListBox: TCustomListBox; const AIndex: integer);
var
  L: TCDListBox;
begin
  L := CDListBoxFromLCL(ACustomListBox);
  if L <> nil then L.ItemIndex := AIndex;
end;

class procedure TCDWSCustomListBox.SetSelectionMode(
  const ACustomListBox: TCustomListBox; const AExtendedSelect, AMultiSelect: boolean);
var
  L: TCDListBox;
begin
  L := CDListBoxFromLCL(ACustomListBox);
  if L = nil then Exit;
  L.MultiSelect := AMultiSelect;
  L.ExtendedSelect := AExtendedSelect;
end;

class procedure TCDWSCustomListBox.SetSorted(
  const ACustomListBox: TCustomListBox; AList: TStrings; ASorted: boolean);
var
  L: TCDListBox;
begin
  L := CDListBoxFromLCL(ACustomListBox);
  if L <> nil then L.Sorted := ASorted;
end;

class procedure TCDWSCustomListBox.SetTopIndex(
  const ACustomListBox: TCustomListBox; const NewTopIndex: integer);
var
  L: TCDListBox;
begin
  L := CDListBoxFromLCL(ACustomListBox);
  if L <> nil then L.TopIndex := NewTopIndex;
end;

end.
