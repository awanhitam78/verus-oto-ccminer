#!/bin/bash
cd ~

# Helper untuk menjalankan perintah dengan atau tanpa sudo
run_root() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo "$@"
    else
        echo "Error: butuh akses root atau sudo untuk menjalankan: $*"
        exit 1
    fi
}

# Deteksi cabang CPU ARM secara lokal (tanpa mengunduh binary eksternal)
select_ccminer_version() {
    CPU_INFO=""
    if command -v lscpu >/dev/null 2>&1; then
        CPU_INFO=$(lscpu 2>/dev/null || true)
    fi
    CPU_INFO="$CPU_INFO $(cat /proc/cpuinfo 2>/dev/null || true)"

    if echo "$CPU_INFO" | grep -qiE "A76|0xd0b" && echo "$CPU_INFO" | grep -qiE "A55|0xd05"; then
        CC_BRANCH="a76-a55"
    elif echo "$CPU_INFO" | grep -qiE "A75|0xd0a" && echo "$CPU_INFO" | grep -qiE "A55|0xd05"; then
        CC_BRANCH="a75-a55"
    elif echo "$CPU_INFO" | grep -qiE "A72|0xd08" && echo "$CPU_INFO" | grep -qiE "A53|0xd03"; then
        CC_BRANCH="a72-a53"
    elif echo "$CPU_INFO" | grep -qiE "A73|0xd09" && echo "$CPU_INFO" | grep -qiE "A53|0xd03"; then
        CC_BRANCH="a73-a53"
    elif echo "$CPU_INFO" | grep -qiE "A57|0xd07" && echo "$CPU_INFO" | grep -qiE "A53|0xd03"; then
        CC_BRANCH="a57-a53"
    elif echo "$CPU_INFO" | grep -qiE "X1|0xd44" && echo "$CPU_INFO" | grep -qiE "A78|0xd41"; then
        CC_BRANCH="x1-a78-a55"
    elif echo "$CPU_INFO" | grep -qiE "A78|0xd41"; then
        CC_BRANCH="a78"
    elif echo "$CPU_INFO" | grep -qiE "A77|0xd0d"; then
        CC_BRANCH="a77"
    elif echo "$CPU_INFO" | grep -qiE "A76|0xd0b"; then
        CC_BRANCH="a76"
    elif echo "$CPU_INFO" | grep -qiE "A75|0xd0a"; then
        CC_BRANCH="a75"
    elif echo "$CPU_INFO" | grep -qiE "A73|0xd09"; then
        CC_BRANCH="a73"
    elif echo "$CPU_INFO" | grep -qiE "A72|0xd08"; then
        CC_BRANCH="a72"
    elif echo "$CPU_INFO" | grep -qiE "A57|0xd07"; then
        CC_BRANCH="a57"
    elif echo "$CPU_INFO" | grep -qiE "A55|0xd05"; then
        CC_BRANCH="a55"
    elif echo "$CPU_INFO" | grep -qiE "A53|0xd03"; then
        CC_BRANCH="a53"
    elif echo "$CPU_INFO" | grep -qiE "A35|0xd04"; then
        CC_BRANCH="a35"
    else
        CC_BRANCH="generic"
    fi
}

echo "=== Installing and updating dependencies ==="
sarch=$(uname -m)
oarch=$(uname -o 2>/dev/null || echo "GNU/Linux")

if [ "$sarch" = "aarch64" ] || [ "$sarch" = "armv8l" ]; then
    if command -v termux-info >/dev/null 2>&1; then
        pkg update -y || true
        yes | pkg upgrade -y || true
        pkg install -y libjansson libcurl openssl zlib git nano wget jq screen cronie termux-services || true
        timeout 3 termux-wake-lock >/dev/null 2>&1 || true
    else
        run_root apt-get update -y || true
        run_root apt-get install -y libcurl4-openssl-dev libjansson-dev libomp-dev git screen nano jq wget curl cron build-essential automake autoconf pkg-config libssl-dev || true
        run_root service cron start >/dev/null 2>&1 || true
        if ! ldconfig -p 2>/dev/null | grep -q "libssl.so.1.1"; then
            wget -q http://ports.ubuntu.com/pool/main/o/openssl/libssl1.1_1.1.0g-2ubuntu4_arm64.deb -O /tmp/libssl1.1.deb || true
            if [ -s /tmp/libssl1.1.deb ]; then
                run_root dpkg -i /tmp/libssl1.1.deb || run_root apt-get --fix-broken install -y || true
                rm -f /tmp/libssl1.1.deb
            fi
        fi
    fi
