{ Wayland pre-flight environment check.

  This unit must stay FIRST in the demo's uses clause: FPC initializes units
  in the order they appear, and the LCL Interfaces unit connects to the
  Wayland compositor during its own initialization. If WAYLAND_DISPLAY is set
  but points to a missing socket, that initialization raises SIGSEGV which
  LCL's exception handler swallows, producing a silent exit with status 0.
  Running this check before Interfaces gives the user a clear diagnostic.

  Keep dependencies to the FPC runtime only -- no LCL, no Forms, no Interfaces.
}
unit wl_envcheck;

{$mode objfpc}{$H+}

interface

implementation

uses
  SysUtils;

procedure FailAndHalt(const AReason: string);
begin
  {$IFDEF UNIX}
  WriteLn(StdErr, '');
  WriteLn(StdErr, '[wl_envcheck] Fatal: not a usable Wayland environment.');
  WriteLn(StdErr, '[wl_envcheck] Reason: ', AReason);
  WriteLn(StdErr, 'This demo requires a running Wayland compositor.');
  WriteLn(StdErr, 'Run it from a Wayland session, or set WAYLAND_DISPLAY and');
  WriteLn(StdErr, 'XDG_RUNTIME_DIR to a valid compositor socket in your terminal.');
  Flush(StdErr);
  {$ENDIF}
  Halt(1);
end;

procedure CheckWaylandEnvironment;
var
  DisplayName, RuntimeDir, SocketPath: string;
begin
  {$IFDEF UNIX}
  DisplayName := GetEnvironmentVariable('WAYLAND_DISPLAY');
  if DisplayName = '' then
    FailAndHalt('WAYLAND_DISPLAY is not set');

  if DisplayName[1] = '/' then
    SocketPath := DisplayName
  else
  begin
    RuntimeDir := GetEnvironmentVariable('XDG_RUNTIME_DIR');
    if RuntimeDir = '' then
      FailAndHalt('XDG_RUNTIME_DIR is not set');
    SocketPath := IncludeTrailingPathDelimiter(RuntimeDir) + DisplayName;
  end;

  if not FileExists(SocketPath) then
    FailAndHalt('Wayland socket not found: ' + SocketPath);
  {$ENDIF}
end;

initialization
  CheckWaylandEnvironment;

end.
