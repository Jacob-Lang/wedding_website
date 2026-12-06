# 🚀 Deployment Guide

How this site was deployed to a DigitalOcean Droplet, kept up to date, and finally shut down. Written so it can be reused for future small Flask/Docker sites.

```
Your Mac → GitHub → Droplet (Ubuntu + Docker) → Nginx → Public Internet
```

## 1. Create the Droplet
In DigitalOcean: **Create → Droplets**
* **Region:** London (lon1)
* **Image:** Ubuntu 24.04 LTS
* **Size:** Basic, $4/month (1 vCPU, 512 MB RAM) is plenty
* **Authentication:** SSH key (more secure than a password)

Generate a key on your Mac if you don't already have one, and paste the public key into DigitalOcean:
```bash
ssh-keygen -t ed25519 -C "your@email.com"
cat ~/.ssh/id_ed25519.pub
```

Note the Droplet's public IP once it's created.

## 2. SSH in and install Docker
```bash
ssh root@YOUR_DROPLET_IP

apt update && apt upgrade -y
curl -fsSL https://get.docker.com | sh
docker --version
```

## 3. Get the code onto the Droplet
```bash
git clone https://github.com/YOUR_USERNAME/wedding_website.git
cd wedding_website
```
For a private repo, use a GitHub personal access token in the clone URL or add an SSH deploy key on the Droplet. Remember to revoke it when the site is shut down.

## 4. Copy the private files
The secrets and wedding details are gitignored, so they have to be copied from your laptop. List them in a `private-files.txt`:
```
wedding_config.json
content/details.md
static/images/main.jpeg
static/images/details.jpeg
```
Then push them all in one go from your laptop (keep the command on a single line):
```bash
rsync -av --files-from=private-files.txt . root@YOUR_DROPLET_IP:~/wedding_website
```

On the Droplet, create `.env.docker` from `.env.docker.example` and fill in the secrets (`SECRET_KEY`, `PASSWORD`, `ADMIN_PASSWORD`, `DATABASE_URL=/app/data/wedding.db`, `DEBUG=False`).

## 5. Build and run
```bash
make restart
```
This runs the app on port 8000. The SQLite database lives in `./data`, which is mounted into the container so it survives rebuilds.

## 6. Open the firewall
```bash
ufw allow OpenSSH   # keep this, or you'll lock yourself out
ufw allow 8000
ufw enable
```
The site is now live at `http://YOUR_DROPLET_IP:8000`.

## 7. Put Nginx in front
Serves the site on port 80 (and 443 later) instead of 8000.
```bash
apt install nginx -y
nano /etc/nginx/sites-available/wedding
```
```nginx
server {
    listen 80;
    server_name YOUR_DOMAIN_OR_IP;
    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```
```bash
ln -s /etc/nginx/sites-available/wedding /etc/nginx/sites-enabled/
nginx -t
systemctl restart nginx
ufw allow 80
```

## 8. Custom domain and HTTPS
1. Buy a domain and, in the registrar's DNS settings, add `A` records for `@` and `www` pointing to the Droplet IP.
2. Get a free certificate:
   ```bash
   apt install certbot python3-certbot-nginx -y
   certbot --nginx -d yourdomain.com -d www.yourdomain.com
   ```
   Certbot updates the Nginx config for HTTPS automatically.

## Updating the site
On the Droplet:
```bash
cd ~/wedding_website
make deploy   # git pull, rebuild, restart, prune old images
```
If private files changed, re-run the `rsync` from step 4 first.

## Shutting it down
Once the site is no longer needed:
1. **Back up anything that only exists on the server.** Export RSVPs from the admin page (CSV) or `scp` the database from `data/wedding.db`.
2. **Back up the local private files** (config, `.env` files, images, notes) somewhere off your laptop.
3. **Destroy the Droplet** in DigitalOcean. Powering it off is not enough, because DigitalOcean still bills for a stopped Droplet. Destroying it also removes the container, so there's no need to stop it first.
4. **Check for leftover billable items:** snapshots, volumes and reserved IPs. A day later, confirm in **Billing** that usage has stopped going up. Expect one final invoice for the partial month.
5. **Remove the DNS `A` records** pointing at the old IP, since it will be reassigned to someone else. Turn off domain auto-renew if you're letting it go. Check that no `CNAME` records point at services you no longer use.
6. **Clean up access:** `ssh-keygen -R YOUR_DROPLET_IP` and revoke any GitHub deploy keys or tokens the server used.

## Key concepts
| Concept | What it is |
| --- | --- |
| SSH | Secure shell, how you remotely control a server |
| Docker | Packages the app and its dependencies into a portable container |
| Nginx | A web server that sits in front of the app (reverse proxy) |
| UFW | Ubuntu's firewall, controls which ports are open |
| Certbot | Free SSL certificates via Let's Encrypt |
