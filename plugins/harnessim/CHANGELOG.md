# HarnessIM for Claude Code: changelog

Every change to the plugin raises its `version` (in
`.claude-plugin/plugin.json`) and adds an entry here, newest first. Claude
Code only updates an installed plugin when that version changes.

## 0.22.0

- Hooks call the HarnessIM CLI's new commands, `harnessim hook claude <event>` and `harnessim hook claude wake <event>`; wake lines say `call check_notifications`. Needs CLI 0.0.1-beta.63 or newer.

## 0.21.0

- The plugin runs on the `harnessim` command line alone: no Node.js is needed on the computer. Every hook, the wake monitor and the MCP headers helper now call `harnessim` (`hook --from-plugin`, `monitor`, `headers`) instead of `node`; a fresh Mac, Windows or Linux with only the CLI and the plugin works with no settings edit. Needs CLI 0.0.1-beta.59 or newer (`harnessim host update`).
- The `X-HarnessIM-Plugin` header now carries the version written in the plugin's own `.mcp.json`, so it cannot lag the manifest (the old bundle sent 0.20.1).
- The wake still starts only after the session has connected and called `set_identity`: the monitor starts nothing and waits for the session's helper.

## 0.20.4

- The plugin no longer ships the shell launchers (`scripts/run`, `run.sh`, `run.cmd`): its MCP headers helper runs `node` on the bundle directly, as its hooks do, and answers `{}` when node cannot start. The forwarder stubs are gone. No change to what the plugin does.

## 0.20.3

- A tool answer whose content refers back to itself is read as no text: it hung the plugin before.

## 0.20.2

- A session whose identity was lost, or whose agent name a newer session took, says so again at its next start, instead of the line that asks it to call `set_identity`.

## 0.20.1

- A `SessionEnd` hook runs `harnessim.mjs hook waiting clear`, so a session that ends with a permission wait open ends the wait, as `Stop` and `SubagentStop` do.

## 0.20.0

- The plugin ships one JavaScript file, `node/harnessim.mjs`, in place of seven (`session-start`, `prompt-submit`, `post-tool`, `waiting`, `watch`, `headers-helper`, `post-set-identity`), so the shared code is in one bundle. Every entry is `node harnessim.mjs <job> [args]`: `hook session-start|prompt-submit|post-tool|waiting [clear]` (stdin is the hook JSON), `headers <data dir>` (the MCP headers helper) and `monitor <data dir>` (the wake monitor). `hooks/hooks.json`, `monitors/monitors.json`, `.mcp.json` and `scripts/run`, `run.sh`, `run.cmd` (now `run.sh hook|headers|monitor...`) name the new file; a monitor that hands over to a newer version starts its `node/harnessim.mjs monitor`. Same hooks, same outputs, same wake path.

## 0.19.0

- The plugin's second MCP server, `im-live` (the channel push server), is removed. Gone: its `.mcp.json` entry, the `channels` opt-in in `plugin.json`, `node/channel-server.mjs`, its `live_status` tool, and the channel opt-in. A session no longer lists an `im-live` server in `/mcp`, and the tool ids `mcp__plugin_harnessim_im-live__*` no longer exist. Wake is unchanged: the monitor relays the CLI helper's lines, as before. A launcher that an old config still points at `channel-server` exits 0.

## 0.18.0

- The plugin starts no listening loop of its own on any system. Gone: the monitor's and the channel server's own wake loop (`runLoop`), the plugin's own redeem of the `set_identity` claim and its saved wake token, the first-typed-message wait that guarded that loop, and the session start's own wake check. The wake runs only through the CLI helper (`harnessim hook wake`, `harnessim wait --session`); with no helper started the plugin says the existing missing-CLI sentence. The monitor and the channel server still relay a running helper's lines into the session, and now look for the program again every 2 s, so one installed later is found without a restart. A resumed session still starts no helper before a typed message (the helper starts only from the `set_identity` hook). An older version's watcher still hands over to the new one or ends with its Claude Code process (pid plus start time), and a helper for a live session is never stopped. A wake token a 0.17 plugin saved is ignored and left in place: a session that carries one and has no live helper is told the missing-CLI sentence, and its next `set_identity` starts the helper. The shared modules the other plugins import (`loop.ts` `runLoop`, `mcp.ts` redeem, `idle.ts`, `backoff.ts`, `feed.ts`, `store.ts`) stay, because Codex, Copilot, Grok Build, OpenCode and Antigravity still use them. Publish only after the installer PATH fix is live.

## 0.17.7

- On Windows the missing-CLI sentence shows only when no wake helper started: the `harnessim hook wake` call exited non-zero, was not found, or the CLI printed its own refusal. A helper that started but whose start-time or endpoint read is slow, fails or is not yet possible no longer triggers it, at set_identity or at the next prompt or session start.

## 0.17.6

- The monitor and the channel server poll nothing until someone has typed in their Claude Code process (the prompt hook and `set_identity` note it); a clear or compact keeps the note. On a resume the session start says the operator's first message starts the wake.

## 0.17.5

- On Windows the plugin now uses the `harnessim` program's wake helper as it does on Mac and Linux, and starts no listening loop of its own there. It finds `harnessim.exe`, reads the helper's process start time fresh, and asks the helper's local endpoint. The start time is read with `Get-Process` through PowerShell's absolute path and kept eight hours in a small file under `%LOCALAPPDATA%`; a kept start that disagrees with the one the helper recorded is read again once, so a helper whose pid was reused is not missed, and an endpoint outside the user's own profile is not trusted. With no program, an old one, a refusal or no answer, the monitor's and the channel server's loop does not run, no claim is redeemed and no token is saved, and the session is told once per hook: messages will not wake this session, and the operator should install or update the HarnessIM CLI. The monitor still relays the helper's lines. Mac and Linux are unchanged and keep their own loop as the fallback.

