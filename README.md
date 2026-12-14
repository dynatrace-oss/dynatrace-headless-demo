# Dynatrace headless demo

One agent skill that lets a coding agent run the Dynatrace on-call SRE demos on a demo tenant, with
[dtctl](https://github.com/dynatrace-oss/dtctl) as its only link to Dynatrace.

It is for Dynatrace sales engineers and anyone else who has dtctl connected to a demo tenant and wants to show
or try the demos from VS Code, a terminal or another coding agent, without cloning a repository.

## What it does

The demos are real incidents on the demo tenant (a payment failure, missing product images, a Lambda that lost a
permission, a Kubernetes slowdown) and a Kubernetes tour. They are written as Dynatrace Assist skills and live on the
tenant as documents. You explore an incident together with the agent, or have it walk you through one.

This repository holds only the thin skill that tells your agent how to run them:

- fetch the demo skills from the tenant with `dtctl get documents`
- run their queries with `dtctl query`
- stay read-only, and stop if the dtctl context is not set to `readonly`

No scenario, query, tenant ID or account detail is stored here. Your agent always runs what is deployed on the
tenant, which is the same text the in-product Assist demo runs.

## Prerequisites

- A coding agent that supports [Agent Skills](https://agentskills.io), for example Claude Code, GitHub Copilot in
  VS Code, Codex or OpenCode.
- dtctl, logged in with `dtctl auth login`.
- A dtctl context for a demo tenant (Playground or demo-live), set to read-only:

  ```bash
  dtctl config set-context <context-name> --safety-level readonly
  ```

- The demo skills deployed on that tenant. The Playground gets updates with each release of the Dynatrace use case
  guides app, so it can run an older version of the demos than demo-live.

## Install

```bash
npx skills add dynatrace-oss/dynatrace-headless-demo
```

Or copy the folder `skills/running-dynatrace-demos` into your agent's skills folder, for example
`~/.agents/skills/`.

## Use

Open your agent in any folder and ask for a demo:

```text
Run a Dynatrace demo for me.
```

The agent opens with what is live on the tenant and asks which incident to take first.
You can also name one, ask to be walked through it, or ask for the Kubernetes tour.

## Limits

- Read-only. The skill never changes anything on the tenant.
- It needs your own access: each person signs in with their own `dtctl auth login`.
- Cloud costs are not part of the demos. Assist's own cost analysis answers those questions.
- Large playbook files are fetched one at a time, so the first answer takes a few seconds longer than in Assist.

## Support

This repository is maintained on a best-effort basis and is not covered by standard Dynatrace commercial support.
See [SUPPORT.md](SUPPORT.md).

## License

Apache License 2.0, see [LICENSE](LICENSE).
