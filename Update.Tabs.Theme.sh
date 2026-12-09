#!/bin/sh
# Update Tabs Theme — Batocera / Knulli. Run it from the Tools menu.
#
# This is the updater and installer tool for the Tabs theme and
# CoverSwap: no SSH, no terminal.
#
# How to use:
#   1. Download this file:
#        https://raw.githubusercontent.com/NunoWired/es-theme-tabs/main/Update.Tabs.Theme.sh
#   2. Copy it to the device's shared folder (\\KNULLI\share on Windows),
#      folder roms/tools/ — on the device it is /userdata/roms/tools/.
#   3. On the device: Start > Game Settings > Update Gamelists, so the
#      "Update Tabs Theme" entry shows up in Tools.
#   4. Open Tools > Update Tabs Theme and wait. It checks the latest
#      Tabs theme release on GitHub and, when there is a newer version,
#      downloads it and installs it — replacing the installed theme,
#      when there is one. Then it does the same for CoverSwap in Tools:
#      it installs CoverSwap when it is missing, updates it when there
#      is a newer version, or moves it to Tools when its launcher is
#      still in Ports. At the end it shows the result for both, for a
#      few seconds, and closes BY ITSELF — it never waits for a
#      keypress, because a handheld has no keyboard. When something
#      was installed or updated, it then restarts EmulationStation
#      BY ITSELF a few seconds later, so the new theme loads and
#      CoverSwap shows up in Tools — there is nothing else to do.
#      When everything is already on the latest version, it does not
#      restart.
#      This tool lives in Tools: run it again any time a new version
#      comes out.
#
# What it does:
#   - finds the installed Tabs theme in /userdata/themes/; when there
#     is none (the folder was deleted, or it is broken — no valid
#     theme.xml on top), it installs the latest release from scratch
#     into /userdata/themes/es-theme-tabs instead of stopping
#   - reads its VERSION file (a theme from before versioning counts
#     as 0.0.0)
#   - checks the latest release on the normal GitHub web page
#     (github.com/.../releases/latest, which redirects to
#     /releases/tag/vX.Y.Z) — the GitHub API is NOT used, because it
#     can answer 403 when its unauthenticated limit (60/hour per IP)
#     is spent
#   - when there is a newer version, downloads the release tarball,
#     checks that it really is a Tabs theme of that version, and only
#     then swaps the folders by RENAME only: the old folder is moved
#     aside to a staging folder outside /userdata/themes/, and the
#     new one is moved in (on a fresh install there is no old folder
#     to move aside: the new one just goes in). A rename never
#     deletes contents, so it
#     works even while EmulationStation keeps files open — and it
#     has to: EmulationStation keeps one controle.webp open per _inc
#     folder while the Tabs theme is loaded, and /userdata is a FUSE
#     filesystem (fuseblk) where open files cannot be deleted, so
#     rm -rf of the live theme ALWAYS fails on every _inc folder
#     (the 1.0.3 and 1.0.4 updates both broke this way: the new theme
#     ended up nested inside the old one). After the move, theme.xml
#     and the new VERSION must be in place, or the update is reported
#     as failed and the old theme is put back — "updated" is never
#     printed without that check. The staging folder is deleted
#     best-effort at the start of the next run, after EmulationStation
#     restarts with the new theme and releases the old files; it is
#     NOT a backup. There is NO backup of the theme on the device:
#     the theme can always be downloaded again from GitHub. (A backup
#     inside the themes folder would become a second theme that
#     EmulationStation could load instead of the new one.)
#   - after a successful update it also updates itself: the new
#     Update.Tabs.Theme.sh from the release replaces this tool, in
#     the folder it runs from (via a temp file and an atomic rename,
#     never copied over the running script). From 1.0.3 on it updates
#     itself, so no manual copy is needed for newer versions.
#   - after the theme, it installs or updates CoverSwap in Tools: it
#     reads the installed CoverSwap version (system/coverswap/
#     coverswap.py), checks the latest CoverSwap release on GitHub
#     (same web-redirect check, never the API), and when there is a
#     newer version — or when CoverSwap is not in Tools yet — it
#     downloads the release, checks it, and installs it in Tools
#     (app, launcher, images, gamelist entry), then removes the old
#     CoverSwap traces from Ports. Key files, config, cache, frames
#     and originals are never touched, and the iiDB key is not handled
#     here (the user adds it later inside the CoverSwap app). The two
#     steps are independent: a failure in one never stops the other,
#     and the result reports each one separately.
#   - after installing or updating, it restarts EmulationStation by
#     itself (see below), so the new theme loads and CoverSwap shows
#     up in Tools. It only restarts when something was actually
#     installed or updated.
#   - on every run it deletes the saved RetroAchievements profile
#     picture (EmulationStation downloads it once and keeps it
#     forever, so a picture changed on the site never shows up in
#     the theme) and installs a small script that deletes it again
#     every time EmulationStation exits, so the theme always
#     downloads the current picture on the next start.
#   - on every run it deletes any stray <folder>.bak left inside
#     /userdata/themes/, so a leftover backup can never be loaded
#     as a theme again
#   - on every run it also removes its old traces from Ports, when it
#     runs from Tools: the <game> entry in roms/ports/gamelist.xml
#     and any old copy of the script in roms/ports/
#   - on its first run it also adds itself to the gamelist of the
#     system it runs in (roms/tools/gamelist.xml when run from
#     Tools), with a backup, so it shows up as "Update Tabs Theme"
#   - on every run it also fixes its own gamelist entry when it is
#     already there: the name back to "Update Tabs Theme" (an entry
#     created by EmulationStation itself from the file name shows up
#     as "Update.Tabs.Theme") and the cover and logo, installed from
#     the theme's tools/images/ — with a backup, and without
#     duplicating the entry or touching anything else in it
#   - logs everything to /userdata/system/tema-tabs-update.log
# After an update or an install, it restarts EmulationStation by
# itself, a few seconds after the result screen — so the new theme
# loads and CoverSwap shows up in Tools without the user having to
# restart it by hand. It only restarts when something was actually
# installed or updated: when everything is already on the latest
# version, it does not restart. The restart is scheduled as the very
# last thing the tool does (after the result screen and after updating
# itself), because this tool runs from inside EmulationStation and
# restarting it earlier would kill the tool itself.
#
# NOTE on the executable bit: files copied to the device over the
# network share arrive without the executable bit (Batocera's Samba
# share creates files as 0600), and EmulationStation needs it to
# launch a .sh tool (see the Batocera wiki, systems:ports — "Don't
# forget to mark them as executable!"). If the "Update Tabs Theme"
# entry does not start, set the bit once over SSH:
#   chmod +x /userdata/roms/tools/Update.Tabs.Theme.sh
#
# NOTE on the download: it is done without any login, so this repository must be public — make it public in the repository settings before the first run.
#
# For testing only: TABS_USERDATA overrides /userdata,
# TABS_RELEASE_URL overrides the release page, TABS_TARBALL_BASE
# overrides the tarball download address, TABS_NO_WAIT=1 skips
# the result screen at the end (so automated tests do not wait),
# and TABS_NO_RESTART=1 skips the EmulationStation restart at the
# end (the decision is still written to the log).

USERDATA="${TABS_USERDATA:-/userdata}"
RELEASE_URL="${TABS_RELEASE_URL:-https://github.com/NunoWired/es-theme-tabs/releases/latest}"
TARBALL_BASE="${TABS_TARBALL_BASE:-https://codeload.github.com/NunoWired/es-theme-tabs/tar.gz/refs/tags}"