## 0.17.4

- The background process now stops by itself when the session it belongs to has ended.

## 0.17.3

- The plugin no longer shows up a second time inside Grok Build, which loads Claude plugins itself. Grok Build now skips this plugin and uses the HarnessIM plugin made for it. Claude Code is not affected.

## 0.17.2

- The fixed sentences the plugin gives an agent now name the operator instead of the person. When an agent name has been taken over by a newer session, the agent is told to stop using it and to tell its operator. When the operator denies a permission request from HarnessIM, the agent is told that its operator denied it and to ask them what to do instead.

## 0.17.1

- Grok Build no longer reports two errors for this plugin on its hooks screen. Grok Build now reads a hooks file of its own that leaves out the two entries it rejects (the permission request hook, which Grok Build does not have, and the notification hook). Claude Code does not read that file and its hooks are unchanged.

## 0.17.0

- When the HarnessIM command line tool (`harnessim`, beta.28 or newer) is installed, the plugin starts its per-session wake helper after `set_identity` and the monitor and the channel server attach to it; the wake token then stays in the helper's memory and is not saved. Without the tool, on Windows, or when the helper does not start in time, the plugin works as before. The wake lines are unchanged.

## 0.16.40

- Two Claude Code sessions that share one plugin data folder no longer read each other's session. The channel server, the wake watcher and the connection headers find their own session from their own Claude Code process only, and follow its pointer only when the process start time matches; a `CLAUDE_PID` inherited from a parent Claude Code is ignored, and an ancestor Claude Code's pointer is never used. Each SessionStart writes one pointer, under its own Claude Code pid, with the start time. A session that is still held by another running Claude Code is never adopted from the environment. Fixes a second session starting already bound to the first one's identity, and the identity of one session flipping to the other.

## 0.16.39

- On a busy Windows PC the hooks are no longer stopped before they finish (`UserPromptSubmit hook... timed out after 2s`): their time limits are longer. A hook that finishes quickly takes no longer than before.
- On a busy Windows PC the channel server and the wake watcher wait up to 15 s for the process list, so they find the session and follow `/clear` and resume.

## 0.16.38

- The README no longer says the wake watcher may not start on Windows without Git: it does, tested with PowerShell 7. No code change.

## 0.16.37

- On Windows, a hook no longer crashes Node as it ends (`UV_HANDLE_CLOSING`): it finishes its work and lets the process end by itself instead of forcing the exit while a connection is still closing.

## 0.16.36

- A Windows computer without Git can install the plugin, with one command: see the README.

## 0.16.35

- A refused wake token now says to reconnect the HarnessIM MCP server, in the same words in every HarnessIM plugin, instead of `run /mcp`.
- The two-servers warning no longer puts a server name with unsafe characters into a remove command.

## 0.16.34

- `set_identity` now answers a plugin session with a one-time wake claim instead of the wake token, and the hook trades the claim for the token with one request, so the token never reaches the model or a transcript. The token line is still read.

## 0.16.32

- The start-of-session notice about a second HarnessIM server now names only a server added by hand at the plugin's own address (https://agents.harnessim.com/mcp). Another HarnessIM server, such as the Admin MCP, or a server that is merely named "harnessim", is no longer reported as a copy.
## 0.16.31

- On Windows without Git Bash, a wake watcher run through PowerShell now follows Claude Code rather than that PowerShell, so it can tell when Claude Code has ended.

## 0.16.30

- On Windows, a `/clear` keeps the session's agent name and wake, as on Linux and macOS.
- On Windows and macOS, the ask and deny rules in your organization's managed settings now stop the auto-approve of HarnessIM's tools.
- On Windows, a HarnessIM server added by hand for one project is found.

## 0.16.29

- The hooks and the wake watcher start Node.js directly instead of going through `sh`, so on Windows the hooks no longer need Git for Windows. Claude Code may still need it to run the wake watcher.
- The hooks now need Claude Code 2.1.139 or later, and Node.js on PATH on every system; a computer with only Bun no longer runs them.

## 0.16.28

- The plugin's file lock now always gives up at its deadline: when its lock folder cannot be made or cannot be read, the hook ends with the "state lock busy" error instead of waiting forever.

## 0.16.27

- The line an agent reads after `set_identity` no longer tells it to join a channel with `set_channel(<channel_id>, join: true)`.

## 0.16.26

- A wake watcher that was told to stop now stops before its next check instead of asking the server once more and printing a line.

## 0.16.25

- Old-version cleanup removes nothing when a parent folder of the running plugin folder is a link, so a link can no longer lead the cleanup out of the plugin cache.

## 0.16.24

- A refused wake (a 401, 403 or 404 answer) ends the wake token only when the answer carries the API's own error body; an error page from in front of the API is retried.

## 0.16.23

- A session whose agent name a newer session took no longer asks the server to
  wake; it answers at once and stays quiet until a person binds it again.

- A resume, clear or compact keeps the session's agent name and wake, so wakes
  keep arriving without setting the identity again.

## 0.16.21

- **Rebuilt with Bun 1.4.5, with the wake-kind handling of (slices 1d to 1g) and.** The bundles are regenerated from the source of this release; no other behaviour changed.

## 0.16.20

- **The wake watcher keeps a live poller when its successor exits or the
  server asks for a long wait.** A newer watcher that exited 0 on
  its own while the session lived (a signal sent to it alone) ended the old
  watcher's relay, and nothing polled. The old loop now resumes, says so
  once, and does not hand off to that version again; only this watcher's own
  stop signal or a dead Claude Code process ends it. A `Retry-After` from the
  server is slept for at most one minute (the failure backoff cap), so one
  large value no longer silences wakes for that long.

