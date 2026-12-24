# Shared by every machine. Edit on andy-pc, then run `syncShell --confirm`.

# Common aliases - safe everywhere
alias d='ls -al'
alias h='history'
command -v vim >/dev/null 2>&1 && alias vi='vim'
alias deleteb='git for-each-ref --format="%(refname:short) %(upstream:track)" refs/heads | awk '\''$2=="[gone]"{print $1}'\'' | xargs -r git branch -D'

# .bashrc sets SHELL_HOST; work it out here if this file is loaded on its own.
SHELL_HOST="${SHELL_HOST:-$(hostname -s | tr '[:upper:]' '[:lower:]')}"

# Desktop PCs share these; machine-specific aliases follow below.
case "$SHELL_HOST" in
    andy-pc|tv-pc)
        alias addons='cd "/mnt/games/lutris/games/battlenet/drive_c/Program Files (x86)/World of Warcraft/_retail_/Interface/AddOns/organiseMyAlts"'
        alias lutris='flatpak run net.lutris.Lutris'
        alias m1='cd /mnt/movies/Movies'
        alias qt='pyside6-designer'
        alias savedv='cd "/mnt/games/lutris/games/battlenet/drive_c/Program Files (x86)/World of Warcraft/_retail_/WTF/Account/GLAWSTER/SavedVariables"'
        alias v2='cd /mnt/video/TV'
        alias tofile='cd /mnt/video/toFile'
        alias rmov='cd /mnt/raid/Movies'
        alias rtv='cd /mnt/raid/TV'
        alias wowenv='export WINEPREFIX="/mnt/games2/prefixes/battlenet"; \
export WINE="/home/andy/.local/share/lutris/runners/wine/wine-10.20-staging-tkg-amd64/bin/wine"'
        alias updateall='sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y && flatpak update -y'
        alias noraid='sudo umount /mnt/raid'
        alias update-vscode='sudo apt update && sudo apt install --only-upgrade code'
        ;;
esac

case "$SHELL_HOST" in
    andy-pc)
        alias forever='cd "/mnt/games/lutris/games/battlenet/drive_c/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/LiteRotation"'
        alias lpduplex='lp -d '\''Canon_GX4000_series@c98D55600000.local'\'' -o Duplex=DuplexNoTumble'
        alias mp10='python -m pip install --upgrade "git+file:///home/andy/Source/myProjects@v0.10"'
        alias _codex="codex --ask-for-approval never"
        ;;

    tv-pc)
        alias ls='ls --color=auto'
        alias grep='grep --color=auto'
        alias ll='ls -alF'
        alias la='ls -A'
        alias l='ls -CF'
        alias deletep='git for-each-ref --format="%(refname:short) %(upstream:track)" refs/heads | awk '\''$2=="[gone]"{print $1}'\'''
        alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history | tail -n1 | sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'
        ;;

    raid-pc)
        # RAID/server-specific aliases go here
        alias updateall='sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y'
        alias disks='lsblk -o NAME,SIZE,MODEL,SERIAL,FSTYPE,MOUNTPOINTS'
        alias smart='sudo smartctl -a'
        alias services='systemctl --failed'
        alias temps='sensors'
        ;;

    runpod)
        # Pod-specific aliases go here
        ;;
esac
