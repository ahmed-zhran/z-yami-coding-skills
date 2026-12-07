---
name: spec-flow
description: "Ship one spec: publish or keep it, slice its tickets, build each ready ticket in a fresh session, land those tickets under this session's authority, and land spec/<issue> when the door that owns this level approves. Use when the user runs ship-spec, or when release-flow ships one feature of a release. One feature per run."
---

# Spec flow

One spec, from a usable issue through its tickets to a merged pull request into its base. This run has one spec.

`ship-spec` is the human door. `release-flow` calls this once per feature and waits until that spec has landed before the next feature. `to-spec` and `to-tickets` are the human doors onto publish and slice. They are user-invoked, so this skill contains those outcomes. If you change a template or a slice rule there, change the matching step here in the same edit. `ticket-flow` is what each ticket session runs.

**Authority.** The human door that started the chain owns the land gate for that level. `/ship-spec` owns the spec land: this session lands every ticket pull request, then waits for the user only on the spec pull request into its base. `/ship-release` owns the release land: when `release-flow` calls this, this session also lands the spec pull request itself and reports done. A ticket session never lands the spec.

Call the Skill tool with "branch-lineage" before any step that creates, lands, or restacks a branch.

The issue tracker should have been provided to you. If not, tell the user to run `/setup-z-yami-coding-skills`.

## 1. One spec

The caller names an issue, or a feature that has no issue yet.

**An issue was named.** Fetch it. Keep it when the body has `**Base:**`, `**Surfaces:**`, Problem Statement, Solution, User Stories, Implementation Decisions, Testing Decisions, Out of Scope, and Further Notes, the base is the open `release/<N>` (or the base the user names), and the decisions are concrete enough to slice. When a section or the base is missing, say what is missing and stop. This run publishes no second issue.

**No issue was named.** Publish one spec from what is already settled. Do not interview. When the problem, the solution, or the seams are not already in the conversation, stop and tell the user to run `/grill-with-docs`. Explore the repo if you have not. Use the glossary. Read `docs/agents/surfaces.md`, `docs/agents/stack.md`, and each surface's architecture doc when they exist. The base is the default base in `docs/agents/branching.md` (normally the open `release/<N>`), unless the user names another. When that branch does not exist, tell the user to run `/release start <N>` first.

Sketch the seams. Prefer an existing seam, at the highest point you can. Publish that choice. Escalate to the human in this session only when no seam fits.

Publish to the tracker with `ready-for-agent` and a `surface:<name>` label per surface. The body has these sections, in order: `**Base:**`, `**Surfaces:**`, Problem Statement, Solution, User Stories (as an actor, I want, so that; a long numbered list), Implementation Decisions (no file paths; a prototype snippet may be inlined when prose cannot hold the decision), Testing Decisions, Out of Scope, Further Notes. The spec issue's `**Base:**` is where `spec/<issue>` lands, which is the release.

Cut `spec/<issue-number>` from that base when the branch is missing. Record `branch.spec/<issue-number>.base`. Push it. Leave the pull request for step 5.

## 2. Tickets

When this spec already has published tickets whose `**Base:**` is `spec/<issue>`, keep that set. Show the list. Run the **blocker checker** below on every ticket in the set. Repair until it passes, then continue at step 3.