TMPDIR_ROOT="${TMPDIR:-/tmp}"
# The folder this tool runs from (Tools, or the old Ports home). The
# gamelist entry and the self-update both use it, so the tool works
# wherever it lives — never a fixed folder.
case "$0" in
    */*) SELF_DIR=${0%/*} ;;
    *) SELF_DIR="$PWD" ;;
esac
SELF_DIR=$(cd "$SELF_DIR" 2>/dev/null && pwd) || SELF_DIR="$PWD"
# The old home of this tool (before 1.0.3): only used to clean up its
# old traces there.
PORTS_DIR="$USERDATA/roms/ports"
THEMES_DIR="$USERDATA/themes"

# Holding area for leftover theme folders (an old theme moved aside
# by a swap, a failed-install leftover, a stray .bak copy, a temp
# folder from a failed download). They are MOVED here, never
# deleted: /userdata is a FUSE filesystem (fuseblk) and removing a
# whole theme (thousands of files) in one go saturates its I/O and
# freezes the whole device — that is what happened on the 1.0.15
# update attempt, when the Port hung right after "Theme found"
# while the cleanup tried to rm -rf the old 1.0.8 theme left in
# staging. A rename is instant and never deletes contents, so
# moving is always safe. A folder here is never loaded as a theme
# (it lives outside the themes folder) and can be deleted later by
# hand (for example from a computer over Samba), or left there.
ARQUIVO_DIR="$USERDATA/.tabs-archive"

# Full log of this run (everything the updater prints).
LOG="$USERDATA/system/tema-tabs-update.log"

# Files used to pass the result from the updater (which runs in a
# pipeline, so it cannot set variables for the code after it) to the
# part that shows the final screen.
_STATUS_FILE="$TMPDIR_ROOT/tabs-update-status.$$"
_SUMMARY_FILE="$TMPDIR_ROOT/tabs-update-summary.$$"
# Written by main() when a new theme version was installed (new version
# on the first line, path of the new tool script on the second), so the
# part after the pipeline can update this tool itself.
_UPDATE_FILE="$TMPDIR_ROOT/tabs-update-port.$$"

# CoverSwap (second step, after the theme): same web-redirect check
# as the theme, never the GitHub API. The app lives in
# /userdata/system/coverswap/ either way; the launcher, images and
# gamelist entry live in roms/tools/ (the old Ports traces are
# removed after a successful install in Tools).
CS_RELEASE_URL="${TABS_COVERSWAP_RELEASE_URL:-https://github.com/NunoWired/CoverSwap/releases/latest}"
CS_TARBALL_BASE="${TABS_COVERSWAP_TARBALL_BASE:-https://codeload.github.com/NunoWired/CoverSwap/tar.gz/refs/tags}"
CS_APP_DIR="$USERDATA/system/coverswap"
CS_APP="$CS_APP_DIR/coverswap.py"
CS_TOOLS_DIR="$USERDATA/roms/tools"

# One-line result of each step, written by the step itself (each step
# runs in its own subshell, so it cannot set variables for main()).
# main() reads them and builds the combined final result.
_TEMA_SUMMARY_FILE="$TMPDIR_ROOT/tabs-theme-summary.$$"
_CS_SUMMARY_FILE="$TMPDIR_ROOT/tabs-coverswap-summary.$$"
# Written by a step when it installed, updated or moved something, so
# main() knows EmulationStation must restart (see agendar_reinicio_es).
_TEMA_MUDOU_FILE="$TMPDIR_ROOT/tabs-theme-changed.$$"
_CS_MUDOU_FILE="$TMPDIR_ROOT/tabs-coverswap-changed.$$"
# Written by main() with 1 when something changed (restart wanted)
# or 0 when nothing changed, so the part after the pipeline can
# schedule the restart at the very end.
_REINICIAR_FILE="$TMPDIR_ROOT/tabs-restart.$$"

# dialog needs TERM; EmulationStation may launch tools without it.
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


# Check the latest release on the GitHub web page. $1 is the release
# page URL (default: the Tabs theme page — the CoverSwap step passes
# its own page). Prints one of:
#   TAG <tag>      a release exists, e.g. TAG v1.2.0
#   NORELEASES     the releases page answers 404: no releases yet
#   NONET          no network (or the page could not be reached)
#   BAD            GitHub answered, but not with a release redirect
#   NOTESTED       no curl, wget or python3 to check with
# The tag comes from the redirect Location of
# github.com/.../releases/latest, which points to /releases/tag/vX.Y.Z.
check_latest() {
    _url="${1:-$RELEASE_URL}"
    _cabecalhos=""
    if command -v curl >/dev/null 2>&1; then
        _cabecalhos=$(curl -sI --max-time 15 "$_url" 2>/dev/null) || _cabecalhos=""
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
        _cabecalhos=$(wget -S --spider -O /dev/null "$_url" 2>&1) || true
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
        _final=$(python3 - "$_url" <<'PYEOF' 2>/dev/null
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


# Move a leftover folder aside to the holding area (see
# ARQUIVO_DIR) instead of deleting it. Never use rm -rf on a folder
# that can hold a whole theme: on this device /userdata is a FUSE
# filesystem (fuseblk) and deleting thousands of files in one go
# saturates its I/O, freezing the whole device (the 1.0.15 update
# attempt hung right after "Theme found" while the cleanup tried to
# rm -rf the old 1.0.8 theme left in staging). A rename is instant
# and never deletes contents, so moving is always safe. The folder
# is NOT deleted automatically — it stays in the holding area, is
# never loaded as a theme, and can be deleted later by hand.
# Best-effort: failing to move never fails the update; the folder is
# simply left where it was, for the next run to retry.
mover_para_arquivo() {
    _orig="$1"
    [ -d "$_orig" ] || return 0
    mkdir -p "$ARQUIVO_DIR" 2>/dev/null || return 1
    _base=$(basename "$_orig")
    _dest="$ARQUIVO_DIR/$_base"
    if [ -e "$_dest" ]; then
        _dest="$ARQUIVO_DIR/$_base.$$"
    fi
    if mv "$_orig" "$_dest" 2>/dev/null; then
        echo "Moved $_orig aside to $_dest (not deleted: removing a whole theme at once can freeze the device; delete it later by hand if you want the space back)."
        return 0
    fi
    return 1
}


# Move any stray <folder>.bak out of the themes folder, into the
# holding area (see mover_para_arquivo). A backup inside
# /userdata/themes/ is a second theme for EmulationStation, which
# may load it instead of the new one (that is why the 1.0.0 updates
# did not show up until the .bak was moved out by hand). There is no
# backup of the theme anywhere else: the theme can always be
# downloaded again from GitHub. The folder that was just found as
# the installed theme is never moved. Runs on every run, even when
# there is no update. The .bak is moved, not deleted: it can hold a
# whole theme, and deleting a whole theme at once can freeze the
# device (see mover_para_arquivo).
limpar_backups_perdidos() {
    for _b in "$THEMES_DIR"/*.bak; do
        [ -d "$_b" ] || continue
        case "$_b" in "$THEME_DIR") continue ;; esac
        if ! mover_para_arquivo "$_b"; then
            echo "WARNING: could not move stray backup $_b out of $THEMES_DIR; it was left where it was."
        fi
    done
}


# Move staging folders left by previous runs out of the way (see
# step 10): after a swap, the old theme sits in
# /userdata/system/.tabs-old.<pid> until EmulationStation restarts
# with the new theme and releases its files. A failed install also
# leaves a .tabs-bad.<pid> folder (the new theme moved aside). The
# folders are MOVED to the holding area, never deleted: they can
# hold a whole theme, and deleting a whole theme at once with rm -rf
# freezes the device (/userdata is a FUSE filesystem — the 1.0.15
# update attempt hung right after "Theme found" while this cleanup
# tried to rm -rf the old 1.0.8 theme left in staging). Best-effort
# only: failing to move here is never fatal, the update goes on, and
# a leftover staging folder is never loaded as a theme (it lives
# outside the themes folder). Runs on every run, even when there is
# no update.
limpar_staging_antigo() {
    for _s in "$USERDATA"/system/.tabs-old.* "$USERDATA"/system/.tabs-bad.*; do
        [ -d "$_s" ] || continue
        if ! mover_para_arquivo "$_s"; then
            echo "NOTE: could not move staging folder $_s out of the way yet; it will be retried on the next run."
        fi
    done
}


# Remove the <game> entry whose <path> is $2 from the gamelist $1
# (with a backup), keeping every other game. $3 is the display name
# for the log, $4 a note appended to the success line. Best-effort:
# warnings only, never fatal.
remover_entrada_gamelist() {
    _gl_rem="$1"
    _marcador_rem="$2"
    _nome_rem="$3"
    _nota_rem="$4"
    if [ -f "$_gl_rem" ] && grep -q "<path>$_marcador_rem</path>" "$_gl_rem" 2>/dev/null; then
        if ! cp "$_gl_rem" "$_gl_rem.bak" 2>/dev/null; then
            echo "WARNING: could not back up $_gl_rem; the old Ports entry was left as it was."
        else
            _tmp_rem="$_gl_rem.tmp.$$"
            _marcador_rx=$(printf '%s' "$_marcador_rem" | sed 's/\./\\./g')
            if awk -v marcador="$_marcador_rx" '
                /<game>/ { dentro=1; bloco=""; }
                dentro {
                    bloco = bloco $0 "\n"
                    if (/<\/game>/) {
                        dentro=0
                        if (bloco !~ marcador) printf "%s", bloco
                    }
                    next
                }
                { print }
            ' "$_gl_rem" > "$_tmp_rem" && mv "$_tmp_rem" "$_gl_rem"; then
                echo "Removed the old $_nome_rem entry from $_gl_rem $_nota_rem."
            else
                rm -f "$_tmp_rem"
                echo "WARNING: could not remove the old entry from $_gl_rem."
            fi
        fi
    fi
}


# The tool used to live in roms/ports/. When it now runs from
# somewhere else (roms/tools/), remove its old traces from Ports on
# every run: the <game> entry in roms/ports/gamelist.xml and any old
# copy of the script left in roms/ports/. The script that is running
# is never deleted (the folders are compared first). When the tool
# still runs from Ports itself, nothing is migrated — its entry there
# is the live one.
migrar_de_ports() {
    [ "$SELF_DIR" = "$PORTS_DIR" ] && return 0
    remover_entrada_gamelist "$PORTS_DIR/gamelist.xml" './Update.Tabs.Theme.sh' 'Update Tabs Theme' '(the tool lives in Tools now)'
    _copia_antiga="$PORTS_DIR/Update.Tabs.Theme.sh"
    if [ -f "$_copia_antiga" ]; then
        if rm -f "$_copia_antiga"; then
            echo "Removed the old copy of the tool in $_copia_antiga (the tool lives in Tools now)."
        else
            echo "WARNING: could not remove the old copy in $_copia_antiga."
        fi
    fi
}


# The <game> block for this tool, merged into the gamelist of the
# system it runs in (see merge_gamelist).
game_block() {
    cat <<'XMLEOF'
	<game>
		<path>./Update.Tabs.Theme.sh</path>
		<name>Update Tabs Theme</name>
		<desc>Installs or updates the Tabs theme and CoverSwap (in Tools) to the latest releases on GitHub. EmulationStation restarts by itself after installing or updating, so the new theme loads and CoverSwap shows up in Tools.</desc>
		<image>./images/Update-Tabs-Theme-thumb.png</image>
		<thumbnail>./images/Update-Tabs-Theme-thumb.png</thumbnail>
		<marquee>./images/Update-Tabs-Theme-marquee.png</marquee>
		<developer>NunoWired</developer>
		<genre>Tool</genre>
		<players>1</players>
	</game>
XMLEOF
}


# Fix the <game> entry for a tool that is already in a gamelist ($1):
# its <name> must be the display name ($4) and its image tags must be
# the ones in the canonical <game> block (printed by the function in
# $3) — an entry created by EmulationStation itself from the file
# name shows up as "Update.Tabs.Theme" (with dots), and an entry from
# before the tool had a cover has no image tags at all. The entry is
# never duplicated and nothing else in it is touched; the gamelist is
# only rewritten (with a backup first) when something actually
# changed. Best-effort: a warning, and the gamelist is left as it
# was, when the fix cannot be applied. Sets _GAMELIST_CORRIGIDO=1
# when the entry was changed, so the caller knows EmulationStation
# must restart to show it.
corrigir_entrada_gamelist() {
    _gl_fix="$1"
    _marcador_fix="$2"
    _bloco_fn_fix="$3"
    _nome_fix="$4"
    _bloco_fix=$(mktemp "$TMPDIR_ROOT/tabs-bloco.XXXXXX" 2>/dev/null || echo "$TMPDIR_ROOT/tabs-bloco.$$")
    if ! "$_bloco_fn_fix" > "$_bloco_fix" 2>/dev/null; then
        echo "WARNING: could not read the gamelist entry for $_nome_fix; $_gl_fix left unchanged."
        rm -f "$_bloco_fix"
        return 0
    fi
    # Canonical tag texts (without indentation: the fix keeps the
    # indentation the entry already has, so a correct entry is left
    # byte for byte alone).
    _nome_tag=$(sed -n 's/^[[:space:]]*\(<name>[^<]*<\/name>\).*/\1/p' "$_bloco_fix" | head -n 1)
    _img_tag=$(sed -n 's/^[[:space:]]*\(<image>[^<]*<\/image>\).*/\1/p' "$_bloco_fix" | head -n 1)
    _thumb_tag=$(sed -n 's/^[[:space:]]*\(<thumbnail>[^<]*<\/thumbnail>\).*/\1/p' "$_bloco_fix" | head -n 1)
    _marq_tag=$(sed -n 's/^[[:space:]]*\(<marquee>[^<]*<\/marquee>\).*/\1/p' "$_bloco_fix" | head -n 1)
    rm -f "$_bloco_fix"
    [ -n "$_nome_tag" ] || {
        echo "WARNING: the gamelist entry for $_nome_fix has no <name>; $_gl_fix left unchanged."
        return 0
    }
    _novo_fix=$(mktemp "$TMPDIR_ROOT/tabs-gamelist-fix.XXXXXX" 2>/dev/null || echo "$TMPDIR_ROOT/tabs-gamelist-fix.$$")
    if ! awk -v marcador="$_marcador_fix" -v nome="$_nome_tag" -v img="$_img_tag" -v thumb="$_thumb_tag" -v marquee="$_marq_tag" '
        function ident(s) { match(s, /^[[:space:]]*/); return substr(s, 1, RLENGTH) }
        /^[[:space:]]*<game>[[:space:]]*$/ { em_jogo=1; n=0; alvo=0; tem_nome=0; tem_img=0; tem_thumb=0; tem_marq=0 }
        em_jogo {
            buf[++n]=$0
            if (index($0, "<path>" marcador "</path>") > 0) alvo=1
            if (index($0, "<name>") > 0) tem_nome=1
            if (index($0, "<image>") > 0) tem_img=1
            if (index($0, "<thumbnail>") > 0) tem_thumb=1
            if (index($0, "<marquee>") > 0) tem_marq=1
            if ($0 ~ /^[[:space:]]*<\/game>[[:space:]]*$/) {
                for (i=1; i<=n; i++) {
                    linha=buf[i]
                    if (alvo) {
                        if (index(linha, "<name>") > 0) linha=ident(linha) nome
                        else if (img != "" && index(linha, "<image>") > 0) linha=ident(linha) img
                        else if (thumb != "" && index(linha, "<thumbnail>") > 0) linha=ident(linha) thumb
                        else if (marquee != "" && index(linha, "<marquee>") > 0) linha=ident(linha) marquee
                    }
                    print linha
                    if (alvo && (index(buf[i], "<name>") > 0 || (!tem_nome && index(buf[i], "<path>") > 0))) {
                        ind=ident(buf[i])
                        if (!tem_nome && index(buf[i], "<path>") > 0) print ind nome
                        if (img != "" && !tem_img) print ind img
                        if (thumb != "" && !tem_thumb) print ind thumb
                        if (marquee != "" && !tem_marq) print ind marquee
                    }
                }
                em_jogo=0
            }
            next
        }
        { print }
        END { if (em_jogo) { for (i=1; i<=n; i++) print buf[i] } }
    ' "$_gl_fix" > "$_novo_fix"; then
        echo "WARNING: could not check the entry for $_nome_fix in $_gl_fix; the gamelist was left unchanged."
        rm -f "$_novo_fix"
        return 0
    fi
    if cmp -s "$_novo_fix" "$_gl_fix"; then
        echo "$_nome_fix entry in $_gl_fix is already correct."
        rm -f "$_novo_fix"
        return 0
    fi
    if ! cp "$_gl_fix" "$_gl_fix.bak"; then
        echo "WARNING: could not back up $_gl_fix; the entry was left unchanged."
        rm -f "$_novo_fix"
        return 0
    fi
    if mv "$_novo_fix" "$_gl_fix"; then
        echo "Fixed the $_nome_fix entry in $_gl_fix (backup: gamelist.xml.bak)."
        _GAMELIST_CORRIGIDO=1
    else
        echo "WARNING: could not write the fixed entry to $_gl_fix; the gamelist was left unchanged."
        rm -f "$_novo_fix"
    fi
}