elif [ "$sarch" = "x86_64" ]; then
    run_root apt-get update -y || true
    run_root apt-get install -y libcurl4-openssl-dev libjansson-dev libomp-dev git screen nano jq wget curl cron build-essential automake autoconf pkg-config libssl-dev || true
    if ! ldconfig -p 2>/dev/null | grep -q "libssl.so.1.1"; then
        wget -q http://archive.ubuntu.com/ubuntu/pool/main/o/openssl/libssl1.1_1.1.0g-2ubuntu4_amd64.deb -O /tmp/libssl1.1.deb || true
        if [ -s /tmp/libssl1.1.deb ]; then
            run_root dpkg -i /tmp/libssl1.1.deb || run_root apt-get --fix-broken install -y || true
            rm -f /tmp/libssl1.1.deb
        fi
    fi
else
    echo "Unsupported architecture: $sarch"
    exit 1
fi

echo "=== Checking device compatibility ==="
echo "Architecture: $sarch | OS: $oarch"
read -p "Do you want to continue installation? (y/n): " choice
case "$choice" in
    [yY][eE][sS]|[yY]) echo "Continuing..." ;;
    *) echo "Installation cancelled."; exit 1 ;;
esac

if [ -d ~/ccminer ]; then
    mv ~/ccminer ~/ccminer_backup_$(date +"%Y%m%d_%H%M%S")
fi
mkdir -p ~/ccminer
cd ~/ccminer

if [ "$sarch" = "aarch64" ] || [ "$sarch" = "armv8l" ]; then
    if [ "$oarch" = "Android" ] || command -v termux-info >/dev/null 2>&1; then
        select_ccminer_version
        echo "Downloading pre-compiled ccminer for ARM branch: $CC_BRANCH"
        if ! wget -q "https://raw.githubusercontent.com/Darktron/pre-compiled/$CC_BRANCH/ccminer" -O ~/ccminer/ccminer || [ ! -s ~/ccminer/ccminer ]; then
            echo "Fallback to generic ARM binary..."
            wget -q "https://raw.githubusercontent.com/Darktron/pre-compiled/generic/ccminer" -O ~/ccminer/ccminer
        fi
    else
        GITHUB_RELEASE_JSON=$(curl -s "https://api.github.com/repos/Oink70/CCminer-ARM-optimized/releases?per_page=1")
        GITHUB_DOWNLOAD_URL=$(echo "$GITHUB_RELEASE_JSON" | jq -r ".[0].assets[0].browser_download_url")
        echo "Downloading latest ARM release..."
        wget -q "$GITHUB_DOWNLOAD_URL" -O ~/ccminer/ccminer || true
    fi
    chmod +x ~/ccminer/ccminer 2>/dev/null || true

