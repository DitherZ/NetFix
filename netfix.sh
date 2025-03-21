#!/bin/bash

# ANSI Color Definitions
TQ="\033[38;5;51m"            # Turquoise
BOG="\033[1;38;5;208m"        # Bold Orange
AMBER="\033[38;2;255;191;0m"  # Amber
RED="\033[1;38;5;196m"        # Bold Red
HG="\033[1;38;5;82m"          # Bold Hacker Green 
WHITE="\033[1;38;5;231m"      # Bold White
DG="\033[38;5;240m"           # Non-Bold Dark Grey
BDG="\033[1;38;5;240m"        # Bold Dark Grey
BLG="\033[1;38;5;250m"        # Bold Light Grey
RC="\033[0m"                  # Reset Color

# Error Log File
ERROR_LOG="network-ts_errors.log"

# First-Run Setup
first_run_setup() {
    echo -e "${DG}[ ${HG}+ ${DG}] ${WHITE}Checking and installing dependencies...${RC}"
    sudo apt update
    sudo apt install -y aircrack-ng iw net-tools xterm procps psmisc grep gawk iproute2 wireless-tools xfce4-terminal curl lolcat

    echo -e "${DG}[ ${HG}+ ${DG}] ${WHITE}Creating symlink in /usr/bin/ as 'netfix'...${RC}"
    sudo ln -sf "$(pwd)/$(basename "$0")" /usr/bin/netfix
    sudo chmod +x /usr/bin/netfix

    echo -e "${DG}[ ${HG}🗸 ${DG}] ${WHITE}Setup complete! You can now run the script from anywhere using:${RC}"
    echo -e "${DG}    netfix${RC}"
    sleep 3
    clear
}

# Check if it's the first run
if [[ ! -f ~/.netfix_initialized ]]; then
    first_run_setup
    touch ~/.netfix_initialized
fi

## Function to Display Banner
netfix_banner() {
    clear
    cat << "EOF" | lolcat
                                                                
    ▀███▄   ▀███▀███▀▀▀██████▀▀██▀▀██████▀▀▀███████▀███▀   ▀██▀ 
      ███▄    █   ██    ▀██▀   ██   ▀█ ██    ▀█ ██   ███▄  ▄█   
      █ ███   █   ██   █       ██      ██   █   ██    ▀██▄█▀    
      █  ▀██▄ █   ██████       ██      ██▀▀██   ██      ███     
      █   ▀██▄█   ██   █  ▄    ██      ██    █  ██    ▄█▀▀██▄   
      █     ███   ██     ▄█    ██      ██       ██   ▄█   ▀██▄  
    ▄███▄    ██ ▄██████████  ▄████▄  ▄████▄   ▄████▄██▄▄  ▄▄███▄
EOF
    echo -e "${DG}    ————————————————————————————————————————————————————————————"
    echo -e "        ——— KALI-LINUX WIFI/NETWORK TROUBLESHOOTING TOOL ———         " | lolcat -f
    echo -e "      ${BDG}author ${BLG}BlackFlame444      ${BDG}ver ${BLG}1.1     ${BDG}updated ${BLG}21.03.2025       "
    echo -e "${DG}    ————————————————————————————————————————————————————————————"
}

