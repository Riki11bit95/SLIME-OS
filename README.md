[slimeos_slimehost_readme.md](https://github.com/user-attachments/files/36588183/slimeos_slimehost_readme.md)
<div align="center">

# 🟢 SlimeOS & SlimeHost
**L'ambiente Arch Linux definitivo per Web Hosting, Port Forwarding e Gestione Server.**

![Arch Linux](https://img.shields.io/badge/Base-Arch%20Linux-1793D1?style=for-the-badge&logo=arch-linux&logoColor=white)
![Hyprland](https://img.shields.io/badge/Compositor-Hyprland-00E5FF?style=for-the-badge)
![Firewall](https://img.shields.io/badge/Firewall-nftables-39FF14?style=for-the-badge)
![VPN](https://img.shields.io/badge/Tunnel-WireGuard-88171A?style=for-the-badge&logo=wireguard&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-39FF14?style=for-the-badge)

*Veloce. Fluido. Bioluminescente. Progettato per sviluppatori, sysadmin e self-hoster.*

</div>

---

## ✨ Panoramica

**SlimeOS** è una distribuzione desktop/server personalizzata basata su **Arch Linux**, pensata per unire la potenza di un server Linux moderno a un'interfaccia grafica fluida (Hyprland + blur glassmorphic + animazioni elastiche).

Al suo cuore si trova **SlimeHost**, lo stack integrato (GUI + Demone `slimeosd` + CLI `slimeos`) per gestire in pochi clic:
- 🌐 **Web Hosting** (Virtual Host Nginx/Caddy con SSL automatico Let's Encrypt)
- 🔀 **Port Forwarding** (regole `nftables` DNAT/SNAT TCP & UDP)
- 🔒 **Tunneling VPN** (WireGuard integrato per aggirare NAT/CGNAT)
- 🎨 **SlimeOS Control Center** (personalizzazione tema Slime Neon, animazioni e monitoraggio live)

---

## 📦 Requisiti di Sistema

| Componente | Minimo | Consigliato |
| :--- | :--- | :--- |
| **CPU** | 2 Core x86_64 | 4+ Core x86_64 |
| **RAM** | 2 GB | 4+ GB |
| **Disco** | 20 GB | 40+ GB SSD/NVMe |
| **Rete** | Scheda Ethernet/Wi-Fi (modalità **Bridge** su VM) | IP Pubblico o VPS relay con WireGuard |

---

## 🚀 Installazione di SlimeOS

### 1. Creazione della ISO Bootabile (su Arch Linux)
Se hai il profilo `archiso` di SlimeOS (`slimeos-iso/`):

```bash
# Entra nella cartella del profilo
cd slimeos-iso

# Rendi eseguibile lo script di build
chmod +x build-iso.sh

# Avvia la compilazione (richiede root)
sudo ./build-iso.sh
```
Al termine troverai l'immagine pronta in:
```text
out/slimeos-YYYY.MM.DD-x86_64.iso
```

### 2. Avvio su Macchina Virtuale o PC Fisico
- **VirtualBox / VMware / Proxmox:**
  1. Crea una VM Linux 64-bit (`Arch Linux`).
  2. Monta la ISO `slimeos-*.iso` come unità ottica.
  3. **Importante:** imposta la scheda di rete in modalità **Bridge** (per testare Web Hosting e Port Forwarding dalla tua rete locale).
  4. Avvia la VM e goditi il desktop SlimeOS (tastiera `it` e locale `it_IT.UTF-8` preimpostati).
- **Chiavetta USB:**
  Usa [BalenaEtcher](https://etcher.balena.io/), **Rufus** (modalità DD) o `dd`:
  ```bash
  sudo dd if=out/slimeos-*.iso of=/dev/sdX bs=4M status=progress oflag=sync
  ```

### 3. Primo Avvio e Tastiera Italiana (se sei su TTY)
Se avviando una base Arch minima il terminale è in inglese:
```bash
# Temporaneo (sessione corrente)
loadkeys it

# Permanente
localectl set-keymap it
```

---

## 🛠️ Guida all'Uso di SlimeHost

Puoi controllare **SlimeHost** sia dall'interfaccia grafica **SlimeOS Control Center** sia da terminale con la CLI `slimeos`.

### 1. Stato Generale del Sistema
```bash
slimeos status --all
```
Mostra lo stato di `slimeosd`, servizi attivi (Nginx/Caddy, WireGuard), regole `nftables`, certificati SSL e risorse CPU/RAM.

### 2. Gestione Web Hosting (Virtual Host + SSL)
Mappa un dominio o sottodominio verso un servizio locale (es. un'app sulla porta `3000`):
```bash
slimeos host addmiosito.it 3000
```
Cosa fa automaticamente SlimeHost:
- Crea la configurazione reverse proxy in `/etc/slimeos/hosts/`.
- Isola la root directory in `/var/www/miosito.it`.
- Richiede e attiva il certificato TLS **Let's Encrypt** con rinnovo automatico.

### 3. Gestione Port Forwarding (`nftables`)
Inoltra una porta esterna TCP o UDP verso un IP e porta interni (es. game server, SSH, container):
```bash
# Sintassi: slimeos forward add <nome> <porta_esterna> <ip_interno>:<porta_interna> [--tcp|--udp]
slimeos forward add minecraft 25565 192.168.1.50:25565 --tcp
slimeos forward add teamspeak 9987 192.168.1.50:9987 --udp
```

### 4. Personalizzazione & Animazioni
Regola il tema, la velocità delle animazioni fluide (Hyprland) e il blur:
```bash
slimeos config set --theme slime-neon --animation-speed 0.25
```

### 5. Gestione Certificati SSL
Per forzare il rinnovo manuale di tutti i certificati:
```bash
slimeos cert renew
```

---

## 📂 Struttura delle Directory Principali

```text
/etc/slimeos/           # File di configurazione (config.toml, regole nftables, host)
/usr/bin/slimeos        # Strumento CLI principale
/usr/share/slimeos/     # File della GUI (SlimeOS Control Center) e tema
/var/www/               # Root directory dei siti ospitati
```

---

## 🚑 Risoluzione Problemi Comuni (Troubleshooting)

### ❌ 1. Il sito non è raggiungibile dall'esterno
- **Verifica il servizio web:** controlla che Nginx/Caddy sia attivo con `systemctl status nginx` (o `caddy`).
- **Verifica il firewall:** assicurati che le porte `80` e `443` siano aperte in `nftables`:
  ```bash
  sudo nft list ruleset
  ```
- **CGNAT / Router domestico:** se il tuo provider usa CGNAT (non hai un IP pubblico diretto), il port forwarding sul router non basta. Attiva il **tunnel WireGuard** verso una VPS relay dal pannello *Port Forwarding Center*.

### ❌ 2. Errore nel rinnovo o emissione del certificato SSL (Let's Encrypt)
- Controlla che il record DNS `A` del dominio punti correttamente al tuo IP pubblico.
- Verifica che la porta `80` non sia occupata da un altro processo (`sudo ss -tulpn | grep :80`).
- Controlla i log del servizio:
  ```bash
  journalctl -u slimeosd -n 50 --no-pager
  ```

### ❌ 3. Il Port Forwarding non inoltra il traffico
- Controlla che il forwarding IP del kernel sia attivo:
  ```bash
  sysctl net.ipv4.ip_forward
  ```
  Deve restituire `net.ipv4.ip_forward = 1`. Se è `0`, attivalo con `sudo sysctl -w net.ipv4.ip_forward=1`.
- Su una VM, assicurati che la rete sia impostata su **Bridge** e non su **NAT**.

### ❌ 4. La GUI di SlimeOS Control Center non applica le modifiche
- Il demone `slimeosd` gestisce i privilegi root tramite **Polkit**. Verifica che sia in esecuzione:
  ```bash
  sudo systemctl status slimeosd
  sudo systemctl restart slimeosd
  ```

### ❌ 5. Problemi di permessi in `/var/www/`
- Se vedi errori `403 Forbidden`, ripristina i permessi corretti sulla cartella del sito:
  ```bash
  sudo chown -R http:http /var/www/tuodominio.it
  sudo chmod -R 755 /var/www/tuodominio.it
  ```

---

## 📝 Licenza & Crediti

Progetto basato su **Arch Linux**, **Hyprland**, **nftables**, **WireGuard** e **Let's Encrypt**.  
Creato per semplificare il self-hosting moderno senza rinunciare al controllo totale del sistema.

<div align="center">
  <sub>Powered by <b>SlimeOS</b> 🟢</sub>
</div>
