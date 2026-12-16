# Fabroq CLI

A coding agent for your terminal. It reads your project, proposes edits as diffs, runs commands in a sandbox and asks before it changes anything. You choose the model it talks to.

## What you need

- A Mac with Apple silicon and macOS 11 or later
- An internet connection for the installation
- A model server with an OpenAI-compatible chat API. It can run on your own computer (llama.cpp, vLLM, LM Studio, Ollama) or elsewhere. The model must support tool calls. Fabroq is built for `qwen4-35b-a3b`. It also runs with small models such as Qwen3-4B (tried with llama.cpp), which manage simple edits and often fail at larger ones.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/loaitayem/fabroq-downloads/main/install/cli.sh | sh
```

The script downloads one archive, checks its SHA-256 and installs into `~/.local/share/fabroq-cli` and `~/.local/bin/fabroq`. If your Mac's Python is too old, it also downloads Python for Fabroq, checked the same way. It needs no administrator rights. If another `fabroq` is already there, it stops and says so.

Make the command available in this window and in every new one:

```sh
export PATH="$HOME/.local/bin:$PATH"
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zprofile
```

Then tell Fabroq where your model is. For a model server on this Mac, put in the address of your server and a name from its model list:

```sh
export FABROQ_BASE_URL="http://127.0.0.1:11434/v1"
export FABROQ_MODEL="your-model-name"
fabroq doctor
```

`fabroq doctor` checks the setup and says what to fix. `CHECK · Sign-in` is normal: you need no Fabroq account. Now go to a project folder and run `fabroq`.

For a model on another computer, use its `https://` address and give the key that server's owner issued. This is not your Fabroq account password. Type it in a hidden prompt, so that it stays out of your command history:

```sh
export FABROQ_BASE_URL="https://your-server.example/v1"
export FABROQ_MODEL="your-model-name"
read -rs "FABROQ_API_KEY?Key: " && export FABROQ_API_KEY
```

Fabroq refuses to send a key over plain `http://` to another computer. Some servers on your own computer ask for a key too; set it the same way.

## What it does

- `fabroq` opens the full-screen program. `/help` lists every command, `?` shows the shortcuts.
- `fabroq -p "TASK"` answers once and exits, for scripts. `--output-format json` and `--json-schema FILE` give structured answers.
- Sessions you can name, search, resume, fork, archive and delete.
- `/worktree` and `/ship`: a separate Git copy, then commit, push and pull request, each after its own yes.
- Skills, custom commands, hooks, sub-agents, plugins and MCP tool servers.
- `/loop` and `/schedule` for repeated work, `/goal` for work that ends when a check passes.
- `/permissions` for allow, ask and deny rules. Deny always wins.
- `fabroq import` copies chosen settings from Codex or Claude Code. It never copies sign-ins or history.

## Safety

Edits and commands ask first. Commands run in the macOS sandbox without network access and cannot write to your project. Files such as `.env` and keys are protected. Web tools ask before they connect. Sessions are stored only on your computer, in `~/.config/fabroq-cli`.

## Your Fabroq account

An account is optional; the program works with your own model without one. Fabroq accounts are in a closed beta: invited members can sign in with `fabroq login`. `fabroq usage` shows the work done on this computer; account usage and plans are not available from the command line yet.

## Update, go back, remove

- Update: run the install line again. Your sessions and settings stay.
- Go back to the version before: `sh ~/.local/share/fabroq-cli/install.sh --rollback`. Running it again returns to the newer one.
- Remove: `sh ~/.local/share/fabroq-cli/install.sh --uninstall`. Sessions and settings in `~/.config/fabroq-cli` stay until you delete them.

Questions and problems: contact@fabroq.com. `/bug` writes a local report; nothing is sent.

# Release notes

## 0.12.1 (December 16, 2026)

- Esc and Ctrl+C also end what a command, a hook or a tool server started in a session of its own. A program that cut every tie to its parent before the stop can still go on.
- One task list, Ctrl+B or `/tasks`, for background commands, agents, loops and schedules. A task that waits for your answer comes first.
- The answer grows on the screen while it arrives. A lost connection or a busy server is tried again up to five times, and Esc ends it.
- Tool servers can sign in through the browser (`fabroq mcp login NAME`). There are more hook events and plugin options.
- More keys, all changeable in `/keymap`.

## 0.9.11 (beta, December 15, 2026)

First public beta of the Fabroq command line.
