#!/bin/bash
#
# OpenVario Deadband Manager
# By Sigged, Jan 2026

# --- Configuration Paths ---
CONF_DIR="/opt/conf"
MAIN_CONF="$CONF_DIR/variod.conf"
BACKUP_BAK="$CONF_DIR/variod.conf.bak"
DB_OFF="$CONF_DIR/variod-deadband-off.conf"
DB_ON="$CONF_DIR/variod-deadband-on.conf"

# --- Header ---
echo "      .O."
echo "      ..O"
echo "      OOO"
echo "--------------------------"
echo "  OpenVario Deadband Mgr  "
echo "        by Sigged         "
echo "--------------------------"

# --- 1. First Time Setup Logic ---
if [ ! -f "$DB_OFF" ]; then
    echo "[!] First run detected. Initializing files..."

    # Detect if symlink
    if [ -L "$MAIN_CONF" ]; then
        echo "[+] $MAIN_CONF is a symlink."
    else
        echo "[+] $MAIN_CONF is a regular file."
    fi

    # Backup current vario.d file
    cp "$MAIN_CONF" "$BACKUP_BAK"
    echo "[+] Backups created: variod-default.conf & variod.conf.bak"

    # Create Deadband OFF file
    cat <<EOF > "$DB_OFF"
deadband_low -0.0
deadband_high 0.0
pulse_length 12288
pulse_length_gain 0.4
pulse_duty 2.6
pulse_rise 0.3
pulse_fall 0.3
base_freq_pos 500
base_freq_neg 500
freq_gain_pos 100
freq_gain_neg 0.132

stf_deadband_low -2.0
stf_deadband_high 2.0
stf_pulse_length 12288
stf_pulse_length_gain 0.4
stf_pulse_duty 2.6
stf_pulse_rise 0.3
stf_pulse_fall 0.3
stf_base_freq_pos 500
stf_base_freq_neg 500
stf_freq_gain_pos 100
stf_freq_gain_neg 0.132
EOF

    # Create Deadband ON file
    cat <<EOF > "$DB_ON"
deadband_low -0.1
deadband_high 0.1
pulse_length 12288
pulse_length_gain 0.4
pulse_duty 2.6
pulse_rise 0.3
pulse_fall 0.3
base_freq_pos 500
base_freq_neg 500
freq_gain_pos 100
freq_gain_neg 0.132

stf_deadband_low -2.0
stf_deadband_high 2.0
stf_pulse_length 12288
stf_pulse_length_gain 0.4
stf_pulse_duty 2.6
stf_pulse_rise 0.3
stf_pulse_fall 0.3
stf_base_freq_pos 500
stf_base_freq_neg 500
stf_freq_gain_pos 100
stf_freq_gain_neg 0.132
EOF

    # Initial Symlink setup
    rm -f "$MAIN_CONF"
    ln -s "$DB_OFF" "$MAIN_CONF"
    echo "[+] Created initial symlink: variod.conf -> OFF"
fi

# --- 2. Status Check ---
CURRENT=$(readlink -f "$MAIN_CONF")
if [[ "$CURRENT" == *"$DB_ON"* ]]; then
    STATUS="[ Deadband is ON ]"
elif [[ "$CURRENT" == *"$DB_OFF"* ]]; then
    STATUS="[ Deadband is OFF ]"
else
    STATUS="[ Warning: Unknown/Original config ]"
fi

echo "--------------------------"
echo "$STATUS"
echo "--------------------------"

# --- 3. Menu ---
PS3='Select Action: '
options=("Deadband ON" "Deadband OFF" "Reset (Uninstall)" "Quit")

select opt in "${options[@]}"
do
    case $opt in
        "Deadband ON")
            ln -sf "$DB_ON" "$MAIN_CONF"
            echo "Switched to ON."
            break
            ;;
        "Deadband OFF")
            ln -sf "$DB_OFF" "$MAIN_CONF"
            echo "Switched to OFF."
            break
            ;;
        "Reset (Uninstall)")
            echo "Rolling back changes..."
            rm -f "$MAIN_CONF"
            cp "$BACKUP_BAK" "$MAIN_CONF"
            rm -f "$BACKUP_BAK" "$DB_OFF" "$DB_ON"
            echo "Reset complete. Files removed."
            exit 0
            ;;
        "Quit")
            exit 0
            ;;
        *) echo "invalid option $REPLY";;
    esac
done
