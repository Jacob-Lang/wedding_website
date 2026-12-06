# 💍 Wedding Website

I'm getting married! Let's build a website from scratch.

A password-protected wedding website where guests could read the day's details and RSVP with their meal choices. It was hosted on a DigitalOcean Droplet for the run-up to the wedding in 2026 and has since been taken down.

## ✨ Features
* Guest login with a shared password, plus a separate admin login
* Wedding details page rendered from Markdown
* RSVP form with starter/main choices and dietary requirements
* Admin dashboard listing all RSVPs, with CSV export
* Private wedding details kept out of git (see [Private Config](#-private-config))

## 🧱 Stack
* **App:** Python, Flask, Flask-SQLAlchemy, SQLite
* **Serving:** gunicorn in Docker (Docker Compose), behind Nginx
* **Hosting:** DigitalOcean Droplet (Ubuntu), HTTPS via Certbot / Let's Encrypt
* **Tooling:** uv, Make, pre-commit (ruff), GitHub Actions running pre-commit on PRs

## 🛠 Prerequisites
* uv
* Docker & Docker Compose
* Make

## 🏃‍♂️ Getting Started

### 1. Project Initialization
```bash
make setup
```

### 2. Local Development
Run the website directly as a Flask app.
```bash
make local-run
```
Access the local website at http://127.0.0.1:5000

### 3. Production Simulation (Docker)
Run the website inside a container with gunicorn.

```bash
make restart
make logs
```
Access the containerized website at http://localhost:8000

## 🔒 Private Config

Wedding details (date, venue, meal options) live in `wedding_config.json`, which is gitignored. Copy `wedding_config.example.json` to get started:

```bash
cp wedding_config.example.json wedding_config.json
# then fill in your real details
```

The same goes for `content/details.md` (copy `content/details.example.md`) and the `.env` / `.env.docker` secrets files.

Because these files are never pushed to git, they're copied to the server separately. See [docs/deployment.md](docs/deployment.md).

## 🚀 Deployment

The full step-by-step guide (Droplet setup, Docker, Nginx, HTTPS, updating, and shutting it down again) is in [docs/deployment.md](docs/deployment.md).

## 📝 Lessons Learned
* **Keep private config out of git from day one.** Gitignored config files plus an example version in git kept personal details out of a public repo. Pushing them to the server with `rsync --files-from` made that painless.
* **The real data only lives on the server.** RSVPs were stored in SQLite on the Droplet, not on my laptop. Export or back them up before changing or shutting down the server.
* **Mount the database as a Docker volume.** `./data:/app/data` means rebuilding the container doesn't wipe the RSVPs.
* **Put Nginx in front of the app.** It serves the site on ports 80/443 and lets Certbot handle HTTPS, so the app itself doesn't have to.
* **Plan the shutdown too.** A side project keeps costing money until the server, DNS records and any leftover snapshots or IPs are removed.
