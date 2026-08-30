#!/bin/bash
set -e          # Salir inmediatamente si algún comando falla
set -o pipefail # Detectar fallos también dentro de comandos con pipes (ej: curl | bash)

echo -e "\e[36m"
cat << "EOF"
 _     _       _     _              _                 ____             _____ _____ _   _ 
| |   (_) __ _| |__ | |___      __ | |    _____   __ |  _ \  _____   __| ____|  _ \\ | | |
| |   | |/ _` | '_ \| __\ \ /\ / / | |   / _ \ \ / / | | | |/ _ \ \ / /|  _| | | | \ \| | |
| |___| | (_| | | | | |_ \ V  V /  | |__|  __/\ V /  | |_| |  __/\ V / | |___| |_| |\ \| |
|_____|_|\__, |_| |_|\__| \_/\_/   |_____\___| \_/   |____/ \___| \_/  |_____|____/  \___|
         |___/                                                                            

               ENTORNO LIGERO DE DESARROLLO   -   By BEBO
EOF
echo -e "\e[0m"

read -p "¿Estás seguro de continuar? (s/n): " respuesta

if [[ "$respuesta" =~ ^[sS]$ ]]; then
    echo "[+] Continuando el proceso..."
else
    echo "[x] Operacion cancelada."
    exit 1
fi

# Lo que se va a instalar:

sudo apt update
sudo apt install -y curl wget git build-essential xorg

# i3 window manager, Alacritty y KeePassXC
sudo apt install -y i3 alacritty keepassxc python3 python3-pip

# Agregar repositorio e instalar Firefox (version oficial de Mozilla)
sudo install -d -m 0755 /etc/apt/keyrings
# Limpiar restos de una corrida anterior por si quedo una URL vieja/rota
sudo rm -f /etc/apt/sources.list.d/mozilla.list /etc/apt/keyrings/mozilla-archive-keyring.gpg
wget -q https://packages.mozilla.org/apt/repo-signing-key.gpg -O- | sudo tee /etc/apt/keyrings/mozilla-archive-keyring.gpg > /dev/null
echo "deb [signed-by=/etc/apt/keyrings/mozilla-archive-keyring.gpg] https://packages.mozilla.org/apt mozilla main" | sudo tee /etc/apt/sources.list.d/mozilla.list
sudo apt update && sudo apt install -y firefox

# Compilador de C (gcc) y herramientas clasicas de red/auditoria
sudo apt install -y gcc nmap wireshark aircrack-ng dirb gobuster

# Instalar Go (necesario para pdtm)
sudo apt install -y golang-go

# Instalar pdtm (Open Source Tool Manager de ProjectDiscovery) via go install
go install -v github.com/projectdiscovery/pdtm/cmd/pdtm@latest

# Agregar el bin de Go al PATH de esta sesion y de forma permanente
export PATH=$PATH:$(go env GOPATH)/bin
if ! grep -q 'go env GOPATH' ~/.bashrc; then
    echo 'export PATH=$PATH:$(go env GOPATH)/bin' >> ~/.bashrc
fi

# Instalar Nuclei con pdtm
pdtm -install nuclei

# Instalar dependencias de compilacion para Ly
sudo apt install -y libpam0g-dev libxcb-xkb-dev build-essential

# Instalar Zig (Ly ya no usa make, usa Zig como sistema de compilacion)
if ! command -v zig &> /dev/null; then
    ZIG_VERSION="0.16.0"
    cd /tmp
    wget -q "https://ziglang.org/download/${ZIG_VERSION}/zig-x86_64-linux-${ZIG_VERSION}.tar.xz"
    tar -xf "zig-x86_64-linux-${ZIG_VERSION}.tar.xz"
    sudo mv "zig-x86_64-linux-${ZIG_VERSION}" /opt/zig
    sudo ln -sf /opt/zig/zig /usr/local/bin/zig
    rm "zig-x86_64-linux-${ZIG_VERSION}.tar.xz"
    cd -
fi

# Clonar, compilar e instalar Ly
sudo rm -rf ~/ly
git clone --recurse-submodules https://github.com/fairyglade/ly ~/ly
cd ~/ly
zig build
sudo zig build installexe -Dinit_system=systemd

# Habilitar el servicio para que inicie con el sistema
# Nota: ly@.service es una "template unit" de systemd, se instancia con el TTY donde correra (tty1)
sudo systemctl daemon-reload
sudo systemctl disable getty@tty1.service 2>/dev/null || true
sudo systemctl enable ly@tty1.service

echo "[+] Instalacion completa."

# Preguntar si se desea reiniciar para que Ly (login manager) tome efecto
read -p "¿Deseas reiniciar ahora para que se aplique Ly y puedas iniciar sesion en i3? (Y/N): " reiniciar

if [[ "$reiniciar" =~ ^[Yy]$ ]]; then
    echo "[+] Reiniciando el sistema..."
    sudo reboot
else
    echo "[i] No se reinicio. Recuerda reiniciar manualmente (sudo reboot) para que Ly quede activo."
fi
