#!/bin/sh
# Update Tabs Theme — Batocera / Knulli. Run it from the Ports menu.
#
# This is the updater port for the Tabs theme: no SSH, no terminal.
#
# How to use:
#   1. Download this file:
#        https://raw.githubusercontent.com/NunoWired/es-theme-tabs/main/Update.Tabs.Theme.sh
#   2. Copy it to the device's shared folder (\\KNULLI\share on Windows),
#      folder roms/ports/ — on the device it is /userdata/roms/ports/.
#   3. On the device: Start > Game Settings > Update Gamelists, so the
#      "Update Tabs Theme" entry shows up in Ports.
#   4. Open Ports > Update Tabs Theme and wait. It checks the latest
#      Tabs theme release on GitHub and, when there is a newer version,
#      downloads it and replaces the installed theme. At the end it
#      shows the result for a few seconds and closes BY ITSELF — it
#      never waits for a keypress, because a handheld has no keyboard.
#      This port stays in Ports: run it again any time a new version
#      comes out.
#
# What it does:
#   - finds the installed Tabs theme in /userdata/themes/
#   - reads its VERSION file (a theme from before versioning counts
#     as 0.0.0)
#   - checks the latest release on the normal GitHub web page
#     (github.com/.../releases/latest, which redirects to
#     /releases/tag/vX.Y.Z) — the GitHub API is NOT used, because it
#     can answer 403 when its unauthenticated limit (60/hour per IP)
#     is spent
#   - when there is a newer version, downloads the release tarball,
#     checks that it really is a Tabs theme of that version, keeps a
#     backup of the old theme in /userdata/system/backup/ (never
#     inside the themes folder, where EmulationStation could load it
#     as a second theme) and swaps the folders
#   - after a successful update it also updates itself: the new
#     Update.Tabs.Theme.sh from the release replaces this port (via a
#     temp file and an atomic rename, never copied over the running
#     script). To update to version 1.0.2, copy the new
#     Update.Tabs.Theme.sh once by hand, because the older port cannot
#     update itself yet; from 1.0.2 on it updates itself.
#   - on every run it moves any stray <folder>.bak left inside
#     /userdata/themes/ to the backup folder, so a leftover backup
#     can never be loaded as a theme again
#   - on its first run it also adds itself to roms/ports/gamelist.xml
#     (with a backup), so it shows up as "Update Tabs Theme"
#   - logs everything to /userdata/system/tema-tabs-update.log
# After an update, restart EmulationStation from its menu so the new
# theme loads. The updater never restarts it by itself.
#
# NOTE on the executable bit: files copied to the device over the
# network share arrive without the executable bit (Batocera's Samba
# share creates files as 0600), and EmulationStation needs it to
# launch a .sh port (see the Batocera wiki, systems:ports — "Don't
# forget to mark them as executable!"). If the "Update Tabs Theme"
# entry does not start, set the bit once over SSH:
#   chmod +x /userdata/roms/ports/Update.Tabs.Theme.sh
#
# NOTE on the download: it is done without any login, so this repository must be public — make it public in the repository settings before the first run.
#
# For testing only: TABS_USERDATA overrides /userdata,
# TABS_RELEASE_URL overrides the release page, TABS_TARBALL_BASE
# overrides the tarball download address, and TABS_NO_WAIT=1 skips
# the result screen at the end (so automated tests do not wait).

USERDATA="${TABS_USERDATA:-/userdata}"
RELEASE_URL="${TABS_RELEASE_URL:-https://github.com/NunoWired/es-theme-tabs/releases/latest}"
TARBALL_BASE="${TABS_TARBALL_BASE:-https://codeload.github.com/NunoWired/es-theme-tabs/tar.gz/refs/tags}"

TMPDIR_ROOT="${TMPDIR:-/tmp}"
PORTS_DIR="$USERDATA/roms/ports"
THEMES_DIR="$USERDATA/themes"
# Old themes are kept here, never inside the themes folder (a backup
# there becomes a second theme that EmulationStation may load instead
# of the new one).
BACKUP_DIR="$USERDATA/system/backup"

# Full log of this run (everything the updater prints).
LOG="$USERDATA/system/tema-tabs-update.log"

