#!/data/data/com.termux/files/usr/bin/bash

set -euo pipefail

PHOTO_PATHS_FILE="./photo_paths.txt"
SOURCE_DOCUMENTS_DIR="/data/data/com.termux/files/home/storage/shared/Documents"
SOURCE_MUSIC_DIR="/data/data/com.termux/files/home/storage/shared/Music"
SOURCE_VIDEO_DIR="/data/data/com.termux/files/home/storage/shared/Movies"
SOURCE_EXTRA_DIR="/data/data/com.termux/files/home/storage/shared/.videos"

DEST_USERNAME="harsh"
DEST_HOST_DEFAULT="10.10.10.10"
DEST_SSH_PORT="22"
DEST_PICTURES_DIR="/data/Pictures"
DEST_DOCUMENTS_DIR="/data/Documents"
DEST_MUSIC_DIR="/data/Music"
DEST_VIDEO_DIR="/data/Videos"
DEST_EXTRA_DIR="/data/.videos"
DEST_BACKUP_ROOT="/data/RSYNC"

DEST_HOST="$DEST_HOST_DEFAULT"
TASK_INPUT=""
DESTRUCTIVE_MODE=0

while [ $# -gt 0 ]; do
    case "$1" in
        --ip)
            shift
            DEST_HOST="${1:-}"
            ;;
        --task)
            shift
            TASK_INPUT="${1:-}"
            ;;
        --destructive)
            DESTRUCTIVE_MODE=1
            ;;
        --help|-h)
            echo "Usage: $0 [--ip IP] [--task TASKS] [--destructive]"
            echo ""
            echo "--destructive enables 1:1 sync for Music and Documents"
            echo "Deleted remote files are moved into backup snapshots."
            exit 0
            ;;
        *)
            # allow legacy positional: if it's a digit string and TASK_INPUT empty, treat as task
            if [[ -z "$TASK_INPUT" && "$1" =~ ^[0-6]+$ ]]; then
                TASK_INPUT="$1"
            else
                echo "Unknown arg: $1" >&2
                exit 2
            fi
            ;;
    esac
    shift
done

TIMESTAMP="$(date +%F_%H_%M_%S)"

SSH_OPTS=(
    -p "$DEST_SSH_PORT"
    -o ServerAliveInterval=30
    -o ServerAliveCountMax=6
)

COMMON_RSYNC_OPTS=(
    --archive
    --verbose
    --human-readable
    --partial
    --progress
    --mkpath
)

push_backup() {
    local name="$1"
    local source="$2"
    local dest="$3"
    shift 3
	
	if [ ! -d "$source" ]; then
		echo "Source directory missing: $source" >&2
		return 1
	fi

    local extra_opts=("$@")

    echo "Backing up $name..."
    echo "Source: $source"
    echo "Destination: $DEST_HOST:$dest"

    rsync \
        "${COMMON_RSYNC_OPTS[@]}" \
        "${extra_opts[@]}" \
        -e "ssh ${SSH_OPTS[*]}" \
        "$source/" \
        "$DEST_USERNAME@$DEST_HOST:$dest/"

    echo "$name backup completed"
}

generate_photos_path() {
    local out="${1:-./photo_paths.txt}"

    local folders=(
        "/data/data/com.termux/files/home/storage/shared/Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Images"
		"/data/data/com.termux/files/home/storage/shared/Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Documents"
        "/data/data/com.termux/files/home/storage/shared/DCIM"
        "/data/data/com.termux/files/home/storage/shared/Pictures"
        "/data/data/com.termux/files/home/storage/shared/Tailscale"
    )

    local exts=(
        "jpg"
        "jpeg"
        "png"
        "gif"
        "webp"
        "heic"
        "heif"
        "tiff"
        "bmp"
    )

    local find_expr=()

    for e in "${exts[@]}"; do
        find_expr+=( -iname "*.${e}" -o )
    done

    unset 'find_expr[${#find_expr[@]}-1]'

    local tmp
    tmp="$(mktemp)"

    trap 'rm -f "$tmp"' EXIT

    echo "Generating photo paths list: $out"

    : > "$tmp"

    local total=0

    for d in "${folders[@]}"; do
        if [ ! -e "$d" ]; then
            echo "  Skipping missing: $d" >&2
            continue
        fi

        echo "  Scanning: $d"

        local added

        added=$(
            find "$d" \
                \( -path "*/.thumbnails" -prune \) -o \
                -type f \( "${find_expr[@]}" \) -print 2>/dev/null \
            | tee -a "$tmp" \
            | wc -l
        )

        total=$((total + added))

        echo "  Found so far: $total"
    done

    mv -f "$tmp" "$out"

    trap - EXIT

    echo "Scan complete. Total files: $total"
    echo "List written to: $out"
}

