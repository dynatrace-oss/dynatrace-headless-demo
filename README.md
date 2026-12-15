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

## Run it in a Codespace

The fastest start needs nothing on your machine but a browser.
The Codespace comes with OpenCode, dtctl, a read-only Playground context and this skill already installed.

1. On this repository's page, select **Code**, then **Codespaces**, then **Create codespace on main**.
1. Wait until the terminal prints the setup summary, then sign in to the Playground (a free Playground account, [sign up](https://www.dynatrace.com/signup/playground/)):

   ```bash
   dtctl auth login --context playground --environment "https://playground.apps.dynatrace.com"
   ```

   If the browser ends on a "can't connect" page, copy that page's URL into the prompt in the terminal.

1. Start OpenCode and ask for a demo:

   ```bash
   opencode
   ```

   ```text
   Run a Dynatrace demo for me.
   ```

OpenCode starts on a free bundled model, so no API key is needed.
If its answers are weak, type `/connect` in OpenCode and pick your own provider.

Codespaces are billed to whoever owns the Codespace, within your GitHub plan's included hours.
Stop or delete it when you are done.

### Use another demo tenant

The Playground is only the default.
To run the demos on another demo tenant, use the tenant URL your team gave you:

```bash
dtctl auth login --context my-demo --environment "https://<your-tenant>.apps.dynatrace.com"
dtctl config set-context my-demo --safety-level readonly
dtctl config use-context my-demo
```

The skill uses whichever context is current, so the next demo runs on that tenant.
Switch back with `dtctl config use-context playground`.

### Prefer Claude Code?

The skill is also installed where Claude Code looks for it.
Install Claude Code in the Codespace terminal, start it, sign in, and ask for a demo the same way:

```bash
npm install -g @anthropic-ai/claude-code
claude
```

Claude Code asks before each command it runs.
The read-only context is what prevents changes on the tenant, whichever agent you use.

## Set up on your own machine

You need a coding agent that supports [Agent Skills](https://agentskills.io), for example Claude Code, GitHub Copilot
in VS Code, Codex or OpenCode. Then three steps, once.

### 1. Install dtctl

Pick the command for your system.
The [dtctl installation guide](https://github.com/dynatrace-oss/dtctl/blob/main/docs/INSTALLATION.md) covers other options.

On macOS with Homebrew:

```bash
brew install dynatrace-oss/tap/dtctl
```

On macOS or Linux with the install script:

```bash
curl -fsSL https://raw.githubusercontent.com/dynatrace-oss/dtctl/main/install.sh | sh
```

On Windows in PowerShell:

```powershell
irm https://raw.githubusercontent.com/dynatrace-oss/dtctl/main/install.ps1 | iex
```

Then open a new terminal and check that `dtctl version` prints a version.

### 2. Connect dtctl to a demo tenant

To use the Dynatrace Playground, which needs a free Playground account ([sign up](https://www.dynatrace.com/signup/playground/)):

```bash
dtctl auth login --context playground --environment "https://playground.apps.dynatrace.com"
```

A browser window opens for your Dynatrace sign-in. After you sign in, dtctl stores the login, so you do not paste a token.
If the browser ends on a "can't connect" page (this can happen in containers and remote setups), copy that page's URL into the terminal prompt that dtctl shows.

For another demo tenant, use its URL instead of the Playground URL and pick a context name of your own.

Then make the context read-only, which the skill requires, and check the connection:

```bash
dtctl config set-context playground --safety-level readonly
dtctl doctor
dtctl config get-contexts
```

The last command should list your context with a `*` in the `Current` column and the safety level `readonly`.
If you have several contexts, switch with `dtctl config use-context playground`.

### 3. Install the skill

```bash
npx skills add dynatrace-oss/dynatrace-headless-demo
```

Or copy the folder `skills/running-dynatrace-demos` from this repository into your agent's skills folder.
For Claude Code that is `~/.claude/skills/`, for example in PowerShell:

```powershell
Copy-Item -Recurse skills\running-dynatrace-demos $env:USERPROFILE\.claude\skills\
```

Other agents read a different folder, or the cross-agent `~/.agents/skills/`.
Check your agent's documentation for the right one.
Start a new session afterwards, because a running session does not pick up new skills.

The demo skills must also be deployed on the tenant you connected to.
The Playground gets updates with each release of the Dynatrace use case guides app, so it can run an older version of the demos than a showcase tenant.

## Use

Open your agent in any folder and ask for a demo:

```text
Run a Dynatrace demo for me.
```

The agent opens with what is live on the tenant and asks which incident to take first.
You can also name one, ask to be walked through it, or ask for the Kubernetes tour.

## Troubleshooting

- **The survey is empty, or it says the environment looks clean.**
  On Windows, make sure the agent runs commands in Bash (Git Bash or WSL), not Windows PowerShell 5.1, which strips the double quotes inside DQL.
  Nothing is wrong with the tenant in that case.
- **It says the context allows writes.**
  Run `dtctl config set-context <name> --safety-level readonly`, using the context name from `dtctl config get-contexts`.
- **It says your login expired.**
  Run `dtctl auth login` again for the same context.
- **It says the demo is not deployed on this tenant.**
  The tenant does not have the demo skills. Try another tenant, or ask the owners of the demo skills.
- **The agent does not offer the skill.**
  Check that the folder is `running-dynatrace-demos` with a `SKILL.md` inside it, and start a new session.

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
