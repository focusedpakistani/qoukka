<div align="center">

# ⚡ Qoukka

### Turn any Gemini web session into a **smart, agentic, mobile-first AI assistant** — with one command.

`qoukka` launches the proxy, serves the chat UI, and opens your browser. Done.

[![Platform](https://img.shields.io/badge/platform-Termux%20%7C%20Linux%20%7C%20macOS%20%7C%20Windows-blue)](#)
[![Python](https://img.shields.io/badge/python-3.8+-yellow)](#)
[![License](https://img.shields.io/badge/license-MIT-green)](#)
[![Single%20File](https://img.shields.io/badge/UI-one%20HTML%20file-orange)](#)

<p>
  <img src="https://img.shields.io/badge/🤖_Agentic_Tool_Engine-20%2B_live_APIs-purple" alt="agentic"/>
  <img src="https://img.shields.io/badge/📱_Mobile_First-drawer_%2B_touch-teal" alt="mobile"/>
  <img src="https://img.shields.io/badge/🔍_Auditable_Logs-every_URL_logged-indigo" alt="logs"/>
</p>

</div>

---

## 🚀 Quick Start

```bash
# 1. Clone
git clone https://github.com/focusedpakistani/qoukka.git
cd qoukka

# 2. Install (Termux / Linux / macOS / Windows-WSL)
bash install.sh

# 3. Launch
source ~/.bashrc      # first time only (adds `qoukka` to PATH)
qoukka                # 🎉 starts proxy + web UI + opens browser
```

That's it. **One command.** No build step, no npm, no Docker required.

```
[Qoukka] Starting Gemini proxy on port 8081...
[✓] Proxy ready
[Qoukka] Starting web server on port 3000...
[✓] Web server ready
[Qoukka] Opening browser...

  Web UI:  http://localhost:3000
  Proxy:   http://localhost:8081
  Press Ctrl+C to stop
```

---

## 🧠 What is Qoukka?

Qoukka is a **deterministic agentic layer** on top of a non-agentic LLM.

Instead of asking the model to emit tool commands (unreliable), a **pure-JS intent engine** in the browser:

1. **Detects intent** (weather, crypto, images, news, recipes, …) with regex/state-machine.
2. **Executes live API calls** (multi-step chains: geocode → forecast).
3. **Injects the raw data** into the prompt as a `[LIVE DATA]` block.
4. **Calls Gemini once** to *format* the result beautifully.
5. **Logs every request** (exact URL + params + status + latency) in an auditable panel.

```
User: "weather in Tokyo + photos"
        │
        ▼
[1] INTENT DETECTOR (no LLM)  → plan=[weather, images]
[2] EXECUTOR  → GET geocoding…  GET forecast…  GET pexels…
[3] INJECT    → [LIVE DATA] appended to prompt
[4] GEMINI    → formats only (single call)
[5] RENDER    → bubble-free AI + image gallery + activity log
```

> The LLM never decides tools. The client does. That's why it works on **any** model behind an OpenAI-compatible proxy.

---

## ✨ Features

| Category | What you get |
|---|---|
| 🤖 **Agentic** | 20+ live APIs, multi-step chains, no model-side tooling |
| 📱 **Mobile** | Slide-in drawer, 44px touch targets, safe-area, no-zoom |
| 🔍 **Auditable** | Every request logged with exact URL/params/status/ms |
| 🖼 **Images** | Pexels (key auto-injected) → Unsplash fallback → gallery |
| 💾 **Memory** | localStorage sessions, configurable context window |
| 🔁 **Versions** | Regenerate keeps history; switch between versions |
| 🌗 **Theme** | Dark/light auto-detect |
| ⚙️ **Controls** | Temp, top-P, max-tokens, stream, agent toggle, Pexels key |
| 🛡 **Safety** | Hardcoded NSFW/harmful refusal in hidden protocol |

---

## 🛠 Built-in Skills

| Skill | Trigger example | API |
|---|---|---|
| 🌦 Weather | "weather in Tokyo" | Open-Meteo |
| 🫁 Air quality | "air quality in Lahore" | Open-Meteo AQ |
| 📍 Time | "time in Paris" | Open-Meteo Geo + Intl |
| 📸 Photos | "photos of mountains" | Pexels |
| 💰 Crypto | "bitcoin price" | CoinGecko |
| 💱 Forex | "100 usd to pkr" | Frankfurter |
| 📰 News | "news about AI" | HN Algolia |
| 📖 Define | "define serendipity" | DictionaryAPI |
| 🔤 Synonyms | "synonyms for happy" | Datamuse |
| 📚 Wiki | "who is Tesla" | Wikipedia |
| 🌍 Country | "capital of Japan" | REST Countries |
| 😂 Joke | "tell me a joke" | JokeAPI |
| 🧠 Trivia | "trivia" | OpenTDB |
| 🍳 Recipe | "recipe for biryani" | TheMealDB |
| 🍸 Cocktail | "mojito" | CocktailDB |
| 🎌 Anime | "anime like Naruto" | Jikan |
| 🛰 ISS | "where is the iss" | wheretheiss.at |
| 🌌 APOD | "astronomy picture" | NASA |
| 🚀 SpaceX | "latest launch" | SpaceXData |
| 🌐 IP | "my ip" | ipapi.co |

---

## 📦 Platform Support

| Platform | Package manager | Install dir | Browser opener |
|---|---|---|---|
| **Termux** | `pkg` | `~/.qoukka` | `termux-open-url` |
| **Linux** | `apt/dnf/yum/pacman` | `~/.local/share/qoukka` | `xdg-open` |
| **macOS** | `brew` | `~/.qoukka` | `open` |
| **Windows** | WSL / Git Bash | `~/.qoukka` | `start` |

---

## ⚙️ Configuration

Open the **gear icon** in the app:

- **LLM Endpoint** — `http://localhost:8081/v1/chat/completions`
- **Model ID** — `gemini-3.5-flash`
- **API Key** — your proxy key
- **Pexels Key** — free at [pexels.com/api](https://www.pexels.com/api/)
- **Memory / Temp / Top-P / Max-Tokens**
- **Stream** & **Agent Mode** toggles
- **System Prompt** (hidden agent protocol auto-appended)

---

## 🗂 Project Structure

```
qoukka/
├── index.html            # Single-file agentic chat UI (mobile-first)
├── install.sh            # Cross-platform installer
├── gemini_web2api.py     # Upstream proxy entry (auto-copied)
├── gemini_web2api/       # Upstream proxy package
├── requirements.txt      # Python deps
├── README.md             # ← you are here
└── docs/
    └── UPSTREAM.md       # Original gemini-web2api docs (reference)
```

---

## 🙏 Credits

- **Proxy backbone:** [Sophomoresty/gemini-web2api](https://github.com/Sophomoresty/gemini-web2api)
- **Public APIs:** [public-apis/public-apis](https://github.com/public-apis/public-apis)
- **Built by:** [focusedpakistani](https://github.com/focusedpakistani) · Muhammad Awais · Talagang, Pakistan 🇵🇰

---

## 📜 License

MIT — see [LICENSE](LICENSE). Keep the credit. ⭐ if it helps!

---

<div align="center">
  <sub>One HTML file. One command. Infinite agents.</sub>
</div>