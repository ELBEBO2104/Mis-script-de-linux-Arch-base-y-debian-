#!/bin/bash

# Colores para la terminal
GREEN="\e[32m"
RED="\e[31m"
BLUE="\e[34m"
YELLOW="\e[33m"
CYAN="\e[36m"
RESET="\e[0m"

# Banner Principal
clear
echo -e "${CYAN}"
echo "  ██╗      ██████╗  ██████╗██╗  ██╗███████╗██████╗  "
echo "  ██║     ██╔═══██╗██╔════╝██║ ██╔╝██╔════╝██╔══██╗ "
echo "  ██║     ██║   ██║██║     █████╔╝ █████╗  ██║  ██║ "
echo "  ██║     ██║   ██║██║     ██╔═██╗ ██╔══╝  ██║  ██║ "
echo "  ███████╗╚██████╔╝╚██████╗██║  ██╗███████╗██████╔╝ "
echo "  ╚══════╝ ╚═════╝  ╚═════╝╚═╝  ╚═╝╚══════╝╚═════╝  "
echo -e "${YELLOW}           SYSTEM RESTRICTIONS RESTORED            "
echo -e "${CYAN}==============================================================="
echo -e "${RED}             🔒 Lockdown Tool By Bebo 🔒             "
echo -e "${CYAN}===============================================================${RESET}"
echo ""

# Advertencia
echo -e "${YELLOW}[!] AVISO: Estás a punto de restaurar TODAS las protecciones de Omarchy.${RESET}"
echo -e "${YELLOW}    Esto cerrará el cortafuegos y bloqueará la red de tus máquinas virtuales.${RESET}"
echo ""
read -p "¿Confirmas el bloqueo del sistema? (s/n): " confirmacion

if [[ "$confirmacion" != "s" && "$confirmacion" != "S" && "$confirmacion" != "y" && "$confirmacion" != "Y" ]]; then
    echo -e "${CYAN}[*] Operación cancelada. El sistema sigue expuesto.${RESET}"
    exit 1
fi

echo ""
echo -e "${GREEN}[+] Iniciando protocolo Lockdown...${RESET}"
echo ""

# 1. Revertir el Kernel a modo Paranoico
echo -e "${BLUE}[*] Restaurando el endurecimiento del Kernel...${RESET}"

# Desactivar IP Forwarding (Cierra el enrutamiento)
sudo sysctl -w net.ipv4.ip_forward=0 > /dev/null

# Ignorar Pings (Te hace invisible en la red local)
sudo sysctl -w net.ipv4.icmp_echo_ignore_all=1 > /dev/null
sudo sysctl -w net.ipv4.icmp_echo_ignore_broadcasts=1 > /dev/null

# Activar protección estricta de rutas (Previene IP Spoofing)
sudo sysctl -w net.ipv4.conf.all.rp_filter=1 > /dev/null
sudo sysctl -w net.ipv4.conf.default.rp_filter=1 > /dev/null

# Rechazar paquetes redirigidos
sudo sysctl -w net.ipv4.conf.all.accept_redirects=0 > /dev/null
sudo sysctl -w net.ipv4.conf.default.accept_redirects=0 > /dev/null

# 2. Restaurar el Cortafuegos de Omarchy
echo -e "${BLUE}[*] Levantando los escudos del Cortafuegos (nftables/iptables)...${RESET}"
# Al reiniciar el servicio, Arch vuelve a cargar las reglas por defecto cerradas
sudo systemctl restart nftables 2>/dev/null
sudo systemctl restart iptables 2>/dev/null

# 3. Reactivar Servicios de Seguridad
echo -e "${BLUE}[*] Reactivando módulos de seguridad preventiva...${RESET}"
sudo systemctl start apparmor 2>/dev/null
sudo systemctl start fail2ban 2>/dev/null

# 4. Apagar la red vulnerable de Libvirt
echo -e "${BLUE}[*] Aislado la red de máquinas virtuales...${RESET}"
sudo virsh net-destroy default > /dev/null 2>&1

echo ""
echo -e "${RED}[🔒] ¡Sistema Blindado!${RESET}"
echo -e "${GREEN}     Omarchy ha vuelto a su configuración restrictiva de fábrica.${RESET}"
echo ""
