# Deploy and Host Forma on Railway

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/deploy/forma?referralCode=sLjDXb&utm_medium=integration&utm_source=button&utm_campaign=forma)

[Forma](https://github.com/wrong-nebula/forma) is a pure-Rust headless 3D modelling engine built for AI agents: a compact pipe language (`box | bevel | cut`), watertight booleans, a built-in renderer with no GPU, and export to GLB, STL, OBJ, 3MF and STEP. This template runs Forma's own HTTP server, a pinned release, as a private API on one HTTPS address, so agents, scripts and apps anywhere can model, render and convert 3D parts without installing anything.

## About Hosting Forma

- **Locked from the first second.** Forma's server has no login of its own. This template puts a gate in front of it and generates `FORMA_API_KEY` at deploy. Every API call needs it as `Authorization: Bearer <key>`; without it the answer is 401. Only the healthcheck and a static how-to page are open.
- **Tiny and stateless.** The server is a 2.6 MB static binary that used about 10–60 MB of RAM in testing, so it fits the 0.5 GB Free plan with plenty of room. It keeps nothing on disk, so there is no volume and nothing to back up.
- **Renders without a GPU.** `format: "png"` returns a 4-view studio render and `"svg"` a dimensioned blueprint, straight from the CPU.
- **A clear page instead of a crash loop.** If the key is missing or weak, the service shows a page that says what to fix and starts nothing.

## Common Use Cases

- A modelling backend for AI agents: an LLM writes a Forma-Pipe script, the API returns geometry facts, a render to check, and a mesh
- On-demand 3D parts for apps: brackets, enclosures, flanges or signs generated from parameters and exported as STL or 3MF for printing
- Converting and cleaning meshes: import GLB, OBJ or STL, scale, center, decimate, export another format
- Engineering previews: PNG renders and SVG blueprints of a part for a web page, a ticket or a chat reply

## Dependencies for Forma Hosting

- An HTTP client: an agent with a fetch or HTTP tool, `curl`, or any language

### Deployment Dependencies

- [Forma on GitHub](https://github.com/wrong-nebula/forma)
- [Forma agent guide (AGENTS.md)](https://github.com/wrong-nebula/forma/blob/main/AGENTS.md)
- [Template source on GitHub](https://github.com/two-workspaces/forma)

### Implementation Details

Copy `FORMA_API_KEY` from the service's **Variables** tab. Below, `https://<your-domain>` is the service's Railway domain.

**Run a script and get a render:**

```bash
curl -s https://<your-domain>/v1/eval \
  -H "Authorization: Bearer $FORMA_API_KEY" \
  -d '{"code":"flange = box(4, 2, 0.4) | cut(cyl(0.5, 1))","format":"png"}' \
  -o flange.png
```

`format` is `json` by default (volume, bounding box, watertightness and other facts per part), or `text`, `png`, `svg`, `glb`, `stl`, `obj`, `3mf` or `step`. Other fields: `unit` (`"mm"`, default metres), `size` for PNGs, `part` to export one named part, `strict` (default `true`), and `assets` (base64 meshes the script can `load()`).

**Give an agent the language.** `GET /spec` (with the bearer) returns the Forma-Pipe reference, short enough for a system prompt. `?dialect=compact`, `?gbnf=1` (a grammar for constrained decoding) and `?topic=curves|deform|uv|remesh|scene` are also available.

**Convert a mesh.** `POST /v1/process` with `{"asset_base64": "...", "input_format": "stl", "output_format": "glb"}`. Optional: `scale`, `center_z0`, `decimate` or `target_faces`, `unit`.

**Other services in the same Railway project** can reach it at `http://forma.railway.internal:8080` with the same bearer.

**Settings.** `FORMA_WORKERS` (default 2) is how many models run at once. Requests over that queue briefly, and a full queue answers 503. Raise it along with the service's CPU if many agents share one server.

Notes and limits:

- The local filesystem is off in the server: scripts can `load()` only meshes sent in `assets`.
- Request bodies are capped at 16 MB, and a request must arrive within 15 seconds.
- The MCP server and the CLI stay on your machine (`npx -y -p forma-3d forma-3d-mcp`); this template hosts the HTTP API.
- Rotating `FORMA_API_KEY` locks out every client until you give them the new value.
- Forma is GPL-3.0-or-later. This template only downloads upstream's release binaries; its own wrapper files are MIT.

## Why Deploy Forma on Railway?

Railway is a singular platform to deploy your infrastructure stack. Railway will host your infrastructure so you don't have to deal with configuration, while allowing you to vertically and horizontally scale it.

By deploying Forma on Railway, you are one step closer to supporting a complete full-stack application with minimal burden. Host your servers, databases, AI agents, and more on Railway.
