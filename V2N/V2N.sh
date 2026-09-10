#!/bin/bash

echo -e "${CYAN}"
echo "  ____  _____ ____   ___  "
echo " | __ )| ____| __ ) / _ \ "
echo " |  _ \|  _| |  _ \| | | |"
echo " | |_) | |___| |_) | |_| |"
echo " |____/|_____|____/ \___/ "
echo -e "${BLUE}    T O O L   S U I T E${RESET}"
echo "=========================="
echo ""


echo -e "${YELLOW}[!] AVISO:Estas a punto de habilitar los servicios de virt-manager.${RESET}"
echo -e "${YELLOW}    Esto configura  la red de tus máquinas virtuales.${RESET}"
echo ""
read -p "¿Confirmas el bloqueo del sistema? (s/n): " confirmacion

if [[ "$confirmacion" != "s" && "$confirmacion" != "S" && "$confirmacion" != "y" && "$confirmacion" != "Y" ]]; then
    echo -e "${CYAN}[*] Operación cancelada. El sistema sigue expuesto.${RESET}"
    exit 1
fi

#Ejecuta estos comandos para que el firewall permita a la máquina virtual comunicarse con la red local y obtener una dirección IP
echo -e "${BLUE}[*] Conectandose a una red local...${RESET}"

sudo ufw allow in on virbr0 to any port 53 proto udp
sudo ufw allow in on virbr0 to any port 67 proto udp


#Habilitar el enrutamiento (Forwarding)
echo -e "${BLUE}[*] Atravesando el firewall...${RESET}"

sudo ufw route allow in on virbr0
sudo ufw route allow out on virbr0


# Resolución de conflictos: Forzar el backend de iptables en libvirt
echo -e "${BLUE}[*] Resolviendo conflictos de UFW: forzando iptables en libvirt...${RESET}"

if grep -q "firewall_backend" /etc/libvirt/network.conf; then
    sudo sed -i 's/^#*firewall_backend.*/firewall_backend = "iptables"/' /etc/libvirt/network.conf
else
    echo 'firewall_backend = "iptables"' | sudo tee -a /etc/libvirt/network.conf > /dev/null
fi

# Aplicar la configuración
echo -e "${BLUE}[*] Recargando el firewall y reiniciando el servicio de virtualización...${RESET}"

sudo ufw reload
sudo systemctl restart libvirtd


# Verificación de estado
if systemctl is-active --quiet libvirtd; then
    echo -e "${BLUE}[*] libvirtd se ha reiniciado correctamente y está activo.${RESET}"
else
    echo -e "${BLUE}[*] Advertencia: Hubo un problema al reiniciar libvirtd. Revisa los logs.${RESET}"
fi

#1)New features found 10/9/2026

#Presionar ebter para cerrar

read -p "Presiona Enter para salir..."

