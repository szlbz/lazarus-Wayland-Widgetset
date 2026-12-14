{ =============================================================================
  Wayland Widgetset -- locally authored source file
  Author : Qiufeng, Wayland Widgetset Maintainer (QQ: 315795176)
  Date   : 2026-12-01
  See    : docs/04-Source-Provenance-and-Acknowledgment.md
  ============================================================================= }
unit wlgui_main;

{$mode objfpc}{$H+}
{$codepage utf8}
{ Temporary diagnostic switch: when defined the form fires one synthetic
  click on the combobox arrow a few seconds after activation, so the
  dropdown path can be traced without an input-injection tool. }
{$define WLDEMO_AUTOTEST}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Menus, Clipbrd, ComCtrls, LCLProc, customdrawn_common
  {$ifdef WLDEMO_AUTOTEST}, LCLMessageGlue, CustomDrawnProc,
  CustomDrawnControls{$endif};

//const
//  WLEventLog = '/home/lbz/wltest/events.log';

type

  { TDemoForm }

  TDemoForm = class(TForm)
    FCombo: TComboBox;
    LabelPalette: TLabel;
    PaletteCombo: TComboBox;
    MainMenu1: TMainMenu;
    FileMenu: TMenuItem;
    ExitItem: TMenuItem;
    HelpMenu: TMenuItem;
    AboutItem: TMenuItem;
    Label1: TLabel;
    FEdit: TEdit;
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    Button5: TButton;
    GroupBox1: TGroupBox;
    FList: TListBox;
    GroupBox2: TGroupBox;
    FCheck: TCheckBox;
    FRadio1: TRadioButton;
    FRadio2: TRadioButton;
    Label2: TLabel;
    FMemo: TMemo;
    FStatus: TLabel;
    PageControl1: TPageControl;
    ProgressBar1: TProgressBar;
    RadioGroup1: TRadioGroup;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    TrackBar1: TTrackBar;
    procedure FormActivate(Sender: TObject);
    procedure PaletteComboChange(Sender: TObject);
    procedure ButtonClick(Sender: TObject);
    procedure ShowMessageClick(Sender: TObject);
    procedure HintClick(Sender: TObject);
    procedure MessageDlgClick(Sender: TObject);
    procedure InputBoxClick(Sender: TObject);
    procedure CopyClick(Sender: TObject);
    procedure PasteClick(Sender: TObject);
    procedure ClearClick(Sender: TObject);
    procedure ListClick(Sender: TObject);
    procedure ComboChange(Sender: TObject);
    procedure CheckChange(Sender: TObject);
    procedure RadioClick(Sender: TObject);
    procedure EditChange(Sender: TObject);
    procedure AboutClick(Sender: TObject);
    procedure ExitClick(Sender: TObject);
  private
    FClickCount: Integer;
    {$ifdef WLDIAG_TEXTSHAKE}
    { Diagnostic only: repaint a label caption on a timer so the frame where
      a label changes can be captured without typing. Enabled by WLPERTURB. }
    FShakeTimer: TTimer;
    FShakeCount: Integer;
    {$endif}
    {$ifdef WLDEMO_AUTOTEST}
    FAutoTestTimer: TTimer;
    FAutoTested: Boolean;
    { Temporary probe: opens a TPopupMenu so the popup shadow can be
      verified without pointer injection. }
    FMenuProbeTimer: TTimer;
    {$endif}
    procedure Log(const AMessage: string);
    procedure WriteEvent(const AMessage: string);
    procedure SetStatus(const AMessage: string);
    {$ifdef WLDIAG_TEXTSHAKE}
    procedure ShakeTimer(Sender: TObject);
    {$endif}
    {$ifdef WLDEMO_AUTOTEST}
    procedure AutoTestTimer(Sender: TObject);
    procedure MenuProbeTimer(Sender: TObject);
    {$endif}
    {$ifdef WLDEMO_DUMPCOLORS}
    procedure DumpColors(AControl: TControl);
    {$endif}
  public
    constructor Create(AOwner: TComponent); override;
    procedure AppException(Sender: TObject; E: Exception);
  end;

var
  DemoForm: TDemoForm;

implementation

{$R *.lfm}

constructor TDemoForm.Create(AOwner: TComponent);
var
  B: TButton;
