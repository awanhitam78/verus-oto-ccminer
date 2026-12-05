# verus-oto-ccminer

Automated installation and configuration script for mining **VerusCoin (VRSC)** using `ccminer`. Designed for quick, hassle-free deployment across desktop and mobile Linux environments.

## Supported Environments

* **Linux Desktop / Server:** Ubuntu, Debian, and derivatives (`x86_64` & `aarch64`)
* **Android / Mobile Linux:** Termux, UserLAnd

## Features

* **Automated Dependencies:** Automatically installs required system packages and libraries.
* **Smart Setup & Fallback:** Detects your CPU architecture, downloads the optimal pre-compiled `ccminer` binary (with automatic source compilation fallback on `x86_64`), and configures everything automatically.
* **Interactive Configuration:** Prompts for your wallet address, worker name, and CPU threads during setup to generate `config.json` and startup scripts (`start.sh` & `run`).

## Quick Installation

Run the following commands in your terminal to clone the repository and execute the automated installer:

```bash
git clone https://github.com/awanhitam78/verus-oto-ccminer.git
cd verus-oto-ccminer
chmod +x install.sh
./install.sh
```

## Usage & Configuration

All miner binaries, scripts, and configuration files are located in the `~/ccminer` directory.

### Running the Miner

* **Background Mode (Recommended):**
  ```bash
  cd ~/ccminer && ./start.sh
  ```
* **Foreground Mode (Direct output):**
  ```bash
  cd ~/ccminer && ./run
  ```

### Managing Background Session

* **View live mining logs:** `screen -x ccminer`
* **Detach from screen (keep mining running):** Press `Ctrl + A`, then press `D`
* **Stop the miner:** `screen -X -S ccminer quit`

### Editing Configuration

During installation, the script automatically generates `~/ccminer/config.json` with your pool, wallet, and thread settings. To modify these values later, open the file with a text editor:

```bash
nano ~/ccminer/config.json
```

## Contributing

Contributions, bug reports, and feature requests are welcome. Feel free to open an issue or submit a pull request.

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
