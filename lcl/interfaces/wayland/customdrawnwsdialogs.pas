{ Local modifications by Qiufeng, DRM/KMS Widgetset Maintainer (QQ: 315795176),
  2026-12-01. Upstream original copyright stays with its respective authors.
  See docs/04-Source-Provenance-and-Acknowledgment.md. }
{
 *****************************************************************************
 *                          CustomDrawnWSDialogs.pp                          *
 *                              --------------                               * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CustomDrawnWSDialogs;

{$mode objfpc}{$H+}
{$modeswitch anonymousfunctions}
{$modeswitch functionreferences}
{$I customdrawndefines.inc}

interface

uses
  // RTL
  SysUtils, Classes, Types,
  // LCL
  // RTL + LCL
  LCLType, LCLProc, Dialogs, Controls, Forms, Graphics, StdCtrls, ExtCtrls,
  Grids, ComCtrls, Buttons, FileUtil, Masks, LCLIntf, LResources,
  // Widgetset
  WSDialogs, WSLCLClasses,
  customdrawncontrols, customdrawnwscontrols, customdrawnproc;

type

  { TCDWSCommonDialog }

  TCDWSCommonDialog = class(TWSCommonDialog)
  published
    class function  CreateHandle(const ACommonDialog: TCommonDialog): TLCLHandle; override;
    class procedure DestroyHandle(const ACommonDialog: TCommonDialog); override;
  end;

  { TCDWSFileDialog }

  { Every standard dialog is implemented as a plain LCL form built at
    run time from the controls this widgetset already draws, so the
    dialog code itself is backend independent. }

  TCDWSFileDialog = class(TWSFileDialog)
  published
    class procedure ShowModal(const ACommonDialog: TCommonDialog); override;
  end;

  { TCDWSOpenDialog }

  TCDWSOpenDialog = class(TCDWSFileDialog)
  published
  end;

  { TCDWSSaveDialog }

  TCDWSSaveDialog = class(TCDWSOpenDialog)
  published
  end;

  { TCDWSSelectDirectoryDialog }

  TCDWSSelectDirectoryDialog = class(TCDWSOpenDialog)
  published
    class procedure ShowModal(const ACommonDialog: TCommonDialog); override;
  end;

  { TCDWSColorDialog }

  TCDWSColorDialog = class(TWSColorDialog)
  published
    class procedure ShowModal(const ACommonDialog: TCommonDialog); override;
  end;

  { TCDWSColorButton }

  TCDWSColorButton = class(TWSColorButton)
  published
  end;

  { TCDWSFontDialog }

  TCDWSFontDialog = class(TWSFontDialog)
  published
    class procedure ShowModal(const ACommonDialog: TCommonDialog); override;
  end;


implementation

uses
  Math;

type
  TCDFileMode = (fdmOpen, fdmSave, fdmDir);

  { -------------------- file dialog -------------------- }

  TCDFileDialogForm = class(TForm)
  private
    FDlg: TOpenDialog;
    FMode: TCDFileMode;
    FCurDir: string;
    FPaths: TStringList;
    FDirEdit: TEdit;
    FNameEdit: TEdit;
    FList: TListBox;
    FFilterBox: TComboBox;
    procedure Build;
    procedure FillList;
    procedure EnterDir(const ADir: string);
    procedure UpClick(Sender: TObject);
    procedure FilterChanged(Sender: TObject);
    procedure ListDblClick(Sender: TObject);
    procedure ListClick(Sender: TObject);
    procedure DirKeyPress(Sender: TObject; var Key: char);
    procedure OkClick(Sender: TObject);
    procedure CancelClick(Sender: TObject);
  public
    constructor CreateForDialog(ADlg: TOpenDialog; AMode: TCDFileMode);
    destructor Destroy; override;
  end;

  { -------------------- colour dialog -------------------- }

  TCDColorDialogForm = class(TForm)
  private
    FDlg: TColorDialog;
    FCur: TColor;
    FGrid: TDrawGrid;
    FPreview: TPanel;
    FEdR, FEdG, FEdB: TEdit;
    function  CellColor(ACol, ARow: Integer): TColor;
    procedure GridDraw(Sender: TObject; ACol, ARow: Integer;
      ARect: TRect; AState: TGridDrawState);
    procedure GridSelect(Sender: TObject; ACol, ARow: Integer;
      var CanSelect: Boolean);
    procedure SyncEdits;
    procedure OkClick(Sender: TObject);
    procedure CancelClick(Sender: TObject);
  public
    constructor CreateForDialog(ADlg: TColorDialog);
  end;

  { -------------------- font dialog -------------------- }

  TCDFontDialogForm = class(TForm)
  private
    FDlg: TFontDialog;
    FCurFont: TFont;
    FFontList, FSizeList: TListBox;
    FChkBold, FChkItalic, FChkUnder, FChkStrike: TCheckBox;
    FSample: TPanel;
    procedure Build;
    procedure UpdateSampleBody;
    procedure UpdateSample(Sender: TObject);
    procedure UpdateSelection(Sender: TObject; User: Boolean);
    procedure SyncFromFont;
    procedure OkClick(Sender: TObject);
    procedure CancelClick(Sender: TObject);
  public
    constructor CreateForDialog(ADlg: TFontDialog);
    destructor Destroy; override;
  end;

{ ------------------------------------------------------------------
  helpers
  ------------------------------------------------------------------ }

function FilterMasks(const AFilter: string; AIndex: Integer): string;
var
  Parts: TStringList;
begin
  Result := '*';
  if AFilter = '' then Exit;
  Parts := TStringList.Create;
  try
    Parts.Delimiter := '|';
    Parts.StrictDelimiter := True;
    Parts.DelimitedText := AFilter;
    if (AIndex * 2 + 1) < Parts.Count then
      Result := Parts[AIndex * 2 + 1];
  finally
    Parts.Free;
  end;
end;

procedure FilterDescriptions(const AFilter: string; ADest: TStrings);
var
  Parts: TStringList;
  i: Integer;
begin
  ADest.Clear;
  if AFilter = '' then
  begin
    ADest.Add('所有文件 (*.*)');
    Exit;
  end;
  Parts := TStringList.Create;
  try
    Parts.Delimiter := '|';
    Parts.StrictDelimiter := True;
    Parts.DelimitedText := AFilter;
    i := 0;
    while i + 1 < Parts.Count do
    begin
      ADest.Add(Parts[i] + ' (' + Parts[i + 1] + ')');
      Inc(i, 2);
    end;
    if ADest.Count = 0 then ADest.Add('所有文件 (*.*)');
  finally
    Parts.Free;
  end;
end;

function MaskMatches(const AName, AMasks: string): Boolean;
var
  Parts: TStringList;
  i: Integer;
  M: TMask;
begin
  Result := False;
  Parts := TStringList.Create;
  try
    Parts.Delimiter := ';';
    Parts.StrictDelimiter := True;
    Parts.DelimitedText := AMasks;
    for i := 0 to Parts.Count - 1 do
    begin
      if Trim(Parts[i]) = '' then Continue;
      M := TMask.Create(Trim(Parts[i]));
      try
        if M.Matches(AName) then Exit(True);
      finally
        M.Free;
      end;
    end;
  finally
    Parts.Free;
  end;
end;

function HSVToColor(AHue, ASat, AVal: Double): TColor;
var
  i: Integer;
  f, p, q, t, r, g, b: Double;
begin
  AHue := AHue - Int(AHue);
  i := Trunc(AHue * 6);
  f := AHue * 6 - i;
  p := AVal * (1 - ASat);
  q := AVal * (1 - f * ASat);
  t := AVal * (1 - (1 - f) * ASat);
  case i mod 6 of
    0: begin r := AVal; g := t; b := p; end;
    1: begin r := q; g := AVal; b := p; end;
    2: begin r := p; g := AVal; b := t; end;
    3: begin r := p; g := q; b := AVal; end;
    4: begin r := t; g := p; b := AVal; end;
  else
    r := AVal; g := p; b := q;
  end;
  Result := RGBToColor(Round(r * 255), Round(g * 255), Round(b * 255));
end;

{ ------------------------------------------------------------------
  TCDFileDialogForm
  ------------------------------------------------------------------ }

constructor TCDFileDialogForm.CreateForDialog(ADlg: TOpenDialog; AMode: TCDFileMode);
begin
  inherited CreateNew(nil);
  FDlg := ADlg;
  FMode := AMode;
  FPaths := TStringList.Create;
  Build;
end;

destructor TCDFileDialogForm.Destroy;
begin
  FPaths.Free;
  inherited Destroy;
end;

procedure TCDFileDialogForm.Build;
var
  BtnUp, BtnOk, BtnCancel: TButton;
  Lbl: TLabel;
begin
  Name := 'CDFileDialog';
  if FDlg.Title <> '' then Caption := FDlg.Title
  else case FMode of
    fdmSave: Caption := '保存文件';
    fdmDir:  Caption := '选择目录';
  else
    Caption := '打开文件';
  end;
  BorderStyle := bsDialog;
  SetBounds(160, 90, 720, 520);

  FCurDir := GetCurrentDir;
  if FDlg.InitialDir <> '' then FCurDir := FDlg.InitialDir
  else if FDlg.FileName <> '' then FCurDir := ExtractFileDir(FDlg.FileName);
  if FCurDir = '' then FCurDir := '/';

  FDirEdit := TEdit.Create(Self);
  FDirEdit.Parent := Self;
  FDirEdit.SetBounds(12, 12, 560, 32);

  BtnUp := TButton.Create(Self);
  BtnUp.Parent := Self;
  BtnUp.SetBounds(580, 12, 120, 32);
  BtnUp.Caption := '上一级';
  BtnUp.OnClick := @UpClick;

  FList := TListBox.Create(Self);
  FList.Parent := Self;
  FList.SetBounds(12, 54, 688, 300);
  FList.OnDblClick := @ListDblClick;
  FList.OnClick := @ListClick;

  Lbl := TLabel.Create(Self);
  Lbl.Parent := Self;
  Lbl.SetBounds(12, 366, 66, 28);
  Lbl.Caption := '文件名：';

  FNameEdit := TEdit.Create(Self);
  FNameEdit.Parent := Self;
  FNameEdit.SetBounds(80, 362, 340, 32);

  FFilterBox := TComboBox.Create(Self);
  FFilterBox.Parent := Self;
  FFilterBox.SetBounds(432, 362, 268, 32);
  FilterDescriptions(FDlg.Filter, FFilterBox.Items);
  FFilterBox.ItemIndex := 0;
  FFilterBox.OnChange := @FilterChanged;

  BtnOk := TButton.Create(Self);
  BtnOk.Parent := Self;
  BtnOk.SetBounds(500, 420, 100, 36);
  case FMode of
    fdmSave: BtnOk.Caption := '保存';
    fdmDir:  BtnOk.Caption := '确定';
  else
    BtnOk.Caption := '打开';
  end;
  BtnOk.OnClick := @OkClick;

  BtnCancel := TButton.Create(Self);
  BtnCancel.Parent := Self;
  BtnCancel.SetBounds(610, 420, 90, 36);
  BtnCancel.Caption := '取消';
  BtnCancel.OnClick := @CancelClick;

  FillList;
end;

procedure TCDFileDialogForm.FillList;
var
  SR: TSearchRec;
  Masks: string;
  i: Integer;
  Dirs, Files: TStringList;
begin
  FPaths.Clear;
  FList.Items.BeginUpdate;
  try
    FList.Items.Clear;
    if FCurDir <> '/' then
    begin
      FPaths.Add(ExtractFileDir(ExcludeTrailingPathDelimiter(FCurDir)));
      FList.Items.Add('[..] 上级目录');
    end;
    Dirs := TStringList.Create;
    Files := TStringList.Create;
    try
      Masks := FilterMasks(FDlg.Filter, Max(0, FFilterBox.ItemIndex));
      if FindFirst(IncludeTrailingPathDelimiter(FCurDir) + '*', faAnyFile, SR) = 0 then
      begin
        repeat
          if (SR.Name = '.') or (SR.Name = '..') then Continue;
          if (SR.Attr and faDirectory) <> 0 then
            Dirs.Add(SR.Name)
          else if (FMode <> fdmDir) and MaskMatches(SR.Name, Masks) then
            Files.Add(SR.Name);
        until FindNext(SR) <> 0;
        FindClose(SR);
      end;
      Dirs.Sort;
      Files.Sort;
      for i := 0 to Dirs.Count - 1 do
      begin
        FPaths.Add(IncludeTrailingPathDelimiter(FCurDir) + Dirs[i]);
        FList.Items.Add('[' + Dirs[i] + ']');
      end;
      for i := 0 to Files.Count - 1 do
      begin
        FPaths.Add(IncludeTrailingPathDelimiter(FCurDir) + Files[i]);
        FList.Items.Add(Files[i]);
      end;
    finally
      Dirs.Free;
      Files.Free;
    end;
  finally
    FList.Items.EndUpdate;
  end;
  FDirEdit.Text := FCurDir;
end;

procedure TCDFileDialogForm.EnterDir(const ADir: string);
begin
  if (ADir <> '') and DirectoryExists(ADir) then
  begin
    FCurDir := ExcludeTrailingPathDelimiter(ADir);
    if FCurDir = '' then FCurDir := '/';
    FillList;
  end;
end;

procedure TCDFileDialogForm.UpClick(Sender: TObject);
begin
  EnterDir(ExtractFileDir(ExcludeTrailingPathDelimiter(FCurDir)));
end;

procedure TCDFileDialogForm.FilterChanged(Sender: TObject);
begin
  FillList;
end;

procedure TCDFileDialogForm.ListDblClick(Sender: TObject);
var
  P: string;
begin
  if FList.ItemIndex < 0 then Exit;
  P := FPaths[FList.ItemIndex];
  if DirectoryExists(P) then
    EnterDir(P)
  else
  begin
    FNameEdit.Text := ExtractFileName(P);
    { Reuse OkClick so the full path is written back to FDlg.FileName
      (and the file is validated) instead of closing with a stale name. }
    OkClick(Self);
  end;
end;

procedure TCDFileDialogForm.ListClick(Sender: TObject);
var
  P: string;
begin
  if FList.ItemIndex < 0 then Exit;
  P := FPaths[FList.ItemIndex];
  if (not DirectoryExists(P)) and (FMode <> fdmDir) then
    FNameEdit.Text := ExtractFileName(P);
end;

procedure TCDFileDialogForm.DirKeyPress(Sender: TObject; var Key: char);
begin
  if Key = #13 then EnterDir(FDirEdit.Text);
end;

procedure TCDFileDialogForm.OkClick(Sender: TObject);
var
  P: string;
begin
  if FMode = fdmDir then
  begin
    P := FCurDir;
    if (FList.ItemIndex >= 0) and DirectoryExists(FPaths[FList.ItemIndex]) then
      P := FPaths[FList.ItemIndex];
    FDlg.FileName := ExcludeTrailingPathDelimiter(P);
    ModalResult := mrOk;
    Exit;
  end;
  if Trim(FNameEdit.Text) = '' then Exit;
  P := Trim(FNameEdit.Text);
  if not (P[1] in ['/', '\']) then
    P := IncludeTrailingPathDelimiter(FCurDir) + P;
  if (FMode = fdmOpen) and not FileExists(P) then
  begin
    FNameEdit.Text := '';
    Exit;
  end;
  FDlg.FileName := P;
  ModalResult := mrOk;
end;

procedure TCDFileDialogForm.CancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

{ ------------------------------------------------------------------
  TCDColorDialogForm
  ------------------------------------------------------------------ }

constructor TCDColorDialogForm.CreateForDialog(ADlg: TColorDialog);
var
  BtnOk, BtnCancel: TButton;
  Lbl: TLabel;
begin
  inherited CreateNew(nil);
  FDlg := ADlg;
  FCur := ADlg.Color;
  Name := 'CDColorDialog';
  Caption := '选择颜色';
  BorderStyle := bsDialog;
  SetBounds(240, 120, 480, 470);

  FGrid := TDrawGrid.Create(Self);
  FGrid.Parent := Self;
  FGrid.SetBounds(12, 12, 440, 200);
  FGrid.ColCount := 16;
  FGrid.RowCount := 8;
  FGrid.FixedCols := 0;
  FGrid.FixedRows := 0;
  FGrid.DefaultColWidth := 26;
  FGrid.DefaultRowHeight := 24;
  FGrid.OnDrawCell := @GridDraw;
  FGrid.OnSelectCell := @GridSelect;

  FPreview := TPanel.Create(Self);
  FPreview.Parent := Self;
  FPreview.SetBounds(12, 224, 120, 90);
  FPreview.BevelOuter := bvLowered;

  FEdR := TEdit.Create(Self); FEdR.Parent := Self; FEdR.SetBounds(150, 230, 80, 32);
  FEdG := TEdit.Create(Self); FEdG.Parent := Self; FEdG.SetBounds(240, 230, 80, 32);
  FEdB := TEdit.Create(Self); FEdB.Parent := Self; FEdB.SetBounds(330, 230, 80, 32);
  Lbl := TLabel.Create(Self); Lbl.Parent := Self; Lbl.SetBounds(150, 264, 20, 24);
  Lbl.Caption := 'R';
  Lbl := TLabel.Create(Self); Lbl.Parent := Self; Lbl.SetBounds(240, 264, 20, 24);
  Lbl.Caption := 'G';
  Lbl := TLabel.Create(Self); Lbl.Parent := Self; Lbl.SetBounds(330, 264, 20, 24);
  Lbl.Caption := 'B';

  BtnOk := TButton.Create(Self);
  BtnOk.Parent := Self;
  BtnOk.SetBounds(250, 380, 100, 36);
  BtnOk.Caption := '确定';
  BtnOk.OnClick := @OkClick;

  BtnCancel := TButton.Create(Self);
  BtnCancel.Parent := Self;
  BtnCancel.SetBounds(360, 380, 90, 36);
  BtnCancel.Caption := '取消';
  BtnCancel.OnClick := @CancelClick;

  SyncEdits;
end;

function TCDColorDialogForm.CellColor(ACol, ARow: Integer): TColor;
var
  L: Integer;
begin
  if ARow = 0 then
  begin
    L := (ACol * 255) div 15;
    Exit(RGBToColor(L, L, L));
  end;
  Result := HSVToColor((ACol * 15 + (ARow - 1) * 7) / 360,
    0.80, 0.30 + 0.09 * (ARow - 1));
end;

procedure TCDColorDialogForm.GridDraw(Sender: TObject; ACol, ARow: Integer;
  ARect: TRect; AState: TGridDrawState);
begin
  FGrid.Canvas.Brush.Color := CellColor(ACol, ARow);
  FGrid.Canvas.FillRect(ARect);
end;

procedure TCDColorDialogForm.GridSelect(Sender: TObject; ACol, ARow: Integer;
  var CanSelect: Boolean);
begin
  FCur := CellColor(ACol, ARow);
  SyncEdits;
end;

procedure TCDColorDialogForm.SyncEdits;
var
  C: TColor;
begin
  C := ColorToRGB(FCur);
  FEdR.Text := IntToStr(Red(C));
  FEdG.Text := IntToStr(Green(C));
  FEdB.Text := IntToStr(Blue(C));
  FPreview.Color := FCur;
end;

procedure TCDColorDialogForm.CancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TCDColorDialogForm.OkClick(Sender: TObject);
begin
  FCur := RGBToColor(StrToIntDef(FEdR.Text, 0), StrToIntDef(FEdG.Text, 0),
    StrToIntDef(FEdB.Text, 0));
  ModalResult := mrOk;
end;

{ ------------------------------------------------------------------
  TCDFontDialogForm
  ------------------------------------------------------------------ }

constructor TCDFontDialogForm.CreateForDialog(ADlg: TFontDialog);
begin
  inherited CreateNew(nil);
  FDlg := ADlg;
  FCurFont := TFont.Create;
  Build;
end;

destructor TCDFontDialogForm.Destroy;
begin
  FCurFont.Free;
  inherited Destroy;
end;

procedure TCDFontDialogForm.Build;
var
  BtnOk, BtnCancel: TButton;
begin
  Name := 'CDFontDialog';
  Caption := '选择字体';
  BorderStyle := bsDialog;
  SetBounds(240, 110, 620, 480);

  FFontList := TListBox.Create(Self);
  FFontList.Parent := Self;
  FFontList.SetBounds(12, 12, 300, 340);
  FFontList.OnSelectionChange := @UpdateSelection;

  FSizeList := TListBox.Create(Self);
  FSizeList.Parent := Self;
  FSizeList.SetBounds(324, 12, 80, 340);
  FSizeList.Items.CommaText := '8,9,10,11,12,14,16,18,20,24,28,32,36,48,72';
  FSizeList.OnSelectionChange := @UpdateSelection;

  FChkBold := TCheckBox.Create(Self);
  FChkBold.Parent := Self; FChkBold.SetBounds(418, 16, 160, 30);
  FChkBold.Caption := '粗体'; FChkBold.OnChange := @UpdateSample;
  FChkItalic := TCheckBox.Create(Self);
  FChkItalic.Parent := Self; FChkItalic.SetBounds(418, 52, 160, 30);
  FChkItalic.Caption := '斜体'; FChkItalic.OnChange := @UpdateSample;
  FChkUnder := TCheckBox.Create(Self);
  FChkUnder.Parent := Self; FChkUnder.SetBounds(418, 88, 160, 30);
  FChkUnder.Caption := '下划线'; FChkUnder.OnChange := @UpdateSample;
  FChkStrike := TCheckBox.Create(Self);
  FChkStrike.Parent := Self; FChkStrike.SetBounds(418, 124, 160, 30);
  FChkStrike.Caption := '删除线'; FChkStrike.OnChange := @UpdateSample;

  FSample := TPanel.Create(Self);
  FSample.Parent := Self;
  FSample.SetBounds(12, 360, 480, 60);
  FSample.Caption := 'AaBbCc 中文示例 123';

  BtnOk := TButton.Create(Self);
  BtnOk.Parent := Self;
  BtnOk.SetBounds(392, 430, 100, 36);
  BtnOk.Caption := '确定';
  BtnOk.OnClick := @OkClick;

  BtnCancel := TButton.Create(Self);
  BtnCancel.Parent := Self;
  BtnCancel.SetBounds(502, 430, 90, 36);
  BtnCancel.Caption := '取消';
  BtnCancel.OnClick := @CancelClick;

  FFontList.Items.Assign(Screen.Fonts);
  FFontList.Sorted := True;
  FCurFont.Assign(FDlg.Font);
  SyncFromFont;
  UpdateSampleBody;
end;

procedure TCDFontDialogForm.SyncFromFont;
var
  i: Integer;
begin
  i := FFontList.Items.IndexOf(FCurFont.Name);
  if i >= 0 then FFontList.ItemIndex := i;
  i := FSizeList.Items.IndexOf(IntToStr(FCurFont.Size));
  if i >= 0 then FSizeList.ItemIndex := i
  else if FSizeList.Items.Count > 0 then FSizeList.ItemIndex := 2;
  FChkBold.Checked := fsBold in FCurFont.Style;
  FChkItalic.Checked := fsItalic in FCurFont.Style;
  FChkUnder.Checked := fsUnderline in FCurFont.Style;
  FChkStrike.Checked := fsStrikeOut in FCurFont.Style;
end;

procedure TCDFontDialogForm.UpdateSampleBody;
var
  Styles: TFontStyles;
begin
  if FFontList.ItemIndex >= 0 then
    FCurFont.Name := FFontList.Items[FFontList.ItemIndex];
  if FSizeList.ItemIndex >= 0 then
    FCurFont.Size := StrToIntDef(FSizeList.Items[FSizeList.ItemIndex], 10);
  { Font.Style is a property, so it cannot be passed to Include(). }
  Styles := [];
  if FChkBold.Checked then Include(Styles, fsBold);
  if FChkItalic.Checked then Include(Styles, fsItalic);
  if FChkUnder.Checked then Include(Styles, fsUnderline);
  if FChkStrike.Checked then Include(Styles, fsStrikeOut);
  FCurFont.Style := Styles;
  FSample.Font.Assign(FCurFont);
end;

procedure TCDFontDialogForm.UpdateSample(Sender: TObject);
begin
  UpdateSampleBody;
end;

procedure TCDFontDialogForm.UpdateSelection(Sender: TObject; User: Boolean);
begin
  UpdateSampleBody;
end;

procedure TCDFontDialogForm.OkClick(Sender: TObject);
begin
  ModalResult := mrOk;
end;

procedure TCDFontDialogForm.CancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

{ ------------------------------------------------------------------
  WS entry points
  ------------------------------------------------------------------ }

class function TCDWSCommonDialog.CreateHandle(
  const ACommonDialog: TCommonDialog): TLCLHandle;
begin
  Result := 0;
end;

class procedure TCDWSCommonDialog.DestroyHandle(const ACommonDialog: TCommonDialog);
begin
end;

class procedure TCDWSFileDialog.ShowModal(const ACommonDialog: TCommonDialog);
var
  F: TCDFileDialogForm;
begin
  F := TCDFileDialogForm.CreateForDialog(TOpenDialog(ACommonDialog), fdmOpen);
  try
    if F.ShowModal = mrOk then
      ACommonDialog.UserChoice := mrOk
    else
      ACommonDialog.UserChoice := mrCancel;
  finally
    F.Free;
  end;
end;

class procedure TCDWSSelectDirectoryDialog.ShowModal(
  const ACommonDialog: TCommonDialog);
var
  F: TCDFileDialogForm;
begin
  F := TCDFileDialogForm.CreateForDialog(TOpenDialog(ACommonDialog), fdmDir);
  try
    if F.ShowModal = mrOk then
      ACommonDialog.UserChoice := mrOk
    else
      ACommonDialog.UserChoice := mrCancel;
  finally
    F.Free;
  end;
end;

class procedure TCDWSColorDialog.ShowModal(const ACommonDialog: TCommonDialog);
var
  F: TCDColorDialogForm;
begin
  F := TCDColorDialogForm.CreateForDialog(TColorDialog(ACommonDialog));
  try
    if F.ShowModal = mrOk then
    begin
      TColorDialog(ACommonDialog).Color := F.FCur;
      ACommonDialog.UserChoice := mrOk;
    end
    else
      ACommonDialog.UserChoice := mrCancel;
  finally
    F.Free;
  end;
end;

class procedure TCDWSFontDialog.ShowModal(const ACommonDialog: TCommonDialog);
var
  F: TCDFontDialogForm;
begin
  F := TCDFontDialogForm.CreateForDialog(TFontDialog(ACommonDialog));
  try
    if F.ShowModal = mrOk then
    begin
      TFontDialog(ACommonDialog).Font.Assign(F.FCurFont);
      ACommonDialog.UserChoice := mrOk;
    end
    else
      ACommonDialog.UserChoice := mrCancel;
  finally
    F.Free;
  end;
end;

end.