# Files used to pass the result from the updater (which runs in a
# pipeline, so it cannot set variables for the code after it) to the
# part that shows the final screen.
_STATUS_FILE="$TMPDIR_ROOT/tabs-update-status.$$"
_SUMMARY_FILE="$TMPDIR_ROOT/tabs-update-summary.$$"
# Written by main() when a new theme version was installed (new version
# on the first line, path of the new port script on the second), so the
# part after the pipeline can update this port itself.
_UPDATE_FILE="$TMPDIR_ROOT/tabs-update-port.$$"

# dialog needs TERM; EmulationStation may launch ports without it.
: "${TERM:=linux}"

# The visible console, following Batocera's own scripts (S02resize):
# fgconsole tells which tty is active; fallback is tty1, then /dev/tty.
console_ativa() {
    _n=""
    if command -v fgconsole >/dev/null 2>&1; then
        _n=$(fgconsole 2>/dev/null)
    fi
    if [ -n "$_n" ] && [ -c "/dev/tty$_n" ]; then
        echo "/dev/tty$_n"
    elif [ -c /dev/tty1 ]; then
        echo "/dev/tty1"
    elif [ -c /dev/tty ]; then
        echo "/dev/tty"
    else
        echo ""
    fi
}
CONSOLA=$(console_ativa)


# 'v1.2.3' or '1.2' -> '1 2 3'; anything that is not a plain dotted
# number -> no output, exit 1 (a tag like that is never an update).
parse_version() {
    _v="$1"
    case "$_v" in
        v*|V*) _v=${_v#?} ;;
    esac
    case "$_v" in
        *[!0-9.]*) return 1 ;;
        *..*|.*|*.) return 1 ;;
    esac
    _a=""; _b=""; _c=""; _n=0; _rest="$_v"
    while [ -n "$_rest" ]; do
        _n=$((_n + 1))
        case "$_rest" in
            *.*) _part=${_rest%%.*}; _rest=${_rest#*.} ;;
            *) _part="$_rest"; _rest="" ;;
        esac
        case "$_part" in ''|*[!0-9]*) return 1 ;; esac
        case $_n in
            1) _a="$_part" ;;
            2) _b="$_part" ;;
            3) _c="$_part" ;;
            *) return 1 ;;
        esac
    done
    [ "$_n" -ge 1 ] || return 1
    echo "${_a:-0} ${_b:-0} ${_c:-0}"
    return 0
}


# Compare two version strings: prints -1, 0 or 1 (numeric, so
# 1.10.0 is newer than 1.9.0). An unreadable version counts as 0.0.0.
ver_cmp() {
    _a=$(parse_version "$1") || _a="0 0 0"
    _b=$(parse_version "$2") || _b="0 0 0"
    set -- $_a; _a1=$1; _a2=$2; _a3=$3
    set -- $_b; _b1=$1; _b2=$2; _b3=$3
    if [ "$_a1" -gt "$_b1" ]; then echo 1; return 0; fi
    if [ "$_a1" -lt "$_b1" ]; then echo -1; return 0; fi
    if [ "$_a2" -gt "$_b2" ]; then echo 1; return 0; fi
    if [ "$_a2" -lt "$_b2" ]; then echo -1; return 0; fi
    if [ "$_a3" -gt "$_b3" ]; then echo 1; return 0; fi
    if [ "$_a3" -lt "$_b3" ]; then echo -1; return 0; fi
    echo 0
}


# Download a URL to a file. Tries curl, then wget, then python3.
# Prints nothing; returns 0 on success.
baixar() {
    _url="$1"
    _dest="$2"
    if command -v curl >/dev/null 2>&1; then
        curl -sL -f --max-time 60 -o "$_dest" "$_url" 2>/dev/null
        return $?
    elif command -v wget >/dev/null 2>&1; then
        wget -q -T 60 -O "$_dest" "$_url" 2>/dev/null
        return $?
    elif command -v python3 >/dev/null 2>&1; then
        python3 - "$_url" "$_dest" <<'PYEOF' 2>/dev/null
import sys, urllib.request
try:
    with urllib.request.urlopen(sys.argv[1], timeout=60) as r, open(sys.argv[2], 'wb') as f:
        f.write(r.read())
except Exception:
    sys.exit(1)
PYEOF
        return $?
    else
        return 1
    fi
}