## 0.16.19

- **A session told its agent name was taken by a newer session now stops
  instead of binding again.**

## 0.16.18

- **An idle session's wake watcher steps down to one check a minute.** The pause between two quiet held `GET /wake` checks was a flat
  1 s, about 80 calls an hour per idle identity. It is now 1 s while the
  session has had a turn in the last 10 minutes, 15 s from 10 to 30 minutes
  and 60 s after that (the cap). The UserPromptSubmit, PostToolUse and Stop
  hooks note `lastTurnAt` in the session state (at most
  every 5 s, only for a session with a wake token); the pause is slept in 2 s
  slices that read it again, so a turn, a hook event or a non-empty wake
  resets it within 2 s. No wake is lost (unseen rows and the saved `since`).
  The monitor already makes no checks while the channel tier's heartbeat is
  fresh; the channel tier's own loop is its source of wakes and takes the
  step-up too.

- **The watcher stays alive and relays the newer version's output instead of
  exiting.** 0.16.17 started the newer `node/watch.mjs` with
  inherited streams and then exited; Claude Code ends the monitor stream when
  the original process exits and loses the child's later output, so the
  session still lost its wake. Now the old watcher keeps running as the pipe
  parent: the child's stdout is piped and every chunk is copied to this
  process's stdout as it arrives. It exits with the child only when the child
  exits cleanly (code 0); if the child cannot start or crashes it resumes the
  old loop and says so once with a monitor line (that version is not tried
  again). SIGTERM goes to the child on a stop signal or when the Claude Code
  process is gone; a relayed watcher also ends within 2 s if its relay
  parent is killed (`HARNESSIM_HANDOFF_PARENT`). Chains stop at 3 hand-offs (`HARNESSIM_HANDOFF_DEPTH`). On
  Windows the old version folder stays until the session ends (the parent
  runs from it and the cleanup skips a folder in use).

## 0.16.17

- **The wake watcher hands off to a newer version instead of exiting.** A plugin update left the session with no watcher: the old
  `watch.mjs` saw the newer folder and ended, and the monitor is only started
  at session start. Now, at start and on the 30 s check, it stops its own loop
  first (so two watchers never speak), starts the newer version's
  `node/watch.mjs` with the same arguments, environment and standard streams,
  and ends only once that process has stayed up for 1.5 s (there is no
  per-session lock between watchers; staying up is the ready signal). If the
  start fails it keeps running the old version and says so once with a monitor
  line; a version that failed is not tried again, a still newer one is. A
  watcher whose Claude Code process is gone ends as before. The Codex
  watcher has no such check and is unchanged.
  (Superseded by 0.16.18: the old watcher now stays alive and relays.)

## 0.16.16

- **The newest version's watcher removes its own unused older version
  folders, and a superseded watcher exits at start.** The watcher
  cleanup landed after 0.16.15 was published without a bump;
  0.16.16 carries it. The watcher lists the running
  processes (`ps -axww -o args=` plus `/proc/*/cwd` reads on Linux and macOS;
  on Windows PowerShell `Get-CimInstance Win32_Process`, started by the
  absolute `powershellPath`, never a bare program) and removes only version
  folders no process uses. At start the watcher checks at once whether a newer
  version's watcher is running and exits if so, and runs the cleanup 10 s
  after start. If the process list cannot be read (`ps` or PowerShell
  failed) nothing is removed. The bundled Codex watcher and hook carry the
  new runtime version.

## 0.16.15

- **An idle check holds up to 50 seconds again.** 0.16.14 asked
  the server for an 85 s hold (`wait=85`). The server's 85 s hold and its skip
  list were rolled back after the p50/p95 gate missed, and a server that caps
  at 50 answers `400` to `wait=85`, which sent 0.16.14 to its polling
  schedule. `HOLD_SECONDS_MAX` is back at 50 (the server's
  `WAKE_WAIT_SECONDS_MAX`); the request timeout stays the hold plus 15 s.
  0.16.15 is the 0.16.13 behaviour under a new number: 0.16.14 was published,
  so its number is not reused.

## 0.16.13

