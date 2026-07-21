# Ollama cheat sheet — standard CLI

Ollama runs and manages local models. Model files can consume many gigabytes of
disk, and loaded models consume RAM or GPU memory. Inspect both before assuming
that general Windows cleanup will solve Ollama resource use.

## Install and discover

### Windows

```powershell
winget install --id Ollama.Ollama --exact
ollama --version
ollama --help
```

### Linux

Use Ollama's official Linux installation instructions, then inspect the service:

```bash
ollama --version
systemctl status ollama
journalctl -e -u ollama
```

CLI features evolve quickly. Use `ollama --help` and `ollama COMMAND --help` as
the authority for the installed version.

## Models

```bash
ollama pull gemma3             # download or update a model
ollama ls                      # locally installed models
ollama show gemma3             # metadata and model information
ollama rm gemma3               # delete a local model
```

Model names may include a tag:

```bash
ollama pull MODEL:TAG
ollama run MODEL:TAG
```

Choose a model size appropriate for available RAM/VRAM. Pulling a model uses
disk; running it loads model data into memory.

## Run and chat

```bash
ollama run gemma3
ollama run gemma3 "Explain git rebase in five sentences"
```

Inside interactive chat:

```text
>>> Send a normal prompt
>>> """Enter
... a multiline
... prompt"""
```

Use the interactive help displayed by the installed client for chat commands
and exit keys rather than relying on custom aliases.

Pipe standard input for scripts:

```bash
printf 'Summarize this text: %s\n' "$(cat notes.txt)" | ollama run gemma3
echo 'Hello world' | ollama run nomic-embed-text
```

Be careful with command substitution on very large files; APIs or a purpose-built
client handle large inputs more predictably.

## Running-model memory

```bash
ollama ps                      # models currently loaded
ollama stop gemma3             # unload one running model
```

`ollama stop` is the relevant action when a loaded model is consuming memory.
`ollama rm` additionally removes its stored model data from disk.

## Server

```bash
ollama serve
ollama serve --help            # server flags and supported environment variables
```

The local API normally listens on port `11434`. Test it without a client:

```bash
curl http://localhost:11434/api/tags
```

List the listening process with native system tools:

```bash
ss -lntp | grep 11434          # Linux/WSL
```

```powershell
Get-NetTCPConnection -LocalPort 11434 -State Listen
```

## REST API

Non-streaming chat request:

```bash
curl http://localhost:11434/api/chat \
  -H 'Content-Type: application/json' \
  -d '{
    "model": "gemma3",
    "messages": [
      {"role": "user", "content": "Why is the sky blue?"}
    ],
    "stream": false
  }'
```

Streamed generation is the default for many endpoints. Pipe JSON responses to
`jq` when you want to inspect fields, but first understand whether the response
is one JSON document or newline-delimited streaming JSON.

## Custom model with a Modelfile

Create `Modelfile`:

```text
FROM gemma3
SYSTEM """You are a concise terminal tutor. Use standard command names."""
PARAMETER temperature 0.2
```

Then inspect the installed CLI syntax and create the model:

```bash
ollama create --help
ollama create terminal-tutor -f Modelfile
ollama run terminal-tutor
```

## Integrations and sign-in

Recent Ollama versions may provide these native commands:

```bash
ollama launch                  # interactively configure a supported integration
ollama launch codex --model MODEL
ollama signin
ollama signout
```

Check `ollama launch --help` because supported integrations and model options
change more frequently than the core model-management commands.

## Troubleshooting

```bash
ollama --version
ollama ps
ollama ls
ollama serve --help
curl http://localhost:11434/api/tags
```

- If a command is missing, your client may be older than the documentation.
- If WSL cannot reach Windows Ollama, verify the Windows server, port, firewall,
  and the WSL networking mode rather than assuming `localhost` forwarding.
- If a model is slow, inspect whether `ollama ps` reports CPU or GPU placement.
- If disk usage is high, inventory models with `ollama ls` before using `rm`.
- Never commit private prompts, model credentials, or sensitive API payloads.

Official references: <https://docs.ollama.com/cli> and
<https://docs.ollama.com/api/introduction>