# Check the latest release on the GitHub web page. Prints one of:
#   TAG <tag>      a release exists, e.g. TAG v1.2.0
#   NORELEASES     the releases page answers 404: no releases yet
#   NONET          no network (or the page could not be reached)
#   BAD            GitHub answered, but not with a release redirect
#   NOTESTED       no curl, wget or python3 to check with
# The tag comes from the redirect Location of
# github.com/.../releases/latest, which points to /releases/tag/vX.Y.Z.
check_latest() {
    _cabecalhos=""
    if command -v curl >/dev/null 2>&1; then
        _cabecalhos=$(curl -sI --max-time 15 "$RELEASE_URL" 2>/dev/null) || _cabecalhos=""
        if [ -z "$_cabecalhos" ]; then
            echo "NONET"
            return 0
        fi
        _local=$(printf '%s' "$_cabecalhos" | tr -d '\r' | grep -i '^location:' | head -n 1 | sed 's/^[Ll]ocation:[[:space:]]*//;s/[[:space:]]*$//')
        case "$_local" in
            *"/releases/tag/"*)
                _tag=${_local##*/releases/tag/}
                _tag=${_tag%%/*}
                _tag=${_tag%%\?*}
                _tag=$(printf '%s' "$_tag" | tr -d '[:space:]')
                if [ -n "$_tag" ]; then
                    echo "TAG $_tag"
                    return 0
                fi
                ;;
        esac
        _codigo=$(printf '%s' "$_cabecalhos" | tr -d '\r' | grep '^HTTP' | tail -n 1 | sed 's/^HTTP[^ ]* \([0-9][0-9][0-9]\).*/\1/')
        case "$_codigo" in
            404) echo "NORELEASES" ;;
            *) echo "BAD" ;;
        esac
        return 0
    elif command -v wget >/dev/null 2>&1; then
        _cabecalhos=$(wget -S --spider -O /dev/null "$RELEASE_URL" 2>&1) || true
        if [ -z "$_cabecalhos" ]; then
            echo "NONET"
            return 0
        fi
        _local=$(printf '%s' "$_cabecalhos" | tr -d '\r' | grep -i 'location:' | grep '/releases/tag/' | head -n 1 | sed 's/^.*[Ll]ocation:[[:space:]]*//;s/[[:space:]]*$//')
        case "$_local" in
            *"/releases/tag/"*)
                _tag=${_local##*/releases/tag/}
                _tag=${_tag%%/*}
                _tag=${_tag%%\?*}
                _tag=$(printf '%s' "$_tag" | tr -d '[:space:]')
                if [ -n "$_tag" ]; then
                    echo "TAG $_tag"
                    return 0
                fi
                ;;
        esac
        case "$_cabecalhos" in
            *" 404 "*) echo "NORELEASES" ;;
            *" 404"*) echo "NORELEASES" ;;
            *) echo "BAD" ;;
        esac
        return 0
    elif command -v python3 >/dev/null 2>&1; then
        _final=$(python3 - "$RELEASE_URL" <<'PYEOF' 2>/dev/null
import sys, urllib.request, urllib.error
try:
    with urllib.request.urlopen(sys.argv[1], timeout=15) as r:
        print('FINAL ' + r.geturl())
except urllib.error.HTTPError as e:
    print('HTTP %d' % e.code)
except Exception:
    print('NONET')
PYEOF
)
        case "$_final" in
            *"/releases/tag/"*)
                _tag=${_final##*/releases/tag/}
                _tag=${_tag%%/*}
                _tag=${_tag%%\?*}
                _tag=$(printf '%s' "$_tag" | tr -d '[:space:]')
                if [ -n "$_tag" ]; then
                    echo "TAG $_tag"
                    return 0
                fi
                echo "BAD"
                ;;
            "HTTP 404") echo "NORELEASES" ;;
            "NONET") echo "NONET" ;;
            *) echo "BAD" ;;
        esac
        return 0
    else
        echo "NOTESTED"
        return 0
    fi
}


# Find the installed Tabs theme: the folder under /userdata/themes/
# whose theme.xml header says "theme name: Tabs". Prints the folder
# (without a trailing slash) or nothing.
find_theme_dir() {
    for _d in "$THEMES_DIR"/*/; do
        # A leftover backup is not a theme (and EmulationStation must
        # never load it as one).
        case "$_d" in *.bak/) continue ;; esac
        if [ -f "${_d}theme.xml" ] && grep -q "theme name: *Tabs" "${_d}theme.xml" 2>/dev/null; then
            printf '%s' "${_d%/}"
            return 0
        fi
    done
    return 1
}


