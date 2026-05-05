# Jarvis

[![GitHub Stars](https://img.shields.io/github/stars/himanshutak-jio/jarvis?style=social)](https://github.com/himanshutak-jio/jarvis)

> Created by **Himanshu Tak**

Ask a local LLM questions about any project from your terminal —
**no API keys, no internet, no cost, no data leaves your machine.**

```bash
cd ~/projects/my-api
jarvis "find all API endpoints in this project"
jarvis "what does this codebase do?"
jarvis "which files handle authentication?"
```

---

## Why jarvis over paid tools?

| | jarvis | GitHub Copilot | ChatGPT / Claude API |
|---|---|---|---|
| **Cost** | Free forever | $10–19/user/month | Pay per token |
| **Privacy** | 100% local, no data sent anywhere | Code sent to GitHub servers | Prompts sent to OpenAI/Anthropic |
| **Internet required** | No | Yes | Yes |
| **Rate limits** | None | None | Yes (tier-based) |
| **Works offline** | Yes | No | No |
| **Custom models** | Any Ollama model | Fixed | Fixed |
| **Context window** | Configurable | Limited | Limited on free tiers |
| **Self-hosted** | Yes | No | No |

**Best fit for:** teams with sensitive codebases, air-gapped environments, cost-conscious projects, or anyone who wants a private coding assistant.

---

## Prerequisites

- **macOS 12+** or **Linux** (Ubuntu 20.04+, Debian 11+)
- **Python 3.8+** — check with `python3 --version`
- **[Ollama](https://ollama.com)** — `install.sh` handles this automatically

---

## Quick Install

```bash
git clone https://github.com/himanshutak-jio/jarvis.git
cd jarvis
bash install.sh

# Reload your shell to activate PATH:
source ~/.zshrc      # zsh (macOS default)
source ~/.bash_profile  # bash on macOS
source ~/.bashrc        # bash on Linux
```

That's it. `install.sh` will:
1. Verify Python 3.8+
2. Install Ollama if missing
3. Copy `jarvis` to `~/bin` and add it to your PATH
4. Pull the default model (`llama3.2`)
5. Verify everything works

---

## Usage

### Ask about the current project

```bash
cd ~/projects/my-api

jarvis "what does this project do?"
jarvis "find all database queries in this project"
jarvis "list all API endpoints"
jarvis "which files handle authentication?"
jarvis "are there any TODO comments in this codebase?"
jarvis "explain the folder structure"
jarvis "what dependencies does this project use?"
jarvis --force-context "give me a 5-line summary"
```

### Ask general questions (no file scan)

```bash
jarvis "explain async/await in Python"
jarvis --no-context "write a Dockerfile for a Node app"
jarvis "what is the difference between REST and GraphQL?"
jarvis "write a regex to match email addresses"
```

### Choose a model

```bash
jarvis --list                              # see all pulled models
jarvis -m mistral "review this code"       # one-off override
jarvis -m codellama "refactor this function"

export JARVIS_MODEL=mistral                # persist in ~/.zshrc
```

---

## All Flags

| Flag | Short | Description |
|---|---|---|
| `--model MODEL` | `-m` | Ollama model to use |
| `--list` | `-l` | List available models and exit |
| `--force-context` | | Always scan project files, even without keywords |
| `--no-context` | | Skip project file scan, answer directly |
| `--url URL` | | Ollama base URL (default: `http://localhost:11434`) |
| `--max-chars N` | | Max total context characters (default: 120000) |
| `--no-color` | | Disable ANSI color output |
| `--version` | | Print version and exit |

---

## Environment Variables

Set these in your `~/.zshrc` or `~/.bash_profile` for persistent defaults:

```bash
export JARVIS_MODEL=mistral          # default model
export JARVIS_URL=http://localhost:11434  # if Ollama runs on a different port
export NO_COLOR=1                        # disable colors globally
```

---

## Excluding Files Per-Project

Create a `.jarvis-ignore` in your project root to exclude specific files or directories from the context scan. Format is one glob per line, `#` for comments.

```bash
cp /path/to/jarvis/.jarvis-ignore.example .jarvis-ignore
```

Example `.jarvis-ignore`:

```
# Generated output
dist/
build/
*.min.js
*.pb.go

# Large data files
migrations/
fixtures/
*.csv

# Secrets — never scan these
.env
credentials.json
```

---

## Recommended Models

Pull any of these with `ollama pull <name>`:

| Model | Size | Best for |
|---|---|---|
| `tinyllama` | 637 MB | Quick tests, low RAM |
| `llama3.2` | 2.0 GB | General purpose (default) |
| `mistral` | 4.1 GB | Strong reasoning, instructions |
| `codellama` | 3.8 GB | Code generation and review |
| `llama3.2:70b` | ~40 GB | Best quality (needs 64 GB+ RAM) |
| `deepseek-coder` | 776 MB | Fast code tasks |

```bash
ollama pull mistral
jarvis -m mistral "review the authentication module"
```

---

## How It Works

1. Checks if Ollama is running — starts it automatically if not
2. Detects whether your query is about the current project (keyword heuristic)
3. If yes: walks the directory tree and collects source files up to the character budget
4. Respects `.jarvis-ignore` for per-project exclusions
5. Sends files + question to the model via Ollama's local REST API
6. Streams the response token-by-token to your terminal

**No data ever leaves your machine.**

---

## Linux Notes

On Linux, Ollama runs as a background process. `install.sh` starts it automatically. To start it manually:

```bash
ollama serve &
```

To run it as a persistent background service:

```bash
# systemd (most distros)
systemctl --user enable ollama
systemctl --user start ollama
```

---

## Troubleshooting

| Symptom | Fix |
|---|---|
| `jarvis: command not found` | Run `source ~/.zshrc` (or your shell profile) |
| `Ollama API error: model not found` | Run `ollama pull llama3.2` |
| `Could not start Ollama` | Run `ollama serve` in a separate terminal |
| Response feels slow | Use a smaller model: `jarvis -m tinyllama "..."` |
| `context limit reached` message | Add heavy folders to `.jarvis-ignore` |
| Wrong files scanned | Use `--force-context` or `--no-context` to override detection |
| Works in one terminal but not another | Run `source ~/.zshrc` in the new terminal |

---

## Project Structure

```
localLLM/
├── jarvis               # main CLI script (Python, no dependencies)
├── install.sh              # one-command team setup
├── test_ollama.py          # smoke test for the Ollama setup
├── .jarvis-ignore.example  # template for per-project ignore files
├── .gitattributes          # ensures LF line endings for shell scripts
└── README.md
```

---

## Author

**Himanshu Tak** — [himanshu.tak@jiostar.com](mailto:himanshu.tak@jiostar.com)

---

## License

MIT — free to use, modify, and distribute.
