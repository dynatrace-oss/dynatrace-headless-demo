# AGENTS.md

## Purpose

This repository holds one agent skill, `skills/running-dynatrace-demos`, that lets a coding agent run the Dynatrace
on-call SRE demos on a demo tenant through dtctl. The demos themselves are Dynatrace Assist skills deployed on the
tenant; they are not stored here.

Agents working in this repository should optimize for:

- a skill that stays a thin tool mapping
- text that is safe to publish
- documentation that a sales engineer can follow without cloning anything else

## The skill is tool mapping only

`skills/running-dynatrace-demos/SKILL.md` maps the Assist runtime's tools onto dtctl: how to check the context, fetch
the demo skills from the tenant and run a query. It must stay that way.

- No behaviour rules, persona text, scenario content or DQL. Those live in the demo skills on the tenant, and a copy
  here would drift from what is deployed.
- No tenant IDs or hosts, email addresses, account IDs, tokens or customer data. The environment comes from the
  user's dtctl context at run time. The CI job `sensitive-content` fails on the first three.
- Keep the skill read-only. It must refuse to run on a dtctl context whose safety level is not `readonly`.
- Follow the Agent Skills layout: the folder name equals the frontmatter `name`, the description says what the
  skill does and when to use it and stays under 1024 characters, and `SKILL.md` stays short.

## The Codespace

`.devcontainer/` and `opencode.json` set up the Codespace path: OpenCode, dtctl, a read-only Playground context and the
skill copied from this checkout. They must not name any tenant other than the public Playground, and must not install
a second copy of the skill. Other tenants are documented in the README with a placeholder URL.

## Repository expectations

- Keep changes simple, explicit and easy to review, in small pull requests.
- Preserve the baseline files: `README.md`, `LICENSE`, `CODEOWNERS`, `SUPPORT.md`, `.github/` and `AGENTS.md`.
- Keep the README accurate about prerequisites, install and limits. A change to the skill that changes how it is used
  changes the README in the same pull request.
- Markdown follows the lint configuration in `.markdownlint-cli2.yaml`. Write one sentence per line where practical,
  give every fenced code block a language, and use `-` for bullets.

## Pull request guidance

- Summarize what changed and why.
- Say how the change was tested: a run against a demo tenant, which one, and what the agent did.
- Say what was not tested.

## Review checklist

When reviewing a change, verify that:

- the skill still only maps tools and holds no demo content
- nothing in the diff names a tenant, a person or an account
- the skill still refuses a context that is not read-only
- the README matches the skill
- ownership and support information are still correct