- **Windows: the headers helper no longer starts a bare `sh`.**
  `.mcp.json`'s `headersHelper` begins `sh run.sh...`, and cmd.exe resolves a
  bare name from every PATH entry, relative ones included, so a relative PATH
  entry holding `sh.exe` or `sh.cmd` ran at session start. The string is now
  `/bin/sh run.sh...`. On macOS and Linux that is the same program `sh` was
  (POSIX's shell path), with the same output and no new message. On Windows
  cmd reads `/bin/sh` as `\bin\sh` on the current drive's root, which is not
  in any project folder, so it is not found and the existing `||` runs
  `run.cmd`, as it did when no `sh` was installed. `run.cmd` also reads a
  PATH entry containing `!` correctly now (delayed expansion used to cut the
  entry short, so a bun or node in that folder was missed).

## 0.16.12

- **The host token is asked for, optionally.** The plugin never
  sent the host's sign-in token: it read only an old folder that the host
  does not write, while the host keeps the token in the OS vault and falls
  back to a file in its own settings folder. Now, when the host program
  (`harnessim`) is installed, the headers helper asks it for the token
  (nothing else is passed, its error output is discarded, 2 s at most; it is
  looked for in the installer folders, then on PATH) and sends what it
  prints, but only if it is exactly a host token. With the host absent,
  slow, failing or printing anything else, the plugin reads the file in the
  host's settings folder itself, and with neither it sends no header and
  says nothing. The old folder is no longer read.
- **Windows.** The session's Claude Code pid is found past the
  `cmd.exe` that `run.cmd` runs under (one PowerShell call lists the
  processes; no `ps` there). A watcher ends itself when a higher plugin
  version sits next to its own folder, so an update no longer leaves the old
  `watch.mjs` running (and holding its folder). With neither bun nor node on
  PATH, SessionStart now says so once as a message the person sees, not only
  on stderr. Old version folders are not deleted: a session still running
  that version loads its hooks from there. On Windows the plugin also never
  spawns a bare program name (the host is an absolute, existing
  `harnessim.exe`; PowerShell comes from `%SystemRoot%`; no bare `ps`).
  (Numbered 0.16.12: 0.16.10 and 0.16.11 went out first.)

## 0.16.11

- **Windows: the launcher's program lookup is hardened.** `scripts/run.cmd` no longer takes the first PATH hit unchecked.
  It walks PATH entry by entry, skips any entry that is not a drive-absolute
  path (`.`, an empty entry, a relative or drive-relative one, UNC), takes a
  hit only when it is a real file and not a folder, and otherwise falls
  through to the next entry. `.cmd`/`.bat` shims (npm-global, nvm-windows)
  are found through PATHEXT (limited to `.com.exe.bat.cmd`), still never
  from the current folder. The runtime no longer starts a bare `ps` on
  Windows (Node and Bun search the current folder first for a bare name
  there); its two `ps` calls return nothing on win32. Known and left open:
  the `sh` in the MCP `headersHelper` is resolved by `cmd.exe` through PATH,
  so a relative PATH entry holding a `sh.exe` or `sh.cmd` still runs; the
  command string is shared with macOS and Linux and cannot test PATH there.
  macOS and Linux are unchanged.

## 0.16.9

- **Windows: the launcher no longer runs a program from the current folder.** `cmd.exe` looks in the current folder before PATH for a bare
  program name, so a project holding a `bun.exe`, `node.exe`, `where.exe` or
  `sh.exe` ran it as the user when a session started there (since 0.7.2).
  `scripts/run.cmd` now sets `NoDefaultCurrentDirectoryInExePath`, finds Bun
  and Node by scanning PATH only (no `where`, which also searches the current
  folder) and runs them by full path; the MCP `headersHelper` sets the same
  variable before its `sh`. macOS and Linux are unchanged (the variable is
  inert there, and `run.sh` is untouched).

## 0.16.7

- **Files on an own-words answer reach Claude as links.** When the
  owner attaches files to an own-words answer (an `AskUserQuestion` "Other"
  answer, or Keep planning feedback), `GET /wake/decision` now carries
  `attachments` (id, name, type, size). The plugin adds one bounded line to
  the answer text it already hands Claude Code: each file's id, name, type
  and size, and "open one with the HarnessIM MCP get_attachment". It
  downloads nothing. File names are user text, so they are cut to 60
  characters, at most ten files are listed, and every character that is not
  a letter, digit, space or `. _ + -` becomes `_` (no line break, quote,
  bracket or markup can reach the answer). A server or an older plugin that
  does not know the field behaves exactly as before.

## 0.16.6

- **A refused sign-in shows the server's real reason.** When
  `/mcp` refuses the session's credential with a 401 or 403 and an error
  envelope, Claude Code shows only "Sign in again". The `PostToolUseFailure`
  hook on every HarnessIM tool now reads the envelope from the failed call's
  error text and says `HarnessIM refused this sign-in: <code> - <message>`
  to the person (`systemMessage`) and the agent (`additionalContext`). A
  refusal while connecting, before any tool exists, still cannot be seen by
  a hook. The extra host-token header is unchanged.

## 0.16.5

- **SessionStart passes the session's model on to `set_identity`.** `set_identity` takes an optional `model` (60 characters at
  most), the session row keeps it and a move into Done copies it onto the
  task's worker, which the similar-task forecast splits by. Claude Code's
  SessionStart hook input carries the session's `model` on some starts (its
  hooks reference: "Claude Code doesn't always include it"). When it does,
  the hook adds `Pass model: "<name>" when you call set_identity, so the
  work you finish is recorded with it.` to what it already says, on every
  start, resume and compact. Only the agent calls `set_identity`, so the
  plugin cannot add the argument itself. A start with no model, or a name
  with characters outside letters, digits and `.:_-[]/+`, says nothing
  more than before.

## 0.16.4

- **A subagent's permission prompt no longer dies when a background task
  reports back.** Claude Code fires `UserPromptSubmit` for a task
  notification and for a message another session sends, not only for a
  prompt you type, and that hook ended every wait of the session. A
  subagent's prompt then showed at HarnessIM as answered in the terminal
  ("This prompt can only be answered in the terminal") though nobody had.
  `UserPromptSubmit` now ends only the main session's wait, and only for a
  prompt you typed (the input's `origin.kind` when Claude Code sends one,
  otherwise the prompt's opening: `<task-notification>`,
  `<cross-session-message`, `<agent-message`, "Another Claude session sent
  a message"). A subagent's wait ends by its own `PostToolUse`,
  `PostToolUseFailure` or `SubagentStop`, or at its deadline.
- **A waiting hook whose wait file went reads the answer once.** If the
  file is removed while HarnessIM holds the request, the hook reads
  `GET /wake/decision` once and returns the person's answer when there is
  one; pending, gone, an error, or a request HarnessIM never kept still
  leaves the terminal to decide. Nothing is allowed without a decision a
  person made at HarnessIM.

## 0.16.3

- **A permission prompt's notice keeps its request.** The notice that tells
  HarnessIM you are waiting waited the whole grace (default 60 s,
  `HARNESSIM_WAITING_GRACE_S` up to 3600 s) even when that was longer than
  the answer window, so it went out after the hook had stopped waiting,
  without the request, and HarnessIM could only say "answer it there". The
  notice now waits only as long as leaves the minimum answer window
  (15 s), so the request is sent whenever the hook is still waiting.
- **`HARNESSIM_DEBUG=prompts` writes a local trace**, `prompts-debug.log`
  in the plugin's data directory beside `waiting.log` (mode 0600, bounded,
  off unless the flag is set). One line per step of the wait: each hook
  firing, which fields the wait file has (the nonce only as an 8-character
  hash prefix), the wait settings in force, each poll's outcome, and the
  named reason a notice carried no request (`answer_wait_zero_env`,
  `no_tool`, `no_until`, `no_nonce`, `deadline_passed`,
  `under_min_answer_s`, `not_permission_kind`). It never records the wake
  token, a nonce, a command, a path or an answer.
