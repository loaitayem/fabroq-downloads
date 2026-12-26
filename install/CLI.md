# Fabroq CLI

A coding agent for your terminal. It reads your project, proposes edits as diffs, runs commands in a sandbox and asks before it changes anything. You choose the model it talks to.

## What you need

- A Mac with Apple silicon and macOS 11 or later, or Linux on x86_64 or ARM64
- On Linux, `bubblewrap` to isolate commands, with user namespaces and overlayfs. Without isolation Fabroq says so and asks before each command. On Debian and Ubuntu, install it with `sudo apt install bubblewrap`, on Fedora with `sudo dnf install bubblewrap`, on Arch with `sudo pacman -S bubblewrap`.
- An internet connection for the installation
- A model server with an OpenAI-compatible chat API. It can run on your own computer (llama.cpp, vLLM, LM Studio, Ollama) or elsewhere. The model must support tool calls. Fabroq was designed for the model `qwen4-35b-a3b`. It also runs with small models such as Qwen3-4B (tried with llama.cpp), which manage simple edits and often fail at larger ones.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/loaitayem/fabroq-downloads/main/install/cli.sh | sh
```

The script downloads one archive, checks its SHA-256 and installs into `~/.local/share/fabroq-cli` and `~/.local/bin/fabroq`. If your computer's Python is too old, it also downloads Python for Fabroq, checked the same way. It needs no administrator rights. If another `fabroq` is already there, it stops and says so.

Make the command available in this window and in every new one. On Linux, use your shell's startup file, such as `~/.bashrc`, instead of `~/.zprofile`:

```sh
export PATH="$HOME/.local/bin:$PATH"
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zprofile
```

Then tell Fabroq where your model is. For a model server on this computer, put in the address of your server and the name of one of its models. `11434` is Ollama's default port; other servers use different ports. If you don't know the model's name yet, leave `your-model-name` as it is. Then run all three lines:

```sh
export FABROQ_BASE_URL="http://127.0.0.1:11434/v1"
export FABROQ_MODEL="your-model-name"
fabroq doctor
```

`fabroq doctor` checks the setup and says what to fix. First it asks for permission to test the sandbox, the closed-off space where Fabroq runs commands. Then it asks for permission to get the list of models from your server. Answer both with `y`, then Enter. If the name isn't right, it shows the names your server has. Run the second `export` line again with one of those names, then run `fabroq doctor` again. `PASS · Model` means that Fabroq has found your model. `CHECK · Sign-in` is normal: you need no Fabroq account. Now go to a project folder and run `fabroq`.

The two `export` lines only last until you close the window. To keep them, add both, with your model's real name, to `~/.zprofile`, or on Linux to `~/.bashrc`.

If Fabroq can't reach your model, check these four things:

1. Is the model server running?
2. Are the address and port in `FABROQ_BASE_URL` right? For most servers, the address ends in `/v1`.
3. Does your server need an API key, a secret code that lets you use it? If so, set `FABROQ_API_KEY` as described below.
4. If the server answers, check that the model's name is spelled exactly as in the list that `fabroq doctor` shows.

For a model on another computer, use its `https://` address and give the key that server's owner issued. This is not your Fabroq account password. Type it in a hidden prompt, so that it stays out of your command history. This is for zsh; in bash the last line is `read -rsp "Key: " FABROQ_API_KEY && export FABROQ_API_KEY`:

```sh
export FABROQ_BASE_URL="https://your-server.example/v1"
export FABROQ_MODEL="your-model-name"
read -rs "FABROQ_API_KEY?Key: " && export FABROQ_API_KEY
```

Fabroq refuses to send a key over plain `http://` to another computer. Some servers on your own computer ask for a key too; set it the same way.

## What it does

- `fabroq` opens the full-screen program. `/help` lists every command, `?` shows the shortcuts.
- `fabroq -p "TASK"` answers once and exits, for scripts. `--output-format json` and `--json-schema FILE` give structured answers.
- Press Esc to stop an answer or a command that is still running.
- To continue later, open the same project folder in your terminal and run `fabroq --continue`. That opens your newest conversation there. `fabroq resume` shows a list, so you can choose an older one.
- You can also name, search, copy, archive and delete conversations. In Fabroq, `/help` lists the commands for this.
- `/worktree` and `/ship`: a separate Git copy, then commit, push and pull request, each after its own yes.
- Skills, custom commands, hooks, sub-agents, plugins and MCP tool servers.
- `/loop` and `/schedule` for repeated work, `/goal` for work that ends when a check passes.
- `/permissions` for allow, ask and deny rules. Deny always wins.
- `fabroq import` copies chosen settings from Codex or Claude Code. It never copies sign-ins or history.

## Safety

Edits and commands ask first. Commands run isolated, in the macOS sandbox or with bubblewrap on Linux, and without network access. A command you approve can change files in your project, but not Git's internal files, `.env` or keys. Fabroq's own file tools refuse `.env` and keys too. If a command cannot be isolated, Fabroq says so before you decide. Web tools ask before they connect. Sessions are stored only on your computer, in `~/.config/fabroq-cli`.

## Your Fabroq account

You don't need a Fabroq account. Without one, Fabroq uses the AI model server whose address you set in the "Install" section above. If you already have one, sign in with `fabroq login`. Run `fabroq usage` to see how many requests and tokens you've used on this computer. If you're signed in, it also shows your plan and how much of your account's daily limits you've used. Once you're signed in, `fabroq plans` compares the plans.

## Update, go back, remove