# Read the installed version from a theme folder's VERSION file.
# A theme from before versioning (no VERSION file) counts as 0.0.0.
read_installed_version() {
    if [ -f "$1/VERSION" ]; then
        _v=$(head -n 1 "$1/VERSION" 2>/dev/null | tr -d '[:space:]')
        if parse_version "$_v" >/dev/null 2>&1; then
            printf '%s' "$_v"
            return 0
        fi
        echo "WARNING: $1/VERSION has an unreadable version ('$_v'); treating it as 0.0.0."
    fi
    printf '0.0.0'
}


# Move any stray <folder>.bak left inside the themes folder to the
# backup folder. A backup inside /userdata/themes/ is a second theme
# for EmulationStation, which may load it instead of the new one (that
# is why the 1.0.0 updates did not show up until the .bak was moved
# out by hand). The folder that was just found as the installed theme
# is never moved. Runs on every run, even when there is no update.
migrar_backups_perdidos() {
    mkdir -p "$BACKUP_DIR" 2>/dev/null || return 0
    for _b in "$THEMES_DIR"/*.bak; do
        [ -d "$_b" ] || continue
        case "$_b" in "$THEME_DIR") continue ;; esac
        _nome=$(basename "$_b")
        rm -rf "$BACKUP_DIR/$_nome"
        if mv "$_b" "$BACKUP_DIR/$_nome"; then
            echo "Moved stray backup $_b to $BACKUP_DIR/$_nome."
        else
            echo "WARNING: could not move stray backup $_b out of $THEMES_DIR."
        fi
    done
}


# The <game> block for this port, merged into roms/ports/gamelist.xml
# on the first run (see merge_gamelist).
game_block() {
    cat <<'XMLEOF'
	<game>
		<path>./Update.Tabs.Theme.sh</path>
		<name>Update Tabs Theme</name>
		<desc>Updates the Tabs theme to the latest release on GitHub, when a new version is available. After updating, restart EmulationStation for the new theme to load.</desc>
		<developer>NunoWired</developer>
		<genre>Tool</genre>
		<players>1</players>
	</game>
XMLEOF
}


# Add this port to roms/ports/gamelist.xml on the first run (never
# replacing the whole file): copy a fresh gamelist when there is none,
# merge the <game> block when there is one (with a backup). If the
# entry is already there, or the merge fails, the gamelist is left
# as it was (apart from its backup).
merge_gamelist() {
    _gl="$PORTS_DIR/gamelist.xml"
    if [ ! -f "$_gl" ]; then
        {
            printf '%s\n' '<?xml version="1.0"?>' '<gameList>'
            game_block
            printf '%s\n' '</gameList>'
        } > "$_gl" && echo "Installed: $_gl"
        return 0
    fi
    if grep -q '<path>./Update.Tabs.Theme.sh</path>' "$_gl"; then
        echo "Update Tabs Theme is already in $_gl — nothing to merge."
        return 0
    fi
    if ! cp "$_gl" "$_gl.bak"; then
        echo "WARNING: could not back up $_gl; gamelist left unchanged."
        return 0
    fi
    echo "Backup: $_gl -> $_gl.bak"
    _bloco=$(mktemp "$TMPDIR_ROOT/tabs-gamelist.XXXXXX" 2>/dev/null || echo "$TMPDIR_ROOT/tabs-gamelist.$$")
    game_block > "$_bloco"
    if awk -v blkfile="$_bloco" '
            BEGIN { while ((getline l < blkfile) > 0) bloco = bloco l "\n" }
            /<\/gameList>/ && !feito { printf "%s", bloco; feito = 1 }
            { print }
        ' "$_gl" > "$_gl.novo"; then
        mv "$_gl.novo" "$_gl"
    else
        rm -f "$_gl.novo"
    fi
    rm -f "$_bloco"
    if grep -q '<path>./Update.Tabs.Theme.sh</path>' "$_gl"; then
        echo "Merged Update Tabs Theme into $_gl (backup: gamelist.xml.bak)."
    else
        cp "$_gl.bak" "$_gl"
        echo "WARNING: could not merge into $_gl (no </gameList> found)."
        echo "Nothing was changed. Please merge the <game> block into"
        echo "$_gl by hand."
    fi
}


# Save the final summary and the exit status, so the part after the
# pipeline can show the result on screen.
guardar_resultado() {
    printf '%s' "$2" > "$_SUMMARY_FILE" 2>/dev/null
    printf '%s' "$1" > "$_STATUS_FILE" 2>/dev/null
}


# Build the final summary text (success or failure) and save it.
resumo_final() {
    if [ "$1" -eq 0 ]; then
        _resumo="$2

This window closes by itself in a few seconds.
Full log: $LOG"
    else
        _resumo="Tabs theme update FAILED.

$2

The installed theme was NOT changed, so you can run
Update Tabs Theme again.

This window closes by itself in a few seconds.
Full log: $LOG"
    fi
    guardar_resultado "$1" "$_resumo"
}


# Print an error, save the final summary, and stop the update.
# The result screen is shown by the part after the pipeline.
erro_sair() {
    echo ""
    echo "ERROR: $1"
    resumo_final 1 "$1"
    exit 1
}


# Show the final summary on screen for a few seconds, then close by
# itself — it NEVER waits for a keypress. A handheld has no keyboard,
# and on the Trimui the result screen was invisible (black screen the
# whole time), so waiting for a key would look frozen. Uses dialog
# with --timeout when available, otherwise plain text + sleep.
mostrar_resumo() {
    _texto="$1"
    if [ -z "$TABS_NO_WAIT" ]; then
        if command -v dialog >/dev/null 2>&1 && [ -n "$CONSOLA" ]; then
            # --timeout closes the box by itself after 10 seconds, with
            # or without a keypress. Whatever dialog returns (OK pressed,
            # timeout, or error), we are done — never fall through to
            # another wait.
            dialog --timeout 10 --title "Tabs theme updater" --msgbox "$_texto" 19 66 < "$CONSOLA" > "$CONSOLA" 2>&1
            clear > "$CONSOLA" 2>/dev/null || true
            return 0
        fi
        # No dialog: print the result (to the screen and to the console,
        # if there is one) and pause 10 seconds. sleep always ends by
        # itself — no read, because dash's read has no -t and a plain
        # read would wait forever.
        printf '%s\n\nClosing by itself in a few seconds...\n' "$_texto"
        if [ -n "$CONSOLA" ]; then
            printf '%s\n\nClosing by itself in a few seconds...\n' "$_texto" > "$CONSOLA" 2>/dev/null || true
            clear > "$CONSOLA" 2>/dev/null || true
        fi
        sleep 10
    fi
}


# After a successful theme update, replace this port with the new
# Update.Tabs.Theme.sh that came in the release tarball. This runs
# AFTER the result screen, at the very end: the shell reads this file
# as it runs, so the new file is first written to a temp file and then
# moved over the old one (an atomic rename). It is NEVER copied over
# the running script, because that would corrupt the execution.
# main() records the update in $_UPDATE_FILE (new version on the first
# line, path of the new script on the second). Only the result is
# written to the log; the result screen has already closed.
self_update_port() {
    [ -f "$_UPDATE_FILE" ] || return 0
    _versao_port=$(sed -n '1p' "$_UPDATE_FILE" 2>/dev/null)
    _origem_port=$(sed -n '2p' "$_UPDATE_FILE" 2>/dev/null)
    [ -n "$_versao_port" ] && [ -n "$_origem_port" ] || return 0
    _destino_port="$PORTS_DIR/Update.Tabs.Theme.sh"
    if [ ! -f "$_origem_port" ]; then
        echo "Port self-update: the new theme has no Update.Tabs.Theme.sh; the port was left unchanged." >> "$LOG" 2>/dev/null || true
        return 0
    fi
    if command -v cmp >/dev/null 2>&1 && cmp -s "$_origem_port" "$_destino_port"; then
        echo "Port self-update: already the latest version; nothing to do." >> "$LOG" 2>/dev/null || true
        return 0
    fi
    _tmp_port="$_destino_port.tmp.$$"
    if cp "$_origem_port" "$_tmp_port" && mv "$_tmp_port" "$_destino_port" && chmod +x "$_destino_port"; then
        echo "Port self-update: Update.Tabs.Theme.sh replaced with the version from the $_versao_port release." >> "$LOG" 2>/dev/null || true
    else
        rm -f "$_tmp_port"
        echo "WARNING: Port self-update failed; the old port is still in place." >> "$LOG" 2>/dev/null || true
    fi
}


main() {
    echo "Update Tabs Theme"
    echo "================="
    echo ""

    # 1. Are we on the device?
    if [ ! -d "$USERDATA" ]; then
        erro_sair "$USERDATA not found. This updater must run ON the device (Batocera / Knulli)."
    fi

    # 2. Do we have the tools?
    if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1 \
            && ! command -v python3 >/dev/null 2>&1; then
        erro_sair "no curl, wget or python3 found on this device. Cannot check for updates."
    fi
    if ! command -v tar >/dev/null 2>&1; then
        erro_sair "tar was not found on this device. Cannot unpack the theme."
    fi

    # 3. Find the installed Tabs theme.
    THEME_DIR=$(find_theme_dir) || THEME_DIR=""
    if [ -z "$THEME_DIR" ]; then
        erro_sair "the Tabs theme was not found under $THEMES_DIR. Install the theme first (see the README)."
    fi
    echo "Theme found: $THEME_DIR"

    # 3b. Move any stray backup out of the themes folder (see above).
    migrar_backups_perdidos

    # 4. Add this port to the Ports gamelist on the first run.
    merge_gamelist

    # 5. Installed version.
    INSTALLED=$(read_installed_version "$THEME_DIR")
    echo "Installed version: $INSTALLED"

    # 6. Latest release on GitHub.
    if command -v dialog >/dev/null 2>&1 && [ -n "$CONSOLA" ]; then
        dialog --infobox "Checking for a Tabs theme update...\nPlease wait." 5 42 < "$CONSOLA" > "$CONSOLA" 2>&1
    fi
    echo "Checking the latest release..."
    _latest=$(check_latest)
    case "$_latest" in
        TAG\ *)
            _tag=${_latest#TAG }
            ;;
        NORELEASES)
            erro_sair "there are no Tabs theme releases on GitHub yet. There is nothing to update to."
            ;;
        NONET)
            erro_sair "no network connection (could not reach $RELEASE_URL). Check the Wi-Fi and run Update Tabs Theme again."
            ;;
        BAD)
            erro_sair "GitHub gave an unexpected answer for $RELEASE_URL. Check that the repository is public, then run Update Tabs Theme again."
            ;;
        *)
            erro_sair "could not check for updates (no curl, wget or python3 to check with)."
            ;;
    esac
    _nova=$(parse_version "$_tag") || erro_sair "the latest release tag ('$_tag') is not a version number. Nothing was changed."
    NOVA_VERSAO=$(printf '%s' "$_nova" | tr ' ' '.')
    _cmp=$(ver_cmp "$NOVA_VERSAO" "$INSTALLED")
    if [ "$_cmp" -le 0 ]; then
        resumo_final 0 "Tabs theme is already on the latest version ($INSTALLED)."
        exit 0
    fi
    echo "A new version is available: $NOVA_VERSAO (installed: $INSTALLED)."

    # 7. Download the release tarball to a temp folder (next to the
    #    themes, so the swap below stays on the same filesystem).
    THEMES_PARENT=$(dirname "$THEME_DIR")
    TMP=$(mktemp -d "$THEMES_PARENT/.tabs-update.XXXXXX" 2>/dev/null) || {
        TMP="$THEMES_PARENT/.tabs-update.$$"
        mkdir -p "$TMP" || erro_sair "could not create a temp folder ($TMP)."
    }
    TGZ="$TMP/theme.tar.gz"
    echo "Downloading version $NOVA_VERSAO..."
    if ! baixar "$TARBALL_BASE/$_tag" "$TGZ" || [ ! -s "$TGZ" ]; then
        rm -rf "$TMP"
        erro_sair "the download failed. Check the Wi-Fi and run Update Tabs Theme again."
    fi

    # 8. Check the download really is a Tabs theme of the new version.
    if ! tar -tzf "$TGZ" 2>/dev/null | grep -q 'theme.xml$'; then
        rm -rf "$TMP"
        erro_sair "the downloaded file is not a valid theme package (no theme.xml inside). Try again."
    fi
    echo "Download OK. Unpacking..."
    tar -xzf "$TGZ" -C "$TMP" || {
        rm -rf "$TMP"
        erro_sair "could not unpack the download. Try again."
    }
    SRC=""
    for _d in "$TMP"/*/; do
        if [ -f "${_d}theme.xml" ] && grep -q "theme name: *Tabs" "${_d}theme.xml" 2>/dev/null; then
            SRC="${_d%/}"
            break
        fi
    done
    if [ -z "$SRC" ]; then
        rm -rf "$TMP"
        erro_sair "could not find the Tabs theme in the download. Try again."
    fi
    if [ ! -f "$SRC/VERSION" ]; then
        rm -rf "$TMP"
        erro_sair "the downloaded theme has no VERSION file. Try again."
    fi
    _versao_pacote=$(head -n 1 "$SRC/VERSION" 2>/dev/null | tr -d '[:space:]')
    if [ "$(ver_cmp "$_versao_pacote" "$NOVA_VERSAO")" -ne 0 ]; then
        rm -rf "$TMP"
        erro_sair "the downloaded theme says version '$_versao_pacote', but the release is '$NOVA_VERSAO'. Try again."
    fi

    # 9. Swap the folders, keeping a backup of the old theme in the
    #    backup folder (never inside the themes folder).
    echo "Installing version $NOVA_VERSAO..."
    mkdir -p "$BACKUP_DIR" || {
        rm -rf "$TMP"
        erro_sair "could not create the backup folder ($BACKUP_DIR). Nothing was changed."
    }
    _backup="$BACKUP_DIR/$(basename "$THEME_DIR").bak"
    rm -rf "$_backup"
    if ! mv "$THEME_DIR" "$_backup"; then
        rm -rf "$TMP"
        erro_sair "could not move the old theme aside. Nothing was changed."
    fi
    if ! mv "$SRC" "$THEME_DIR"; then
        mv "$_backup" "$THEME_DIR" 2>/dev/null || true
        rm -rf "$TMP"
        erro_sair "could not install the new theme. The old theme was put back."
    fi
    rm -rf "$TMP"
    echo "Installed version $NOVA_VERSAO in $THEME_DIR (old theme kept as $_backup)."
    printf '%s\n%s\n' "$NOVA_VERSAO" "$THEME_DIR/Update.Tabs.Theme.sh" > "$_UPDATE_FILE" 2>/dev/null || true
    resumo_final 0 "Tabs theme updated to $NOVA_VERSAO!

Please restart EmulationStation from its menu
so the new theme loads.

The old theme was kept as:
$_backup"
    exit 0
}