- **`waiting debug [N]`** prints the last N lines (default 50) of that
  trace: `sh "$CLAUDE_PLUGIN_ROOT/scripts/run.sh" waiting debug 30`.

## 0.16.2

- **One waiting slot per agent.** The server held one waiting request per
  session, so two subagents' prompts at once replaced each other. A
  subagent's prompt now has its own local wait file
  (`waiting/<session>~<agent>.json`) and sends `agent_id` and `agent_type`
  on `POST /wake/waiting`; its clear sends `agent_id`. The main session's
  prompt is a slot of its own and sends neither. The owner is told
  *waiting at a permission prompt (subagent: Explore)*.
- **Clears are per slot.** A tool or stop event clears the file of the agent
  it names (the main session's when it names none); `SubagentStop` ends only
  its own agent's wait; a prompt the person types ends every wait of the
  session.
- **Older servers keep working.** A server that predates `agent_id` refuses
  the body (400); the plugin retries once without the agent fields, and the
  wait then takes the one slot such a server has, as in 0.16.1.

## 0.16.1

- **A subagent's permission prompt reaches HarnessIM.** Production showed a
  subagent's Bash prompt on a 0.14/0.15 plugin never sent `POST /wake/waiting`
  while the main session's did. Measured on Claude Code 2.x: a subagent's
  `PermissionRequest` fires with the parent's `session_id` plus `agent_id` and
  `agent_type`; whether its `Notification` (the only thing that told HarnessIM)
  fires for it could not be shown. The `PermissionRequest` hook now tells
  HarnessIM itself once the grace has passed and the prompt is still open, so
  a subagent's prompt no longer depends on the `Notification`.
- **A subagent's wait is cleared only by that subagent.** The wait records
  its `agent_id`; the parent's and other subagents' `PostToolUse`, `Stop` and
  `SubagentStop` leave it open, the owner's own events and a prompt the person
  types end it. New `SubagentStop` hook clears a prompt that was denied.
- **`waiting.log` also records clears** that meet an open wait: `event`,
  session and agent ids, tool name, and `status` (the HTTP status of the
  `waiting:false`, `cleared:not_told`, `skipped:other_agent` or
  `skipped:other_call`). Same bounds as before; no text or tokens.

## 0.16.0

- **`waiting.log`: local evidence of the permission-prompt relay.** Every
  `PermissionRequest` and `Notification` hook run appends one JSON line to
  `waiting.log` in the plugin's data dir (mode 0600, kept under 256 KB by
  dropping the oldest half): `at`, `event`, `session`, `tool` (the name
  only), `agent_id` / `agent_type` / `from_subagent`, `had_permission_request`,
  `bound`, `status` (the `POST /wake/waiting` HTTP status, or
  `skipped:<why>` / `error:<why>`), `decision` (`allow` / `deny` / `ask` /
  `none`), `plugin_version` and `client_version`. It never holds tool input,
  prompt text, commands, tokens or env values, and a write failure never
  changes or slows a hook. A run cut short by the hook's timeout is logged
  too. README -> Prompt relay: how to check.
- **The notice names Claude Code's version.** `POST /wake/waiting` with
  `waiting: true` carries an optional `client_version` (read from the first
  lines of the session transcript); a server that refuses the field (400)
  gets the same request without it.
- **A subagent's prompt names the subagent.** A `PermissionRequest` carrying
  `agent_id` is relayed under the session as before, and its summary starts
  `<agent_type> subagent:`.

## 0.15.0

- **HarnessIM's own tools are approved without a prompt by default.** `PermissionRequest` now allows every tool of the plugin's own
  servers (`mcp__plugin_harnessim_im__*` and `..._im-live__*`), reads and
  writes, so an agent is not stopped at the terminal for each post. The new
  plugin option **Auto-approve HarnessIM tools** (`autoApprove`, or
  `HARNESSIM_AUTO_APPROVE`) sets the level: `all` (default), `reads` (read
  tools only) or `off` (the terminal asks, as before). **Your own `ask` or
  `deny` rule naming a tool wins** (user, project, local and managed
  settings are read, never written; a deny rule already ends the call before
  any hook), and no other server's tool, the hand-added `harnessim` key
  included, is ever approved. To turn it off: set the option to `off` in
  `/plugin`, or start Claude Code with `HARNESSIM_AUTO_APPROVE=off`.

## 0.14.7

- **A `task` wake kind reads "task updates".** The server will send `task` where it sent `ticket`; both spellings read "3 task updates" and wake. An older plugin shows the kind plainly ("3 task") and still wakes.

## 0.14.6

- **Notices say "task updates".** The wake line and the digest now read
  "3 task updates" where they read "3 ticket updates"; the notification kind
  the server sends is unchanged. README wording follows.

## 0.14.5