# Merge a <game> block (printed by the function named in $1) into a
# gamelist ($2): copy a fresh gamelist when there is none, merge the
# block when there is one (with a backup, and never duplicating the
# entry whose <path> is $3). $4 is the display name for the log. If
# the entry is already there, its name and image tags are fixed when
# they differ from the block (see corrigir_entrada_gamelist); if the
# merge fails, the gamelist is left as it was (apart from its
# backup). Best-effort: warnings only — the caller checks afterwards
# whether the entry is really there.
merge_game_block() {
    _bloco_fn="$1"
    _gl="$2"
    _marcador="$3"
    _nome="$4"
    if [ ! -f "$_gl" ]; then
        {
            printf '%s\n' '<?xml version="1.0"?>' '<gameList>'
            "$_bloco_fn"
            printf '%s\n' '</gameList>'
        } > "$_gl" && echo "Installed: $_gl"
        return 0
    fi
    if grep -q "<path>$_marcador</path>" "$_gl"; then
        echo "$_nome is already in $_gl — checking its name and images."
        corrigir_entrada_gamelist "$_gl" "$_marcador" "$_bloco_fn" "$_nome"
        return 0
    fi
    if ! cp "$_gl" "$_gl.bak"; then
        echo "WARNING: could not back up $_gl; gamelist left unchanged."
        return 0
    fi
    echo "Backup: $_gl -> $_gl.bak"
    _bloco=$(mktemp "$TMPDIR_ROOT/tabs-gamelist.XXXXXX" 2>/dev/null || echo "$TMPDIR_ROOT/tabs-gamelist.$$")
    "$_bloco_fn" > "$_bloco"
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
    if grep -q "<path>$_marcador</path>" "$_gl"; then
        echo "Merged $_nome into $_gl (backup: gamelist.xml.bak)."
    else
        cp "$_gl.bak" "$_gl"
        echo "WARNING: could not merge into $_gl (no </gameList> found)."
        echo "Nothing was changed. Please merge the <game> block into"
        echo "$_gl by hand."
    fi
}