# Function to Gather and Display Network Info
net_info() {
    # Get Interface Name (First Active Wireless Interface)
    INTERFACE=$(iw dev | awk '$1=="Interface"{print $2; exit}')

    # Get WiFi Mode (Managed/Monitor)
    WIFI_MODE=$(iwconfig "$INTERFACE" 2>/dev/null | grep -o 'Mode:[^ ]*' | cut -d':' -f2)
    [[ "$WIFI_MODE" == "Monitor" ]] && WIFI_MODE="Monitor" || WIFI_MODE="Managed"

    # Get Public IP Address
    PUBLIC_IP=$(curl -s https://ifconfig.me || echo -e "Unavailable")

    # Get Network Type (Ethernet or Wireless)
    NETWORK_TYPE=$(nmcli -t -f TYPE,DEVICE connection show --active | grep "$INTERFACE" | cut -d':' -f1)
    [[ "$NETWORK_TYPE" == "802-11-wireless" ]] && NETWORK_TYPE="WiFi" || NETWORK_TYPE="Ethernet"

    # Get SSH Status
    SSH_STATUS=$(systemctl is-active ssh)
    [[ "$SSH_STATUS" == "active" ]] && SSH_STATUS="active" || SSH_STATUS="inactive"

    # Get Distro Info
    DISTRO=$(grep '^PRETTY_NAME=' /etc/os-release | cut -d= -f2 | tr -d '"')

    # Display Network Information
    echo -e "    ${DG}—————————————————————[${TQ}NET INFORMATION${DG}]——————————————————————${RC}"
    echo -e "    ${BLG}Interface:${HG} $INTERFACE\t\t\t ${BLG}Public IP:${HG} $PUBLIC_IP${RC}"
    echo -e "    ${BLG}Type:${HG} $NETWORK_TYPE\t\t\t\t      ${BLG}WiFi Mode:${HG} $WIFI_MODE${RC}"
    echo -e "    ${BLG}Distro:${HG} $DISTRO\t      ${BLG}SSH Status:${HG} $SSH_STATUS${RC}"
    echo -e "    ${DG}————————————————————————————————————————————————————————————${RC}"
}

# Function: Pause & Return to Menu
pause_and_return() {
    sleep 0.5
    echo -e "${DG}[ ${TQ}* ${DG}] ${RC}Press ${DG}[${AMBER}ENTER${DG}] ${RC}to return to the main menu or ${DG}[${AMBER}Q${DG}]${RC} to quit.${RC}"
    read -r input
    if [[ "$input" =~ ^[Qq]$ ]]; then
        exit 0
    else
        main_menu
    fi
}

# Function: Restart NetworkManager
restart_network_manager() {
    echo -e "${DG}[ ${HG}+ ${DG}] ${WHITE}Restarting Network Manager...${RC}"
    sudo systemctl restart NetworkManager 2>> "$ERROR_LOG" || echo -e "${DG}[ ${RED}🗴 ${DG}] ${WHITE}Failed to restart Network Manager. Check $ERROR_LOG for details.${RC}"
    pause_and_return
}

# Function: Reload WiFi Drivers
reload_wifi_drivers() {
    echo -e "${DG}[ ${HG}+ ${DG}] ${WHITE}Reloading WiFi drivers...${RC}"
    sudo modprobe -r iwlwifi && sudo modprobe iwlwifi 2>> "$ERROR_LOG" || echo -e "${DG}[ ${RED}🗴 ${DG}] ${WHITE}Failed to reload WiFi drivers. Check $ERROR_LOG for details.${RC}"
    pause_and_return
}

# Function: Restart Networking Services
restart_network_services() {
    echo -e "${DG}[ ${HG}+ ${DG}] ${WHITE}Restarting networking services...${RC}"
    sudo systemctl restart networking 2>> "$ERROR_LOG" || echo -e "${DG}[ ${RED}🗴 ${DG}] ${WHITE}Failed to restart networking services. Check $ERROR_LOG for details.${RC}"
    pause_and_return
}

# Function: Reset Network Interfaces
reset_interfaces() {
    if [[ -z "$INTERFACE" ]]; then
        echo -e "${DG}[ ${BOG}! ${DG}] ${WHITE}No active wireless interface found.${RC}"
        pause_and_return
        return
    fi
    echo -e "${DG}[ ${HG}+ ${DG}] ${WHITE}Resetting network interfaces...${RC}"
    sudo ip link set "$INTERFACE" down && sudo ip link set "$INTERFACE" up 2>> "$ERROR_LOG" || echo -e "${DG}[ ${RED}🗴 ${DG}] ${WHITE}Failed to reset network interfaces. Check $ERROR_LOG for details.${RC}"
    pause_and_return
}

# Function: Scan for Networks
scan_networks() {
    if ! command -v nmcli &> /dev/null; then
        echo -e "${DG}[ ${BOG}! ${DG}] ${WHITE}nmcli is not installed. Please install NetworkManager.${RC}"
        pause_and_return
        return
    fi
    echo -e "${DG}[ ${HG}+ ${DG}] ${WHITE}Scanning for available networks...${RC}"
    nmcli dev wifi list 2>> "$ERROR_LOG" || echo -e "${DG}[ ${RED}🗴 ${DG}] ${WHITE}Failed to scan networks. Check $ERROR_LOG for details.${RC}"
    pause_and_return
}

# Function: Check WiFi Status
check_wifi_status() {
    if ! command -v nmcli &> /dev/null; then
        echo -e "${DG}[ ${BOG}! ${DG}] ${WHITE}nmcli is not installed. Please install NetworkManager.${RC}"
        pause_and_return
        return
    fi
    echo -e "${DG}[ ${HG}+ ${DG}] ${WHITE}Checking WiFi status...${RC}"
    nmcli radio wifi 2>> "$ERROR_LOG" || echo -e "${DG}[ ${RED}🗴 ${DG}] ${WHITE}Failed to check WiFi status. Check $ERROR_LOG for details.${RC}"
    pause_and_return
}

# Function: Clear DNS Cache
clear_dns_cache() {
    echo -e "${DG}[ ${HG}+ ${DG}] ${WHITE}Clearing DNS cache...${RC}"
    sudo systemctl restart systemd-resolved 2>> "$ERROR_LOG" || echo -e "${DG}[ ${RED}🗴 ${DG}] ${WHITE}Failed to clear DNS cache. Check $ERROR_LOG for details.${RC}"
    pause_and_return
}

# Function: Restart DHCP Client
restart_dhcp() {
    echo -e "${DG}[ ${HG}+ ${DG}] ${WHITE}Restarting DHCP client...${RC}"
    sudo systemctl restart dhclient 2>> "$ERROR_LOG" || echo -e "${DG}[ ${RED}🗴 ${DG}] ${WHITE}Failed to restart DHCP client. Check $ERROR_LOG for details.${RC}"
    pause_and_return
}

# Function: Kill Conflicting Processes
kill_conflicting_processes() {
    if ! command -v airmon-ng &> /dev/null; then
        echo -e "${DG}[ ${BOG}! ${DG}] ${WHITE}airmon-ng is not installed. Please install aircrack-ng.${RC}"
        pause_and_return
        return
    fi
    echo -e "${DG}[ ${HG}+ ${DG}] ${WHITE}Killing conflicting network processes...${RC}"
    sudo airmon-ng check kill 2>> "$ERROR_LOG" || echo -e "${DG}[ ${RED}🗴 ${DG}] ${WHITE}Failed to kill conflicting processes. Check $ERROR_LOG for details.${RC}"
    pause_and_return
}

# Function: Toggle Monitor Mode & Airgeddon
toggle_monitor_airgeddon() {
    if [[ -z "$INTERFACE" ]]; then
        echo -e "${DG}[ ${BOG}! ${DG}] ${WHITE}No active wireless interface found.${RC}"
        pause_and_return
        return
    fi

    # Check if Airgeddon is installed
    if [[ ! -f "/opt/airgeddon/airgeddon.sh" ]]; then
        echo -e "${DG}[ ${BOG}! ${DG}] ${WHITE}Airgeddon is not installed.${RC}"
        echo -e "${WHITE}Would you like to install it now? (Y/n)${RC}"
        read -r install_choice

        if [[ "$install_choice" =~ ^[Yy]$ || -z "$install_choice" ]]; then
            echo -e "${DG}[ ${HG}+ ${DG}] ${WHITE}Installing Airgeddon...${RC}"
            sudo mkdir -p /opt/airgeddon
            sudo curl -o /opt/airgeddon/airgeddon.sh https://raw.githubusercontent.com/v1s1t0r1sh3r3/airgeddon/master/airgeddon.sh
            sudo chmod +x /opt/airgeddon/airgeddon.sh
            echo -e "${DG}[ ${HG}🗸 ${DG}] ${WHITE}Airgeddon installed successfully.${RC}"
        else
            echo -e "${DG}[ ${TQ}* ${DG}] ${WHITE}Airgeddon installation skipped.${RC}"
            echo -e "${BLG}To install Airgeddon manually, run the following commands:${RC}"
            echo -e "${BLG}sudo git clone https://github.com/v1s1t0r1sh3r3/airgeddon.git /opt/airgeddon${RC}"
            echo -e "${BLG}sudo chmod +x /opt/airgeddon/airgeddon.sh${RC}"
            pause_and_return
            return
        fi
    fi

    if iw "$INTERFACE" info | grep -q "type monitor"; then
        echo -e "${DG}[ ${HG}+ ${DG}] ${WHITE}Switching to Managed Mode & Stopping Airgeddon...${RC}"
        sudo ip link set "$INTERFACE" down
        sudo iw "$INTERFACE" set type managed
        sudo ip link set "$INTERFACE" up
        sudo pkill -f airgeddon 2>> "$ERROR_LOG" || echo -e "${DG}[ ${RED}🗴 ${DG}] ${WHITE}Failed to stop Airgeddon. Check $ERROR_LOG for details.${RC}"
    else
        echo -e "${DG}[ ${HG}+ ${DG}] ${WHITE}Switching to Monitor Mode & Starting Airgeddon...${RC}"
        sudo ip link set "$INTERFACE" down
        sudo iw "$INTERFACE" set type monitor
        sudo ip link set "$INTERFACE" up

        # Start Airgeddon
        if sudo bash /opt/airgeddon/airgeddon.sh 2>> "$ERROR_LOG"; then
            echo -e "${DG}[ ${HG}🗸 ${DG}] ${WHITE}Airgeddon started successfully.${RC}"
        else
            echo -e "${DG}[ ${RED}🗴 ${DG}] ${WHITE}Failed to start Airgeddon. Check $ERROR_LOG for details.${RC}"
            echo -e "${WHITE}Ensure all dependencies are installed and the interface supports monitor mode.${RC}"
        fi
    fi
    pause_and_return
}

# Function: Run All Fixes at Once
run_all_fixes() {
    echo -e "${DG}[ ${HG}+ ${DG}] ${WHITE}Running all fixes...${RC}"
    restart_network_manager
    reload_wifi_drivers
    restart_network_services
    reset_interfaces
    clear_dns_cache
    restart_dhcp
    kill_conflicting_processes
    pause_and_return
}

# Function to Display Main Menu and Read User Choice
main_menu() {
    while true; do
        netfix_banner
        net_info
        echo -e "${DG}    —————————————————————————[${TQ}OPTIONS${DG}]——————————————————————————${RC}"
        echo -e "${BLG}    [${BOG} 1${BLG}]${RC} Restart Network Manager      ${BLG}[${BOG} 2${BLG}]${RC}   Reload WiFi Drivers${RC}"
        echo -e "${BLG}    [${BOG} 3${BLG}]${RC} Restart Network Services     ${BLG}[${BOG} 4${BLG}]${RC}      Reset Interfaces${RC}"
        echo -e "${BLG}    [${BOG} 5${BLG}]${RC} Scan Networks                ${BLG}[${BOG} 6${BLG}]${RC}     Check WiFi Status${RC}"
        echo -e "${BLG}    [${BOG} 7${BLG}]${RC} Clear DNS Cache              ${BLG}[${BOG} 8${BLG}]${RC}          Restart DHCP${RC}"
        echo -e "${BLG}    [${BOG} 9${BLG}]${RC} Kill Conflicting Processes   ${BLG}[${BOG}10${BLG}]${RC}  Toggle Mon/Airgeddon${RC}"
        echo -e "${BLG}    [${BOG}11${BLG}]${RC} Run All Fixes                ${BLG}[${BOG} 0${BLG}]${RC}                  Exit${RC}"
        echo -e "${DG}    ————————————————————————————————————————————————————————————"
        echo -ne "${TQ}    OPTION: ${AMBER}》${RC}"

        read -r choice

        case $choice in
            1) restart_network_manager ;;
            2) reload_wifi_drivers ;;
            3) restart_network_services ;;
            4) reset_interfaces ;;
            5) scan_networks ;;
            6) check_wifi_status ;;
            7) clear_dns_cache ;;
            8) restart_dhcp ;;
            9) kill_conflicting_processes ;;
            10) toggle_monitor_airgeddon ;;
            11) run_all_fixes ;;
            0) exit 0 ;;
            *) echo -e "${DG}[ ${RED}🗴 ${DG}] ${WHITE}Invalid option. Try again.${RC}" ;;
        esac

        # Sleep and return to menu
        echo -e "\n${DG}[ ${TQ}* ${DG}] ${WHITE}Returning to Main Menu ...${RC}"
        sleep 2.5
    done
}

# Run Main Menu
main_menu