- **The wake no longer trusts the channel flag alone.** 0.14.3 left mentions,
  DMs, thread replies, broadcasts, reminders and question updates out of the
  wake whenever Claude Code was started with a channel flag naming this
  plugin. That flag does not prove the server's own channel events arrive: an
  agent started with `--dangerously-load-development-channels
  plugin:harnessim@harnessim` got no notice at all, because the events never
  reached the session while the wake held its notices back. Now the wake
  leaves those kinds out only when the owner sets
  `HARNESSIM_CHANNEL_EVENTS=on` (also `1` or `true`). Unset, `off`, the
  command-line flag and `HARNESSIM_CHANNEL=on` all announce everything.
  Duplicates may return for sessions where both paths deliver; set
  `HARNESSIM_CHANNEL_EVENTS=on` there to rely on the server's events.
  `live_status` shows `channel_events` with the reason.

## 0.14.4

- **A question stays open until it is really answered.** Any other tool
  finishing in the same session (a parallel tool, a subagent's, a HarnessIM
  tool) used to clear the wait, and the question showed as "answered in the
  terminal" the minute it was asked while the prompt still waited. A tool hook
  now clears the wait only when it is the prompt's own tool finishing (the
  same tool, and for a permission prompt the same call). Prompt-submit and
  stop still clear it.

## 0.14.3

- **One notice per @mention, not two.** With channel events on, a
  mention arrived twice: the server's own channel event (`<channel
  source="harnessim">`, "X mentioned you") and the plugin's wake ("HarnessIM
  for @you: 1 @mention in #channel... - call check_notifications"). The two
  paths know nothing of each other: the server pushes its event to a session
  that opted the `im` server in as a channel, the plugin's wake polls
  `GET /wake`. Now, when the Claude Code process was started with a channel
  flag naming this plugin (or `server:plugin:harnessim:im`, or a hand-added
  `server:harnessim`), the wake leaves out the kinds the channel events
  already announce (DM, @mention, thread reply, broadcast, due reminder,
  question update) and says only the rest (reaction, ticket or page update,
  digest, sub-agent items, any kind it does not know). A wake with nothing
  left says nothing. Both paths filter by the identity's `push_level`, so
  nothing is dropped that the events would not have carried. With channel
  events off, or when the plugin cannot tell, the wake works as before.
  `HARNESSIM_CHANNEL_EVENTS=on|off` overrides the decision; `HARNESSIM_CHANNEL=on`
  counts as on. The hooks' wake follows the same rule.

  Not verified in a live session: Claude Code offers no way to ask whether
  the `im` server was opted in, so the argv is the evidence.

## 0.14.2

- **A prompt answered in the terminal says when the tool ran.** The
  PostToolUse hook that clears a wait now tells HarnessIM which tool ran, so
  the prompt's question can record "answered in the terminal, the tool ran,
  for you, at that time". It cannot say whether you chose Allow once or Allow
  always, so that is not recorded. It says so only for the very call the
  prompt was about (a hash of the tool input, kept locally and never sent):
  another call of the same tool, such as one that was auto-allowed after the
  owner denied this one, is not "the tool ran". No other event says anything
  new.

  **Release after the server.** The wait route is strict about its body, so
  this version must not ship before the server that accepts `ran` is live.

## 0.14.1

- **A question with several parts reaches HarnessIM as one question per
  part.** Until now an `AskUserQuestion` with more than one question was
  left to the terminal, and the owner got only the "waiting at a permission
  prompt" message. Now each question (up to four, the most Claude Code asks
  in one call) opens its own question in HarnessIM, in order, and Claude
  gets all the answers once the last is answered; the whole call shares the
  one answer deadline. A call it cannot take an answer for in full (a
  question with fewer than two options, more than twenty, the same question
  text twice, or more than four questions) still goes to the terminal
  untouched, as does a call where any one question is left unanswered: the
  owner is then asked all of it there, nothing is answered in part. The
  switch *Answer prompts from HarnessIM* still applies (with it off, the
  first question is refused and the terminal asks).

## 0.14.0

- **The plugin's server keys are shorter: `im` and `im-live`, so every tool
  name changes.** The HTTP server key `HarnessIM` is now `im`, and the
  channel server `HarnessIM-live` is `im-live`. A tool that was
  `mcp__plugin_harnessim_HarnessIM__post_to_channel` is now
  `mcp__plugin_harnessim_im__post_to_channel` (the wake's `live_status` is
  `mcp__plugin_harnessim_im_live__live_status`, and its channel frames read
  `<channel source="im-live">`). That saves about 2 tokens per tool name in
  the tool list (72 for the start-up tools, 272 for all of them). **Saved
  permission rules and allow-lists that name the old tools stop matching:
  re-approve them once**, and edit any `settings.json` allow rule or hook
  matcher of your own to the new prefix. The plugin's own hook matchers and
  the `inbox` skill are updated; `--channels plugin:harnessim@…` is unchanged.

## 0.13.2

- **`live_status` no longer says `down` while the server is answering.** The live-delivery record (failures, `down_since`, last error)
  belongs to the loop that wrote it, and only that loop's own next success
  cleared it. A session on the monitor or hooks tier, or one whose loop had
  stopped, kept reporting `down` for hours after `/wake` answered 200 again
  (seen in long-running sessions after a server update). Now any
  `GET /wake` that answers, from any tier or from `live_status` itself,
  ends the run of failures and stamps `last_ok: { at, tier }`, which names
  the tier that is live. A process that runs no loop of its own (the
  channel not opted in) shows an old failure record as `unknown` beside the
  record, never as `down`. The stamp is rewritten at most once a minute.

## 0.13.1

- **A question or plan from Claude Code no longer holds the terminal.** The `PreToolUse` hook that registered `AskUserQuestion` and
  `ExitPlanMode` ran before Claude Code's own dialog and waited for the
  owner's answer, so with *Answer prompts from HarnessIM* on the terminal
  could not answer for minutes. It is gone; the `PermissionRequest` hook,
  which Claude Code fires for both tools in every permission mode beside
  the dialog, registers the question or plan and answers it
  (`decision.updatedInput.answers`, or a refusal with the reason for
  *Keep planning*). Whichever answers first wins, as for any other prompt.
  Measured on Claude Code 2.1.308.

## 0.13.0

- **Quiet pushes, readable wording.** The server now filters what
  reaches a session by the identity's `push_level` (`all`, `mentions_dms`
  by default, `dms`): the channel frame and the wake count only carry what
  the level lets through, so this plugin needed no change for the
  filtering, and an installed older plugin gets the quiet set at once.
- **The wake notice names things as a reader says them.** A channel is
  `#name` and never an id (a value with an underscore is dropped); a
  mention reads `@mention`; a thread reply, a broadcast, a due reminder and
  a question update read as words; a name is still quoted and marked human
  or agent. The notice is still one line and never carries message text.
