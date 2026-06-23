# iPhone Cold Storage Node (iSH + Tailscale)
This project transforms an idle, legacy iPhone into a dedicated, low-power "Cold Storage" archival node for a multi-cloud/VM mesh network.
## Why "Cold Storage"?
While technically a live server, this setup is considered **Cold Storage** because of its usage pattern:
 1. **Isolated Data Tier:** Data is air-gapped from active compute nodes.
 2. **Archival-First:** Uses a manual push/pull pattern for project preservation, not continuous real-time syncing.
 3. **Low-Power:** Runs on an iPhone processor drawing <2W of power, perfect for 24/7 static data retention.
## Architecture
 * **Hardware:** iPhone (iOS) running the iSH Alpine Linux emulator.
 * **Network:** Tailscale for secure, zero-trust mesh networking.
 * **Server:** A lightweight, dependency-free Python 3 HTTP server (receive.py).
 * **Client:** Bash functions that read IP configurations securely from a local .env file.
## 1. Server Setup (iPhone / iSH)
 1. Install iSH and Tailscale. Connect Tailscale to your mesh.
 2. Open iSH and install prerequisites:
   ```bash
   apk update && apk add python3 tmux
   
   ```
 3. Copy server/receive.py to /root/receive.py.
 4. Start the server in a persistent session:
   ```bash
   tmux new -s storage "python3 /root/receive.py"
   
   ```
## 2. Client Setup (Remote VM / Desktop)
To use this setup securely, we separate the logic from your IP address.
 1. **Set up your environment variables:**
   Copy the example config to your home directory and add your iPhone's Tailscale IP:
   ```bash
   cp client/.env.example ~/.ish_node.env
   nano ~/.ish_node.env
   
   ```
 2. **Install the functions:**
   Copy the functions script to your home directory:
   ```bash
   cp client/ish_functions.sh ~/.ish_functions.sh
   
   ```
 3. **Source it in your bash profile:**
   Add this to your ~/.bashrc or ~/.zshrc:
   ```bash
   source ~/.ish_functions.sh
   
   ```
## Usage
Once sourced, interact with the iPhone as if it were a local directory:
 * ish-push my_dataset.zip
 * ish-pull my_dataset.zip
 * ish-ls