# Run the updater. Everything it prints goes to the log file as well
# as to the screen (tee), so a failure can be diagnosed afterwards.
# The log folder is only created when /userdata exists: creating it
# first would make the "are we on the device?" check pass anywhere.
if [ -d "$USERDATA" ] && mkdir -p "$USERDATA/system" 2>/dev/null; then
    main 2>&1 | tee "$LOG"
else
    main 2>&1
fi

_RC=$(cat "$_STATUS_FILE" 2>/dev/null)
case "$_RC" in
    ''|*[!0-9]*) _RC=1 ;;
esac
_RESUMO=$(cat "$_SUMMARY_FILE" 2>/dev/null)
if [ -z "$_RESUMO" ]; then
    if [ "$_RC" -eq 0 ]; then
        _RESUMO="Tabs theme update finished.

Full log: $LOG"
    else
        _RESUMO="Tabs theme update FAILED.

Full log: $LOG"
    fi
fi
printf '%s\n' "$_RESUMO" >> "$LOG" 2>/dev/null || true
mostrar_resumo "$_RESUMO"

# After the result screen, update this port itself when the theme was
# updated (see self_update_port). This port stays in Ports: run it
# again any time a new version comes out.
self_update_port
rm -f "$_STATUS_FILE" "$_SUMMARY_FILE" "$_UPDATE_FILE"
exit "$_RC"
