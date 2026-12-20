{ Local modifications by Qiufeng, DRM/KMS Widgetset Maintainer (QQ: 315795176),
  2026-12-01. Upstream original copyright stays with its respective authors.
  See docs/04-Source-Provenance-and-Acknowledgment.md. }
{
 *****************************************************************************
 *                           CustomDrawnWSComCtrls.pas                       *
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
unit CustomDrawnWSComCtrls;

{$mode objfpc}{$H+}

interface

//{$I qtdefines.inc}

uses
  // LCL
  SysUtils, Classes, Types, ComCtrls, Controls, LCLType, Graphics, StdCtrls,
  LCLProc, LCLIntf, Forms, ImgList, Calendar,
  customdrawncontrols, customdrawn_common,
  // Widgetset
  WSProc, WSComCtrls, WSLCLClasses, WSCalendar,
  // LCL-CustomDrawn
  customdrawnproc, customdrawnwscontrols, customdrawnprivate;

type
  { TCDWSCustomPage }

  TCDWSCustomPage = class(TWSCustomPage)
  published
    class function CreateHandle(const AWinControl: TWinControl;
          const AParams: TCreateParams): TLCLHandle; override;
//    class procedure UpdateProperties(const ACustomPage: TCustomPage); override;}
  end;

  { TCDWSCustomTabControl }

  TCDWSCustomTabControl = class(TWSCustomTabControl)
  public
    class procedure InjectCDControl(const AWinControl: TWinControl; var ACDControlField: TCDControl);
  published
    class function  CreateHandle(const AWinControl: TWinControl;
          const AParams: TCreateParams): TLCLHandle; override;
    class procedure ShowHide(const AWinControl: TWinControl); override;

    class procedure AddPage(const ATabControl: TCustomTabControl;
      const AChild: TCustomPage; const AIndex: integer); override;
    class procedure MovePage(const ATabControl: TCustomTabControl;
      const AChild: TCustomPage; const NewIndex: integer); override;
    class procedure RemovePage(const ATabControl: TCustomTabControl;
      const AIndex: integer); override;

    class function GetCapabilities: TCTabControlCapabilities; override;
    class function GetDesignInteractive(const AWinControl: TWinControl; AClientPos: TPoint): Boolean; override;
    class function GetTabIndexAtPos(const ATabControl: TCustomTabControl; const AClientPos: TPoint): integer; override;
    class function GetTabRect(const ATabControl: TCustomTabControl; const AIndex: Integer): TRect; override;
    class procedure SetPageIndex(const ATabControl: TCustomTabControl; const AIndex: integer); override;
    class procedure SetTabCaption(const ATabControl: TCustomTabControl; const AChild: TCustomPage; const AText: string); override;
    class procedure SetTabPosition(const ATabControl: TCustomTabControl; const ATabPosition: TTabPosition); override;
    class procedure ShowTabs(const ATabControl: TCustomTabControl; AShowTabs: boolean); override;
    class procedure UpdateProperties(const ATabControl: TCustomTabControl); override;
  end;

  { TCDWSStatusBar }

  TCDWSStatusBar = class(TWSStatusBar)
  public
    class procedure InjectCDControl(const AWinControl: TWinControl;
      var ACDControlField: TCDControl);
  published
    class function  CreateHandle(const AWinControl: TWinControl;
      const AParams: TCreateParams): TLCLHandle; override;
    class procedure DestroyHandle(const AWinControl: TWinControl); override;
    class procedure ShowHide(const AWinControl: TWinControl); override;
    class procedure GetPreferredSize(const AWinControl: TWinControl;
      var PreferredWidth, PreferredHeight: integer; WithThemeSpace: Boolean); override;
    class procedure PanelUpdate(const AStatusBar: TStatusBar; PanelIndex: integer); override;
    class procedure SetPanelText(const AStatusBar: TStatusBar; PanelIndex: integer); override;
    class procedure SetSizeGrip(const AStatusBar: TStatusBar; SizeGrip: Boolean); override;
    class procedure Update(const AStatusBar: TStatusBar); override;
  end;

  { TCDWSTabSheet }

  TCDWSTabSheet = class(TWSTabSheet)
  published
  end;

  { TCDWSPageControl }

  TCDWSPageControl = class(TWSPageControl)
  published
  end;

  { TCDWSCustomListView -- the whole TListView implementation.

    TCustomListView has no painting of its own: every visual detail is
    delegated to the widgetset, so this class forwards the LCL item and
    column model to the injected TCDListView (customdrawncontrols.pas)
    and answers the geometry queries the LCL needs.  Almost all the
    setters just invalidate: the painter reads the live TListItems.

    The only state kept on this side is the owner-data (virtual) item
    count, which the LCL reports through SetItemsCount because in that
    mode it owns no TListItem objects at all. }

  TCDWSCustomListView = class(TWSCustomListView)
  public
    class procedure InjectCDControl(const AWinControl: TWinControl;
      var ACDControlField: TCDControl);
  published
    class function  CreateHandle(const AWinControl: TWinControl;
      const AParams: TCreateParams): TLCLHandle; override;
    class procedure DestroyHandle(const AWinControl: TWinControl); override;
    class procedure ShowHide(const AWinControl: TWinControl); override;
    class procedure GetPreferredSize(const AWinControl: TWinControl;
      var PreferredWidth, PreferredHeight: integer;
      WithThemeSpace: Boolean); override;

    // columns
    class procedure ColumnDelete(const ALV: TCustomListView; const AIndex: Integer); override;
    class function  ColumnGetWidth(const ALV: TCustomListView; const AIndex: Integer;
      const AColumn: TListColumn): Integer; override;
    class procedure ColumnInsert(const ALV: TCustomListView; const AIndex: Integer;
      const AColumn: TListColumn); override;
    class procedure ColumnMove(const ALV: TCustomListView; const AOldIndex,
      ANewIndex: Integer; const AColumn: TListColumn); override;
    class procedure ColumnSetAlignment(const ALV: TCustomListView; const AIndex: Integer;
      const AColumn: TListColumn; const AAlignment: TAlignment); override;
    class procedure ColumnSetAutoSize(const ALV: TCustomListView; const AIndex: Integer;
      const AColumn: TListColumn; const AAutoSize: Boolean); override;
    class procedure ColumnSetCaption(const ALV: TCustomListView; const AIndex: Integer;
      const AColumn: TListColumn; const ACaption: String); override;
    class procedure ColumnSetImage(const ALV: TCustomListView; const AIndex: Integer;
      const AColumn: TListColumn; const AImageIndex: Integer); override;
    class procedure ColumnSetMaxWidth(const ALV: TCustomListView; const AIndex: Integer;
      const AColumn: TListColumn; const AMaxWidth: Integer); override;
    class procedure ColumnSetMinWidth(const ALV: TCustomListView; const AIndex: Integer;
      const AColumn: TListColumn; const AMinWidth: integer); override;
    class procedure ColumnSetWidth(const ALV: TCustomListView; const AIndex: Integer;
      const AColumn: TListColumn; const AWidth: Integer); override;
    class procedure ColumnSetVisible(const ALV: TCustomListView; const AIndex: Integer;
      const AColumn: TListColumn; const AVisible: Boolean); override;
    class procedure ColumnSetSortIndicator(const ALV: TCustomListView; const AIndex: Integer;
      const AColumn: TListColumn; const ASortIndicator: TSortIndicator); override;

    // items
    class procedure ItemDelete(const ALV: TCustomListView; const AIndex: Integer); override;
    class function  ItemDisplayRect(const ALV: TCustomListView; const AIndex,
      ASubItem: Integer; ACode: TDisplayCode): TRect; override;
    class procedure ItemExchange(const ALV: TCustomListView; AItem: TListItem;
      const AIndex1, AIndex2: Integer); override;
    class procedure ItemMove(const ALV: TCustomListView; AItem: TListItem;
      const AFromIndex, AToIndex: Integer); override;
    class function  ItemGetChecked(const ALV: TCustomListView; const AIndex: Integer;
      const AItem: TListItem): Boolean; override;
    class function  ItemGetPosition(const ALV: TCustomListView;
      const AIndex: Integer): TPoint; override;
    class function  ItemGetState(const ALV: TCustomListView; const AIndex: Integer;
      const AItem: TListItem; const AState: TListItemState;
      out AIsSet: Boolean): Boolean; override;
    class function  ItemGetStates(const ALV: TCustomListView; const AIndex: Integer;
      out AStates: TListItemStates): Boolean; override;
    class procedure ItemInsert(const ALV: TCustomListView; const AIndex: Integer;
      const AItem: TListItem); override;
    class procedure ItemSetChecked(const ALV: TCustomListView; const AIndex: Integer;
      const AItem: TListItem; const AChecked: Boolean); override;
    class procedure ItemSetImage(const ALV: TCustomListView; const AIndex: Integer;
      const AItem: TListItem; const ASubIndex, AImageIndex: Integer); override;
    class function  ItemSetPosition(const ALV: TCustomListView; const AIndex: Integer;
      const ANewPosition: TPoint): Boolean; override;
    class procedure ItemSetStateImage(const ALV: TCustomListView; const AIndex: Integer;
      const AItem: TListItem; const ASubIndex, AStateImageIndex: Integer); override;
    class procedure ItemSetState(const ALV: TCustomListView; const AIndex: Integer;
      const AItem: TListItem; const AState: TListItemState;
      const AIsSet: Boolean); override;
    class procedure ItemSetText(const ALV: TCustomListView; const AIndex: Integer;
      const AItem: TListItem; const ASubIndex: Integer; const AText: String); override;
    class procedure ItemShow(const ALV: TCustomListView; const AIndex: Integer;
      const AItem: TListItem; const PartialOK: Boolean); override;
    class procedure ItemUpdate(const ALV: TCustomListView; const AIndex: Integer;
      const AItem: TListItem); override;

    // whole control
    class procedure BeginUpdate(const ALV: TCustomListView); override;
    class procedure EndUpdate(const ALV: TCustomListView); override;
    class function  GetBoundingRect(const ALV: TCustomListView): TRect; override;
    class function  GetDropTarget(const ALV: TCustomListView): Integer; override;
    class function  GetFocused(const ALV: TCustomListView): Integer; override;
    class function  GetHitTestInfoAt(const ALV: TCustomListView; X, Y: Integer): THitTests; override;
    class function  GetHoverTime(const ALV: TCustomListView): Integer; override;
    class function  GetItemAt(const ALV: TCustomListView; x, y: integer): Integer; override;
    class function  GetSelCount(const ALV: TCustomListView): Integer; override;
    class function  GetSelection(const ALV: TCustomListView): Integer; override;
    class function  GetTopItem(const ALV: TCustomListView): Integer; override;
    class function  GetViewOrigin(const ALV: TCustomListView): TPoint; override;
    class function  GetVisibleRowCount(const ALV: TCustomListView): Integer; override;
    class function  GetNextItem(const ALV: TCustomListView; const StartItem: TListItem;
      const Direction: TSearchDirection; const States: TListItemStates): TListItem; override;
    class procedure SelectAll(const ALV: TCustomListView; const AIsSet: Boolean); override;
    class procedure SetAllocBy(const ALV: TCustomListView; const AValue: Integer); override;
    class procedure SetDefaultItemHeight(const ALV: TCustomListView; const AValue: Integer); override;
    class procedure SetHotTrackStyles(const ALV: TCustomListView;
      const AValue: TListHotTrackStyles); override;
    class procedure SetHoverTime(const ALV: TCustomListView; const AValue: Integer); override;
    class procedure SetIconArrangement(const ALV: TCustomListView;
      const AValue: TIconArrangement); override;
    class procedure SetImageList(const ALV: TCustomListView;
      const AList: TListViewImageList; const AValue: TCustomImageListResolution); override;
    class procedure SetItemsCount(const ALV: TCustomListView; const Avalue: Integer); override;
    class procedure SetOwnerData(const ALV: TCustomListView; const AValue: Boolean); override;
    class procedure SetProperty(const ALV: TCustomListView; const AProp: TListViewProperty;
      const AIsSet: Boolean); override;
    class procedure SetProperties(const ALV: TCustomListView;
      const AProps: TListViewProperties); override;
    class procedure SetScrollBars(const ALV: TCustomListView; const AValue: TScrollStyle); override;
    class procedure SetSort(const ALV: TCustomListView; const AType: TSortType;
      const AColumn: Integer; const ASortDirection: TSortDirection); override;
    class procedure SetViewOrigin(const ALV: TCustomListView; const AValue: TPoint); override;
    class procedure SetViewStyle(const ALV: TCustomListView; const Avalue: TViewStyle); override;
    class function  RestoreItemCheckedAfterSort(const ALV: TCustomListView): Boolean; override;
    class function  GetFirstSelected(const ALV: TCustomListView): TListItem; override;
    class procedure InitMultiSelList(const ALV: TCustomListView; AEnable: Boolean); override;
    class procedure UpdateMultiSelList(const ALV: TCustomListView; AItem: TListItem;
      Add: Boolean); override;
    class function  MustHideEditor(const ALV: TCustomListView; ASelectedIdx: Integer): Boolean; override;
  end;

  { TCDWSCustomCalendar -- TCustomCalendar has no paint code: the
    widgetset draws the month view and owns the shown date, which the
    LCL reads back through GetDateTime.  Without a registered class the
    LCL calls SetProps on a nil class and jumps to address 0. }

  TCDWSCustomCalendar = class(TWSCustomCalendar)
  public
    class procedure InjectCDControl(const AWinControl: TWinControl;
      var ACDControlField: TCDControl);
  published
    class function  CreateHandle(const AWinControl: TWinControl;
      const AParams: TCreateParams): TLCLHandle; override;
    class procedure DestroyHandle(const AWinControl: TWinControl); override;
    class procedure ShowHide(const AWinControl: TWinControl); override;
    class procedure GetPreferredSize(const AWinControl: TWinControl;
      var PreferredWidth, PreferredHeight: integer;
      WithThemeSpace: Boolean); override;

    class function  GetDateTime(const ACalendar: TCustomCalendar): TDateTime; override;
    class function  HitTest(const ACalendar: TCustomCalendar;
      const APoint: TPoint): TCalendarPart; override;
    class function  GetCurrentView(const ACalendar: TCustomCalendar): TCalendarView; override;
    class procedure SetDateTime(const ACalendar: TCustomCalendar;
      const ADateTime: TDateTime); override;
    class procedure SetDisplaySettings(const ACalendar: TCustomCalendar;
      const ADisplaySettings: TDisplaySettings); override;
    class procedure SetFirstDayOfWeek(const ACalendar: TCustomCalendar;
      const ADayOfWeek: TCalDayOfWeek); override;
    class procedure SetMinMaxDate(const ACalendar: TCustomCalendar;
      AMinDate, AMaxDate: TDateTime); override;
    class procedure RemoveMinMaxDates(const ACalendar: TCustomCalendar); override;
  end;

  { TCDWSListView }

  TCDWSListView = class(TCDWSCustomListView)
  published
  end;

  { TCDWSProgressBar }

  TCDWSProgressBar = class(TWSProgressBar)
  public
    class procedure InjectCDControl(const AWinControl: TWinControl; var ACDControlField: TCDControl);
  published
    class function CreateHandle(const AWinControl: TWinControl; const AParams: TCreateParams): TLCLHandle; override;
    class procedure ShowHide(const AWinControl: TWinControl); override;
    class procedure ApplyChanges(const AProgressBar: TCustomProgressBar); override;
    class procedure SetPosition(const AProgressBar: TCustomProgressBar; const NewPosition: integer); override;
    class procedure SetStyle(const AProgressBar: TCustomProgressBar; const NewStyle: TProgressBarStyle); override;
  end;

  { TCDWSCustomUpDown }

  TCDWSCustomUpDown = class(TWSCustomUpDown)
  published
  end;

  { TCDWSUpDown }

  TCDWSUpDown = class(TWSUpDown)
  published
  end;

  { TCDWSToolButton }

  TCDWSToolButton = class(TWSToolButton)
  published
  end;

  { TCDWSToolBar registers the toolbar as a customdrawn container,
    matching what every non-native LCL backend ships (qt / cocoa create
    a TCustomControl-equivalent here). The bar's TToolButton children
    are TGraphicControls and paint themselves on the toolbar's canvas;
    the toolbar hosts them and stripes the background. }

  TCDWSToolBar = class(TWSToolBar)
  published
    class function CreateHandle(const AWinControl: TWinControl;
      const AParams: TCreateParams): TLCLHandle; override;
  end;

  { TCDWSTrackBar }

  TCDWSTrackBar = class(TWSTrackBar)
  public
    class procedure InjectCDControl(const AWinControl: TWinControl; var ACDControlField: TCDControl);
  published
    class function  CreateHandle(const AWinControl: TWinControl; const AParams: TCreateParams): TLCLHandle; override;
    class procedure ShowHide(const AWinControl: TWinControl); override;
    class procedure ApplyChanges(const ATrackBar: TCustomTrackBar); override;
    class function  GetPosition(const ATrackBar: TCustomTrackBar): integer; override;
    class procedure SetPosition(const ATrackBar: TCustomTrackBar; const NewPosition: integer); override;
    class procedure SetOrientation(const ATrackBar: TCustomTrackBar; const AOrientation: TTrackBarOrientation); override;
  end;

  { TCDWSCustomTreeView }

  TCDWSCustomTreeView = class(TWSCustomTreeView)
  published
  end;

  { TCDWSTreeView }

  TCDWSTreeView = class(TWSTreeView)
  published
  end;


implementation

{ TCDWSCustomPage }

{ Each LCL TTabSheet gets its own TCDWinControl. The previous design
  shared the parent TPageControl's handle, which collapsed every
  tab sheet's children into a single flat children list -- so the
  per-control Visible check at paint time passed for every kid,
  hit-testing couldn't tell which tab a child belonged to, and focus
  traversal saw all kids of all tabs at the same level. With a real
  per-sheet handle, setting TTabSheet.Visible := False naturally
  hides that sheet's whole subtree and the rest of the LCL
  hierarchy / paint / hit-test logic can use the existing control tree.
  The page-tab visual
  (the headers and the active-tab indicator) is still owned by the
  injected TCDIntfPageControl on the TPageControl's handle, so the
  TCDWSCustomTabControl.AddPage call still drives the per-tab visual
  state independently of where the TabSheet's own children live. }
class function TCDWSCustomPage.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
end;

{ TCDWSToolBar }

class function TCDWSToolBar.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
end;

{ TCDWSCustomTabControl }

class procedure TCDWSCustomTabControl.InjectCDControl(
  const AWinControl: TWinControl; var ACDControlField: TCDControl);
begin
  ACDControlField := TCDIntfPageControl.Create(AWinControl);
  TCDIntfPageControl(ACDControlField).LCLControl := TCustomTabControl(AWinControl);
  ACDControlField.Parent := AWinControl;
  ACDControlField.Align := alClient;
  {$ifdef VerboseCDInjectedControlNames}ACDControlField.Name := 'CustomDrawnInternal_' + AWinControl.Name;{$endif}
end;

class function TCDWSCustomTabControl.CreateHandle(
  const AWinControl: TWinControl; const AParams: TCreateParams): TLCLHandle;
var
  lCDWinControl: TCDWinControl;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
  lCDWinControl := TCDWinControl(Result);
end;

class procedure TCDWSCustomTabControl.ShowHide(const AWinControl: TWinControl);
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

class procedure TCDWSCustomTabControl.AddPage(
  const ATabControl: TCustomTabControl; const AChild: TCustomPage;
  const AIndex: integer);
var
  lCDWinControl: TCDWinControl;
  lCDPC: TCDPageControl;
  R: TRect;
  i: Integer;
  lPage: TCustomPage;
begin
  lCDWinControl := TCDWinControl(ATabControl.Handle);

  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(ATabControl, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;

  lCDPC := TCDPageControl(lCDWinControl.CDControl);
  lCDPC.InsertPage(AIndex, AChild.Caption);

  { The injected TCDIntfPageControl (alClient) draws the whole tab
    control: strip + frame + content background, occupying the page
    control's full client area. Pages need to land inside the frame
    (below the strip), so push them in with BorderSpacing. The drawer
    tells us where the content area lives via GetClientArea -- the
    same source the injected itself uses to position its own CD-side
    TCDTabSheets in TCDPageControl.PositionTabSheet -- so the LCL
    pages are aligned identically to the visual frame the injected
    paints. (Win32 achieves the same by overriding ClientRect
    globally; here ClientRect stays the full rect so the injected
    keeps full bounds, and the offset is applied per-page instead.) }
  R := lCDPC.GetTabContentRect(Size(ATabControl.Width, ATabControl.Height));
  for i := 0 to ATabControl.PageCount - 1 do
  begin
    lPage := ATabControl.Page[i];
    lPage.BorderSpacing.Top    := R.Top;
    lPage.BorderSpacing.Left   := R.Left;
    lPage.BorderSpacing.Right  := ATabControl.Width  - R.Right;
    lPage.BorderSpacing.Bottom := ATabControl.Height - R.Bottom;
  end;
end;

class procedure TCDWSCustomTabControl.MovePage(
  const ATabControl: TCustomTabControl; const AChild: TCustomPage;
  const NewIndex: integer);
begin
  inherited MovePage(ATabControl, AChild, NewIndex);
end;

class procedure TCDWSCustomTabControl.RemovePage(
  const ATabControl: TCustomTabControl; const AIndex: integer);
begin
  inherited RemovePage(ATabControl, AIndex);
end;

class function TCDWSCustomTabControl.GetCapabilities: TCTabControlCapabilities;
begin
  Result:=inherited GetCapabilities;
end;

class function TCDWSCustomTabControl.GetDesignInteractive(
  const AWinControl: TWinControl; AClientPos: TPoint): Boolean;
begin
  Result:=inherited GetDesignInteractive(AWinControl, AClientPos);
end;

class function TCDWSCustomTabControl.GetTabIndexAtPos(
  const ATabControl: TCustomTabControl; const AClientPos: TPoint): integer;
begin
  Result:=inherited GetTabIndexAtPos(ATabControl, AClientPos);
end;

class function TCDWSCustomTabControl.GetTabRect(
  const ATabControl: TCustomTabControl; const AIndex: Integer): TRect;
begin
  Result:=inherited GetTabRect(ATabControl, AIndex);
end;

class procedure TCDWSCustomTabControl.SetPageIndex(
  const ATabControl: TCustomTabControl; const AIndex: integer);
var
  lCDWinControl: TCDWinControl;
begin
  inherited SetPageIndex(ATabControl, AIndex);
  { Sync the injected TCDPageControl's drawn tab-indicator with the
    LCL-side PageIndex. Without this, programmatic / keyboard
    (Ctrl+Tab) changes update FPageIndex and toggle TabSheet.Visible
    correctly but the injected control's tab header keeps highlighting
    the old tab. (The mouse-click path syncs in the other direction
    via TCDIntfPageControl.MouseDown.) }
  if ATabControl.HandleAllocated then
  begin
    lCDWinControl := TCDWinControl(ATabControl.Handle);
    if (lCDWinControl <> nil) and (lCDWinControl.CDControl is TCDPageControl)
    then
      TCDPageControl(lCDWinControl.CDControl).PageIndex := AIndex;
  end;
end;

class procedure TCDWSCustomTabControl.SetTabCaption(
  const ATabControl: TCustomTabControl; const AChild: TCustomPage;
  const AText: string);
begin
  inherited SetTabCaption(ATabControl, AChild, AText);
end;

class procedure TCDWSCustomTabControl.SetTabPosition(
  const ATabControl: TCustomTabControl; const ATabPosition: TTabPosition);
begin
  inherited SetTabPosition(ATabControl, ATabPosition);
end;

class procedure TCDWSCustomTabControl.ShowTabs(
  const ATabControl: TCustomTabControl; AShowTabs: boolean);
begin
  inherited ShowTabs(ATabControl, AShowTabs);
end;

class procedure TCDWSCustomTabControl.UpdateProperties(
  const ATabControl: TCustomTabControl);
begin
  inherited UpdateProperties(ATabControl);
end;

{ TCDWSStatusBar }

function CDStatusBarFromLCL(const AStatusBar: TStatusBar): TCDStatusBar;
var
  WSCtrl: TCDWinControl;
begin
  Result := nil;
  if (AStatusBar = nil) or (AStatusBar.Handle = 0) then Exit;
  WSCtrl := TCDWinControl(AStatusBar.Handle);
  if (WSCtrl = nil) or (WSCtrl.CDControl = nil) then Exit;
  if WSCtrl.CDControl is TCDStatusBar then
    Result := TCDStatusBar(WSCtrl.CDControl);
end;

class procedure TCDWSStatusBar.InjectCDControl(const AWinControl: TWinControl;
  var ACDControlField: TCDControl);
var
  LCL: TStatusBar;
  Inj: TCDIntfStatusBar;
begin
  LCL := TStatusBar(AWinControl);
  Inj := TCDIntfStatusBar(ACDControlField);
  Inj.LCLControl   := LCL;
  Inj.Parent       := AWinControl;
  Inj.Align        := alClient;
  Inj.PanelsRef    := LCL.Panels;
  Inj.SimpleText   := LCL.SimpleText;
  Inj.SimplePanel  := LCL.SimplePanel;
  Inj.SizeGrip     := LCL.SizeGrip;
  {$ifdef VerboseCDInjectedControlNames}
  Inj.Name := 'CustomDrawnInternal_' + AWinControl.Name;
  {$endif}
end;

class function TCDWSStatusBar.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
var
  lCDWinControl: TCDWinControl;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
  lCDWinControl := TCDWinControl(Result);
  lCDWinControl.CDControl := TCDIntfStatusBar.Create(AWinControl);
end;

class procedure TCDWSStatusBar.DestroyHandle(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  lCDWinControl.CDControl.Free;
  lCDWinControl.Free;
end;

class procedure TCDWSStatusBar.ShowHide(const AWinControl: TWinControl);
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

class procedure TCDWSStatusBar.GetPreferredSize(const AWinControl: TWinControl;
  var PreferredWidth, PreferredHeight: integer; WithThemeSpace: Boolean);
var
  Bar: TStatusBar;
  TextH, Pad: Integer;
begin
  { Width=0 so AutoSize only constrains height; the LCL anchors the bar
    to alBottom and stretches it horizontally. Height tracks the bar's
    own font -- TextHeight returns a count for the current rendering
    surface (already DPI-aware via the font system), and the padding
    is also DPI-adjusted to match the drawer's per-DPI vertical
    spacing (2 sunken-top edge + 2 above text + 2 below). }
  PreferredWidth := 0;
  Bar := TStatusBar(AWinControl);
  Bar.Canvas.Font.Assign(Bar.Font);
  TextH := Bar.Canvas.TextHeight('Wg');
  Pad := 0;
  if Screen.PixelsPerInch <= 125 then Pad := 6
  else Pad := Round(6 * Screen.PixelsPerInch / 125);
  if TextH < 1 then TextH := 14 + Pad - 6;
  PreferredHeight := TextH + Pad;
end;

class procedure TCDWSStatusBar.PanelUpdate(const AStatusBar: TStatusBar;
  PanelIndex: integer);
var
  CD: TCDStatusBar;
begin
  CD := CDStatusBarFromLCL(AStatusBar);
  if CD <> nil then CD.Invalidate;
end;

class procedure TCDWSStatusBar.SetPanelText(const AStatusBar: TStatusBar;
  PanelIndex: integer);
var
  CD: TCDStatusBar;
begin
  CD := CDStatusBarFromLCL(AStatusBar);
  if CD <> nil then CD.Invalidate;
end;

class procedure TCDWSStatusBar.SetSizeGrip(const AStatusBar: TStatusBar;
  SizeGrip: Boolean);
var
  CD: TCDStatusBar;
begin
  CD := CDStatusBarFromLCL(AStatusBar);
  if CD <> nil then
  begin
    CD.SizeGrip := SizeGrip;
    CD.Invalidate;
  end;
end;

class procedure TCDWSStatusBar.Update(const AStatusBar: TStatusBar);
var
  CD: TCDStatusBar;
begin
  CD := CDStatusBarFromLCL(AStatusBar);
  if CD <> nil then CD.Invalidate;
end;



{ TCDWSTrackBar }

class procedure TCDWSTrackBar.InjectCDControl(const AWinControl: TWinControl; var ACDControlField: TCDControl);
begin
  ACDControlField := TCDIntfTrackBar.Create(AWinControl);
  TCDIntfTrackBar(ACDControlField).LCLControl := TCustomTrackBar(AWinControl);
  ACDControlField.Parent := AWinControl;
  ACDControlField.Align := alClient;
  {$ifdef VerboseCDInjectedControlNames}ACDControlField.Name := 'CustomDrawnInternal_' + AWinControl.Name;{$endif}
end;

class function TCDWSTrackBar.CreateHandle(const AWinControl: TWinControl; const AParams: TCreateParams): TLCLHandle;
var
  lCDWinControl: TCDWinControl;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
  lCDWinControl := TCDWinControl(Result);
end;

class procedure TCDWSTrackBar.ShowHide(const AWinControl: TWinControl);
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

class procedure TCDWSTrackBar.ApplyChanges(const ATrackBar: TCustomTrackBar);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(ATrackBar.Handle);

  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(ATrackBar, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;

  { Sync the range as well as the position: the injected CD control starts
    with TCDPositionedControl defaults (Min=0, Max=10), so a different range
    would clamp Position and draw the slider at the wrong tick. Choose the
    setter order so neither bound is clamped against the previous opposite
    bound. PageSize is intentionally not forwarded: TCDTrackBar uses the
    positioned-control convention where PageSize > 0 clamps Position to
    Max - PageSize, while the LCL trackbar allows Position = Max. }
  if ATrackBar.Max >= TCDTrackBar(lCDWinControl.CDControl).Min then
  begin
    TCDTrackBar(lCDWinControl.CDControl).Max := ATrackBar.Max;
    TCDTrackBar(lCDWinControl.CDControl).Min := ATrackBar.Min;
  end
  else
  begin
    TCDTrackBar(lCDWinControl.CDControl).Min := ATrackBar.Min;
    TCDTrackBar(lCDWinControl.CDControl).Max := ATrackBar.Max;
  end;
  TCDTrackBar(lCDWinControl.CDControl).Position := ATrackBar.Position;
  TCDTrackBar(lCDWinControl.CDControl).Orientation := ATrackBar.Orientation;

{  QtTrackBar.BeginUpdate;
  try
    QtTrackBar.setRange(ATrackBar.Min, ATrackBar.Max);

    if ATrackBar.TickStyle = tsNone then
      QtTrackBar.SetTickPosition(QSliderNoTicks)
    else
      QtTrackBar.SetTickPosition(TickMarkToQtSliderTickPositionMap[ATrackBar.TickMarks]);

    if QtTrackBar.getPageStep <> ATrackBar.PageSize then
      QtTrackBar.setPageStep(ATrackBar.PageSize);
    if QtTrackBar.getTickInterval <> ATrackBar.Frequency then
      QtTrackBar.setTickInterval(ATrackBar.Frequency);
    if QtTrackBar.getSliderPosition <> ATrackBar.Position then
      QtTrackBar.setSliderPosition(ATrackBar.Position);

    if (QtTrackBar.getOrientation <>
      TrackBarOrientationToQtOrientationMap[ATrackBar.Orientation])
      or TrackBarReversed(ATrackBar, QtTrackBar) then
    begin
      QtTrackBar.Hide;
      QtTrackBar.setOrientation(TrackBarOrientationToQtOrientationMap[ATrackBar.Orientation]);
      if ATrackBar.Orientation = trHorizontal then
        QtTrackBar.setInvertedAppereance(ATrackBar.Reversed)
      else
        {make it delphi and msdn compatibile when vertical then 0 = top}
        QtTrackBar.setInvertedAppereance(not ATrackBar.Reversed);
      QtTrackBar.setInvertedControls(False);
      QtTrackBar.Show;
    end;
  finally
    QtTrackBar.EndUpdate;
  end;}
end;

class function  TCDWSTrackBar.GetPosition(const ATrackBar: TCustomTrackBar): integer;
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(ATrackBar.Handle);

  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(ATrackBar, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;

  Result := TCDTrackBar(lCDWinControl.CDControl).Position;
end;

class procedure TCDWSTrackBar.SetPosition(const ATrackBar: TCustomTrackBar; const NewPosition: integer);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(ATrackBar.Handle);

  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(ATrackBar, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;

  TCDTrackBar(lCDWinControl.CDControl).Position := NewPosition;
end;

class procedure TCDWSTrackBar.SetOrientation(const ATrackBar: TCustomTrackBar;
  const AOrientation: TTrackBarOrientation);
begin
  { Forward to ApplyChanges so the injected TCDIntfTrackBar receives the new
    Orientation (and the current range/position), just like ProgressBar does
    for its orientation. }
  ApplyChanges(ATrackBar);
end;

{ TCDWSProgressBar }

class procedure TCDWSProgressBar.InjectCDControl(const AWinControl: TWinControl; var ACDControlField: TCDControl);
begin
  ACDControlField := TCDIntfProgressBar.Create(AWinControl);
  TCDIntfProgressBar(ACDControlField).LCLControl := TCustomProgressBar(AWinControl);
  ACDControlField.Parent := AWinControl;
  ACDControlField.Align := alClient;
  {$ifdef VerboseCDInjectedControlNames}ACDControlField.Name := 'CustomDrawnInternal_' + AWinControl.Name;{$endif}
end;

class function TCDWSProgressBar.CreateHandle(const AWinControl: TWinControl; const AParams: TCreateParams): TLCLHandle;
var
  lCDWinControl: TCDWinControl;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
  lCDWinControl := TCDWinControl(Result);
end;

class procedure TCDWSProgressBar.ShowHide(const AWinControl: TWinControl);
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

class procedure TCDWSProgressBar.ApplyChanges(const AProgressBar: TCustomProgressBar);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AProgressBar.Handle);

  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(AProgressBar, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;

  TCDProgressBar(lCDWinControl.CDControl).Min := AProgressBar.Min;
  TCDProgressBar(lCDWinControl.CDControl).Max := AProgressBar.Max;
  TCDProgressBar(lCDWinControl.CDControl).Position := AProgressBar.Position;
  TCDProgressBar(lCDWinControl.CDControl).Orientation := AProgressBar.Orientation;
  TCDProgressBar(lCDWinControl.CDControl).Smooth := AProgressBar.Smooth;
  TCDProgressBar(lCDWinControl.CDControl).BarShowText := AProgressBar.BarShowText;
  TCDProgressBar(lCDWinControl.CDControl).Style := AProgressBar.Style;

{  // AProgressBar.Smooth is not supported by qt

  case AProgressBar.Orientation of
    pbVertical:
      begin
        QtProgressBar.setOrientation(QtVertical);
        QtProgressBar.setInvertedAppearance(False);
      end;
    pbRightToLeft:
      begin
        QtProgressBar.setOrientation(QtHorizontal);
        QtProgressBar.setInvertedAppearance(True);
      end;
    pbTopDown:
      begin
        QtProgressBar.setOrientation(QtVertical);
        QtProgressBar.setInvertedAppearance(True);
      end;
  else { pbHorizontal is default }
    begin
      QtProgressBar.setOrientation(QtHorizontal);
      QtProgressBar.setInvertedAppearance(False);
    end;
  end;

  QtProgressBar.setTextVisible(AProgressBar.BarShowText);

  // The position, minumum and maximum values
  SetRangeStyle(QtProgressBar, AProgressBar.Style,
    AProgressBar.Min, AProgressBar.Max,
    csDesigning in AProgressBar.ComponentState);
  QtProgressBar.BeginUpdate;
  QtProgressBar.setValue(AProgressBar.Position);
  QtProgressBar.EndUpdate;}
end;

class procedure TCDWSProgressBar.SetPosition(const AProgressBar: TCustomProgressBar; const NewPosition: integer);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AProgressBar.Handle);

  if not lCDWinControl.CDControlInjected then
  begin
    InjectCDControl(AProgressBar, lCDWinControl.CDControl);
    lCDWinControl.CDControlInjected := True;
  end;

  TCDProgressBar(lCDWinControl.CDControl).Position := NewPosition;
end;

class procedure TCDWSProgressBar.SetStyle(const AProgressBar: TCustomProgressBar;
  const NewStyle: TProgressBarStyle);
begin
  ApplyChanges(AProgressBar);
end;



{ TCDWSCustomCalendar }

function CDCalendarFromLCL(const ACal: TCustomCalendar): TCDCalendar;
var
  WSCtrl: TCDWinControl;
begin
  Result := nil;
  if (ACal = nil) or (ACal.Handle = 0) then Exit;
  WSCtrl := TCDWinControl(ACal.Handle);
  if (WSCtrl = nil) or (WSCtrl.CDControl = nil) then Exit;
  if WSCtrl.CDControl is TCDCalendar then
    Result := TCDCalendar(WSCtrl.CDControl);
end;

class procedure TCDWSCustomCalendar.InjectCDControl(const AWinControl: TWinControl;
  var ACDControlField: TCDControl);
var
  Cal: TCustomCalendar;
  Inj: TCDCalendar;
begin
  Cal := TCustomCalendar(AWinControl);
  Inj := TCDCalendar(ACDControlField);
  Inj.LCLCalendar := Cal;
  Inj.Parent := AWinControl;
  Inj.Align := alClient;
  Inj.Font.Assign(Cal.Font);
  Inj.Display := Cal.DisplaySettings;
  Inj.FirstDow := Cal.FirstDayOfWeek;
  Inj.SelectedDate := Cal.DateTime;
end;

class function TCDWSCustomCalendar.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
var
  lCDWinControl: TCDWinControl;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
  lCDWinControl := TCDWinControl(Result);
  lCDWinControl.CDControl := TCDCalendar.Create(AWinControl);
end;

class procedure TCDWSCustomCalendar.DestroyHandle(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  lCDWinControl.CDControl.Free;
  lCDWinControl.Free;
end;

class procedure TCDWSCustomCalendar.ShowHide(const AWinControl: TWinControl);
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

class procedure TCDWSCustomCalendar.GetPreferredSize(const AWinControl: TWinControl;
  var PreferredWidth, PreferredHeight: integer; WithThemeSpace: Boolean);
begin
  PreferredWidth := 0;
  PreferredHeight := 0;
end;

class function TCDWSCustomCalendar.GetDateTime(
  const ACalendar: TCustomCalendar): TDateTime;
var
  L: TCDCalendar;
begin
  { Must not read ACalendar.DateTime: that getter calls back into here. }
  L := CDCalendarFromLCL(ACalendar);
  if L <> nil then Result := L.SelectedDate else Result := Now;
end;

class function TCDWSCustomCalendar.HitTest(const ACalendar: TCustomCalendar;
  const APoint: TPoint): TCalendarPart;
var
  L: TCDCalendar;
begin
  Result := cpNoWhere;
  L := CDCalendarFromLCL(ACalendar);
  if L = nil then Exit;
  if L.CellAt(APoint.X, APoint.Y) >= 0 then
    Result := cpDate;
end;

class function TCDWSCustomCalendar.GetCurrentView(
  const ACalendar: TCustomCalendar): TCalendarView;
begin
  Result := cvMonth;
end;

class procedure TCDWSCustomCalendar.SetDateTime(const ACalendar: TCustomCalendar;
  const ADateTime: TDateTime);
var
  L: TCDCalendar;
begin
  L := CDCalendarFromLCL(ACalendar);
  if L <> nil then L.SelectedDate := ADateTime;
end;

class procedure TCDWSCustomCalendar.SetDisplaySettings(
  const ACalendar: TCustomCalendar; const ADisplaySettings: TDisplaySettings);
var
  L: TCDCalendar;
begin
  L := CDCalendarFromLCL(ACalendar);
  if L <> nil then
  begin
    L.Display := ADisplaySettings;
    L.Invalidate;
  end;
end;

class procedure TCDWSCustomCalendar.SetFirstDayOfWeek(
  const ACalendar: TCustomCalendar; const ADayOfWeek: TCalDayOfWeek);
var
  L: TCDCalendar;
begin
  L := CDCalendarFromLCL(ACalendar);
  if L <> nil then
  begin
    L.FirstDow := ADayOfWeek;
    L.Invalidate;
  end;
end;

class procedure TCDWSCustomCalendar.SetMinMaxDate(const ACalendar: TCustomCalendar;
  AMinDate, AMaxDate: TDateTime);
var
  L: TCDCalendar;
begin
  L := CDCalendarFromLCL(ACalendar);
  if L <> nil then
  begin
    L.MinDate := AMinDate;
    L.MaxDate := AMaxDate;
    L.HasMin := True;
    L.HasMax := True;
  end;
end;

class procedure TCDWSCustomCalendar.RemoveMinMaxDates(
  const ACalendar: TCustomCalendar);
var
  L: TCDCalendar;
begin
  L := CDCalendarFromLCL(ACalendar);
  if L <> nil then
  begin
    L.HasMin := False;
    L.HasMax := False;
  end;
end;

{ TCDWSCustomListView }

{ ViewStyle sits in the protected section of TCustomListView. }
type
  TCDLVPropAccess = class(TCustomListView)
  public
    property ViewStyle;
  end;

function CDLVAcc(ALV: TCustomListView): TCDLVPropAccess; inline;
begin
  Result := TCDLVPropAccess(ALV);
end;

function CDListViewFromLCL(const ALV: TCustomListView): TCDListView;
var
  WSCtrl: TCDWinControl;
begin
  Result := nil;
  if (ALV = nil) or (ALV.Handle = 0) then Exit;
  WSCtrl := TCDWinControl(ALV.Handle);
  if (WSCtrl = nil) or (WSCtrl.CDControl = nil) then Exit;
  if WSCtrl.CDControl is TCDListView then
    Result := TCDListView(WSCtrl.CDControl);
end;

{ Every setter funnels through here: the painter reads the live
  TListItems / TListColumns, so a redraw is all that is required. }
procedure LVChanged(const ALV: TCustomListView);
var
  L: TCDListView;
begin
  L := CDListViewFromLCL(ALV);
  if L <> nil then L.InvalidateScrollBars;
end;

class procedure TCDWSCustomListView.InjectCDControl(const AWinControl: TWinControl;
  var ACDControlField: TCDControl);
var
  LV: TCustomListView;
  Inj: TCDListView;
begin
  LV := TCustomListView(AWinControl);
  Inj := TCDListView(ACDControlField);
  Inj.LCLListView := LV;
  Inj.Parent := AWinControl;
  Inj.Align := alClient;
  Inj.ViewStyle := CDLVAcc(LV).ViewStyle;
  Inj.ShowColumnHeader := CDLVAcc(LV).ViewStyle = vsReport;
  Inj.Color := LV.Color;
  Inj.Font.Assign(LV.Font);
end;

class function TCDWSCustomListView.CreateHandle(const AWinControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
var
  lCDWinControl: TCDWinControl;
begin
  Result := TCDWSWinControl.CreateHandle(AWinControl, AParams);
  lCDWinControl := TCDWinControl(Result);
  lCDWinControl.CDControl := TCDListView.Create(AWinControl);
end;

class procedure TCDWSCustomListView.DestroyHandle(const AWinControl: TWinControl);
var
  lCDWinControl: TCDWinControl;
begin
  lCDWinControl := TCDWinControl(AWinControl.Handle);
  lCDWinControl.CDControl.Free;
  lCDWinControl.Free;
end;

class procedure TCDWSCustomListView.ShowHide(const AWinControl: TWinControl);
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

class procedure TCDWSCustomListView.GetPreferredSize(const AWinControl: TWinControl;
  var PreferredWidth, PreferredHeight: integer; WithThemeSpace: Boolean);
begin
  { Keep the design-time bounds: autosizing a list view to its content
    would collapse it on an empty model. }
  PreferredWidth := 0;
  PreferredHeight := 0;
end;

{ columns }

class procedure TCDWSCustomListView.ColumnDelete(const ALV: TCustomListView;
  const AIndex: Integer);
var
  L: TCDListView;
begin
  L := CDListViewFromLCL(ALV);
  if L <> nil then L.ResetColWidths;
  LVChanged(ALV);
end;

class function TCDWSCustomListView.ColumnGetWidth(const ALV: TCustomListView;
  const AIndex: Integer; const AColumn: TListColumn): Integer;
var
  L: TCDListView;
begin
  { Never read AColumn.Width here: its getter calls straight back into
    this method.  The cache is authoritative. }
  L := CDListViewFromLCL(ALV);
  if L <> nil then
    Result := L.GetColWidth(AIndex)
  else if AColumn <> nil then
    Result := AColumn.MinWidth
  else
    Result := 80;
  if Result <= 0 then Result := 80;
end;

class procedure TCDWSCustomListView.ColumnInsert(const ALV: TCustomListView;
  const AIndex: Integer; const AColumn: TListColumn);
var
  L: TCDListView;
begin
  L := CDListViewFromLCL(ALV);
  if (L <> nil) and (AColumn <> nil) then
    L.SetColWidth(AIndex, AColumn.MinWidth);
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.ColumnMove(const ALV: TCustomListView;
  const AOldIndex, ANewIndex: Integer; const AColumn: TListColumn);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.ColumnSetAlignment(const ALV: TCustomListView;
  const AIndex: Integer; const AColumn: TListColumn; const AAlignment: TAlignment);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.ColumnSetAutoSize(const ALV: TCustomListView;
  const AIndex: Integer; const AColumn: TListColumn; const AAutoSize: Boolean);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.ColumnSetCaption(const ALV: TCustomListView;
  const AIndex: Integer; const AColumn: TListColumn; const ACaption: String);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.ColumnSetImage(const ALV: TCustomListView;
  const AIndex: Integer; const AColumn: TListColumn; const AImageIndex: Integer);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.ColumnSetMaxWidth(const ALV: TCustomListView;
  const AIndex: Integer; const AColumn: TListColumn; const AMaxWidth: Integer);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.ColumnSetMinWidth(const ALV: TCustomListView;
  const AIndex: Integer; const AColumn: TListColumn; const AMinWidth: integer);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.ColumnSetWidth(const ALV: TCustomListView;
  const AIndex: Integer; const AColumn: TListColumn; const AWidth: Integer);
var
  L: TCDListView;
begin
  L := CDListViewFromLCL(ALV);
  if L <> nil then L.SetColWidth(AIndex, AWidth);
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.ColumnSetVisible(const ALV: TCustomListView;
  const AIndex: Integer; const AColumn: TListColumn; const AVisible: Boolean);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.ColumnSetSortIndicator(const ALV: TCustomListView;
  const AIndex: Integer; const AColumn: TListColumn; const ASortIndicator: TSortIndicator);
begin
  LVChanged(ALV);
end;

{ items }

class procedure TCDWSCustomListView.ItemDelete(const ALV: TCustomListView;
  const AIndex: Integer);
begin
  LVChanged(ALV);
end;

class function TCDWSCustomListView.ItemDisplayRect(const ALV: TCustomListView;
  const AIndex, ASubItem: Integer; ACode: TDisplayCode): TRect;
var
  L: TCDListView;
begin
  Result := Rect(0, 0, 0, 0);
  L := CDListViewFromLCL(ALV);
  if L = nil then Exit;
  Result := L.RowRect(AIndex);
end;

class procedure TCDWSCustomListView.ItemExchange(const ALV: TCustomListView;
  AItem: TListItem; const AIndex1, AIndex2: Integer);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.ItemMove(const ALV: TCustomListView;
  AItem: TListItem; const AFromIndex, AToIndex: Integer);
begin
  LVChanged(ALV);
end;

class function TCDWSCustomListView.ItemGetChecked(const ALV: TCustomListView;
  const AIndex: Integer; const AItem: TListItem): Boolean;
begin
  { AItem.Checked reads back through this very method, so answering it
    from the item recurses forever.  False lets TListItem fall back to
    the LCL-side cached state, which is what the painter reads too. }
  Result := False;
end;

class function TCDWSCustomListView.ItemGetPosition(const ALV: TCustomListView;
  const AIndex: Integer): TPoint;
var
  L: TCDListView;
  R: TRect;
begin
  Result := Point(0, 0);
  L := CDListViewFromLCL(ALV);
  if L = nil then Exit;
  R := L.RowRect(AIndex);
  Result := Point(R.Left, R.Top);
end;

class function TCDWSCustomListView.ItemGetState(const ALV: TCustomListView;
  const AIndex: Integer; const AItem: TListItem; const AState: TListItemState;
  out AIsSet: Boolean): Boolean;
begin
  { Same re-entrancy trap as ItemGetChecked: AItem.Selected /
    AItem.Focused call back into here.  Unsupported => False. }
  AIsSet := False;
  Result := False;
end;

class function TCDWSCustomListView.ItemGetStates(const ALV: TCustomListView;
  const AIndex: Integer; out AStates: TListItemStates): Boolean;
begin
  AStates := [];
  Result := False;
end;

class procedure TCDWSCustomListView.ItemInsert(const ALV: TCustomListView;
  const AIndex: Integer; const AItem: TListItem);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.ItemSetChecked(const ALV: TCustomListView;
  const AIndex: Integer; const AItem: TListItem; const AChecked: Boolean);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.ItemSetImage(const ALV: TCustomListView;
  const AIndex: Integer; const AItem: TListItem; const ASubIndex,
  AImageIndex: Integer);
begin
  LVChanged(ALV);
end;

class function TCDWSCustomListView.ItemSetPosition(const ALV: TCustomListView;
  const AIndex: Integer; const ANewPosition: TPoint): Boolean;
begin
  { Icon positions are laid out by the painter, not stored. }
  Result := False;
end;

class procedure TCDWSCustomListView.ItemSetStateImage(const ALV: TCustomListView;
  const AIndex: Integer; const AItem: TListItem; const ASubIndex,
  AStateImageIndex: Integer);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.ItemSetState(const ALV: TCustomListView;
  const AIndex: Integer; const AItem: TListItem; const AState: TListItemState;
  const AIsSet: Boolean);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.ItemSetText(const ALV: TCustomListView;
  const AIndex: Integer; const AItem: TListItem; const ASubIndex: Integer;
  const AText: String);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.ItemShow(const ALV: TCustomListView;
  const AIndex: Integer; const AItem: TListItem; const PartialOK: Boolean);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.ItemUpdate(const ALV: TCustomListView;
  const AIndex: Integer; const AItem: TListItem);
begin
  LVChanged(ALV);
end;

{ whole control }

class procedure TCDWSCustomListView.BeginUpdate(const ALV: TCustomListView);
begin
end;

class procedure TCDWSCustomListView.EndUpdate(const ALV: TCustomListView);
begin
  LVChanged(ALV);
end;

class function TCDWSCustomListView.GetBoundingRect(const ALV: TCustomListView): TRect;
begin
  Result := Rect(0, 0, 0, 0);
  if ALV = nil then Exit;
  Result := Rect(0, 0, ALV.ClientWidth, ALV.ClientHeight);
end;

class function TCDWSCustomListView.GetDropTarget(const ALV: TCustomListView): Integer;
begin
  Result := -1;
end;

class function TCDWSCustomListView.GetFocused(const ALV: TCustomListView): Integer;
begin
  Result := -1;
  if (ALV <> nil) and (ALV.ItemFocused <> nil) then
    Result := ALV.ItemFocused.Index;
end;

class function TCDWSCustomListView.GetHitTestInfoAt(const ALV: TCustomListView;
  X, Y: Integer): THitTests;
var
  L: TCDListView;
begin
  Result := [];
  L := CDListViewFromLCL(ALV);
  if L = nil then Exit;
  if L.ItemAtY(Y) >= 0 then
  begin
    Include(Result, htOnItem);
    if (ALV <> nil) and ALV.Checkboxes and (X <= 20) then
      Include(Result, htOnStateIcon);
  end;
end;

class function TCDWSCustomListView.GetHoverTime(const ALV: TCustomListView): Integer;
begin
  Result := 1000;
end;

class function TCDWSCustomListView.GetItemAt(const ALV: TCustomListView;
  x, y: integer): Integer;
var
  L: TCDListView;
begin
  Result := -1;
  L := CDListViewFromLCL(ALV);
  if L <> nil then Result := L.ItemAtY(y);
end;

class function TCDWSCustomListView.GetSelCount(const ALV: TCustomListView): Integer;
var
  i: Integer;
begin
  Result := 0;
  if ALV = nil then Exit;
  for i := 0 to ALV.Items.Count - 1 do
    if ALV.Items[i].Selected then Inc(Result);
end;

class function TCDWSCustomListView.GetSelection(const ALV: TCustomListView): Integer;
var
  i: Integer;
begin
  { ALV.Selected would call back into GetSelection. }
  Result := -1;
  if ALV = nil then Exit;
  for i := 0 to ALV.Items.Count - 1 do
    if ALV.Items[i].Selected then Exit(i);
end;

class function TCDWSCustomListView.GetTopItem(const ALV: TCustomListView): Integer;
var
  L: TCDListView;
begin
  Result := 0;
  L := CDListViewFromLCL(ALV);
  if L <> nil then Result := L.TopItemIndex;
end;

class function TCDWSCustomListView.GetViewOrigin(const ALV: TCustomListView): TPoint;
begin
  Result := Point(0, 0);
end;

class function TCDWSCustomListView.GetVisibleRowCount(const ALV: TCustomListView): Integer;
var
  L: TCDListView;
begin
  Result := 0;
  L := CDListViewFromLCL(ALV);
  if L <> nil then Result := L.VisibleRowCount;
end;

class function TCDWSCustomListView.GetNextItem(const ALV: TCustomListView;
  const StartItem: TListItem; const Direction: TSearchDirection;
  const States: TListItemStates): TListItem;
var
  i, Step, Idx: Integer;
  It: TListItem;

  function Matches(AIt: TListItem): Boolean;
  begin
    Result := False;
    if AIt = nil then Exit;
    if (lisSelected in States) and not AIt.Selected then Exit;
    if (lisFocused in States) and not AIt.Focused then Exit;
    if (lisCut in States) and not AIt.Cut then Exit;
    Result := True;
  end;

begin
  Result := nil;
  if ALV = nil then Exit;
  if Direction = sdAll then Step := 1 else Step := 1;
  if StartItem = nil then
  begin
    if Direction = sdLeft then Exit;
    for i := 0 to ALV.Items.Count - 1 do
      if Matches(ALV.Items[i]) then Exit(ALV.Items[i]);
    Exit;
  end;
  Idx := StartItem.Index;
  if Direction = sdLeft then Step := -1;
  i := Idx + Step;
  while (i >= 0) and (i < ALV.Items.Count) do
  begin
    It := ALV.Items[i];
    if Matches(It) then Exit(It);
    Inc(i, Step);
  end;
end;

class procedure TCDWSCustomListView.SelectAll(const ALV: TCustomListView;
  const AIsSet: Boolean);
var
  i: Integer;
begin
  if ALV = nil then Exit;
  for i := 0 to ALV.Items.Count - 1 do
    ALV.Items[i].Selected := AIsSet;
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.SetAllocBy(const ALV: TCustomListView;
  const AValue: Integer);
begin
end;

class procedure TCDWSCustomListView.SetDefaultItemHeight(const ALV: TCustomListView;
  const AValue: Integer);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.SetHotTrackStyles(const ALV: TCustomListView;
  const AValue: TListHotTrackStyles);
begin
end;

class procedure TCDWSCustomListView.SetHoverTime(const ALV: TCustomListView;
  const AValue: Integer);
begin
end;

class procedure TCDWSCustomListView.SetIconArrangement(const ALV: TCustomListView;
  const AValue: TIconArrangement);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.SetImageList(const ALV: TCustomListView;
  const AList: TListViewImageList; const AValue: TCustomImageListResolution);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.SetItemsCount(const ALV: TCustomListView;
  const Avalue: Integer);
var
  L: TCDListView;
begin
  L := CDListViewFromLCL(ALV);
  if L <> nil then
  begin
    L.VirtualCount := Avalue;
    L.InvalidateScrollBars;
  end;
end;

class procedure TCDWSCustomListView.SetOwnerData(const ALV: TCustomListView;
  const AValue: Boolean);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.SetProperty(const ALV: TCustomListView;
  const AProp: TListViewProperty; const AIsSet: Boolean);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.SetProperties(const ALV: TCustomListView;
  const AProps: TListViewProperties);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.SetScrollBars(const ALV: TCustomListView;
  const AValue: TScrollStyle);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.SetSort(const ALV: TCustomListView;
  const AType: TSortType; const AColumn: Integer;
  const ASortDirection: TSortDirection);
begin
  { Sorting itself runs in the LCL (Sort compares through OnCompare);
    the widgetset only draws the arrow in the column header. }
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.SetViewOrigin(const ALV: TCustomListView;
  const AValue: TPoint);
begin
  LVChanged(ALV);
end;

class procedure TCDWSCustomListView.SetViewStyle(const ALV: TCustomListView;
  const Avalue: TViewStyle);
var
  L: TCDListView;
begin
  L := CDListViewFromLCL(ALV);
  if L <> nil then
  begin
    L.ViewStyle := Avalue;
    L.ShowColumnHeader := Avalue = vsReport;
    L.InvalidateScrollBars;
  end;
end;

class function TCDWSCustomListView.RestoreItemCheckedAfterSort(
  const ALV: TCustomListView): Boolean;
begin
  { Check state lives on the TListItem itself, which survives the
    LCL-side sort, so nothing has to be restored. }
  Result := False;
end;

class function TCDWSCustomListView.GetFirstSelected(
  const ALV: TCustomListView): TListItem;
var
  i: Integer;
begin
  Result := nil;
  if ALV = nil then Exit;
  for i := 0 to ALV.Items.Count - 1 do
    if ALV.Items[i].Selected then Exit(ALV.Items[i]);
end;

class procedure TCDWSCustomListView.InitMultiSelList(const ALV: TCustomListView;
  AEnable: Boolean);
begin
end;

class procedure TCDWSCustomListView.UpdateMultiSelList(const ALV: TCustomListView;
  AItem: TListItem; Add: Boolean);
begin
end;

class function TCDWSCustomListView.MustHideEditor(const ALV: TCustomListView;
  ASelectedIdx: Integer): Boolean;
begin
  Result := False;
end;

end.
