#!/bin/bash

# Colores para la terminal
GREEN="\e[32m"
RED="\e[31m"
BLUE="\e[34m"
YELLOW="\e[33m"
RESET="\e[0m"

# Banner
echo -e "${BLUE}"
echo "====================================================="
echo "██████╗ ██╗   ██╗    ██████╗ ███████╗██████╗  ██████╗ "
echo "██╔══██╗╚██╗ ██╔╝    ██╔══██╗██╔════╝██╔══██╗██╔═══██╗"
echo "██████╦╝ ╚████╔╝     ██████╔╝█████╗  ██████╔╝██║   ██║"
echo "██╔══██╗  ╚██╔╝      ██╔══██╗██╔══╝  ██╔══██╗██║   ██║"
echo "██████╦╝   ██║       ██████╔╝███████╗██████╔╝╚██████╔╝"
echo "╚═════╝    ╚═╝       ╚═════╝ ╚══════╝╚═════╝  ╚═════╝ "
echo "====================================================="
echo -e "         Script de Rescate de Red KVM/Libvirt      "
echo -e "=====================================================${RESET}"
echo ""

# Advertencia y confirmación
echo -e "${YELLOW}[!] ADVERTENCIA: Este script deshabilitará temporalmente el cortafuegos de Omarchy${RESET}"
echo -e "${YELLOW}    y reiniciará las redes virtuales para dar acceso a internet a tus VMs.${RESET}"
echo ""
read -p "¿Estás seguro que deseas ejecutar el script? (s/n): " confirmacion

# Lógica de confirmación
if [[ "$confirmacion" != "s" && "$confirmacion" != "S" && "$confirmacion" != "y" && "$confirmacion" != "Y" ]]; then
    echo -e "${RED}[*] Operación cancelada por el usuario. Saliendo...${RESET}"
    exit 1
fi

echo ""
echo -e "${GREEN}[+] Iniciando secuencia de rescate de red...${RESET}"

# 1. Habilitar IP Forwarding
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

# 3. Reiniciar Libvirt y redes
echo -e "${BLUE}[*] Reiniciando el demonio libvirtd...${RESET}"
sudo systemctl restart libvirtd

echo -e "${BLUE}[*] Reconstruyendo la red virtual 'default'...${RESET}"
sudo virsh net-destroy default > /dev/null 2>&1
sudo virsh net-start default > /dev/null

echo ""
echo -e "${GREEN}[✔] ¡Listo! El cortafuegos está abierto y la red de Libvirt ha sido restaurada.${RESET}"
echo -e "${GREEN}    Ya puedes encender tus máquinas virtuales y tendrán internet.${RESET}"
echo ""
