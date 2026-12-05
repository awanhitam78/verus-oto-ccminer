# verus-oto-ccminer

Automated installation and configuration script for mining **VerusCoin (VRSC)** using `ccminer`. Designed for quick, hassle-free deployment across desktop and mobile Linux environments.

## Supported Environments

* **Linux Desktop / Server:** Ubuntu, Debian, and derivatives
* **Android / Mobile Linux:** Termux, UserLAnd

## Features

* **Automated Dependencies:** Automatically installs required build tools, compilers, and libraries.
* **Streamlined Setup:** Compiles and configures `ccminer` without repetitive manual steps.
* **Cross-Environment Support:** Works seamlessly on standard Debian/Ubuntu systems as well as Termux and UserLAnd.

## Quick Installation

Run the following commands in your terminal to clone the repository and execute the automated installer:

```bash
git clone https://github.com/awanhitam78/verus-oto-ccminer.git
cd verus-oto-ccminer
chmod +x install.sh
./install.sh
```

## Configuration

After the installation completes, update your mining pool address, wallet address, and worker name inside the generated configuration file (`config.json` or startup script) before running the miner.

## Contributing

Contributions, bug reports, and feature requests are welcome. Feel free to open an issue or submit a pull request.

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