- Update: run `fabroq update`. Fabroq 0.13.24 and earlier versions don't have this command. To update one of them, run the command from the "Install" section above again. Your sessions and settings stay.
- Go back to the version before: `sh ~/.local/share/fabroq-cli/install.sh --rollback`. The same command also works in the other direction: run it a second time to switch to the newer version again.
- Remove: `sh ~/.local/share/fabroq-cli/install.sh --uninstall`. Sessions and settings in `~/.config/fabroq-cli` stay until you delete them.

Questions and problems: contact@fabroq.com. Inside Fabroq, `/bug` writes a report on your computer; nothing is sent.

# Release notes

Run `fabroq --version` to see which version you have. All versions are under [Releases](https://github.com/loaitayem/fabroq-downloads/releases).

## 0.13.25 (December 26, 2026)

Starting with 0.13.25, you can install future updates with `fabroq update`. We've also fixed three cases where `fabroq exec` reported a failure even though the task succeeded.

### Updates

- `fabroq update` looks for the newest version and installs it. If you already have the newest version and none of its parts are missing or damaged, it says so and changes nothing. If Fabroq won't start, try `fabroq update`. If it finds a missing or damaged part, it installs the newest version again, even if you already have it. If `fabroq update` fails, Fabroq still won't start, or a feature isn't working, run the installer command below. After updating, close any open Fabroq sessions and start them again.
- If the download fails or the file is damaged, Fabroq tells you why and keeps the version you have.
- After an update, Fabroq shows you the command to go back to the version you had. If your previous installation was damaged, Fabroq may not be able to restore it.
- Fabroq 0.13.24 and earlier versions don't have the `fabroq update` command. To get 0.13.25 from one of them, run the installer again: `curl -fsSL https://raw.githubusercontent.com/loaitayem/fabroq-downloads/main/install/cli.sh | sh`

### Checks at the end of a task

- If `pytest` is only installed in your project's `.venv` or `venv` folder, `fabroq exec --approve all` can now use it to check the finished work. In 0.13.24, the check couldn't use it, so `fabroq exec` ended with code 1 even when the work was right. Fabroq tells you when it skips the copy of `pytest` in that folder. It skips that copy if anything in the folder changed during the task. If a command fails, or its output suggests a failed test, Fabroq won't use that copy until a project file changes. A failed `grep` or `ls` and a program that isn't installed don't count here. Neither does an unknown option in a command that starts `pytest` directly. If a command times out and your project files haven't changed since, Fabroq won't use `pytest` from `.venv` or `venv` for its final check until that command succeeds. If that command ran `pytest` or `unittest` directly and still hasn't succeeded, Fabroq may automatically retry it once. To see which Python your virtual environment uses, check the `home` line in `.venv/pyvenv.cfg` or `venv/pyvenv.cfg`. If the path on the `home` line starts with your home folder's path (for example, `/home/alex/` or `/Users/alex/`), Fabroq may not be able to use that environment. If Fabroq still can't run `pytest` from your virtual environment, rename `.venv` to `.venv.backup` or `venv` to `venv.backup`. If a folder with that backup name already exists, use a different name. From your project folder, run `/usr/bin/python3 -m venv .venv`, then `.venv/bin/python -m pip install pytest`. The new environment doesn't include the packages from your old one, so install any other packages your project needs. For example, if your project has a `requirements.txt` file, run `.venv/bin/python -m pip install -r requirements.txt`. To go back to your old environment, delete the new `.venv` folder and give the backup folder its old name again.
- When `fabroq exec` checks the finished work, it now gives your tests up to 120 seconds to finish. In 0.13.24, it stopped them after 12 seconds and ended with code 1, even when the work was right.
- After the checks, the model also reviews the work. If every check passed and its answer says "PASS" together with other words, Fabroq now asks it for a verdict in one word. It doesn't ask if the answer also contains the word "FAIL" or "INCOMPLETE" in capital letters. Such an answer still counts as a failure. In 0.13.24, an answer like "PASS, the fix is correct" counted as a failure.

## 0.13.24 (December 25, 2026)

If you forbid Fabroq to read certain files, a command that it runs, such as `cat`, can no longer read them either. Git can still show versions that you committed earlier. It's also harder to say Yes by accident.

If you use Fabroq in scripts, some commands now refuse input that they used to accept, and some exit codes have changed.

### Your files and conversations

- To stop Fabroq from reading a folder, type a rule like `/permissions deny file private/**`. Commands that Fabroq runs can no longer read files in that folder either. In 0.13.21, they still could.
- If you forbid Fabroq to read a file that you committed to Git earlier, Git can still show the old version. Fabroq now tells you this when it asks you to approve `git show`.
- A hook is a small program of your own that Fabroq runs at certain moments. A hook that guards your files now also checks the files you add to a message with `@` and the files Fabroq adds to the conversation by itself.
- When Fabroq asks you to approve a command that replaces what is in a file, like `echo hi > b.txt`, it now names that file.
- Fabroq now asks before it changes a file that you marked as read-only. In a script, where nobody can answer, it leaves the file as it is.
- Fabroq now also warns you about commands like `timeout 5 rm b.txt`, which deletes `b.txt`, and `git -C app reset --hard`, which discards uncommitted changes to tracked files in the Git repository that contains `app`.
- If Fabroq asks you to approve a file change that contains invisible characters, it now shows their codes, like `<U+202E>`.
- If a command contains an invisible character, Fabroq doesn't run it and names the character.
- Before `/ship` makes a Git commit, it now lists the lines that look like a key or a password.
- When you shorten a conversation with `/compact`, Fabroq now keeps as many of your own messages word for word as there is room for.
- If you set a conversation to read-only, it's still read-only when you continue it later. To allow changes again, type `/permissions workspace-write`.
- If Fabroq is cut off during an answer in `--plain` mode, `fabroq --plain resume --last` now shows the part that had arrived.

### Questions and approvals

- If you hold down a letter key to answer a question, the held key no longer says Yes to the next question, even on a slow computer. This also means that if you say Yes with a letter like `y` and press it again for a question that opens soon after, it may only highlight Yes. In that case, wait about a second, then press Enter.
- If you've used up your plan or your credit, Fabroq now shows the message from the service that runs your model, which may say when you can try again. It used to say only `Too many requests` or `status 402`.
- With `--plain`, if you press Enter just as a question opens, Fabroq no longer takes it as your answer. It asks you to answer again.
- If you've typed a message and a question is open, you now have to press the up arrow twice in a row to reach Yes. In 0.13.21, the two presses didn't have to be in a row. For example, you could look at the whole command with Ctrl+A in between.
- After you select Yes with an arrow key, wait about a second before you press Enter. If you press it sooner, nothing is approved. That gives you time to read what you've selected.
- If you hold down Enter, it no longer says Yes to a question that opens while you hold it, even if your keyboard repeats slowly. This also applies when you press Enter to start `fabroq`, select a conversation from `/resume`, or close the editor you opened with Ctrl+G or `/memory edit`. To say Yes with Enter, wait until the title of the question no longer asks you to pause. That usually takes 2.5 seconds after your last Enter, and longer on a very slow computer. For faster approval, press `y`, or select Yes with an arrow key, wait about a second and press Enter.
- If a question appears within about 2.5 seconds of your last keystroke in another view, `y`, `s` and `a` only highlight your choice. Other views include the Ctrl+R search, lists and Vim's normal mode. To confirm it, wait about a second and then press Enter. That way a key you're still holding down can't say Yes.
- Say a question is open and you send a message with Enter. If you press Enter again within about a second, the question now stays open, with No highlighted. In 0.13.21, that second Enter could count as No. To select Yes, press `y`. This only highlights Yes, so wait about a second and then press Enter. To say No, press `n`.
- In a small window, like 30 columns by 6 rows, you can now read a question and answer it.
- When Fabroq asks you to approve a long command and part of it is out of view, it now says so. Press Ctrl+A to see the whole command.
- Before you say Yes to `/undo`, it now shows the lines it will change.
- Before Fabroq asks to run a program in the background, it now warns you if the program expects you to type something, as `python3` does without a script.
- With `--plain`, if you pause Fabroq with Ctrl+Z while it is asking you something and come back with `fg`, it now shows the question again.
- With `--plain`, a background command that finishes no longer writes over an open question. Its output appears after you answer.

### Guide window and terminal windows

- When a second question replaces the first one in the guide window, you now always get a short pause to read it before you can click Yes.
- If you open the guide window with `/guide` later in a conversation, it now shows what was said before. This also works after `fabroq resume`.
- If you close the terminal window, Fabroq now also stops the command it is running, and everything that command started. If you quit while a `/bg` command is running and press `k` to keep it, that command keeps running.
- If you change settings in two Fabroq windows at the same moment, both changes are now saved.
- Fabroq now keeps to your daily request limit even when several windows send requests at the same time.

### Clearer messages and other changes

- `fabroq doctor` is now short: about ten lines, and what you need to do first is easy to see. `fabroq doctor --all` still shows every setting and file.
- Fabroq now automatically finds programs such as `pytest` in your project's `.venv` or `venv` folder and asks before running them. This works if you created the environment with a version of Python installed in a system folder such as `/usr/bin`. On a Mac, it also works with the Python that Fabroq itself runs on. Fabroq doesn't use environments created with a Python installed elsewhere, such as in your home folder. The question names the program and the folder. `fabroq exec --approve all` doesn't ask and prints these names instead. For an environment in another folder of the project, activate it before you start Fabroq. When `fabroq exec` checks your work at the end of a run, it doesn't use any of these environments, even if you activated one yourself.
- If `pytest` isn't installed, `fabroq exec` no longer calls finished work a failure when your test files use only Python's own `unittest`. Fabroq then runs the same tests with `unittest` and says that `pytest` is missing. If the files need `pytest`, or if Fabroq can't be sure that `unittest` runs all of them, `fabroq exec` still ends with code 1. A test that fails is still a failure.
- If your model server says that the model isn't loaded, Fabroq now tells you what to do.
- If one of your settings files has a mistake, the message says what is wrong and where. It no longer repeats words from the file, because one of them could be a password.
- When the model changes a password in one of your files, Fabroq now hides it in the saved conversation even if the edit contains only the value, or part of it, and not the setting's name, such as `DB_PASSWORD`. In earlier versions, you could still read the password there. The same goes for API keys and access tokens. This works for the usual ways to write them in a file, such as `password: ...` or `API_KEY=...`. This update doesn't remove passwords from conversations you saved with an earlier version.
- `/undo` can now also restore a file that contains a password after you reopen the conversation. If Fabroq can't determine the original password with certainty, `/undo` leaves everything unchanged and tells you why.
- If the connection drops in the middle of an answer, `fabroq exec` now asks the model again.
- If the model sends an empty answer twice in a row, Fabroq now says so clearly.
- If the connection drops after Fabroq has changed files, it now names those files and tells you how to undo the changes.
- If a conversation is already open somewhere else, Fabroq now tells you how you can continue.
- If the last conversation in a folder is damaged, `fabroq exec resume --last` now says so and shows you how to open a copy of what can still be read. In 0.13.21, it continued an older conversation without telling you, or said that there was no saved conversation.
- If you open a copy of a damaged conversation, the copy keeps the limits you had set on what Fabroq may do there.
- If a file you add with `@` is too large or isn't text, Fabroq now names it and says that nothing was sent.
- If Fabroq gives the model only part of a long file, it now tells you which lines.
- If a limit stopped your message and you send it again, the model now receives it only once.
- `fabroq config layers` now shows, for each setting, what each of your settings files says and which one counts.
- The output of a background command no longer contains bits of color codes like `[31m`.
- `/diff` now shows Arabic and Hebrew file names in their own letters.
- In Arabic and Hebrew messages, the arrow keys and Delete now treat a letter and its vowel marks as one.
- If you reinstall the version you already have, Fabroq now keeps the older version it had saved, so you can still go back to it.
- `README.md` now has a command for Bash that you can copy, so that new terminal windows find `fabroq`.
- The user guide, `USER-GUIDE.md`, now explains more of the commands. To see the options, run `fabroq --help`. The notes on earlier versions are together at the end of `README.md`.

### Custom commands, skills and helpers

- When Fabroq starts, it now names command, skill and helper files that it can't use, and says why. `fabroq exec` does this too, but `fabroq -p` doesn't.
- A tool server is a program that gives Fabroq more tools. `fabroq mcp list` now also shows the ones you wrote into `mcp.toml` by hand.
- `fabroq -p "/hello"` now runs your own command or skill with that name. In 0.13.21, the model only got the text `/hello`.

### Settings

- With `effort = "on"`, the model thinks longer and uses more of your tokens. If a project's settings file says this, Fabroq now ignores this setting until you accept that file. `/config` shows you which command to type.

### Scripts: what you may have to change

- If a limit you set stops `fabroq exec` or `fabroq -p`, the command now ends with exit code 3, so a script can tell why it stopped. In 0.13.21, it ended with 1.
- `fabroq delete` and `fabroq archive` no longer take a Yes from a pipe, as in `echo y | fabroq delete ID`. If you try it, nothing changes and the exit code is 2. To delete in a script, use `fabroq delete --force ID`. To archive, you need a terminal.
- Almost all commands that need your Yes now end with exit code 2 if nobody can answer, for example in a script. In 0.13.21, `fabroq clean`, `purge`, `queue`, `sandbox`, `features enable`, `features disable` and `doctor --bundle` ended with 4. `fabroq import` and the `fabroq mcp` and `fabroq plugin` commands that ask first ended with 1.
- If you answer No to `fabroq stop`, it now ends with exit code 4. In 0.13.21, it ended with 0.
- If a script starts Fabroq with `--name`, `-w` or `--add-dir`, Fabroq now stops with exit code 2, because it needs your Yes for that. In 0.13.21, it ended with 0. The exception is `fabroq exec` with `--add-dir`, which still ends with 4.
- `fabroq -p -o FILE` now checks first whether it can save the answer. If it can't, it sends nothing to the model. The exit code is still 1.
- If you type `fabroq sign in`, or `fabroq help` with a word that Fabroq doesn't know, Fabroq now shows an error and ends with exit code 2. In 0.13.21, it sent these words to the model.
- `fabroq doctor` now ends with exit code 1 if `permissions.json` or `config.toml` is broken. In a script, it now skips the two checks that need your approval: the sandbox self-test and the connection to your model server. Piping in `y` doesn't change that. To run them, use `fabroq doctor` in a terminal.
- `fabroq mcp add` now refuses a key that you type into the command, as in `--key abc123`. Put the key in an environment variable, and give Fabroq only the name of that variable, with `--env NAME`.
- If the terminal window closes while Fabroq is running, Fabroq now always ends with exit code 129.
- If you pipe in something that isn't UTF-8 text, the exit code is now 2 instead of 1.
- If every step that the model tried in a script failed or was refused, `fabroq exec` now says so in one line. The exit code is still 0.
- When you run Fabroq in a script, it now tells you if the end of a saved conversation was cut off, even with `--skip-git-repo-check`.
- If the connection is lost after Fabroq changed files, `fabroq exec` now shows the full command to open the conversation again. The conversation then opens with permission to edit files, so you can type `/undo` to reverse those changes. If Fabroq can't determine the original password in one of those files, `/undo` leaves everything unchanged and tells you why.
- `fabroq exec` now writes more messages to the error output (stderr), for example when a tool server isn't available. If your script treats any text there as a failure, make it check the exit code instead. If your script depends on a particular action, check the result of that action too.
- `fabroq exec` no longer reports an error when it successfully reads a file whose name starts with a word like "Exit".

## 0.13.21 (December 24, 2026)

On a Mac, you can now continue your conversation in a small window instead of the terminal, and go back whenever you like.

This version also has clearer messages when something goes wrong. In scripts, Fabroq no longer sends your prompt if the hook that checks it fails.

**A window on your Mac**

- Type `/guide` to open your conversation in a small window beside the terminal. You can write there, read the answers, and click Yes or No when Fabroq asks for your approval.
- The window and the terminal show the same conversation. You can switch between them at any time.
- To start Fabroq with the window open, run `fabroq /guide`. To close the window, click "Back to terminal" or type `/guide off`. Your conversation goes on in the terminal.
- A few things still need the terminal, like menus with several pages and the field for an API key.

**Approvals**

- If you've typed a message but not sent it, and Fabroq asks for your approval, Enter now sends the message. In 0.13.20, Enter could approve the command instead if you had paused for more than a second.
- If your computer freezes while you're holding down Y or Enter, you no longer accidentally approve the next command too. This was rare, but it could happen in 0.13.20.

**Hooks in scripts**

- If you run `fabroq exec` or `fabroq -p` and the hook that checks your prompt takes too long or fails, Fabroq now stops and doesn't send your prompt. The exit code is 4. The same happens if Fabroq can't read your `hooks.toml` file. In 0.13.20, you only saw a warning.
- Your prompt hook now also sees the text you add with `--append-system-prompt`.
- Your tool hooks now also check the files and web pages that `/deep-research` reads.

**Clearer messages**

- If your model server sends nothing back, or an answer that Fabroq can't read, Fabroq now says so. If the server needs an API key, Fabroq tells you which setting to use.
- If the end of a saved conversation is missing, or you open a damaged one by its ID, Fabroq now tells you which part can't be read.
- If a command creates, changes or deletes a link to a file or folder in your project, Fabroq now names that link. `/undo command` can't undo these changes to links.
- After `/undo command`, `/diff` no longer lists the changes you took back.

**Other languages and emoji**

- In answers, Persian words now stay whole, and so do emoji made of several parts, like family emoji. In the full-screen view, however, such an emoji still appears as separate pictures side by side.
- In the list shown by `fabroq resume`, a long title now ends with "…" and is no longer cut in the middle of an emoji.

**For scripts**

- `fabroq clean` asks before it deletes old conversations. If you say No, it now ends with exit code 4.
- When a task fails, the last line of the output from `fabroq exec --json` now has an `error` field with the reason. With `--ephemeral`, the reason stays in the `text` field, as before.

## 0.13.20 (December 24, 2026)

Hooks, small programs of your own, now also run when a script uses Fabroq through `fabroq exec` or `fabroq -p`.

Several messages are clearer too, for example when the folder you name with `-C` doesn't exist.

**Hooks in scripts**

- You can set up hooks: your own small programs that Fabroq runs at certain moments. For example, a hook can stop a prompt before it's sent to the AI model.
- Until now, `fabroq exec` didn't run the hooks for prompts, and `fabroq -p` didn't run any hooks. If you use a hook to keep something private, please update Fabroq.
- Both commands now run the hooks in your own `hooks.toml` file. Hooks from a project or a plugin still don't run in scripts. If a hook blocks your prompt, nothing is sent and Fabroq ends with exit code 4.
- In 0.13.19, if a hook printed the name of a file, Fabroq could send that file to the AI model. This no longer happens.
- If you pipe text from another command into `fabroq -p`, your prompt hook sees that text too.
- Prompt hooks now also see the text you type after `fabroq review`, `/review`, `/plan`, `/side` or `/agents run`, and the text of a prompt that runs on a schedule.
- `fabroq -p --bare` still skips your hooks. So does every command you run with `--ignore-user-config`.
- If a hook takes too long or fails, or Fabroq can't read your `hooks.toml` file, you see a warning, but your prompt is still sent. To check the file, run `fabroq doctor`.

**Clearer messages**

- If the folder you choose with `-C` doesn't exist, every command that works in that folder now says so in plain words. In 0.13.19, `fabroq -p`, `fabroq doctor` and some other commands still showed a technical error.
- If `fabroq exec` only previews a change, it now says at the end that nothing was changed, and how to apply it.
- If the instructions file in your project, like `AGENTS.md`, is too long, Fabroq now tells you that it only uses the beginning.
- If you mistype a `fabroq mcp` command, Fabroq now tells you what's wrong. `fabroq --help` now lists the `mcp` and `plugin` commands.

**For scripts**

- `fabroq doctor` now always ends with exit code 1 if you haven't set a model with `FABROQ_MODEL`. In 0.13.19, it could still end with 0 in a script.
- `fabroq doctor --bundle` asks before it saves a report. If you say no, it now ends with exit code 4.

## 0.13.19 (December 24, 2026)

Fabroq can now read and edit text files saved by older Windows programs. `fabroq help` and `fabroq version` now work. When a task fails, Fabroq now ends with exit code 1, so your scripts can detect the failure.

**Text files from older Windows programs**

- Fabroq can now read and edit files that Notepad saved as "Unicode" (UTF-16).
- It can also read and edit text files in two older encodings: Windows-1256, used for Arabic, and Windows-1252, used for Western European languages.
- Your file keeps its encoding when Fabroq edits it, and `/undo` puts the file back exactly as it was.
- If an edit adds a character that the file's encoding doesn't support, Fabroq leaves the file alone and tells you which character it is.
- If a small part of a UTF-8 file is corrupted, Fabroq can still read the rest, but it won't edit the file.
- Fabroq doesn't support other old encodings yet, like Windows-1251 (Russian) or Windows-1253 (Greek).
- It usually refuses to open those files, but a short one might open with some wrong letters.

**Adding files with `@`**

- To add a file, type `@` followed by its path, like `@notes.txt`. If the path points to a folder, an Office document, a PDF or a picture, Fabroq now tells you why it can't read it. It does the same for web addresses.
- Fabroq can now open notebooks (`.ipynb`) up to 16 MB, as long as the code and text inside are under 256 KB. Before, the whole file had to be under 256 KB.
- If the whole notebook file is over 256 KB, Fabroq reads the code and text but skips the cell outputs, like pictures. Fabroq can't edit a notebook when the whole file is over 256 KB.

**Commands you might try first**

- `fabroq help`, `fabroq help exec` and `fabroq version` now work.
- If you type a command that Fabroq doesn't have, like `fabroq update`, `fabroq models` or `fabroq whoami`, it now tells you what to use instead. Before, some of these words were sent to the AI model as a task.
- If you type a whole sentence, Fabroq still treats it as a task. For example, `fabroq update the readme` asks Fabroq to update the readme.
- If you use `-C` to choose a folder and that folder doesn't exist, Fabroq now says so in plain words.
- If you mistype a command, Fabroq now suggests the right one. For example, if you type `fabroq lgin`, it asks if you meant `fabroq login`.

**For scripts**

- If a script or a CI job gives Fabroq a task and the task fails, Fabroq now ends with exit code 1. Before, it could end with 0, as if the task had worked.
- `fabroq doctor` now ends with exit code 1 if no model is set up. It asks whether it may test the connection to your model server. If you say yes and the server doesn't answer, it ends with 1 too. In a script, where nobody can say yes, it skips this test.
- With `fabroq exec --json`, the last line now also has the answer, the time it took and the tokens used.
- If the model server doesn't answer, Fabroq tries again. In a script, it now prints one line to say so.

**Slides**

- Fabroq can now make PowerPoint files with text in English, Arabic or Chinese. You can ask for one of three color themes: ocean, paper or night. You can then open the file in PowerPoint and edit the slides.

**Also fixed**

- On a Mac, Fabroq now starts normally when you run `fabroq < /dev/tty`.
- If the code and text in a notebook are over 256 KB, Fabroq can't open it, and now it tells you why.
- If Fabroq won't let you sign in with your account, it now explains how to use Fabroq without one.

On a Mac, we've checked that this version installs, updates and rolls back, and that you can approve or refuse a command in full-screen mode. Our other automated tests of full-screen mode have only run on Linux so far. We plan to run them on a Mac by December 26.

## 0.13.17 (December 23, 2026)

This version keeps more passwords out of your saved conversations. It also fixes how Fabroq counts the steps in a numbered list.

**Passwords in saved conversations**

- Long commands are often split over several lines, with a backslash at the end of each line. If Fabroq read or edited a file with a command like that, the password in the command could be saved as plain text. Now Fabroq hides it.
- Config files often store a command as an array, like `["docker", "login", "-p", "…"]`. In JSON files, Fabroq now hides the password in these arrays too. In YAML files, it only does that when the password comes after a flag like `--password`.
- Fabroq now also hides passwords that come after `redis-cli --pass` or `REDISCLI_AUTH=`, and passwords in escaped JSON, like `{\"password\": \"…\"}`.
- Fabroq still misses some passwords, like one in a normal sentence. Those are saved as plain text.
- This update doesn't remove passwords from conversations you saved with an earlier version.

**Numbers in a list no longer count as extra steps**

- After Fabroq changes your code, it checks its work against every step you asked for. If you wrote those steps as a numbered list, it could count the numbers as extra steps. Now it doesn't.
- Fabroq now also recognizes steps that don't end with a period. If a step has two sentences, Fabroq still counts it as two steps.

## 0.13.16 (December 23, 2026)

This version starts faster, tells you why `/undo` can't restore a file, and keeps more passwords out of saved conversations.

**Startup**

- Fabroq now starts more than twice as fast. In our Linux test, startup took 0.1 seconds instead of 0.25.

**Undo**

- When Fabroq saves a conversation, it leaves out passwords. So after you close and reopen a conversation, `/undo` can't restore a file that had a password in it. Fabroq now tells you that a password is the reason. Before, it only said that the file had "unsupported file content".
- When that happens, none of your files are changed. You can still undo the requests you made after that one, but not the ones before it.

**Time zones on macOS**

- Commands that Fabroq runs on macOS now use your time zone. Before, they always used UTC, and Python programs that use `ZoneInfo` could crash.

**Passwords in saved conversations**

- Fabroq now hides the password in `docker login -p` and `redis-cli -a` commands. This also works when a command spans multiple lines.
- It now finds more passwords in JSON files and in connection strings, such as `host=example;password=…;port=1`.
- It still misses some passwords, for example in a normal sentence or in certain multiline commands. Those are saved as plain text.
- This update doesn't remove passwords from conversations you saved with an earlier version.

## 0.13.15 (December 23, 2026)

This version fixes cases where Fabroq could run a command even though you said no.

**Approvals**

- If you type n or no just as a permission prompt appears and then press Enter, Fabroq now takes it as no. Before, the n went to the model as a message, and pressing Enter again could run the command.
- If you type y or yes just as the prompt appears, nothing runs yet. Wait two or three seconds, then press Enter to approve.
- The same goes if your computer hangs for a moment right after you press y. Before, pressing Enter in that case sent the y to the model as a message.
- If you type or send any other text while a prompt is open, the prompt switches to No. Pressing Enter after that doesn't approve anything. To approve, press y. If there's still text in the input box, delete it first.
- Pressing Esc still means no at any time.

**Telling Fabroq not to run commands**

- If you tell Fabroq not to run any commands, that now overrides any permission you gave earlier. If the model wants to run a command anyway, Fabroq asks you first. With `--approve all`, Fabroq can't ask you, so it doesn't run the command. This also applies to sub-agents.
- Fabroq now understands more ways of saying this, such as "You are not allowed to run commands". For now, this only works in English.
- It still misses some phrases, such as "Skip the tests". To be safe, write "Do not run any commands".
- This only applies to the message you say it in. If you still want it for your next message, say it again.

**Passwords in saved conversations**

- When Fabroq saves a conversation, it hides passwords that come after `--password`. Now it also does this when the password is in quotes. It also hides passwords and keys after `--token`, `--secret`, `mysql -p`, `sshpass -p` and `curl -u`. It also hides the token in an `Authorization: Bearer` header.
- It can't recognize every password. For example, a password in a sentence is still saved as plain text. It can miss a password made only of letters and hyphens, such as `--password my-secret`. It can also miss a short key after `--token` or `--secret`, or a password in a multi-line command.
- The text `--password your_password_here` is no longer hidden, because it's just a placeholder.
- This update doesn't clean up conversations you saved with an earlier version.

**Stopping a command**

- Esc and Ctrl+C now also stop a command when Fabroq was started from a shell script with `&`. Before, they did nothing in that case.

## 0.13.14 (December 23, 2026)

This version makes it harder to approve something by accident.

**Approvals**

- For about the first second after a permission prompt appears, you can't approve it with y or Enter. Before, you could approve something by accident if you pressed y or Enter right as the prompt appeared.
- If you pressed y or Enter too early, wait about a second, then press Enter. If the prompt is still there, press Enter again.
- If there's text in the input box, y alone doesn't approve anything.
- To say no, press Esc. It works at any time. If you were typing just before the prompt appeared, n goes into the input box instead of answering the prompt. Pressing Enter twice after that can approve the command, so use Esc.

**Telling Fabroq not to run commands**

- If you tell Fabroq not to run any commands, it doesn't test its own work, and it tells you that it didn't. It now understands more ways of saying this, such as "Avoid running commands", "You must not run any commands" and "I don't want you to run anything". For now, this only works in English.
- It still misses some phrases, such as "Refrain from running commands". To be safe, write "Do not run any commands".
- If you start with a condition, as in "If CI is on, do not run tests", Fabroq doesn't test its work, even if CI is off. If the condition comes last, as in "Do not run tests if CI is on", Fabroq misses the whole request and may run tests anyway.
- The model can still ask to run a command, and your permission settings apply as usual.

**Undo**

- After `/undo` or `/rewind`, Fabroq tells the model which files were restored. Before, the model could assume its edit was still there.

**Passwords in saved conversations**

- When Fabroq saves a conversation, it now also hides passwords and keys that come after flags such as `--password` and `--api-key`. It does the same for a password inside a JSON string, such as `{"env": "DB_PASSWORD=…"}`.
- It can't recognize every password. For example, a password in a sentence is still saved as plain text. A password after `mysql -p` or `--token` is saved as plain text too, and so is a password after `--password` if it's in quotes. A password with no numbers can be missed too, as in `--password my-secret`.
- If you close a conversation and open it again, `/undo` can't restore a file that contained a password Fabroq recognized. The saved conversation doesn't include that password, so Fabroq can't put it back. This can happen more often now that Fabroq recognizes more passwords.
- This update doesn't clean up conversations you saved with an earlier version.

## 0.13.13 (December 23, 2026)

This version fixes undo after a crash, hides more passwords in saved conversations and stops showing outdated message counts.

**Undo**

- If Fabroq crashes or your computer loses power right after Fabroq changes a file, `/undo` can now restore that file. When you open the conversation again, Fabroq tells you which file it was. Fabroq doesn't save passwords it recognizes, so `/undo` can't restore a file that has one.
- `/undo` now also deletes spreadsheets, PDFs and other documents that Fabroq created. If you've changed a document since then, Fabroq keeps it.

**Passwords in saved conversations**

- Fabroq now hides passwords in more formats, such as `password: …`, `DB_PASSWORD=…`, JSON and URLs.
- It can't recognize every password. For example, these are still saved as plain text: a password in a sentence, a password after `--password` or `mysql -p`, and one with spaces but no quotes. A password in the middle of a longer JSON string is also still saved.
- Before, an edit could replace a password in your file with `[key hidden]`. Fabroq now rejects that edit.
- This update doesn't clean up conversations you saved with an earlier version.
- After you close a conversation and open it again, `/undo` can't restore a file that has a password in it. `/undo` goes back one request at a time and can't skip any. It stops at the request that changed that file, so all edits from that request and from earlier ones stay in your files. You can still undo newer requests. Because Fabroq now recognizes more passwords, this happens more often than before.

**Approvals and commands**

- When Fabroq asks for permission, you can now press y and then Enter. Before, Enter erased the y, so nothing was approved.
- To keep you from approving something by accident, this only works if your input box is empty and the question has been on screen for about a second. If you press y and Enter sooner than that, Fabroq tells you to wait a moment. After that, press Enter by itself to approve.
- If you tell Fabroq not to run any commands, it no longer tests its own work either. It tells you that nothing was tested. For now, Fabroq only understands this request in English.

**Cut-off replies and unsent messages**

- When you open a conversation with `--plain`, Fabroq now shows any reply that was cut off and any message you hadn't sent. To send the message, type it again. If you redirect the output to a file or pipe it to another program, Fabroq doesn't show the reply or the message. It tells you to open the conversation in a terminal instead.
- A conversation now opens even if the draft message saved with it is corrupted.

**Your account**

- `fabroq logout` now also works if your saved login is corrupted. Before, it failed with an error.
- Fabroq no longer shows an old message count after your limit resets or you switch accounts.

## 0.13.12 (December 23, 2026)

This version fixes four security issues that could expose your private data. Please update.

- `fabroq mcp serve` now follows your file permission rules. Until now, an app connected to it could read files you had set to "deny" or "ask". Now it can't read either.
- Fabroq no longer reads `kubeconfig` files, `.keystore` and `.jks` files, or anything in a `.docker` folder. Commands you approve can't read them in your project either.
- When Fabroq saves a conversation on your computer, it now replaces private keys with `[key hidden]`.
- It does the same for passwords and keys on lines that start with `password =`, `secret =`, `access_token =` or `api_key =`. Fabroq won't hide the value if there's a space, a quote or `#` in its first 12 characters. Quotes around the whole value are fine. Values with fewer than 12 characters aren't hidden either.
- Passwords in other formats, such as `password: …`, `DB_PASSWORD=…` or JSON, are still saved as plain text. That includes passwords in files Fabroq reads and in command output.
- This update doesn't clean up conversations you saved with an earlier version.
- If Fabroq edits a file with a password in it and you close the conversation, `/undo` may not work on that file when you open the conversation again. The edits stay in the file.
- When you ask for a new file, such as a spreadsheet or a PDF, Fabroq won't create it if it recognizes a password or a key in the content.
- On macOS and Linux, only your user account can open the spreadsheets, PDFs and other documents Fabroq creates.
- Before you approve a new CSV file, Fabroq lists the cells that a spreadsheet app might run as formulas.

## 0.13.11 (December 23, 2026)

- You can now quit Fabroq and keep a background command running. If a `/bg` command is still running when you quit, Fabroq asks what to do with it. Press `k` to keep it running. This works on macOS and Linux.
- Background commands still stop after 10 minutes by default. To set a different limit, from 1 minute to 24 hours, use `/bg --for 2h COMMAND`.
- From any terminal, use `fabroq jobs` to list the commands you kept, `fabroq logs ID` to read the output, and `fabroq stop ID` to stop one. The next time you open Fabroq in that folder, it tells you if each command finished, failed or was stopped.
- If you don't press `k`, your background commands stop when Fabroq closes, even if it crashes.
- If you uninstall Fabroq, the commands you kept stop too. To be safe, Fabroq also stops them whenever you change your permission settings, unless they're read-only.
- If you stop one of these commands, or its time limit runs out, any files it already changed stay changed. On Linux, you won't see those changes until the command stops. You'll lose them if your computer crashes, restarts or shuts down first, or if a change to your permission settings stops the command.
- You can type `/undo command` to undo the file changes from the last command. This doesn't work for changes made after you quit Fabroq.
- Holding down the `y` key no longer approves a command by accident. It can still happen if your keyboard is set to a long repeat delay.
- On some Linux systems, `/worktree` took 15 seconds to start. That delay is gone.

## 0.13.9 (December 22, 2026)

- When you quit, Fabroq tells you if background commands or `/loop` tasks are still running. You can cancel, or quit anyway. If nothing is running and you have no unsent messages, it quits right away.
- You get the same warning before `/new`, `/fork`, `/resume`, `/cd`, `/worktree`, `/restart`, `/background`, `/archive` and `/delete`.
- Unsent messages are saved when you quit. They come back when you resume the conversation.
- If you clear the input box with Ctrl+C, you can press the up arrow to restore what you typed. Text that looks like a key or password is not saved.
- Command output now uses your theme's colors. When you copy it, you get plain text.
- When a command prints the same line three or more times in a row, Fabroq shows it once with a count. You can press Ctrl+T to open the full output. To turn this off, use `/config collapse-turn-details off`. Long output is still shortened in the conversation. To see all of it there, use `/verbose`.

## 0.13.8 (December 22, 2026)

- Typing a word while Fabroq asks whether to run a command no longer approves that command. Before, typing `you` counted as `y`, the letter for yes, and the command ran. If the computer was slow at that moment, other words starting with `y` or `s` could also count as an answer. The words now go into the input box, where you write your tasks. If you type `y` and then pause for about half a second, it still counts as yes.
- If you press `y` and then an arrow key right away, the `y` no longer counts. The arrow key moves to another answer, and Enter confirms it.
- If you pause while typing during a question, the letters you typed before the pause are no longer lost. They stay in the input box.

## 0.13.7 (December 22, 2026)

- On macOS, a command you approve can no longer read private files in your project such as `.npmrc`, `.netrc`, `.pypirc`, `id_rsa`, `.env-prod`, `aws_credentials` or `my-secrets.json`. Before, it could not change them but could read them. `.env` itself was already closed. Linux already blocked all of these.
- Your own source files can be affected too. On macOS, a command you approve can no longer read a project file whose name contains the word `secret`, `credential` or `private-key`, such as `src/credential-store.py`. A test that loads that file now fails. Linux already works this way. Program files inside `node_modules` and `site-packages` can still be read, even if their names contain these words.

## 0.13.6 (December 22, 2026)

- On macOS, a command you approve can no longer open a private file of your project, such as `.env`, through a hard link, which is a second name for the same file. This does not cover private files inside `node_modules` or `site-packages`. Linux already blocked this.

## 0.13.5 (December 22, 2026)

- Fabroq no longer reads or changes `.envrc`, `.pgpass` and Terraform state files (`*.tfstate`) in your project. Commands you approve cannot open them either, as long as they run in the sandbox. If you have an older version, run the install command from the top of this page again.
- If Fabroq cannot save a message, for example because the disk is full, it tells you.

## 0.13.1 to 0.13.4 (December 2026)

- Linux packages for x86_64 and ARM64.
- `python3 -m venv`, `pip install` from a local file and `npm install --offline` work in the sandbox, where commands have no network access.
- If you close the terminal, Fabroq keeps the message you were writing and any unfinished answer. `fabroq resume` brings them back.

## 0.12.1 (December 16, 2026)

- Esc and Ctrl+C also stop separate background programs that a command, a hook or a tool server started. A program that fully detached itself before you pressed the key can keep running.
- One task list, Ctrl+B or `/tasks`, for background commands, agents, loops and schedules. A task that waits for your answer is listed first.
- The model's answer appears on the screen as it arrives. A lost connection or a busy server is tried again up to five times, and Esc ends it.
- Tool servers can sign in through the browser (`fabroq mcp login NAME`). New hook events and plugin options were added.
- More keys, all changeable in `/keymap`.

## 0.9.11 (December 15, 2026)

First public version of the Fabroq command line.
