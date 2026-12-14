{ =============================================================================
  Wayland Widgetset -- locally authored source file
  Author : Qiufeng, Wayland Widgetset Maintainer (QQ: 315795176)
  Date   : 2026-12-01
  See    : docs/04-Source-Provenance-and-Acknowledgment.md
  ============================================================================= }
program wl_gui_demo;

{ Wayland LCL 综合演示 -- project source.

  Companion files:
    wl_gui_demo.lpi   Lazarus project (target linux/x86_64, -dCD_Wayland)
    wlgui_main.pas    main form unit
    wlgui_main.lfm    main form layout

  Build from the command line with the x86_64-linux cross compiler, e.g.
    fpc -Tlinux -Px86_64 -dCD_Wayland ... wl_gui_demo.lpr
  or open wl_gui_demo.lpi in Lazarus. }

{$mode objfpc}{$H+}
{$codepage utf8}

uses
  {$IFDEF UNIX}{$IFDEF UseCThreads}
  cthreads,
  {$ENDIF}{$ENDIF}
  wl_envcheck,  { must precede Interfaces: LCL connects to Wayland on init }
  Interfaces,
  Forms,
  SysUtils, LCLProc, LCLType,
  {$IFDEF UNIX}BaseUnix,{$ENDIF}
  customdrawnint,
  wlgui_main;

var
  DiagLogFile: Text;
  DiagSavedErr: Text;
  DiagLogActive: Boolean = False;

function TryOpenDiagLog(const APath: string): Boolean;
begin
  Result := False;
  try
    AssignFile(DiagLogFile, APath);
    Rewrite(DiagLogFile);
    Result := True;
  except
  end;
end;

procedure InitDiagLog;
var
  Dir, Path: string;
begin
  {$IFDEF UNIX}
  Dir := ExtractFilePath(ExpandFileName(ParamStr(0)));
  if (Dir <> '') and TryOpenDiagLog(Dir + 'wl_gui_demo.log') then
    Path := Dir + 'wl_gui_demo.log'
  else if TryOpenDiagLog('/tmp/wl_gui_demo.log') then
    Path := '/tmp/wl_gui_demo.log'
  else
    Exit;
  FpDup(StdErr, DiagSavedErr);
  FpDup2(DiagLogFile, StdErr);
  DiagLogActive := True;
  WriteLn(StdErr, 'LOG=', Path);
  Flush(StdErr);
  WriteLn(DiagSavedErr, '[WLDEMO] log file: ', Path);
  Flush(DiagSavedErr);
  {$ENDIF}
end;

procedure Diag(const AMessage: string);
var
  Line: string;
begin
  Line := FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz', Now) + ' ' + AMessage;
  WriteLn(StdErr, Line);
  Flush(StdErr);
  if DiagLogActive then
  begin
    WriteLn(DiagSavedErr, Line);
    Flush(DiagSavedErr);
  end;
end;

procedure DiagEnvironment;
var
  RuntimeDir, DisplayName, SocketPath: string;
begin
  Diag('EXE=' + ExpandFileName(ParamStr(0)));
  Diag('ENV XDG_SESSION_TYPE=' + GetEnvironmentVariable('XDG_SESSION_TYPE'));
  Diag('ENV WAYLAND_DISPLAY=' + GetEnvironmentVariable('WAYLAND_DISPLAY'));
  Diag('ENV WAYLAND_DEBUG=' + GetEnvironmentVariable('WAYLAND_DEBUG'));
  Diag('ENV XDG_RUNTIME_DIR=' + GetEnvironmentVariable('XDG_RUNTIME_DIR'));
  Diag('ENV DISPLAY=' + GetEnvironmentVariable('DISPLAY'));
  RuntimeDir := GetEnvironmentVariable('XDG_RUNTIME_DIR');
  DisplayName := GetEnvironmentVariable('WAYLAND_DISPLAY');
  if DisplayName = '' then
    DisplayName := 'wayland-0';
  if (Length(DisplayName) > 0) and (DisplayName[1] = '/') then
    SocketPath := DisplayName
  else
    SocketPath := IncludeTrailingPathDelimiter(RuntimeDir) + DisplayName;
  Diag('WAYLAND_SOCKET=' + SocketPath + ' exists=' +
    BoolToStr(FileExists(SocketPath), True));
end;

{ The definitive pre-flight check runs in wl_envcheck's initialization,
  before LCL's Interfaces unit touches the compositor. This duplicated check
  only adds a timestamped ENV_OK line to the diagnostic log once the log is
  active; it cannot be the primary guard because by this point WidgetSet
  initialization has already happened. }
procedure LogWaylandEnvironmentOK;
var
  RuntimeDir, DisplayName, SocketPath: string;
begin
  DisplayName := GetEnvironmentVariable('WAYLAND_DISPLAY');
  if DisplayName[1] = '/' then
    SocketPath := DisplayName
  else
  begin
    RuntimeDir := GetEnvironmentVariable('XDG_RUNTIME_DIR');
    SocketPath := IncludeTrailingPathDelimiter(RuntimeDir) + DisplayName;
  end;
  Diag('ENV_OK=Wayland socket=' + SocketPath);
end;

procedure DiagFont;
var
  LF: TLogFont;
  Path, AsciiPath: string;
begin
  try
    FillChar(LF, SizeOf(LF), 0);
    Path := CDWidgetSet.BackendGetFontPath(LF, '');
    Diag('FONT_PATH=' + Path);
    Diag('FONT_PATH_EXISTS=' + BoolToStr((Path <> '') and FileExists(Path), True));
    AsciiPath := CDWLFindAsciiFontPath;
    Diag('ASCII_FONT_PATH=' + AsciiPath);
    Diag('ASCII_FONT_PATH_EXISTS=' +
      BoolToStr((AsciiPath <> '') and FileExists(AsciiPath), True));
  except
    on E: Exception do
      Diag('FONT_EXCEPTION=' + E.ClassName + ': ' + E.Message);
  end;
end;

begin
  InitDiagLog;
  Diag('STAGE=program-start');
  DiagEnvironment;
  LogWaylandEnvironmentOK;
  Diag('STAGE=before Initialize');
  Application.Initialize;
  Diag('STAGE=after Initialize');
  DiagFont;
  Diag('STAGE=before CreateForm');
  try
    Application.CreateForm(TDemoForm, DemoForm);
  except
    on E: Exception do
    begin
      Diag('CREATEFORM EXCEPTION=' + E.ClassName + ': ' + E.Message);
      DumpExceptionBacktrace(StdErr);
      Flush(StdErr);
      raise;
    end;
  end;
  Diag('STAGE=after CreateForm');
  Application.OnException := @DemoForm.AppException;
  Diag('STAGE=Run');
  Application.Run;
end.