backup_pictures() {
    local list="$PHOTO_PATHS_FILE"

    echo "Generating picture list..."
    generate_photos_path "$list"

    if [ ! -s "$list" ]; then
        echo "No pictures found"
        return 0
    fi

    local count
    count=$(wc -l < "$list")

    echo "Uploading $count pictures..."

    tr '\n' '\0' < "$list" | rsync \
        "${COMMON_RSYNC_OPTS[@]}" \
        --from0 \
        --files-from=- \
        --no-relative \
		--ignore-existing \
        --protect-args \
        -e "ssh ${SSH_OPTS[*]}" \
        / \
        "$DEST_USERNAME@$DEST_HOST:$DEST_PICTURES_DIR/"

    echo "Pictures backup completed"
}

backup_documents() {
    local backup_dir="${DEST_BACKUP_ROOT}/documents/${TIMESTAMP}"
    local -a opts=(
        --exclude="*~"
        )

    if [ "$DESTRUCTIVE_MODE" -eq 1 ]; then
        opts+=(
            --delete
            --backup
            --backup-dir="$backup_dir"
            )
    fi

    push_backup \
        "documents" \
        "$SOURCE_DOCUMENTS_DIR" \
        "$DEST_DOCUMENTS_DIR" \
        "${opts[@]}"
}

backup_music() {
    local backup_dir="${DEST_BACKUP_ROOT}/music/${TIMESTAMP}"
    local -a opts=(
        --exclude="*~"
        )

    if [ "$DESTRUCTIVE_MODE" -eq 1 ]; then
        opts+=(
            --delete
            --backup
            --backup-dir="$backup_dir"
            )
    fi

    push_backup \
        "music" \
        "$SOURCE_MUSIC_DIR" \
        "$DEST_MUSIC_DIR" \
        "${opts[@]}"
}

backup_videos() {
    push_backup \
        "videos" \
        "$SOURCE_VIDEO_DIR" \
        "$DEST_VIDEO_DIR" \
		--ignore-existing
}

backup_extra() {
    push_backup \
        "extra files" \
        "$SOURCE_EXTRA_DIR" \
        "$DEST_EXTRA_DIR" \
		--ignore-existing

}

parse_input() {
    local input="$1"
    local -a tasks
    local -a seen
    local i

    for (( i=0; i<${#input}; i++ )); do
        local char="${input:$i:1}"

        # 6 = Backup All
        if [[ "$char" == "6" ]]; then
            printf '%s\n' 1 2 3 4 5
            return
        fi

        if [[ "$char" =~ [0-5] ]]; then
            local skip=0

            for s in "${seen[@]}"; do
                if [ "$char" = "$s" ]; then
                    skip=1
                    break
                fi
            done

            if [ $skip -eq 0 ] && [ "$char" != "0" ]; then
                tasks+=("$char")
                seen+=("$char")
            fi
        fi
    done

    printf '%s\n' "${tasks[@]}"
}

show_menu() {
    echo "Backup Options:"
    echo "  0) Quit"
    echo "  1) Backup Pictures"
    echo "  2) Backup Documents"
    echo "  3) Backup Music"
    echo "  4) Backup Videos"
    echo "  5) Backup Extra Files"
    echo "  6) Backup All"
    echo ""
}

main() {
    local input
    local -a tasks
    local failed=0

    if [ -n "${TASK_INPUT:-}" ]; then
        input="$TASK_INPUT"
    else
        show_menu
        read -r -p "Enter your choice: " input

        if [ "$input" = "0" ]; then
            echo "Exiting..."
            return 0
        fi
    fi

	mapfile -t tasks < <(parse_input "$input")

    if [ ${#tasks[@]} -eq 0 ]; then
        echo "No valid tasks selected" >&2
        return 1
    fi

    if [ "$DESTRUCTIVE_MODE" -eq 1 ]; then
        echo "WARNING: destructive sync enabled"
    fi

    for task in "${tasks[@]}"; do
        case "$task" in
            1) backup_pictures   || ((failed+=1)) ;;
            2) backup_documents  || ((failed+=1)) ;;
            3) backup_music      || ((failed+=1)) ;;
            4) backup_videos     || ((failed+=1)) ;;
            5) backup_extra      || ((failed+=1)) ;;
        esac

        echo ""
    done

    if [ $failed -eq 0 ]; then
        echo "All backup tasks completed successfully"
        return 0
    else
        echo "Some tasks failed: $failed task(s) had errors" >&2
        return 1
    fi
}

main "$@"
