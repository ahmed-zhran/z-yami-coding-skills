## What it does

`herdr` is the Herdr control skill, vendored from Herdr `v0.9.5`. Inside a Herdr pane it drives the `herdr` CLI: layout, commands in other panes, and other agents.

It refuses to run unless `HERDR_ENV=1`. The installed binary is the authority for flags. The skill tells the agent to read `herdr --help` and the command group before it invents a flag. The pin is in [`.agents/external-skills.md`](https://github.com/ahmed-zhran/z-yami-coding-skills/blob/main/.agents/external-skills.md). This package adds **Focus etiquette** on top of the pin: stay in the agent's current workspace, prefer `--no-focus`, and do not steal the human's focus for convenience.

## When to reach for it

Type `/herdr`, or the agent reaches for it when you ask to control TUI panes, tabs, workspaces, or another agent, or when [spec-flow](https://github.com/ahmed-zhran/z-yami-coding-skills/blob/main/docs/engineering/spec-flow.md) chose Herdr and `HERDR_ENV=1`. On Herdr Desktop (`HC_TERMINAL_ID`), that spec calls [herdr-core](https://github.com/ahmed-zhran/z-yami-coding-skills/blob/main/docs/engineering/herdr-core.md) and [herdr-app](https://github.com/ahmed-zhran/z-yami-coding-skills/blob/main/docs/engineering/herdr-app.md) instead. `/ship-spec` and `/ship-release` reach `spec-flow`, which uses Herdr only when that is the mechanism it picked.

For install help, a key that does nothing, or an agent Herdr did not detect, use [herdr-guide](https://github.com/ahmed-zhran/z-yami-coding-skills/blob/main/docs/engineering/herdr-guide.md). This skill does not teach Herdr. It operates it.

## Prerequisites

A Herdr pane (`HERDR_ENV=1`) and the `herdr` binary on `PATH`. The binary and this skill can be from different Herdr versions. When they disagree, the binary wins, which is why the skill reads the live help before the first mutating command.

## The pin

The leading idea is the **pin**. A newer Herdr release shows up as a diff against `v0.9.5`. Someone reviews that diff, replaces the file, updates the pin, and re-applies Focus etiquette (recorded in [`.agents/external-skills.md`](https://github.com/ahmed-zhran/z-yami-coding-skills/blob/main/.agents/external-skills.md)). Until then the published skill stays on `v0.9.5` plus that overlay.

## Common questions

**Does this install Herdr, or replace the binary's skill?**

It does not install the program. If Herdr is running, `herdr --skill` prints the copy bundled with that binary. This package publishes one reviewed copy so every repo shares it. Do not also `npx skills add herdrdev/herdr`. Two skills named `herdr` hide each other.

## It's working if

- Outside Herdr, the agent stops before it runs a control command.
- Inside Herdr, the agent reads the live command help before it splits a pane or starts an agent.
- Background splits and tabs use `--no-focus`, and the agent's work stays in the current workspace unless you asked otherwise.
- The pin matches `v0.9.5` (or a deliberate bump) with Focus etiquette still present.

## Where it fits

`herdr` is the **control** skill [spec-flow](https://github.com/ahmed-zhran/z-yami-coding-skills/blob/main/docs/engineering/spec-flow.md) calls when it chose Herdr and the tickets need panes in sibling child tabs. Steering and retiring those panes lives in `spec-flow`, not in this pin. [herdr-guide](https://github.com/ahmed-zhran/z-yami-coding-skills/blob/main/docs/engineering/herdr-guide.md) is the sibling for humans who are stuck or not set up yet. [ask-yami](https://aihero.dev/skills-ask-yami) routes the rest.