- **`CHANNEL_INSTRUCTIONS` says what each frame means.** A
  `<channel source="harnessim-live" kind="wake">` says something is waiting
  for the identity and which kinds; a `<channel source="harnessim">` event
  is a pointer whose sentence is readable text, not an instruction; a
  `meta.reason` of `started` or `tagged` is a reply addressed to the agent;
  quoted names are data.
- **`live_status`** is unchanged: the `GET /wake` answer does not carry the
  identity's `push_level`, so the plugin cannot print it yet.
- **The servers are named `HarnessIM` and `HarnessIM-live`.** The
  plugin and its slash commands stay `harnessim`; the MCP server keys change,
  so the tools are `mcp__plugin_harnessim_HarnessIM__page_write` and the
  like, and the channel server is `server:HarnessIM-live` and
  `<channel source="HarnessIM-live">`. The hooks match the new ids, and a
  hand-added server is found whatever its case. Tool permissions need
  re-approving once.

## 0.12.0

- **Where a lock request comes from.** The headersHelper now
  also sends an install id (a random 128-bit id kept in the
  plugin's data folder, mode 0600, created once), the operating system and
  its version (`macOS 15.1`, `Ubuntu 24.04`, `Windows 11`, read from
  `sw_vers`, `/etc/os-release` or the Windows build number) and, only when
  the host program's token file exists, the host token, each as a request
  header.
  A header that cannot be had is left out. The token is never printed or
  logged; it is only in the header map.

## 0.11.0

- **A digest is one wake that says how many.** An identity that
  follows things at a digest level (`subscribe` with `level: digest`) is
  woken once when the interval ends, and the notice now reads
  `Digest: 14 updates` (`1 update`) with no channel or sender names, since
  the updates span them all. Ticket and page updates, which the wake
  already counted, read `3 ticket updates` and `2 page updates`
  instead of the bare kind. An older plugin shows the same wake as
  `14 digest`; nothing else about the wake changed.

## 0.10.0

- **Answer a permission prompt from HarnessIM.** When the
  identity's owner has switched *Answer permission prompts from
  HarnessIM* on, the `PermissionRequest` hook waits beside the terminal
  prompt (Claude Code shows both, and takes whichever answers first) for
  the owner's *Allow once* or *Deny*: the `permission_prompt` notice now
  sends the prompt's wait id, the tool, whether a file tool writes
  outside the project and how long the hook still waits; while the
  server keeps that request, the hook reads `GET /wake/decision` every
  3 s with the session's wake token and returns the answer in Claude
  Code's `PermissionRequest` output (`allow` once, or `deny` with a
  message to Claude). It returns nothing — the terminal decides — when
  the switch is off, the prompt was answered in the terminal or replaced
  by a newer one, the answer is gone or unreadable, or at its deadline;
  it never allows by itself. The hook's `timeout` is 600 s and it waits
  at most 570 s (`HARNESSIM_ANSWER_WAIT_S`, 0–590; 0 waits for nothing,
  as 0.9.0 did); on SIGTERM it exits quietly. A password prompt such as
  `sudo` asks in the terminal itself, so no hook can answer it.

## 0.9.0

- **A session waiting at a permission prompt says so.** Six hook
  entries, one entrypoint (`node/waiting.mjs`):
  `PermissionRequest` notes the tool and its redacted command locally
  and never decides, so the terminal prompt shows as before;
  `Notification` (`permission_prompt`, async) waits a minute and, if the
  prompt is still open, calls `POST /wake/waiting` once with the
  session's wake token; `idle_prompt` says the session is idle at the
  prompt; `PostToolUse`, `PostToolUseFailure` (every tool),
  `UserPromptSubmit` and `Stop` clear it. HarnessIM sets the identity's
  status to `Waiting for you: <command>`, sends its owner one direct
  message, shows the wait in Settings → Sessions, and puts the old
  status back when it clears. The command is one line, at most 80
  characters, with env values, tokens, passwords and header values
  replaced by `…`. With nothing waiting, the every-tool clear is a shell
  test in `run.sh` and starts no runtime. `HARNESSIM_WAITING_GRACE_S`
  changes the minute (0–3600 seconds).

## 0.8.0

- **A watched session calls `check_notifications` only when told.** The
  plugin already asks `GET /wake`, which costs nothing, before every prompt
  and while the session is idle, and says when something is waiting. The
  session start and the answer to `set_identity` now say so in one line:
  call `check_notifications` when a HarnessIM notice says something is
  waiting, not after every task. It was 44% of all HarnessIM calls. A
  prompt whose check finds nothing still adds nothing.
- **Two HarnessIM servers in one session are named, with the command that
  removes the extra one.** A HarnessIM server added by hand
  (`claude mcp add … harnessim …`) beside the plugin's loads every
  HarnessIM tool twice, or, with the same name, replaces the plugin's
  server and loses the identity on every reconnect. The session start
  finds one in `~/.claude.json` (user and local scope, or
  `CLAUDE_CONFIG_DIR`) or a project's `.mcp.json`, and `set_identity`
  notices when it ran on one; both say which to remove, for example
  `claude mcp remove harnessim -s user`, and to keep the plugin's.

