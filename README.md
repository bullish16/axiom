# Axiom Oracle — VPS Node Runner

Menjalankan [Axiom Oracle](https://axiomoracle.xyz/dashboard) node di VPS menggunakan headless Chromium + VNC di dalam Docker.

> **Disclaimer:** Axiom Oracle saat ini hanya tersedia sebagai web-based node (connect wallet di browser). Project ini membungkus browser di VPS supaya bisa jalan 24/7.

---

## Requirements

| Software | Minimum Version |
|----------|----------------|
| **OS** | Ubuntu 20.04+ / Debian 11+ (atau Linux apapun yang support Docker) |
| **Docker** | 20.10+ |
| **Docker Compose** | v2.0+ |
| **RAM** | 1 GB+ |
| **Storage** | 2 GB+ |

---

## Instalasi

### 1. Install Docker & Docker Compose

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Docker
curl -fsSL https://get.docker.com | sh

# Tambahkan user ke docker group (opsional, supaya tidak perlu sudo)
sudo usermod -aG docker $USER

# Verifikasi
docker --version
docker compose version
```

### 2. Clone Repository

```bash
git clone https://github.com/USERNAME/axiom-oracle-vps.git
cd axiom-oracle-vps
```

### 3. Setup Environment

```bash
cp .env.example .env
nano .env  # Edit password VNC dan port sesuai keinginan
```

### 4. Download Phantom Wallet Extension

Kamu perlu download Phantom extension secara manual karena tidak bisa di-bundle di repo.

**Opsi A — Dari CRX file:**
1. Buka https://chromewebstore.google.com/detail/phantom/bfnaelmomeimhlpmgjnjophhpkkoljpa
2. Copy extension ID: `bfnaelmomeimhlpmgjnjophhpkkoljpa`
3. Download CRX menggunakan service seperti https://crxextractor.com/
4. Extract ke folder `extensions/phantom/`

**Opsi B — Dari browser lokal:**
1. Di PC kamu, buka `chrome://extensions/`
2. Enable "Developer mode"
3. Cari Phantom → catat ID-nya
4. Buka folder extension: biasanya di `~/.config/google-chrome/Default/Extensions/bfnaelmomeimhlpmgjnjophhpkkoljpa/`
5. Copy folder versi terbaru ke `extensions/phantom/` di project ini

```
extensions/
└── phantom/
    ├── manifest.json
    ├── background.js
    └── ... (file extension lainnya)
```

### 5. Build & Run

```bash
docker compose up -d --build
```

### 6. Akses Browser via VNC

Buka di browser kamu:

```
http://YOUR_VPS_IP:6080
```

Password: sesuai yang kamu set di `.env` (default: `axiom123`)

### 7. Setup Wallet & Run Node

Setelah masuk VNC:

1. Chromium otomatis buka ke `https://axiomoracle.xyz/dashboard`
2. Klik icon Phantom extension di browser → **Create/Import wallet**
3. Connect wallet ke Axiom Oracle
4. Klik **Run Node**
5. Biarkan jalan — VPS akan keep running 24/7

---

## Perintah Berguna

```bash
# Lihat status container
docker compose ps

# Lihat logs
docker compose logs -f

# Restart
docker compose restart

# Stop
docker compose down

# Rebuild (setelah update)
docker compose up -d --build
```

---

## Security Notes

⚠️ **PENTING — Baca sebelum lanjut:**

- **Private key wallet kamu tersimpan di dalam container** (Chrome profile). Siapapun yang punya akses ke VPS bisa mengaksesnya.
- **Ganti VNC password default** — jangan pakai `axiom123` di production.
- **Gunakan firewall** — batasi port 6080 hanya ke IP kamu:
  ```bash
  sudo ufw allow from YOUR_IP to any port 6080
  sudo ufw enable
  ```
- **Gunakan wallet baru** dengan dana minimal — jangan pakai main wallet.
- **Pertimbangkan pakai SSH tunnel** daripada expose port VNC langsung:
  ```bash
  # Dari PC lokal kamu:
  ssh -L 6080:localhost:6080 user@YOUR_VPS_IP
  # Lalu buka http://localhost:6080
  ```

---

## Troubleshooting

| Masalah | Solusi |
|---------|--------|
| VNC tidak bisa diakses | Cek firewall: `sudo ufw status`, pastikan port 6080 terbuka |
| Browser crash | Tambah RAM atau naikkan `shm_size` di `docker-compose.yml` |
| Phantom extension tidak muncul | Pastikan folder `extensions/phantom/` berisi `manifest.json` |
| Layar hitam di VNC | Restart container: `docker compose restart` |
| "Display :99 already in use" | `docker compose down` lalu `docker compose up -d` |

---

## Struktur Project

```
axiom-oracle-vps/
├── Dockerfile              # Image definition
├── docker-compose.yml      # Container orchestration
├── entrypoint.sh           # Startup script
├── supervisord.conf        # Process manager config
├── .env.example            # Environment template
├── .gitignore
├── extensions/             # Wallet extension (not in repo)
│   └── phantom/
└── README.md
```

---

## License

MIT — pakai sesuka hati, risiko ditanggung sendiri.
