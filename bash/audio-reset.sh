#!/bin/bash
#
# By sigged, jan 2026
#
# This script will ensure the audio amp is activated to a desired setting
# The menu lets you set the maximum volume, and ensures the audio is unmuted
#
# numid=1 is the 'Power Amplifier Volume'
# numid=15 is the 'Power Amplifier DAC Playback Switch'
# numid=17 is the 'Power Amplifier Mute Switch'
#
# --- Header Graphic ---
echo "--------------------------"
echo "       Open Vario         "
echo "                          "
echo "  Power Amplifier Reset   "
echo "--------------------------"

PS3='Reset audio mode (or 5 to quit): '
options=("Max" "High" "Medium" "Low" "Quit")

select opt in "${options[@]}"
do
    case $opt in
        "Max")
            VAL=60
            MSG="MAX"
            ;;
        "High")
            VAL=50
            MSG="HIGH"
            ;;
        "Medium")
            VAL=45
            MSG="MEDIUM"
            ;;
        "Low")
            VAL=40
            MSG="LOW"
            ;;
        "Quit")
            echo "Exiting."
            exit 0
            ;;
        *) 
            echo "Invalid option $REPLY. Please choose 1-5."
            continue
            ;;
    esac

    # Apply the volume setting
    amixer -D hw:0 cset numid=1 $VAL
    
    # Ensure DAC and Mute are set to 'on'
    amixer -D hw:0 cset numid=15 on
    amixer -D hw:0 cset numid=17 on
    
    echo "Amp volume set to $MSG..."
    break
done