# Add this tool to the gamelist of the system it runs in
# (roms/tools/gamelist.xml when run from Tools) on the first run
# (never replacing the whole file): copy a fresh gamelist when there
# is none, merge the <game> block when there is one (with a backup).
# If the entry is already there, its name and image tags are fixed
# when they differ from the block (see merge_game_block).
merge_gamelist() {
    merge_game_block game_block "$SELF_DIR/gamelist.xml" './Update.Tabs.Theme.sh' 'Update Tabs Theme'
}


# Install this tool's cover and logo in the system it runs in
# (roms/tools/images/ when run from Tools). The images ship inside
# the installed theme (tools/images/), so they are there after the
# theme step installed the new theme, or when the installed theme is
# already the latest one. The square cover is installed too, for
# later use, even though the gamelist entry points at the
# rectangular one. When the installed theme does not have the images
# yet (an older theme version), the old ones are kept. Best-effort:
# warnings only — the update never fails because of the images.
# Sets _IMAGENS_PORT=1 when at least one image was installed, so the
# caller knows EmulationStation must restart to show them.
instalar_imagens_port() {
    [ -n "$THEME_DIR" ] || {
        echo "WARNING: no theme folder known; the tool cover and logo were not installed."
        return 0
    }
    _origem_img="$THEME_DIR/tools/images"
    _destino_img="$SELF_DIR/images"
    mkdir -p "$_destino_img" 2>/dev/null || {
        echo "WARNING: could not create $_destino_img; the tool cover and logo were not installed."
        return 0
    }
    for _img in Update-Tabs-Theme-thumb.png Update-Tabs-Theme-thumb-quadrado.png Update-Tabs-Theme-marquee.png; do
        if [ -f "$_origem_img/$_img" ]; then
            if cp "$_origem_img/$_img" "$_destino_img/$_img" 2>/dev/null; then
                echo "Installed $_img in $_destino_img."
                _IMAGENS_PORT=1
            else
                echo "WARNING: could not install $_img in $_destino_img."
            fi
        else
            echo "WARNING: $_img is not in the installed theme; the old one was kept."
        fi
    done
}


# Save the final summary and the exit status, so the part after the
# pipeline can show the result on screen.
guardar_resultado() {
    printf '%s' "$2" > "$_SUMMARY_FILE" 2>/dev/null
    printf '%s' "$1" > "$_STATUS_FILE" 2>/dev/null
}


# Build the final summary text (success or failure) and save it.
# $3 (failure only) replaces the default note that the installed
# theme was not changed: it is used when the theme on the device may
# no longer be the old one (a swap that failed halfway, or an old
# theme that was put back), so that note would not be true.
resumo_final() {
    if [ "$1" -eq 0 ]; then
        _resumo="$2

This window closes by itself in a few seconds.
Full log: $LOG"
    else
        if [ -n "$3" ]; then
            _nota="$3"
        else
            _nota="The installed theme was NOT changed, so you can run
Update Tabs Theme again."
        fi
        _resumo="Tabs theme update FAILED.

$2

$_nota

This window closes by itself in a few seconds.
Full log: $LOG"
    fi
    guardar_resultado "$1" "$_resumo"
}


