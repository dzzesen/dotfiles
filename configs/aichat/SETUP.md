# AIChat setup

Install `aichat` and deploy the `home` profile with Dotter. Dotter deploys the config, not the environment file or AIChat history. If an old `~/.config/aichat/config.yaml` blocks deployment, move it aside after revoking any key it contains; do not force Dotter to overwrite it.

In a private editor, create `~/.config/aichat/.env` with permissions `0600`. Put `OLLAMA_API_KEY=` followed immediately by the new key on one line, with no quotes or `export`. AIChat 0.30.0 loads that variable for the `Ollama` client when `api_key` is absent from `config.yaml`. Restore the credential from a password manager or issue a new one after reinstalling; do not put the real `.env` in Git.

The `ai` shortcut uses `aichat -e` for one-shot shell suggestions in the current directory.

## Investigate with approved commands

Start in the directory you want to investigate. `aia` starts interactive AIChat, or accepts an initial question as arguments.

```fish
aia
```

AIChat can propose a program and its arguments, then use the result to decide what to check next. The tool displays the exact invocation and working directory on the foreground terminal. At the `[Y/n]` prompt, press Enter or type `y` and press Enter to approve. Type `n` and press Enter to decline. Without a foreground terminal the tool refuses to run.

The tool passes arguments directly. A proposal can use `fish --no-config -c` for pipelines and other Fish syntax, or `python3 -c` for Python snippets. Multiline arguments are shown as JSON so line breaks and tabs are visible. One approval covers the entire displayed command or script. This is not a sandbox: approved programs run with your user permissions, and output can be sent to Ollama Cloud. Don’t approve commands that expose secrets, make changes you don’t expect, or access systems you don’t intend to use.
