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
echo -e "${RED}"
echo "  ███████╗██████╗ ███████╗███████╗ "
echo "  ██╔════╝██╔══██╗██╔════╝██╔════╝ "
echo "  █████╗  ██████╔╝█████╗  █████╗   "
echo "  ██╔══╝  ██╔══██╗██╔══╝  ██╔══╝   "
echo "  ██║     ██║  ██║███████╗███████╗ "
echo "  ╚═╝     ╚═╝  ╚═╝╚══════╝╚══════╝ "
echo -e "${YELLOW}     FROM NETWORK RESTRICTIONS     "
echo -e "${CYAN}==============================================================="
echo -e "${GREEN}             🔥 Network disable Tool By Bebo 🔥             "
echo -e "${CYAN}===============================================================${RESET}"
echo ""

# Advertencia de seguridad extrema
echo -e "${YELLOW}[!] ADVERTENCIA CRÍTICA: Estás a punto de desarmar todas las protecciones${RESET}"
echo -e "${YELLOW}    del kernel y apagar el cortafuegos de tu máquina anfitriona.${RESET}"
echo -e "${RED}[!] NO EJECUTES ESTO EN REDES WI-FI PÚBLICAS.${RESET}"
echo ""
read -p "¿Estás seguro que deseas exponer el sistema? (s/n): " confirmacion

# Lógica de confirmación
if [[ "$confirmacion" != "s" && "$confirmacion" != "S" && "$confirmacion" != "y" && "$confirmacion" != "Y" ]]; then
    echo -e "${CYAN}[*] Operación cancelada. El sistema sigue asegurado.${RESET}"
    exit 1
fi

echo ""
echo -e "${GREEN}[+] Iniciando protocolo Unchained...${RESET}"
echo ""

#Habilitar ip forwarding
echo -e "${BLUE}[*] Habilitando el reenvío de paquetes (IP Forwarding)...${RESET}"
sudo sysctl net.ipv4.ip_forward=1 > /dev/null

# 2. Limpiar Firewall
echo -e "${BLUE}[*] Pulverizando reglas del Firewall (nftables e iptables)...${RESET}"
sudo nft flush ruleset 2>/dev/null
sudo iptables -F
sudo iptables -X
sudo iptables -t nat -F
sudo iptables -t nat -X
sudo iptables -P INPUT ACCEPT
sudo iptables -P FORWARD ACCEPT
sudo iptables -P OUTPUT ACCEPT

echo -e "${BLUE}[*] Relajando restricciones del Kernel...${RESET}"

#  Permitir que tu máquina responda a los "Pings" (ICMP Echo)
sudo sysctl -w net.ipv4.icmp_echo_ignore_all=0
sudo sysctl -w net.ipv4.icmp_echo_ignore_broadcasts=0

#Desactivar la protección estricta de rutas (Reverse Path Filtering)
# Esto es vital para que no se bloqueen paquetes de red ruteados asimétricamente (muy común en hacking y VMs)
sudo sysctl -w net.ipv4.conf.all.rp_filter=0
sudo sysctl -w net.ipv4.conf.default.rp_filter=0

# . Permitir aceptar paquetes redirigidos (ICMP Redirects)
sudo sysctl -w net.ipv4.conf.all.accept_redirects=1
sudo sysctl -w net.ipv4.conf.default.accept_redirects=1

echo -e "${BLUE}[*] Deteniendo módulos de seguridad...${RESET}"

# Detener AppArmor (si está bloqueando la ejecución de contenedores o scripts)
sudo systemctl stop apparmor 2>/dev/null



# Detener fail2ban (si está baneando tus propias IPs por fallar contraseñas)
sudo systemctl stop fail2ban 2>/dev/null
echo -e "${BLUE}[*] Reiniciando redes virtuales...${RESET}"
sudo systemctl restart libvirtd
sudo virsh net-destroy default > /dev/null 2>&1
sudo virsh net-start default > /dev/null

echo ""
echo -e "${GREEN}[✔] ¡Listo! La máquina liberada!${RESET}"
echo -e "${GREEN}    Ya puedes encender tus máquinas virtuales y tendrán internet.${RESET}"
echo ""
