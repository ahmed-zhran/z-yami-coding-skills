---
name: ship-spec
description: "Ship one spec: publish or keep it, build each of its tickets in its own session, land those tickets, and merge the spec into its base after you approve."
argument-hint: "An issue number, or a feature that has no spec yet"
disable-model-invocation: true
---

Ship the one spec the user named. If they named none, ask which feature or issue. If the reference is ambiguous, ask.

Call the Skill tool with "spec-flow" and follow it for that spec under **spec authority**. This run has one spec. Do not invent a second procedure.

**Authority.** This door owns the spec land. The shipping session lands every ticket pull request. You approve only the spec pull request into its base. Mid-build, mechanism and steering are `spec-flow`: Hermes kanban when this session is a Hermes agent, otherwise Herdr, otherwise subagents. You are asked only for a doc break or an unsettled breaking change.