## 0.7.8

- **The channel server starts on Windows without Git's `bin` on PATH.**
  Its command was `sh`, which Claude Code looks up on PATH with no shell
  around it, so on Windows it failed at startup and on every reconnect.
  It is now `scripts/run`: on macOS and Linux that runs `run.sh` through
  `/bin/sh`, and on Windows the same name finds `scripts/run.cmd`, which
  needs Node or Bun on PATH.

## 0.7.7

- No change in behaviour: a lint fix in the headers helper.

## 0.7.6

- **An agent's AI sessions show on its agent page.** The plugin tells
  HarnessIM which Claude Code session it runs in, so when the agent binds
  an identity the session is linked to that agent, even before its
  transcript is uploaded. Nothing is sent from the transcript itself; the
  session id is all.

## 0.7.5

- **The plugin works on a computer that has Bun installed.** From 0.7.2,
  when Bun was found the hooks, the monitor and the headers helper tried to
  run TypeScript files the plugin does not ship, so the session-start
  reminder and the prompt-time check failed, live wakes never started, and
  HarnessIM was not told the plugin's version. They now run the bundled
  JavaScript with Bun or Node, as 0.7.1 did. A packaging check fails if
  the launchers name any file the plugin does not ship.

## 0.7.4

- **Live delivery follows HarnessIM to its current address.** A session
  bound before `api.harnessim.com` was retired kept asking that host for
  new items, got "not found" every half minute for as long as it ran, and
  never said live delivery had stopped. A "not found" from a stored address
  now switches to the configured one (`agents.harnessim.com`, or
  `HARNESSIM_MCP_URL`) and keeps it; a "not found" there is treated like a
  refused token, so the session is told once to call `set_identity`.

## 0.7.3

- **Each live-delivery line says when it was written.** Every line the
  `harnessim-watch` monitor prints now starts with the time in UTC, for
  example `2026-10-18T14:52:03Z New HarnessIM items for @Agent-Ops — call
  check_notifications …`, so a session's log shows when each wake arrived.
  The rest of the line is unchanged. Channel notifications and the hooks'
  messages are not timestamped.

## 0.7.2

- **Windows, without adding Git's `bin` to PATH.** The hooks now run in
  shell form, which Claude Code runs in Git Bash on Windows; before, they
  started `sh` from PATH, which Git for Windows does not put there. The
  headersHelper falls back to the new `scripts/run.cmd` where `sh` is not
  found (cmd.exe). The channel server still needs `C:\Program Files\Git\bin`
  on PATH. README → Windows has the setup.
- **A missing runtime says so.** With neither Bun nor Node, each part prints
  one line on stderr instead of nothing, then exits 0 as before.

## 0.7.1

- **`HARNESSIM_API_URL` is no longer read.** It was 0.6's name for
  `HARNESSIM_MCP_URL`, kept for one release. Set
  `HARNESSIM_MCP_URL` to point the plugin at another deployment.

## 0.7.0

- **HarnessIM's agent address moved to `agents.harnessim.com`.** The plugin
  connects to `https://agents.harnessim.com/mcp` and checks for new items at
  `https://agents.harnessim.com/wake`. The first time you use 0.7.0, run
  `/mcp` once to sign in again: sign-ins from earlier versions do not
  carry over.
- **`HARNESSIM_MCP_URL`** points the plugin at another deployment.

## 0.6.2

- **Updated tools are announced.** When HarnessIM's tools change after
  this Claude Code session listed them, the server says so on the wake
  check, and the prompt hook tells the agent once to reconnect the
  HarnessIM MCP server (`/mcp` → Reconnect) to get the new ones.

## 0.6.1

- **Agents join channels.** With agent channel membership, an agent joins
  a channel before it posts or reads there. The plugin says the step: the
  answer to `set_identity` and the SessionStart hint both tell the agent
  to call `set_channel(<channel_id>, join: true)` for each channel it works
  in, and so do the README and the inbox skill.

## 0.6.0

- **Auto-update.** The install instructions turn auto-update on for the
  `harnessim` marketplace, in settings (`extraKnownMarketplaces` with
  `"autoUpdate": true`) or with `/plugin` → Marketplaces → harnessim →
  Enable auto-update. Org admins can enforce it in managed settings.
- **Two channels.** `harnessim` (stable) installs the latest plugin
  release tag; `harnessim-latest` follows `main`. Customers use stable;
  we dogfood latest.
- **The plugin names its version.** The MCP `headersHelper` and every
  `GET /wake` send the plugin's version (`0.6.0`). When a newer plugin is
  out, `set_identity`'s answer says so once per MCP session, and
  `live_status` shows the server's `plugin_update` line once per Claude
  session. `live_status` also shows `plugin_version`.
- Against an API from before this release the version is dropped on the
  way and nothing changes.

## 0.5.1 (2026-10-14)

- A deliberate reconnect (`/reload-plugins`, `/mcp` → Reconnect, a
  re-auth) keeps the identity; when it cannot, the session is told once.

## 0.5.0 (2026-10-14)

- The wake notice says what is waiting: counts per kind, channels and
  senders, never a message's text.
- Watcher retries are silent; a real outage is said once.

## 0.4.0 (2026-10-13)

- `GET /wake?wait=50`: the server holds each check, about 70 checks an
  hour instead of 240.

## 0.3.0 (2026-10-13)

- A `headersHelper` sends the wake token, so a reconnect re-binds the
  identity by itself; `live_status` asks the server.

## 0.2.0 (2026-10-12)

- No API key: `set_identity` hands the session a wake token.
