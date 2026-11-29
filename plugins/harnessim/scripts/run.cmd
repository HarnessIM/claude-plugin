@echo off
rem run.cmd <entry> [args...] - run.sh for Windows cmd.exe (0.7.2).
rem
rem Claude Code runs an MCP headersHelper through cmd.exe on Windows, where
rem `sh` is usually not on PATH, so the helper's command falls back to this
rem file when `sh` cannot be found. Same choice as run.sh: HARNESSIM_RUNTIME,
rem then Bun, then Node, and whichever it is runs the prebuilt node\ bundles,
rem never src\ (the published plugin has none; 0.7.5).
rem With neither it prints one line to stderr and exits 0; the headers helper
rem still prints {} so the MCP connection goes ahead. No labels, so the file
rem behaves the same with LF or CRLF line endings.
setlocal
rem cmd.exe looks in the CURRENT FOLDER before PATH for a bare
rem program name, so a project holding a bun.exe, node.exe or where.exe would
rem run it at session start. This variable turns that lookup off for every
rem program cmd starts below (and for the runtime's own children). Bun and
rem Node are then found by scanning PATH only (`%%~$PATH:p`, never the
rem current folder, and `where` is not used: it searches the current folder
rem too), and run by full path.
set "NoDefaultCurrentDirectoryInExePath=1"
set "root=%~dp0.."
set "name=%~1"
set "known="
for %%e in (session-start prompt-submit post-set-identity post-tool watch channel-server headers-helper waiting) do if /i "%name%"=="%%e" set "known=1"
if not defined known exit /b 0
set "runtime="
if defined HARNESSIM_RUNTIME set "runtime=%HARNESSIM_RUNTIME%"
rem `%%~$PATH:p` took the first hit unchecked, and a PATH entry of
rem `.`, an empty one or a relative one made that hit the current folder
rem again, with no way to tell. The scan below is ours instead: it walks PATH
rem entry by entry, skips any entry that is not a drive-absolute path
rem (X:\...; a relative, empty, drive-relative or UNC entry), and takes a
rem file only when it is a real file (not a folder) with an extension from
rem PATHEXT limited to .com .exe .bat .cmd, so an npm-global or nvm-windows
rem bun.cmd / node.cmd shim is found. Otherwise it falls through to the next
rem entry. An absolute entry is the person's own choice and is trusted.
set "pbun="
set "pnode="
set "pe=%PATHEXT%"
if not defined pe set "pe=.COM;.EXE;.BAT;.CMD"
rem Quotes round an entry are dropped first: they would unbalance the list.
set "pth=%PATH:"=%"
rem delayed expansion (on below) would eat a `!` in an entry (a `^`
rem inside quotes is safe), so it is escaped here, while expansion is still
rem off. Delayed expansion reads the `for` line once and `set "d=%%~d"` once,
rem so the `!` is escaped twice and the loop reads every entry back unchanged.
set "pth=%pth:!=^^^!%"
setlocal EnableDelayedExpansion
for %%d in ("%pth:;=" "%") do (
  set "d=%%~d"
  if "!d:~1,2!"==":\" (
    if "!d:~-1!"=="\" set "d=!d:~0,-1!"
    for %%x in (!pe!) do for %%k in (.com .exe .bat .cmd) do if /i "%%x"=="%%k" (
      for %%n in (bun node) do if not defined p%%n if exist "!d!\%%n%%x" for %%f in ("!d!\%%n%%x") do (
        set "a=%%~af"
        if not "!a:~0,1!"=="d" set "p%%n=!d!\%%n%%x"
      )
    )
  )
)
endlocal & set "pbun=%pbun%" & set "pnode=%pnode%"
if not defined runtime if defined pbun set "runtime=%pbun%"
if not defined runtime if exist "%USERPROFILE%\.bun\bin\bun.exe" set "runtime=%USERPROFILE%\.bun\bin\bun.exe"
if not defined runtime if defined pnode set "runtime=%pnode%"
if not defined runtime (
  if /i "%name%"=="headers-helper" echo {}
  echo HarnessIM plugin: neither bun nor node is on PATH, so %name% did not run. Install Node.js or Bun. 1>&2
  rem stderr is not shown to the person: say it once where they can see it.
  rem A SessionStart hook systemMessage is shown; a marker file
  rem in the plugin data folder keeps it to one time.
  set "said="
  if defined CLAUDE_PLUGIN_DATA if exist "%CLAUDE_PLUGIN_DATA%\no-runtime-said" set "said=1"
  if not defined said if /i "%name%"=="session-start" echo {"systemMessage":"HarnessIM plugin: neither bun nor node is on PATH, so its hooks and wake monitor cannot run. Install Node.js or Bun, then restart Claude Code."}
  if not defined said if /i "%name%"=="session-start" if defined CLAUDE_PLUGIN_DATA mkdir "%CLAUDE_PLUGIN_DATA%" 2>nul
  if not defined said if /i "%name%"=="session-start" if defined CLAUDE_PLUGIN_DATA echo said>"%CLAUDE_PLUGIN_DATA%\no-runtime-said"
  exit /b 0
)
"%runtime%" "%root%\node\%name%.mjs" %2 %3 %4 %5 %6 %7 %8 %9
exit /b %errorlevel%
