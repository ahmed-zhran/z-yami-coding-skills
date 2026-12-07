# Child sessions (Herdr)

Use this only when `spec-flow` chose Herdr as the mechanism. `spec-flow` owns that choice. Do not invent a second layout.

The parent session (the one running this ship) stays alone in its own tab. Children never share that tab.

## Policy

1. **Host.** Pick once per run: TUI when `HERDR_ENV` is `1`, Desktop when `HC_TERMINAL_ID` is set. Same host for every child of that run.
2. **Child tabs.** Open children in sibling tabs of the same workspace (TUI) or space (Desktop). Label them `tickets` (or `tickets-2`, `tickets-3`, …). Never split the parent's pane for a ticket.
3. **Cap.** At most **6** live child panes or terminals per child tab. A seventh opens a new child tab and packs the same way.
4. **Grid.** Each child tab aims for a **2×3** board: three panes across the top row, three across the bottom, as equal as the host allows. Fill empty shells before creating a new tab.
5. **Focus.** Stay in the parent's workspace (TUI) or space (Desktop). Create and fill with `--no-focus` / `--focus false`. Never `space.select`, never steal window focus, and never drive the human's focused space for experiments, unless the human asked to watch a child or the task cannot stay in the current space (say so briefly first).
6. **Retire.** When a child this run started has finished its land (or this run no longer needs it), close that pane or terminal so it stops taking a slot. When a child tab this run created has no remaining live children, close the tab. Never close the parent's pane, tab, workspace, or space.

## Open or fill a slot

Before starting a ready ticket, find a free slot on an existing child tab this run owns (fewer than 6 live panes/terminals). If none, create the next child tab and build its empty grid, then take the first free shell.

### TUI (`HERDR_ENV=1`)

Call the Skill tool with "herdr". Commands:

```bash
herdr tab create --workspace "$HERDR_WORKSPACE_ID" --cwd "$PWD" --label tickets --no-focus
```

Read `.result.tab.tab_id` and `.result.root_pane.pane_id`. Build an equal 2×3 from that root (`--ratio` is the fraction kept by the first side). Keep focus off the new panes:

```bash
# root = top-left. Bottom row:
herdr pane split "$ROOT" --direction down --ratio 0.5 --cwd "$PWD" --no-focus
# top row into thirds (first keeps 1/3, then the remainder splits in half):
herdr pane split "$ROOT" --direction right --ratio 0.333 --cwd "$PWD" --no-focus
herdr pane split "$MID_TOP" --direction right --ratio 0.5 --cwd "$PWD" --no-focus
# bottom row the same, starting from the bottom-left pane id
```

Start the ticket agent in a free shell pane (interactive prompt, no foreground command). Name it usefully (`ticket-<issue>`). Task: call the Skill tool with "ticket-flow" for that issue, stop when the pull request is open, wait for this parent to say land.

### Desktop (`HC_TERMINAL_ID` set)

Call the Skill tool with "herdr-core" and "herdr-app". Run `hc --skill` and `herdr-app --skill` before inventing a flag. Keep the parent's space; never `space.select`. Create a sibling tab there without moving the human's view:

```bash
herdr-app ls
herdr-app do tab.new --name tickets --space <space-id> --folder "$PWD" --focus false
```

Read the new tab id from the reply or a fresh `herdr-app ls`. Grow toward the same 2×3 with `pane.split` (`right` / `down`) on panes in that tab. Prefer an empty shell in the grid over a new tab until the tab holds 6. When `pane.split` exposes a ratio argument, use the same thirds as the TUI path; until then, keep the 2×3 tree even if column widths are only approximately even.

Place each ticket with `hc run --bg` in `$PWD`, named `ticket-<issue>` (letters, digits, hyphens only). Pass `--label herdr.space=<id>` and `--label herdr.tab=<id>` for the **child** tab, not the parent's. Start the same kind of agent this session is, in a fresh context window, with the task in the launch: call the Skill tool with "ticket-flow" for that issue, stop when the pull request is open, report that URL with `hc send` to `$HC_TERMINAL_ID`, and wait for this parent to say land. That agent does not land on its own and does not start further agents. If `first_message.sent` is false, read the terminal and send the task once it is ready.

## Steer

Steering is this session's job. The human does not sit in those panes. The generic `hc` / `herdr` manuals say a blocked child needs a person. For children this session started, that person is this session.

Do not wait only on status. Cursor's "Run this command?" / "Not in allowlist" dialog (and "Waiting for approval") often leaves the child status as `working`: the turn does not advance, and `hc wait` sits until its timeout while the dialog is already on screen. While any ticket child is `working` or `blocked`, poll the screen every few seconds (`hc read` / `herdr agent read`). On Desktop you may still use short `hc wait --children any --timeout` check-ins between reads. The read loop is what catches allowlist dialogs. On the TUI use the matching short wait from the herdr skill the same way.

On every read, `blocked`, `error`, timeout check-in, or child report:

1. If the screen shows "Run this command?", "Not in allowlist", or "Waiting for approval": press `hc keys <t> y` (or the matching herdr send-keys) immediately. That is run-once. One `y` clears one queued approval ("Approval 1 of 2"). Read again and repeat until the dialog is gone. Do not send shift+tab or choose Run Everything unless the human in this session asks.
2. A question the ticket, the spec, or the docs already answer: answer it in the child's session (`hc send` / `herdr agent prompt`).
3. An escalate from `spec-flow`: the human answers in the parent session. Relay that answer to the child.
4. The pull request URL: the parent continues `spec-flow` at its land step for that ticket.

Do not treat `working` as "no person needed" when an approval dialog is on screen. Do not leave a child you started waiting on the human at that pane's keyboard. Do not ask the human to press keys in a child pane.

## Retire a finished child

After this session has landed that ticket (or abandoned the child for good):

- **TUI:** `herdr pane close <pane-id>` for the pane this run opened. If the child tab has no panes left that this run still needs, `herdr tab close <tab-id>`.
- **Desktop:** `hc kill <t>; hc rm <t>`, then `herdr-app do pane.close --pane <pane-id>` when a pane remains. If the child tab has no remaining terminals this run owns, `herdr-app do tab.close --id <tab-id> --confirmed true`.

Only clean up children this run started. Leave the parent's tab alone.