Otherwise draft tracer-bullet tickets. Each ticket is a narrow complete path through every layer, demoable on its own, and small enough for one fresh context window. Prefactor tickets come first. A wide mechanical change across the codebase is expand, then migrate in batches, then contract, each batch its own ticket. Each ticket records `**Base:** spec/<issue>` (or a same-spec blocker's branch when it must stack on unlanded code and `docs/agents/branching.md` allows stacking), `**Surfaces:**`, what it delivers, and what blocks it. Run the **blocker checker** on the draft before publish. Never create a blocking edge that fails it.

**Designs folder (external, passive).** When this spec's base is `release/<N>`, check `.designs/release-<N>/` (non-empty: any file other than `.gitkeep`, `.gitignore`, or `README.md`). If non-empty, every UI-touching ticket's body and acceptance criteria must name `designs: .designs/release-<N>/` and require the built UI to match those files; open and read the folder before slicing. Missing or empty: ignore design. Do not start a design tool or invent screens. Logic-only tickets skip this. See `docs/agents/designs.md`.

Show one numbered list for this spec. For each ticket show the title, what blocks it, the base, the surfaces, what it delivers, and the designs path when the folder applies. Publish one issue per ticket, blockers first, with native blocking links where the tracker has them, plus `ready-for-agent` and the surface labels. Only create blocking links the checker accepts. Do not wait for the user to approve the breakdown. On a local tracker, one file per ticket. Leave the spec issue open.

### Blocker checker

For every ticket of this spec, each blocker is either **none**, or **another ticket of this same spec** (`**Base:** spec/<issue>` for this issue, or already landed into this spec). Anything else fails: a blocker on another `spec/<issue>`, on `release/*`, or on `main`.

A fail means the tickets (and maybe the feature cut or the release's feature order) were crafted wrong. **Fix, then continue.** Do not leave a listed fail and build anyway.

1. For each failing edge, decide whether this ticket needs that other ticket's **unlanded** code to deliver its own demo path.
2. **No** (false or soft order): remove the native blocked-by link and any body "Blocked by" line. Soft "comes after feature X" stays prose only.
3. **Yes** (real dependency): the craft is wrong. Recraft until the checker passes: move the shared seam into this spec as ticket(s) of this set, or move this dependent work into the earlier feature's ticket set, or under **release authority** reorder features so the needed spec ships first and re-slice. Feature order across specs is release order, not a cross-spec `blocked_by`.
4. Escalate to the human in this session only when which feature owns the seam, or which feature ships first, is a product choice the docs and settled conversation do not already decide.
5. Re-run the checker. Step 3 starts only on a pass.

## 3. Build the frontier

A ticket is ready when every blocker has landed. Leave a blocked ticket unstarted. A ticket that already has an open pull request into its base is waiting for this session to land it: land it under step 4 and do not start a second session. A ticket that has already landed is done. When every ticket of this spec has landed, continue at step 5.

`/implement-spec` is a different door: one integration branch and one pull request. This procedure gives each ticket its own session, its own branch, and its own pull request into its recorded base.

### Flow

The flow does not change with the mechanism. For every ready ticket that still needs work:

- Build it in a fresh context, not in this session's window.
- The worker follows `ticket-flow` for that issue. It cuts the branch from the recorded base, opens the pull request into that base, reports the URL to this session, and lands only when this session says so. It does not land the spec, and it does not start further tickets.
- This session steers that worker until the URL or an escalate arrives. Answer what the ticket, the spec, or the docs already settle. A change that would break `GLOSSARY.md`, an ADR, `docs/agents/stack.md`, or a surface architecture doc, or a breaking change the ticket did not already settle, is an **escalate**. Tell the human in this session, wait, then relay the answer. The human does not sit in the child.
- When the pull request is open and CI is green, tell the worker to continue `ticket-flow` from its land step. After the land, retire that child. Then start the tickets it was blocking, and steer those the same way.

### Mechanism

Pick once per run. Use the first option you can start, steer, and retire. Say the pick in one line. A missing earlier option is not a stop: use the next one. Do not build the ticket in this session. Do not fold its branch into the spec without that pull request.

1. **Hermes kanban**, when this session is a Hermes agent and the board can run the ticket. This session is a Hermes agent when `kanban_create` is a tool here, or `HERMES_PROFILE` or `HERMES_KANBAN_TASK` is set. Follow Hermes's own kanban guidance. Assign only profiles that already exist. One card per ready ticket. Link blocker cards so a ticket stays gated until those cards are done. The worker runs `ticket-flow` and reports the pull request URL on the card. Steer by commenting on the card. Kanban cannot run when the toolset is off, no assignee profile exists, or the dispatcher will not spawn the worker.

2. **Herdr**, when this session is inside Herdr: `HERDR_ENV` is `1` (TUI) or `HC_TERMINAL_ID` is set (Desktop). Open, pack, steer, and retire through [`CHILD-SESSIONS.md`](CHILD-SESSIONS.md).

3. **Subagents** otherwise. One subagent per ticket, started with a fresh context window (not a fork of this conversation), in its own worktree. The task is `ticket-flow` for that issue: stop at the open pull request, report the URL here, and wait for land. Steer in this session's turn.

Use that same mechanism for every ticket of this run. If it cannot start or steer a later ticket, use the next option for that ticket and say so.

## 4. Land each ticket

This session owns every ticket land for this spec. When a ticket's pull request is open, wait until CI is green, then tell that worker to continue `ticket-flow` from its land step, on the channel that mechanism uses (a kanban comment, a Herdr send, or the subagent's turn). Do not ask the user to approve a ticket pull request. After that ticket has landed, retire the child the way that mechanism retires it (for Herdr, [`CHILD-SESSIONS.md`](CHILD-SESSIONS.md)). Repeat until every ticket whose base is this `spec/<issue>` has landed.

## 5. Land the spec

When every ticket whose base is this spec has landed, open a pull request from `spec/<issue>` into the spec's recorded base. Wait until CI is green.

- **`/ship-spec` owns this land.** Tell the user the pull request URL and wait. After they approve, call the Skill tool with "branch-lineage" and follow its **land** procedure with a merge commit.
- **`/ship-release` owns this land.** `release-flow` called this run: land the spec yourself with that same **land** procedure. Do not ask the user. Report the merge and continue.

A ticket session never lands the spec.

Done when `spec/<issue>` has landed into its base, the spec issue is closed, and you have reported the merge.
