#!/bin/bash
# reSA: GTA San Andreas (PC) with librw's Vulkan renderer, https://github.com/Polarrrris/reSA

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR="/$directory/ports/gtasa"
cd "$GAMEDIR"

> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

if [ -z "$(find -L . -maxdepth 2 -ipath './models/gta3.img')" ]; then
  pm_message "Missing game files. Copy the PC game's files to ports/gtasa."
  sleep 5
  pm_finish
  exit 1
fi

# Settings, saves and the pipeline cache are kept in userfiles
export GTASA_USER_DIR="$GAMEDIR/userfiles"
mkdir -p "$GTASA_USER_DIR"
NEWSETTINGS=
[ -f "$GTASA_USER_DIR/sa.ini" ] || { cp sa.ini.default "$GTASA_USER_DIR/sa.ini"; NEWSETTINGS=1; }

# With the PlayStation 2 disc's files in ps2data (README): those, and the PC version's for the rest. The card's file
# system has no links, so the folder is put together in memory. All names in lower case, as ps2data's are.
DATA="$GAMEDIR"
if [ -f ps2data/models/gta3.img ]; then
  DATA=/tmp/gtasa-data
  rm -rf "$DATA"
  mkdir -p "$DATA"
  find anim audio data models movies text stream.ini -type f 2>/dev/null | while IFS= read -r file; do
    to="$DATA/${file,,}"
    [ -d "${to%/*}" ] || mkdir -p "${to%/*}"
    ln -s "$GAMEDIR/$file" "$to"
  done
  cp -rsf "$GAMEDIR/ps2data/." "$DATA/"
  # The first time, the original's picture too (Options > Graphics > PS2 Graphics)
  [ -z "$NEWSETTINGS" ] || sed -i 's/^\[Display\].*/&\nPS2Graphics=1\nPS2ColourTone=1\nPS2Colours16Bit=1/' "$GTASA_USER_DIR/sa.ini"
fi

chmod +x gta_sa
$ESUDO chmod 666 /dev/uinput
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
export LD_LIBRARY_PATH="$GAMEDIR/libs:$LD_LIBRARY_PATH"
export GTASA_RENDERER=vulkan GTASA_PORT_SELECT=skip GTASA_PORT_NO_MESSAGE_BOX=1
export GTASA_PORT_HANG_SECONDS=60
export GLIBC_TUNABLES=glibc.malloc.arena_max=2 # less memory

$GPTOKEYB "gta_sa" &
pm_platform_helper "$GAMEDIR/gta_sa"
START=$SECONDS
./gta_sa --data "$DATA"
RESULT=$?
echo "exit $RESULT"
if [ $RESULT -ne 0 ] && [ $((SECONDS - START)) -lt 10 ]; then
  pm_message "The game could not start. It needs a Vulkan 1.3 driver and glibc 2.38. See ports/gtasa/log.txt."
  sleep 5
fi

pm_finish