begin
  inherited Create(AOwner);
  { The Lazarus designer runs on the win32 IDE while this project is built
    against the Wayland widgetset, so a designer save can persist the form
    with a 0x0 size (no real surface at design time). A zero-sized toplevel
    is never mapped by the compositor, which looks exactly like "the window
    does not appear", so restore a sane geometry here. }
  if (Width <= 0) or (Height <= 0) or (ClientWidth <= 0) or (ClientHeight <= 0)
  then
    SetBounds(80, 60, 760, 560);
  FClickCount := 0;
  { Runtime verification entries for Hint / MessageDlg / InputBox. }
  B := TButton.Create(Self);
  B.Parent := Self;
  B.SetBounds(500, 123, 150, 45);
  B.Caption := '悬浮提示';
  B.OnClick := @HintClick;
  B := TButton.Create(Self);
  B.Parent := Self;
  B.SetBounds(660, 123, 150, 45);
  B.Caption := 'MessageDlg';
  B.OnClick := @MessageDlgClick;
  B := TButton.Create(Self);
  B.Parent := Self;
  B.SetBounds(820, 123, 180, 45);
  B.Caption := 'InputBox';
  B.OnClick := @InputBoxClick;
  ActiveControl := FEdit;
  Log('Wayland LCL 综合演示已启动');
  {$ifdef WLDEMO_AUTOTEST}
  WriteLn(StdErr, Format('FONTS form h=%d s=%d ppi=%d | label h=%d s=%d | memo h=%d s=%d',
    [Font.Height, Font.Size, Screen.PixelsPerInch,
     Label1.Font.Height, Label1.Font.Size,
     FMemo.Font.Height, FMemo.Font.Size]));
  {$endif}
end;

procedure TDemoForm.AppException(Sender: TObject; E: Exception);
begin
  WriteEvent('EXCEPTION=' + E.ClassName + ': ' + E.Message);
  WriteLn(StdErr, 'EXCEPTION=', E.ClassName, ': ', E.Message);
  DumpExceptionBacktrace(StdErr);
end;

procedure TDemoForm.WriteEvent(const AMessage: string);
begin
  // 写文件日志已屏蔽：目标机不保证存在 /home/lbz/wltest 目录，
  // SaveToFile 失败会抛异常并弹出 ShowException 对话框。
  // 界面上的即时日志仍由 Log() 写入 Memo，不受影响。
end;

procedure TDemoForm.FormActivate(Sender: TObject);
begin
  FEdit.SetFocus;
  {$ifdef WLDEMO_DUMPCOLORS}
  DumpColors(Self);
  {$endif}
  {$ifdef WLDEMO_AUTOTEST}
  if (not FAutoTested) and (GetEnvironmentVariable('WLPROBE') <> '') then
  begin
    FAutoTested := True;
    FAutoTestTimer := TTimer.Create(Self);
    FAutoTestTimer.Interval := 2500;
    FAutoTestTimer.OnTimer := @AutoTestTimer;
  end;
  {$endif}
  {$ifdef WLDIAG_TEXTSHAKE}
  if GetEnvironmentVariable('WLPERTURB') <> '' then
  begin
    FShakeTimer := TTimer.Create(Self);
    FShakeTimer.Interval := 400;
    FShakeTimer.OnTimer := @ShakeTimer;
  end;
  {$endif}
end;

{$ifdef WLDEMO_AUTOTEST}
procedure TDemoForm.AutoTestTimer(Sender: TObject);
var
  lCD: TCDControl;
begin
  FAutoTestTimer.Enabled := False;
  { Regression hook for the memo refresh path: WLMEMO_TEST=1 appends two
    log lines from code (the same Lines.Add a real click performs). }
  if GetEnvironmentVariable('WLMEMO_TEST') <> '' then
  begin
    ButtonClick(nil);
    ButtonClick(nil);
    WriteLn(StdErr, 'MEMOTEST lines=', FMemo.Lines.Count,
      ' textlen=', Length(FMemo.Text));
  end;
  { Drive the injected custom-drawn combobox the same way a real pointer
    press does. LCLSendMouseDownMsg on the LCL TComboBox only reaches the
    LCL wrapper, never the drawn control that owns the drop-down. }
  lCD := TCDWinControl(FCombo.Handle).CDControl;
  if lCD = nil then Exit;
  WriteLn(StdErr, 'AUTOTEST combo cdcontrol ', lCD.Width, 'x', lCD.Height);
  LCLSendMouseDownMsg(lCD, lCD.Width - 5, lCD.Height div 2, mbLeft, []);
  LCLSendMouseUpMsg(lCD, lCD.Width - 5, lCD.Height div 2, mbLeft, []);
  WriteLn(StdErr, 'AUTOTEST combo click done');
  FMenuProbeTimer := TTimer.Create(Self);
  FMenuProbeTimer.Interval := 1500;
  FMenuProbeTimer.OnTimer := @MenuProbeTimer;
end;

procedure TDemoForm.MenuProbeTimer(Sender: TObject);
var
  PM: TPopupMenu;
  MI: TMenuItem;
  i: Integer;
begin
  FMenuProbeTimer.Enabled := False;
  PM := TPopupMenu.Create(Self);
  for i := 1 to 4 do
  begin
    MI := TMenuItem.Create(PM);
    MI.Caption := '菜单项 ' + IntToStr(i);
    PM.Items.Add(MI);
  end;
  WriteLn(StdErr, 'AUTOTEST popup menu at 80,300');
  PM.PopUp(80, 300);
end;
{$endif}

{$ifdef WLDEMO_DUMPCOLORS}
procedure TDemoForm.DumpColors(AControl: TControl);
var
  i: Integer;
begin
  if AControl = nil then Exit;
  WriteLn(StdErr, 'DUMP ', AControl.Name, ':', AControl.ClassName,
    ' own=$', IntToHex(Cardinal(AControl.Color), 8),
    ' resolved=$', IntToHex(Cardinal(AControl.GetRGBColorResolvingParent), 8));
  if AControl is TWinControl then
    with TWinControl(AControl) do
      for i := 0 to ControlCount - 1 do
        DumpColors(Controls[i]);
end;
{$endif}

procedure TDemoForm.Log(const AMessage: string);
begin
  FMemo.Lines.Add(FormatDateTime('hh:nn:ss', Now) + ' ' + AMessage);
  WriteEvent(AMessage);
end;

{$ifdef WLDIAG_TEXTSHAKE}
procedure TDemoForm.ShakeTimer(Sender: TObject);
begin
  Inc(FShakeCount);
  FStatus.Caption := '抖动测试 ' + IntToStr(FShakeCount mod 10) + ' 帧';
end;
{$endif}

procedure TDemoForm.SetStatus(const AMessage: string);
begin
  FStatus.Caption := AMessage;
end;

procedure TDemoForm.PaletteComboChange(Sender: TObject);
begin
  SetCDFlatPalette(TCDFlatPaletteKind(PaletteCombo.ItemIndex));
end;

procedure TDemoForm.ButtonClick(Sender: TObject);
begin
  Inc(FClickCount);
  SetStatus('按钮点击次数：' + IntToStr(FClickCount));
  Log('按钮点击，共 ' + IntToStr(FClickCount) + ' 次');
end;

procedure TDemoForm.ShowMessageClick(Sender: TObject);
begin
  ShowMessage('编辑框内容：' + FEdit.Text);
  Log('已显示消息对话框');
end;

procedure TDemoForm.HintClick(Sender: TObject);
var
  H: THintWindow;
  R: TRect;
  S: string;
begin
  S := '悬浮提示：THintWindow 自绘窗口';
  H := THintWindow.Create(Self);
  R := H.CalcHintRect(420, S, nil);
  OffsetRect(R, 500, 200);
  H.ActivateHint(R, S);
  SetStatus('已创建 THintWindow 并显示提示');
  Log('已创建 THintWindow 并显示提示');
end;

procedure TDemoForm.MessageDlgClick(Sender: TObject);
var
  R: TModalResult;
begin
  R := MessageDlg('验证 MessageDlg',
    '这是一个 MessageDlg 测试。' + LineEnding + '请选择“是”或“否”。',
    mtConfirmation, [mbYes, mbNo], 0);
  SetStatus('MessageDlg 返回：' + IntToStr(Ord(R)));
  Log('MessageDlg 返回：' + IntToStr(Ord(R)));
end;

procedure TDemoForm.InputBoxClick(Sender: TObject);
var
  V: string;
begin
  V := InputBox('验证 InputBox', '请输入内容：', FEdit.Text);
  SetStatus('InputBox 返回：' + V);
  Log('InputBox 返回：' + V);
end;

procedure TDemoForm.CopyClick(Sender: TObject);
begin
  Clipboard.AsText := FEdit.Text;
  SetStatus('已复制到剪贴板：' + FEdit.Text);
  Log('剪贴板复制成功');
end;

procedure TDemoForm.PasteClick(Sender: TObject);
begin
  FEdit.Text := Clipboard.AsText;
  SetStatus('已从剪贴板粘贴');
  Log('剪贴板粘贴成功');
end;

procedure TDemoForm.ClearClick(Sender: TObject);
begin
  FEdit.Text := '';
  FEdit.SetFocus;
  SetStatus('编辑框已清空，焦点已回到编辑框');
  Log('编辑框已清空');
end;

procedure TDemoForm.ListClick(Sender: TObject);
begin
  if FList.ItemIndex >= 0 then
  begin
    SetStatus('列表选择：' + FList.Items[FList.ItemIndex]);
    Log('列表选择：' + FList.Items[FList.ItemIndex]);
  end;
end;

procedure TDemoForm.ComboChange(Sender: TObject);
begin
  SetStatus('下拉框内容：' + FCombo.Text);
  Log('下拉框变化：' + FCombo.Text);
end;

procedure TDemoForm.CheckChange(Sender: TObject);
begin
  if FCheck.Checked then
    Log('复选框：启用中文输入')
  else
    Log('复选框：未启用中文输入');
end;

procedure TDemoForm.RadioClick(Sender: TObject);
begin
  if FRadio1.Checked then
    Log('单选按钮：IME')
  else
    Log('单选按钮：剪贴板');
end;

procedure TDemoForm.EditChange(Sender: TObject);
begin
  SetStatus('当前文本：' + FEdit.Text);
  WriteEvent('EDIT=' + FEdit.Text);
end;

procedure TDemoForm.AboutClick(Sender: TObject);
begin
  ShowMessage('Wayland LCL 综合演示' + LineEnding +
    '纯 Pascal Wayland 协议 + customdrawn 自绘' + LineEnding +
    '用于验证完整 GUI 窗体与中文输入能力');
end;

procedure TDemoForm.ExitClick(Sender: TObject);
begin
  Close;
end;

end.