elif [ "$sarch" = "x86_64" ]; then
    echo "Downloading pre-compiled ccminer x86_64 binary..."
    wget -q "https://github.com/Oink70/ccminer-verus/releases/download/v3.8.3a-CPU/ccminer-v3.8.3a-oink_Ubuntu_18.04" -O ~/ccminer/ccminer || true
    chmod +x ~/ccminer/ccminer 2>/dev/null || true

    # Auto-fallback: kompilasi dari source jika binary gagal jalan (misal konflik OpenSSL 3.0)
    if [ ! -s ~/ccminer/ccminer ] || ! ~/ccminer/ccminer --version >/dev/null 2>&1; then
        echo "Pre-compiled binary incompatible with this OS. Building from source automatically..."
        rm -rf ~/ccminer/*
        git clone https://github.com/Oink70/ccminer-verus.git ~/ccminer
        cd ~/ccminer
        chmod +x build.sh configure.sh autogen.sh 2>/dev/null || true
        if [ -f build.sh ]; then
            ./build.sh
        else
            ./autogen.sh || true
            ./configure.sh || ./configure CXXFLAGS="-O3 -march=native" --with-crypto --with-curl
            make -j"$(nproc)"
        fi
    fi
fi

if [ ! -s ~/ccminer/ccminer ] || ! ~/ccminer/ccminer --version >/dev/null 2>&1; then
    echo "Error: ccminer installation failed or binary cannot run on this system."
    exit 1
fi

echo "######################################################"
echo "   Welcome to CCMiner Auto-Installer (VerusCoin)"
echo "   Created by: github.com/awanhitam78"
echo "######################################################"

wallet=""
while [ -z "$wallet" ]; do
    read -p "Input your Verus wallet address: " wallet
    [ -z "$wallet" ] && echo "Wallet address cannot be empty!"
done

read -p "Input worker name (default: worker1): " worker
[ -z "$worker" ] && worker="worker1"

MAX_CORES=$(nproc 2>/dev/null || echo 4)
number=""
while [[ ! $number =~ ^[0-9]+$ ]] || [ "$number" -lt 1 ]; do
    read -p "Input number of CPU threads (detected $MAX_CORES cores): " number
    [[ ! $number =~ ^[0-9]+$ ]] && echo "Please enter a valid positive number."
done

threads=$number
user="$wallet.$worker"

cat <<EOF > ~/ccminer/run
#!/bin/sh
cd ~/ccminer
./ccminer -a verus -o stratum+tcp://au.vipor.net:5040 -u $user -p x -t $threads
EOF
chmod +x ~/ccminer/run

cat <<EOF > ~/ccminer/config.json
{
  "pools": [
    {
      "name": "LUCKPOOL",
      "url": "stratum+tcp://ap.luckpool.net:3956",
      "timeout": 180,
      "disabled": 1
    },
    {
      "name": "VIPOR",
      "url": "stratum+tcp://au.vipor.net:5040",
      "timeout": 160,
      "disabled": 0
    }
  ],
  "user": "$user",
  "pass": "x",
  "algo": "verus",
  "threads": $threads,
  "cpu-priority": 1,
  "cpu-affinity": -1,
  "retry-pause": 10,
  "api-allow": "192.168.0.0/16",
  "api-bind": "0.0.0.0:4068"
}
EOF

cat << 'EOF' > ~/ccminer/start.sh
#!/bin/sh
screen -S ccminer -X quit >/dev/null 2>&1 || true
screen -wipe >/dev/null 2>&1 || true
screen -dmS ccminer ~/ccminer/ccminer -c ~/ccminer/config.json
printf '\nMining started in background.\n'
printf '============================\n'
printf 'Start   : ~/ccminer/start.sh\n'
printf 'Stop    : screen -X -S ccminer quit\n'
printf 'Monitor : screen -x ccminer (Press CTRL-a then d to detach)\n\n'
EOF
chmod +x ~/ccminer/start.sh

# Tambahkan autostart hanya di Linux non-Termux jika crontab tersedia
if ! command -v termux-info >/dev/null 2>&1 && command -v crontab >/dev/null 2>&1; then
    CRON_JOB="@reboot sleep 10 && ~/ccminer/start.sh"
    if ! crontab -l 2>/dev/null | grep -Fq "$CRON_JOB"; then
        (crontab -l 2>/dev/null || true; echo "$CRON_JOB") | crontab - 2>/dev/null || true
    fi
fi

echo ""
echo "Setup Complete!"
echo "Edit config : nano ~/ccminer/config.json"
echo "Background  : cd ~/ccminer && ./start.sh"
echo "Foreground  : cd ~/ccminer && ./run"