# Print an error, save the final summary, and stop the update.
# The result screen is shown by the part after the pipeline.
# $2 (optional) replaces the default note in the summary, for
# failures where the theme on the device may no longer be the old
# one (a swap that failed halfway, or an old theme put back).
erro_sair() {
    echo ""
    echo "ERROR: $1"
    resumo_final 1 "$1" "$2"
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
            dialog --timeout 10 --title "Update Tabs Theme" --msgbox "$_texto" 19 66 < "$CONSOLA" > "$CONSOLA" 2>&1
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


# After a successful theme update, replace this tool with the new
# Update.Tabs.Theme.sh that came in the release tarball, in the folder
# it runs from (Tools, or wherever it lives). This runs AFTER the
# result screen, at the very end: the shell reads this file as it
# runs, so the new file is first written to a temp file and then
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
    _destino_port="$SELF_DIR/Update.Tabs.Theme.sh"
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


# Restart EmulationStation after installing or updating, so the new
# theme loads and CoverSwap shows up in Tools without the user having
# to restart it by hand. $1 is 1 when something changed (restart
# wanted), 0 when nothing changed.
#
# This MUST run as the very last thing the tool does — after the
# result screen and after the port self-update. The tool runs from
# inside EmulationStation, so restarting it while the tool is still
# running would kill the tool itself. Instead it schedules the
# restart a few seconds in the future with a detached job, then the
# tool exits and EmulationStation returns to the menu — and a few
# seconds later it restarts by itself.
#
# How it restarts:
#   - when available, Batocera's own helper:
#     batocera-es-swissknife --restart
#   - fallback (the helper may not exist on Knulli): stop
#     EmulationStation and let its launcher start it again — SIGTERM
#     first, SIGKILL only if it is still there after a few seconds.
# The detached job also writes one line to the log saying which way
# it restarted, so a restart that never happens can be diagnosed.
# For testing only: TABS_NO_RESTART=1 skips the restart (the
# decision is still written to the log).
agendar_reinicio_es() {
    if [ "$1" != "1" ]; then
        echo "No EmulationStation restart needed (nothing was installed or updated)."
        echo "No EmulationStation restart needed (nothing was installed or updated)." >> "$LOG" 2>/dev/null || true
        return 0
    fi
    if [ -n "$TABS_NO_RESTART" ]; then
        echo "EmulationStation restart skipped (TABS_NO_RESTART is set)."
        echo "EmulationStation restart skipped (TABS_NO_RESTART is set)." >> "$LOG" 2>/dev/null || true
        return 0
    fi
    echo "Scheduling EmulationStation restart in a few seconds..."
    echo "Scheduling EmulationStation restart in a few seconds..." >> "$LOG" 2>/dev/null || true
    # The log path is baked into the job command (with '"$LOG"'): the
    # detached job does not inherit this tool's shell variables.
    _cmd_reinicio='sleep 3
if command -v batocera-es-swissknife >/dev/null 2>&1; then
    echo "EmulationStation restart: running batocera-es-swissknife --restart." >> '"$LOG"' 2>/dev/null || true
    batocera-es-swissknife --restart
else
    _pids=$(pidof emulationstation 2>/dev/null)
    if [ -n "$_pids" ]; then
        echo "EmulationStation restart: swissknife not found; stopping emulationstation (PID $_pids)." >> '"$LOG"' 2>/dev/null || true
        kill $_pids 2>/dev/null
        sleep 5
        _restantes=$(pidof emulationstation 2>/dev/null)
        [ -n "$_restantes" ] && kill -9 $_restantes 2>/dev/null
    else
        echo "EmulationStation restart: swissknife not found and emulationstation is not running." >> '"$LOG"' 2>/dev/null || true
    fi
fi'
    # Detached from this tool (a new session when setsid exists), so
    # it survives the tool exiting and EmulationStation returning to
    # the menu. Its output goes nowhere: there is nothing to show.
    if command -v setsid >/dev/null 2>&1; then
        setsid sh -c "$_cmd_reinicio" >/dev/null 2>&1 < /dev/null &
    else
        sh -c "$_cmd_reinicio" >/dev/null 2>&1 < /dev/null &
    fi
}


# The <game> block for CoverSwap in Tools. The block is taken from
# the CoverSwap release's own gamelist when there is one (see
# passo_coverswap); this is only the fallback for a release without
# one — the same block the CoverSwap installer ships.
coverswap_game_block() {
    if [ -n "$CS_BLOCO_ARQ" ] && [ -f "$CS_BLOCO_ARQ" ]; then
        cat "$CS_BLOCO_ARQ"
    else
        cat <<'XMLEOF'
	<game>
		<path>./CoverSwap.sh</path>
		<name>CoverSwap</name>
		<desc>Troca as capas dos jogos pelas capas do iiDB (iisu.network), usando a sua chave do iiDB. As capas originais ficam guardadas e podem ser devolvidas com a opção Desfazer.</desc>
		<image>./images/CoverSwap-thumb.png</image>
		<thumbnail>./images/CoverSwap-thumb.png</thumbnail>
		<marquee>./images/CoverSwap-marquee.png</marquee>
		<developer>NunoWired</developer>
		<genre>Ferramenta</genre>
		<players>1</players>
	</game>
XMLEOF
    fi
}


# Read the installed CoverSwap version from its VERSAO line
# (VERSAO = '1.2.5'). Missing or unreadable counts as 0.0.0.
read_coverswap_version() {
    if [ -f "$CS_APP" ]; then
        _v=$(sed -n "s/^VERSAO *= *['\"]\([0-9.]*\)['\"].*/\1/p" "$CS_APP" 2>/dev/null | head -n 1)
        if [ -n "$_v" ] && parse_version "$_v" >/dev/null 2>&1; then
            printf '%s' "$_v"
            return 0
        fi
        echo "WARNING: $CS_APP has an unreadable version ('$_v'); treating it as 0.0.0."
    fi
    printf '0.0.0'
}


# Inside a step (which runs in its own subshell): print the error,
# save the one-line step result, and stop the step. The exit only
# ends the subshell, so the other step still runs and the final
# result reports each step separately. $2 (optional) is a note
# appended to the one-line result, for failures where the device
# state may no longer be the old one.
falha_tema() {
    echo ""
    echo "ERROR: $1"
    if [ -n "$2" ]; then
        printf 'FAILED: %s %s' "$1" "$2" > "$_TEMA_SUMMARY_FILE" 2>/dev/null
    else
        printf 'FAILED: %s' "$1" > "$_TEMA_SUMMARY_FILE" 2>/dev/null
    fi
    exit 1
}


falha_cs() {
    echo ""
    echo "ERROR: $1"
    if [ -n "$2" ]; then
        printf 'FAILED: %s %s' "$1" "$2" > "$_CS_SUMMARY_FILE" 2>/dev/null
    else
        printf 'FAILED: %s' "$1" > "$_CS_SUMMARY_FILE" 2>/dev/null
    fi
    exit 1
}


# Put back the CoverSwap files that passo_coverswap replaced, after
# a failed install. The launcher and images come from the temp backup
# in $CS_RESGUARDO (set by passo_coverswap); the app comes from its
# coverswap.py.bak, which passo_coverswap always creates first when
# there was an old app. Files that had no backup are removed, so the
# device ends up as it was before the install.
restaurar_coverswap() {
    if [ "$_tinha_app" -eq 1 ] && [ -f "$CS_APP.bak" ]; then
        cp "$CS_APP.bak" "$CS_APP" 2>/dev/null || true
    elif [ "$_tinha_app" -eq 0 ]; then
        rm -f "$CS_APP" 2>/dev/null || true
    fi
    if [ -f "$CS_RESGUARDO/CoverSwap.sh" ]; then
        cp "$CS_RESGUARDO/CoverSwap.sh" "$CS_TOOLS_DIR/CoverSwap.sh" 2>/dev/null || true
    else
        rm -f "$CS_TOOLS_DIR/CoverSwap.sh" 2>/dev/null || true
    fi
    for _f in CoverSwap-thumb.png CoverSwap-thumb-quadrado.png CoverSwap-marquee.png; do
        if [ -f "$CS_RESGUARDO/$_f" ]; then
            cp "$CS_RESGUARDO/$_f" "$CS_TOOLS_DIR/images/$_f" 2>/dev/null || true
        else
            rm -f "$CS_TOOLS_DIR/images/$_f" 2>/dev/null || true
        fi
    done
}


# After a successful CoverSwap install in Tools, remove its old
# traces from Ports: the <game> entry in roms/ports/gamelist.xml,
# the launcher and the images. Best-effort (warnings only): the
# install already succeeded, so a leftover in Ports is just an old
# entry, never a failure. The script that is running
# (Update.Tabs.Theme.sh) is never touched — only CoverSwap files.
limpar_ports_coverswap() {
    remover_entrada_gamelist "$PORTS_DIR/gamelist.xml" './CoverSwap.sh' 'CoverSwap' '(CoverSwap lives in Tools now)'
    for _f in "$PORTS_DIR/CoverSwap.sh" \
             "$PORTS_DIR/images/CoverSwap-thumb.png" \
             "$PORTS_DIR/images/CoverSwap-thumb-quadrado.png" \
             "$PORTS_DIR/images/CoverSwap-marquee.png"; do
        [ -f "$_f" ] || continue
        if rm -f "$_f"; then
            echo "Removed old CoverSwap file $_f (CoverSwap lives in Tools now)."
        else
            echo "WARNING: could not remove $_f."
        fi
    done
}


# RetroAchievements profile picture: the theme shows it with a
# <webimage> from https://media.retroachievements.org/UserPic/<user>.png,
# and EmulationStation downloads it once and keeps the saved copy
# forever, so a picture changed on the site never shows up in the
# theme. The saved copy lives under the ES tmp folder, one folder
# per host:
#   <ES>/tmp/media.retroachievements.org/UserPic/<user>.png
# Deleting that folder makes the theme download the current picture
# on the next start (ES recreates the folder when it downloads
# again), and touches nothing else in tmp/.

# Delete the saved RetroAchievements profile picture (if any).
# Best-effort only: never fails the run.
apagar_foto_ra() {
    [ -n "$USERDATA" ] || return 0
    _foto_ra_dir="$USERDATA/system/configs/emulationstation/tmp/media.retroachievements.org/UserPic"
    if [ -e "$_foto_ra_dir" ]; then
        if rm -rf "$_foto_ra_dir" 2>/dev/null; then
            echo "RetroAchievements profile picture: saved copy deleted; the theme will download the current one on the next start."
        else
            echo "WARNING: could not delete the saved RetroAchievements profile picture ($_foto_ra_dir)."
        fi
    else
        echo "RetroAchievements profile picture: no saved copy found."
    fi
}


# Install the cleanup script that deletes the saved RetroAchievements
# profile picture every time EmulationStation exits, so the theme
# always downloads the current picture on the next start.
# EmulationStation runs the scripts in .../scripts/<event>/ when it
# exits: quit (a normal exit, including restarting from the menu),
# reboot and shutdown. The same script is written to all three
# (same content), made executable, and verified. Best-effort only:
# a failure here only logs a warning and never fails the run.
instalar_limpeza_foto_ra() {
    [ -n "$USERDATA" ] || return 0
    _foto_ra_dir="$USERDATA/system/configs/emulationstation/tmp/media.retroachievements.org/UserPic"
    _scripts_dir="$USERDATA/system/configs/emulationstation/scripts"
    _tmp_script="$TMPDIR_ROOT/tabs-foto-ra-script.$$"
    cat > "$_tmp_script" <<EOF || return 0
#!/bin/sh
# Tabs theme: delete the saved RetroAchievements profile picture.
# EmulationStation downloads the picture once and keeps the saved
# copy forever, so a picture changed on the RetroAchievements site
# never shows up in the theme. Deleting the saved copy makes the
# theme download the current picture on the next start.
# Installed by Update Tabs Theme; runs when EmulationStation exits.
rm -rf "$_foto_ra_dir"
EOF
    [ -s "$_tmp_script" ] || { rm -f "$_tmp_script"; return 0; }
    for _evento in quit reboot shutdown; do
        _dest="$_scripts_dir/$_evento/apagar-foto-retroachievements.sh"
        if mkdir -p "$_scripts_dir/$_evento" 2>/dev/null \
           && cp "$_tmp_script" "$_dest" 2>/dev/null \
           && chmod +x "$_dest" 2>/dev/null \
           && cmp -s "$_tmp_script" "$_dest" \
           && [ -x "$_dest" ]; then
            echo "RetroAchievements cleanup script installed in $_evento (runs when EmulationStation exits)."
        else
            echo "WARNING: could not install the RetroAchievements cleanup script in $_evento."
        fi
    done
    rm -f "$_tmp_script"
}


main() {
    echo "Update Tabs Theme"
    echo "================="
    echo ""

    # 1. Are we on the device? Without /userdata, neither step can
    #    run, so this stops the whole tool (not just one step).
    if [ ! -d "$USERDATA" ]; then
        erro_sair "$USERDATA not found. This updater must run ON the device (Batocera / Knulli)."
    fi

    # 2. Do we have the tools? Without a way to download or unpack,
    #    neither step can run, so this stops the whole tool too.
    if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1 \
            && ! command -v python3 >/dev/null 2>&1; then
        erro_sair "no curl, wget or python3 found on this device. Cannot check for updates."
    fi
    if ! command -v tar >/dev/null 2>&1; then
        erro_sair "tar was not found on this device. Cannot unpack the theme."
    fi

    # 3. Theme step, then CoverSwap step. Each runs in its own
    #    subshell and saves a one-line result, so a failure in one
    #    step never stops the other — and the final result reports
    #    each step separately.
    ( passo_tema )
    TEMA_RC=$?
    TEMA_RESUMO=$(cat "$_TEMA_SUMMARY_FILE" 2>/dev/null)
    [ -n "$TEMA_RESUMO" ] || TEMA_RESUMO="did not run"
    ( passo_coverswap )
    CS_RC=$?
    CS_RESUMO=$(cat "$_CS_SUMMARY_FILE" 2>/dev/null)
    [ -n "$CS_RESUMO" ] || CS_RESUMO="did not run"

    # 4. RetroAchievements profile picture: install the cleanup
    #    script (it deletes the saved picture every time
    #    EmulationStation exits) and delete the saved copy now, so
    #    the next start downloads the current picture. This never
    #    forces a restart by itself (see step 5) and never fails
    #    the run: it only deletes the one UserPic folder.
    instalar_limpeza_foto_ra
    apagar_foto_ra

    # 5. Did anything change? EmulationStation only needs a restart
    #    when the theme or CoverSwap was installed, updated or moved.
    #    (Each step writes its marker file when it changes something.)
    _REINICIAR=0
    [ -f "$_TEMA_MUDOU_FILE" ] && _REINICIAR=1
    [ -f "$_CS_MUDOU_FILE" ] && _REINICIAR=1
    printf '%s' "$_REINICIAR" > "$_REINICIAR_FILE" 2>/dev/null || true

    # 6. Combined result (success only when both steps succeeded).
    if [ "$TEMA_RC" -eq 0 ] && [ "$CS_RC" -eq 0 ]; then
        _RC=0
        _TITULO="Update finished."
    else
        _RC=1
        _TITULO="Update finished with errors."
    fi
    if [ "$_REINICIAR" -eq 1 ]; then
        _PARA_REINICIO="EmulationStation will restart by itself in a few seconds,
so the new theme loads and CoverSwap shows up in Tools.

"
    else
        _PARA_REINICIO=""
    fi
    _RESUMO="$_TITULO

Tabs theme: $TEMA_RESUMO
CoverSwap: $CS_RESUMO

${_PARA_REINICIO}No backup was kept on the device: the theme
can always be downloaded again from GitHub.

This window closes by itself in a few seconds.
Full log: $LOG"
    guardar_resultado "$_RC" "$_RESUMO"
}


# Theme step: install or update the Tabs theme (steps 3-10 of the old
# main()). Runs in its own subshell (see main), so its failures only
# stop this step: it saves a one-line result and exits, and the
# CoverSwap step still runs.
passo_tema() {
    echo "Tabs theme"
    echo "----------"
    echo ""

    # 3. Find the installed Tabs theme. When there is none — the
    #    folder was deleted, or it exists but has no valid theme.xml
    #    on top (a broken install, like the 1.0.3/1.0.4 nesting) —
    #    install from scratch into the default folder instead of
    #    stopping: this tool is the installer too, not only the
    #    updater.
    THEME_DIR=$(find_theme_dir) || THEME_DIR=""
    INSTALAR=0
    if [ -z "$THEME_DIR" ]; then
        THEME_DIR="$THEMES_DIR/es-theme-tabs"
        INSTALAR=1
        if [ -d "$THEME_DIR" ]; then
            echo "Theme folder $THEME_DIR exists, but it has no valid theme.xml on top (broken install). It will be moved aside and replaced."
        else
            echo "Tabs theme is not installed. Installing it into $THEME_DIR."
        fi
    else
        echo "Theme found: $THEME_DIR"
    fi

    # 3b. Move any stray backup out of the themes folder (see above).
    limpar_backups_perdidos

    # 3c. Move staging folders left by previous runs out of the way
    # (see above). They are moved, never deleted.
    limpar_staging_antigo

    # 4. Remove the old Ports traces when this tool runs from Tools.
    migrar_de_ports

    # 5. Add this tool to the gamelist of the system it runs in.
    merge_gamelist

    # 6. Installed version.
    INSTALLED=$(read_installed_version "$THEME_DIR")
    echo "Installed version: $INSTALLED"

    # 7. Latest release on GitHub.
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
            falha_tema "there are no Tabs theme releases on GitHub yet. There is nothing to update to."
            ;;
        NONET)
            falha_tema "no network connection (could not reach $RELEASE_URL). Check the Wi-Fi and run Update Tabs Theme again."
            ;;
        BAD)
            falha_tema "GitHub gave an unexpected answer for $RELEASE_URL. Check that the repository is public, then run Update Tabs Theme again."
            ;;
        *)
            falha_tema "could not check for updates (no curl, wget or python3 to check with)."
            ;;
    esac
    _nova=$(parse_version "$_tag") || falha_tema "the latest release tag ('$_tag') is not a version number. Nothing was changed."
    NOVA_VERSAO=$(printf '%s' "$_nova" | tr ' ' '.')
    _cmp=$(ver_cmp "$NOVA_VERSAO" "$INSTALLED")
    if [ "$_cmp" -le 0 ]; then
        echo "Tabs theme is already on the latest version ($INSTALLED)."
        # The entry fix in step 5 and the images below may still be
        # new: the theme was already latest, but this tool's own entry
        # and images only change when this code runs (the run that
        # installed the new theme used the old tool, which did not
        # have them yet).
        instalar_imagens_port
        if [ "$_GAMELIST_CORRIGIDO" = 1 ] || [ "$_IMAGENS_PORT" = 1 ]; then
            printf '1' > "$_TEMA_MUDOU_FILE" 2>/dev/null || true
        fi
        printf '%s' "already on the latest version ($INSTALLED)" > "$_TEMA_SUMMARY_FILE" 2>/dev/null
        exit 0
    fi
    if [ "$INSTALAR" -eq 1 ]; then
        echo "Installing the latest version: $NOVA_VERSAO."
    else
        echo "A new version is available: $NOVA_VERSAO (installed: $INSTALLED)."
    fi

    # 8. Download the release tarball to a temp folder (next to the
    #    themes, so the swap below stays on the same filesystem).
    THEMES_PARENT=$(dirname "$THEME_DIR")
    TMP=$(mktemp -d "$THEMES_PARENT/.tabs-update.XXXXXX" 2>/dev/null) || {
        TMP="$THEMES_PARENT/.tabs-update.$$"
        mkdir -p "$TMP" || falha_tema "could not create a temp folder ($TMP)."
    }
    TGZ="$TMP/theme.tar.gz"
    echo "Downloading version $NOVA_VERSAO..."
    if ! baixar "$TARBALL_BASE/$_tag" "$TGZ" || [ ! -s "$TGZ" ]; then
        rm -rf "$TMP"
        falha_tema "the download failed. Check the Wi-Fi and run Update Tabs Theme again."
    fi

    # 9. Check the download really is a Tabs theme of the new version.
    if ! tar -tzf "$TGZ" 2>/dev/null | grep -q 'theme.xml$'; then
        rm -rf "$TMP"
        falha_tema "the downloaded file is not a valid theme package (no theme.xml inside). Try again."
    fi
    echo "Download OK. Unpacking..."
    tar -xzf "$TGZ" -C "$TMP" || {
        mover_para_arquivo "$TMP" || true
        falha_tema "could not unpack the download. Try again."
    }
    SRC=""
    for _d in "$TMP"/*/; do
        if [ -f "${_d}theme.xml" ] && grep -q "theme name: *Tabs" "${_d}theme.xml" 2>/dev/null; then
            SRC="${_d%/}"
            break
        fi
    done
    if [ -z "$SRC" ]; then
        mover_para_arquivo "$TMP" || true
        falha_tema "could not find the Tabs theme in the download. Try again."
    fi
    if [ ! -f "$SRC/VERSION" ]; then
        mover_para_arquivo "$TMP" || true
        falha_tema "the downloaded theme has no VERSION file. Try again."
    fi
    _versao_pacote=$(head -n 1 "$SRC/VERSION" 2>/dev/null | tr -d '[:space:]')
    if [ "$(ver_cmp "$_versao_pacote" "$NOVA_VERSAO")" -ne 0 ]; then
        mover_para_arquivo "$TMP" || true
        falha_tema "the downloaded theme says version '$_versao_pacote', but the release is '$NOVA_VERSAO'. Try again."
    fi

    # 10. Replace the installed theme with the new one, by renames
    #     only. There is NO backup and NO rm -rf of the live theme:
    #     the old folder is moved aside to a staging folder outside
    #     /userdata/themes/ (same filesystem, so both moves below are
    #     atomic renames), and the new folder is moved in. A rename
    #     never deletes contents, so it works even while
    #     EmulationStation keeps files open — rm -rf does not: on
    #     this device EmulationStation keeps one controle.webp open
    #     per _inc folder while the Tabs theme is loaded, and
    #     /userdata is a FUSE filesystem (fuseblk) where open files
    #     cannot be deleted, so rm -rf of the live theme ALWAYS fails
    #     on every _inc folder (the 1.0.3 and 1.0.4 updates both broke
    #     this way: the new theme ended up nested inside the old one).
    #     If either rename fails, the old theme is put back when
    #     possible and the update stops with an error. After the move,
    #     theme.xml and the new VERSION must be in place, or the
    #     update is reported as failed — "updated" is never printed
    #     without that check. The old theme in staging is moved
    #     aside to the holding area best-effort at the end (never
    #     deleted: removing a whole theme at once can freeze the
    #     device — see mover_para_arquivo). If the move fails, the
    #     staging folder stays where it is and the next run moves it
    #     aside (see limpar_staging_antigo).
    echo "Installing version $NOVA_VERSAO..."
    STAGING="$USERDATA/system/.tabs-old.$$"
    # Move the old (or broken) theme aside first — but only when the
    # folder exists at all. On a fresh install there is nothing to
    # move aside, and the new folder goes straight in.
    if [ -d "$THEME_DIR" ]; then
        if ! mv "$THEME_DIR" "$STAGING"; then
            mover_para_arquivo "$TMP" || true
            falha_tema "could not move the old theme folder aside ($THEME_DIR). The update was stopped and the installed theme was NOT changed. Please restart EmulationStation, check the device and run Update Tabs Theme again."
        fi
    fi
    if ! mv "$SRC" "$THEME_DIR"; then
        # The new theme could not be moved in: put the old one back,
        # so the device is not left without a theme. On a fresh
        # install there is nothing to put back.
        _tinha_antigo=0
        if [ -d "$STAGING" ]; then
            _tinha_antigo=1
            mv "$STAGING" "$THEME_DIR" 2>/dev/null
        fi
        mover_para_arquivo "$TMP" || true
        if [ "$_tinha_antigo" -eq 0 ]; then
            falha_tema "could not install the new theme. Nothing was installed. Please check the device and run Update Tabs Theme again." "No theme is installed on the device yet."
        fi
        falha_tema "could not install the new theme. The update was stopped and the old theme was put back when possible. Please restart EmulationStation, check the device and run Update Tabs Theme again." "The old theme was put back when possible; if EmulationStation shows a broken theme, download the theme from GitHub and install it by hand."
    fi
    rm -rf "$TMP"
    _versao_instalada=$(head -n 1 "$THEME_DIR/VERSION" 2>/dev/null | tr -d '[:space:]')
    if [ ! -f "$THEME_DIR/theme.xml" ] || [ "$(ver_cmp "$_versao_instalada" "$NOVA_VERSAO")" -ne 0 ]; then
        # The new theme is not in place: move it aside (renames only
        # — never rm -rf a theme folder) and put the old one back,
        # when there was one. On a fresh install there is nothing
        # to put back.
        _mau="$USERDATA/system/.tabs-bad.$$"
        mv "$THEME_DIR" "$_mau" 2>/dev/null
        _tinha_antigo=0
        if [ -d "$STAGING" ]; then
            _tinha_antigo=1
            mv "$STAGING" "$THEME_DIR" 2>/dev/null
        fi
        if [ "$_tinha_antigo" -eq 0 ]; then
            falha_tema "the new theme was not installed correctly (theme.xml is missing or the version in $THEME_DIR is not $NOVA_VERSAO). Nothing was installed. Please check the device and run Update Tabs Theme again." "No theme is installed on the device yet."
        fi
        falha_tema "the new theme was not installed correctly (theme.xml is missing or the version in $THEME_DIR is not $NOVA_VERSAO). The theme was NOT updated. Please restart EmulationStation, check the device and run Update Tabs Theme again." "The old theme was put back when possible; if EmulationStation shows a broken theme, download the theme from GitHub and install it by hand."
    fi
    # The old theme is now in staging: move it to the holding area,
    # but do not fail the update if it cannot be moved. It is moved,
    # not deleted: deleting a whole theme at once can freeze the
    # device (see mover_para_arquivo). If the move fails, the staging
    # folder stays where it is and the next run moves it aside (see
    # limpar_staging_antigo).
    if [ -d "$STAGING" ]; then
        if ! mover_para_arquivo "$STAGING"; then
            echo "NOTE: the old theme is still in $STAGING; it will be moved aside on the next run."
        fi
    fi
    # Install this tool's cover and logo from the new theme.
    instalar_imagens_port
    echo "Installed version $NOVA_VERSAO in $THEME_DIR (no backup kept: the theme can always be downloaded again from GitHub)."
    printf '%s\n%s\n' "$NOVA_VERSAO" "$THEME_DIR/Update.Tabs.Theme.sh" > "$_UPDATE_FILE" 2>/dev/null || true
    # Something changed: EmulationStation must restart (see main).
    printf '1' > "$_TEMA_MUDOU_FILE" 2>/dev/null || true
    if [ "$INSTALAR" -eq 1 ]; then
        echo "Tabs theme installed (version $NOVA_VERSAO)!"
        printf '%s' "installed (version $NOVA_VERSAO)" > "$_TEMA_SUMMARY_FILE" 2>/dev/null
    else
        echo "Tabs theme updated to $NOVA_VERSAO!"
        printf '%s' "updated to $NOVA_VERSAO" > "$_TEMA_SUMMARY_FILE" 2>/dev/null
    fi
    exit 0
}


# CoverSwap step: install or update CoverSwap in Tools, after the
# theme step. It runs in its own subshell (see main), so it runs
# even when the theme step failed — and a failure here never affects
# the theme step, which already finished. The two steps are
# independent, and the final result reports each one separately.
#
# What it does:
#   - reads the installed CoverSwap version from
#     /userdata/system/coverswap/coverswap.py (VERSAO); missing or
#     unreadable counts as 0.0.0
#   - checks the latest CoverSwap release on the normal GitHub web
#     page (same web-redirect check as the theme — the GitHub API is
#     NOT used) and compares versions numerically
#   - when there is a newer version, or when CoverSwap is not in
#     Tools yet (its launcher still in Ports), downloads the release
#     tarball, checks that it really is a CoverSwap release of that
#     version, and installs it in Tools: coverswap.py goes to
#     system/coverswap/ (with a coverswap.py.bak backup, like the
#     CoverSwap updater does), CoverSwap.sh and the images go to
#     roms/tools/, and the <game> block is merged into
#     roms/tools/gamelist.xml. Key files (key-iidb.txt,
#     key-steamgriddb.txt), config.json, cache.json, molduras/ and
#     the originals are never touched — only the app and the Tools
#     files are replaced. The iiDB key is NOT handled here: the user
#     adds it later inside the CoverSwap app (first-run assistant).
#   - after a successful install it removes the old CoverSwap
#     traces from Ports (gamelist entry, launcher, images)
#   - when CoverSwap is already on the latest version AND already in
#     Tools, it skips with one line in the log
#   - if the check or the download fails, it reports a clear error
#     and stops only this step — the theme result stands
passo_coverswap() {
    echo ""
    echo "CoverSwap"
    echo "---------"
    echo ""

    # 1. Installed version (0.0.0 when not installed or unreadable).
    CS_INSTALLED=$(read_coverswap_version)
    echo "CoverSwap installed version: $CS_INSTALLED"

    # 2. Latest release on GitHub.
    if command -v dialog >/dev/null 2>&1 && [ -n "$CONSOLA" ]; then
        dialog --infobox "Checking for a CoverSwap update...\nPlease wait." 5 42 < "$CONSOLA" > "$CONSOLA" 2>&1
    fi
    echo "Checking the latest CoverSwap release..."
    _latest_cs=$(check_latest "$CS_RELEASE_URL")
    case "$_latest_cs" in
        TAG\ *)
            _tag_cs=${_latest_cs#TAG }
            ;;
        NORELEASES)
            falha_cs "there are no CoverSwap releases on GitHub yet. There is nothing to install."
            ;;
        NONET)
            falha_cs "no network connection (could not reach $CS_RELEASE_URL). Check the Wi-Fi and run Update Tabs Theme again."
            ;;
        BAD)
            falha_cs "GitHub gave an unexpected answer for $CS_RELEASE_URL. Check that the repository is public, then run Update Tabs Theme again."
            ;;
        *)
            falha_cs "could not check for CoverSwap updates (no curl, wget or python3 to check with)."
            ;;
    esac
    _nova_cs=$(parse_version "$_tag_cs") || falha_cs "the latest CoverSwap release tag ('$_tag_cs') is not a version number. Nothing was changed."
    CS_NOVA=$(printf '%s' "$_nova_cs" | tr ' ' '.')
    _cmp_cs=$(ver_cmp "$CS_NOVA" "$CS_INSTALLED")
    # Is CoverSwap already in Tools? The launcher is what places it:
    # the app itself lives in system/coverswap/ either way.
    CS_EM_TOOLS=0
    [ -f "$CS_TOOLS_DIR/CoverSwap.sh" ] && CS_EM_TOOLS=1
    if [ "$_cmp_cs" -le 0 ] && [ "$CS_EM_TOOLS" -eq 1 ]; then
        echo "CoverSwap is already on the latest version ($CS_INSTALLED)."
        printf '%s' "already on the latest version ($CS_INSTALLED)" > "$_CS_SUMMARY_FILE" 2>/dev/null
        exit 0
    fi
    if [ ! -f "$CS_APP" ]; then
        CS_INSTALAR=1
        echo "CoverSwap is not installed. Installing version $CS_NOVA in Tools."
    elif [ "$_cmp_cs" -le 0 ]; then
        CS_INSTALAR=0
        echo "CoverSwap $CS_INSTALLED is already the latest version; moving it to Tools."
    else
        CS_INSTALAR=0
        echo "A new CoverSwap version is available: $CS_NOVA (installed: $CS_INSTALLED)."
    fi

    # 3. Download the CoverSwap release tarball.
    CS_TMP=$(mktemp -d "$TMPDIR_ROOT/.tabs-coverswap.XXXXXX" 2>/dev/null) || {
        CS_TMP="$TMPDIR_ROOT/.tabs-coverswap.$$"
        mkdir -p "$CS_TMP" || falha_cs "could not create a temp folder ($CS_TMP)."
    }
    CS_TGZ="$CS_TMP/coverswap.tar.gz"
    echo "Downloading CoverSwap $CS_NOVA..."
    if ! baixar "$CS_TARBALL_BASE/$_tag_cs" "$CS_TGZ" || [ ! -s "$CS_TGZ" ]; then
        rm -rf "$CS_TMP"
        falha_cs "the CoverSwap download failed. Check the Wi-Fi and run Update Tabs Theme again."
    fi

    # 4. Check the download really is a CoverSwap release of the new version.
    if ! tar -tzf "$CS_TGZ" 2>/dev/null | grep -q 'coverswap.py$'; then
        rm -rf "$CS_TMP"
        falha_cs "the downloaded file is not a valid CoverSwap package (no coverswap.py inside). Try again."
    fi
    echo "Download OK. Unpacking..."
    tar -xzf "$CS_TGZ" -C "$CS_TMP" || {
        rm -rf "$CS_TMP"
        falha_cs "could not unpack the CoverSwap download. Try again."
    }
    CS_SRC=""
    for _d in "$CS_TMP"/*/; do
        if [ -f "${_d}coverswap.py" ]; then
            CS_SRC="${_d%/}"
            break
        fi
    done
    if [ -z "$CS_SRC" ]; then
        rm -rf "$CS_TMP"
        falha_cs "could not find coverswap.py in the CoverSwap download. Try again."
    fi
    _versao_cs_pacote=$(sed -n "s/^VERSAO *= *['\"]\([0-9.]*\)['\"].*/\1/p" "$CS_SRC/coverswap.py" 2>/dev/null | head -n 1)
    if [ -z "$_versao_cs_pacote" ] || [ "$(ver_cmp "$_versao_cs_pacote" "$CS_NOVA")" -ne 0 ]; then
        rm -rf "$CS_TMP"
        falha_cs "the downloaded CoverSwap says version '$_versao_cs_pacote', but the release is '$CS_NOVA'. Try again."
    fi
    # The launcher and images in the release: the CoverSwap repo may
    # ship them under tools/ (after the move to Tools) or under
    # ports/ (before it) — take whichever is there.
    CS_ARQ_DIR=""
    if [ -f "$CS_SRC/tools/CoverSwap.sh" ]; then
        CS_ARQ_DIR="$CS_SRC/tools"
    elif [ -f "$CS_SRC/ports/CoverSwap.sh" ]; then
        CS_ARQ_DIR="$CS_SRC/ports"
    else
        rm -rf "$CS_TMP"
        falha_cs "could not find CoverSwap.sh in the CoverSwap download. Try again."
    fi
    # The <game> block: take it from the release's own gamelist when
    # there is one, so the block always matches the release.
    CS_BLOCO_ARQ=""
    if [ -f "$CS_ARQ_DIR/gamelist.xml" ]; then
        CS_BLOCO_ARQ="$CS_TMP/coverswap-block.xml"
        awk '/<game>/ { dentro=1 } dentro { print } /<\/game>/ { if (dentro) exit }' "$CS_ARQ_DIR/gamelist.xml" > "$CS_BLOCO_ARQ" 2>/dev/null
        if ! grep -q '<path>./CoverSwap.sh</path>' "$CS_BLOCO_ARQ" 2>/dev/null; then
            CS_BLOCO_ARQ=""
        fi
    fi

    # 5. Install CoverSwap in Tools.
    echo "Installing CoverSwap $CS_NOVA in $CS_TOOLS_DIR..."
    mkdir -p "$CS_APP_DIR" "$CS_TOOLS_DIR/images" || {
        rm -rf "$CS_TMP"
        falha_cs "could not create the CoverSwap folders. Please check the device and run Update Tabs Theme again."
    }
    # Back up the files being replaced, so a failed install can put
    # them back. The launcher and images go to a temp backup; the
    # app gets a coverswap.py.bak next to it, like the CoverSwap
    # updater does (kept after a successful install too).
    CS_RESGUARDO="$CS_TMP/resguardo"
    mkdir -p "$CS_RESGUARDO" || {
        rm -rf "$CS_TMP"
        falha_cs "could not create a backup folder ($CS_RESGUARDO)."
    }
    _tinha_app=0
    [ -f "$CS_APP" ] && _tinha_app=1
    for _orig in "$CS_TOOLS_DIR/CoverSwap.sh" \
                 "$CS_TOOLS_DIR/images/CoverSwap-thumb.png" \
                 "$CS_TOOLS_DIR/images/CoverSwap-thumb-quadrado.png" \
                 "$CS_TOOLS_DIR/images/CoverSwap-marquee.png"; do
        _base=${_orig##*/}
        [ -f "$_orig" ] && cp "$_orig" "$CS_RESGUARDO/$_base" 2>/dev/null
    done
    if [ "$_tinha_app" -eq 1 ]; then
        cp "$CS_APP" "$CS_APP.bak" 2>/dev/null || {
            rm -rf "$CS_TMP"
            falha_cs "could not back up $CS_APP. Nothing was changed."
        }
    fi
    _falha_instalar=""
    if ! cp "$CS_SRC/coverswap.py" "$CS_APP" 2>/dev/null; then
        _falha_instalar="could not install coverswap.py."
    elif ! cp "$CS_ARQ_DIR/CoverSwap.sh" "$CS_TOOLS_DIR/CoverSwap.sh" 2>/dev/null; then
        _falha_instalar="could not install CoverSwap.sh in $CS_TOOLS_DIR."
    else
        chmod +x "$CS_TOOLS_DIR/CoverSwap.sh" 2>/dev/null || true
        for _img in CoverSwap-thumb.png CoverSwap-thumb-quadrado.png CoverSwap-marquee.png; do
            if [ -f "$CS_ARQ_DIR/images/$_img" ]; then
                cp "$CS_ARQ_DIR/images/$_img" "$CS_TOOLS_DIR/images/$_img" 2>/dev/null || _falha_instalar="could not install $_img in $CS_TOOLS_DIR/images."
            else
                echo "WARNING: $_img is not in the CoverSwap download; the old one was kept."
            fi
            [ -n "$_falha_instalar" ] && break
        done
    fi
    if [ -n "$_falha_instalar" ]; then
        restaurar_coverswap
        rm -rf "$CS_TMP"
        falha_cs "$_falha_instalar Nothing was changed."
    fi
    # Merge the <game> block into the Tools gamelist (with a backup,
    # never duplicating the entry).
    merge_game_block coverswap_game_block "$CS_TOOLS_DIR/gamelist.xml" './CoverSwap.sh' 'CoverSwap'
    # Verify the install: the new app with the new version, the
    # launcher, and the gamelist entry must all be in place — or the
    # install is reported as failed and the old files are put back.
    _versao_cs_instalada=$(sed -n "s/^VERSAO *= *['\"]\([0-9.]*\)['\"].*/\1/p" "$CS_APP" 2>/dev/null | head -n 1)
    if [ ! -f "$CS_TOOLS_DIR/CoverSwap.sh" ] \
            || [ -z "$_versao_cs_instalada" ] \
            || [ "$(ver_cmp "$_versao_cs_instalada" "$CS_NOVA")" -ne 0 ] \
            || ! grep -q '<path>./CoverSwap.sh</path>' "$CS_TOOLS_DIR/gamelist.xml" 2>/dev/null; then
        restaurar_coverswap
        rm -rf "$CS_TMP"
        if [ "$_tinha_app" -eq 0 ]; then
            _nota_cs="Nothing was installed: no CoverSwap is in Tools yet."
        else
            _nota_cs="The old CoverSwap was put back when possible."
        fi
        falha_cs "CoverSwap was not installed correctly (coverswap.py, CoverSwap.sh or the gamelist entry is missing, or the version is not $CS_NOVA). Please check the device and run Update Tabs Theme again." "$_nota_cs"
    fi
    # Remove the old CoverSwap traces from Ports (only after a
    # successful install in Tools).
    limpar_ports_coverswap
    rm -rf "$CS_TMP"
    # Something changed: EmulationStation must restart (see main).
    printf '1' > "$_CS_MUDOU_FILE" 2>/dev/null || true
    if [ "$CS_INSTALAR" -eq 1 ]; then
        echo "CoverSwap installed (version $CS_NOVA)!"
        printf '%s' "installed (version $CS_NOVA)" > "$_CS_SUMMARY_FILE" 2>/dev/null
    elif [ "$_cmp_cs" -le 0 ]; then
        echo "CoverSwap moved to Tools (version $CS_NOVA)!"
        printf '%s' "moved to Tools (version $CS_NOVA)" > "$_CS_SUMMARY_FILE" 2>/dev/null
    else
        echo "CoverSwap updated to $CS_NOVA!"
        printf '%s' "updated to $CS_NOVA" > "$_CS_SUMMARY_FILE" 2>/dev/null
    fi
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

# After the result screen, update this tool itself when the theme was
# updated (see self_update_port). This tool lives in Tools: run it
# again any time a new version comes out.
self_update_port
_REINICIAR=$(cat "$_REINICIAR_FILE" 2>/dev/null)
rm -f "$_STATUS_FILE" "$_SUMMARY_FILE" "$_UPDATE_FILE" "$_TEMA_SUMMARY_FILE" "$_CS_SUMMARY_FILE" "$_TEMA_MUDOU_FILE" "$_CS_MUDOU_FILE" "$_REINICIAR_FILE"
# Last action: restart EmulationStation when something was installed
# or updated (see agendar_reinicio_es). It only schedules the restart
# for a few seconds in the future — the tool exits first, so
# EmulationStation returns to the menu and then restarts by itself.
agendar_reinicio_es "$_REINICIAR"
exit "$_RC"
