#!/data/data/com.termux/files/usr/bin/bash

# Configuration
readonly DOWNLOAD_DIR="/data/data/com.termux/files/home/storage/shared/Download"
readonly MUSIC_DIR="/data/data/com.termux/files/home/storage/shared/Music"
readonly DOCUMENTS_DIR="/data/data/com.termux/files/home/storage/shared/Documents/downloaded-docs"
readonly PICTURES_DIR="/data/data/com.termux/files/home/storage/shared/Pictures/downloaded-pictures"
readonly VIDEOS_DIR="/data/data/com.termux/files/home/storage/shared/Movies/downloaded-videos"

# Define file type mappings as associative arrays
# Format: extension -> destination_directory
declare -A FILE_TYPES=(
    [m4a]="$MUSIC_DIR"
    [mp3]="$MUSIC_DIR"
    [flac]="$MUSIC_DIR"
    [pdf]="$DOCUMENTS_DIR"
    [zip]="$DOCUMENTS_DIR"
    [epub]="$DOCUMENTS_DIR"
    [txt]="$DOCUMENTS_DIR"
    [md]="$DOCUMENTS_DIR"
    [apk]="$DOCUMENTS_DIR"
    [png]="$PICTURES_DIR"
    [jpg]="$PICTURES_DIR"
    [jpeg]="$PICTURES_DIR"
    [webp]="$PICTURES_DIR"
    [gif]="$PICTURES_DIR"
    [mp4]="$VIDEOS_DIR"
    [webm]="$VIDEOS_DIR"
    [avi]="$VIDEOS_DIR"
)

# Function to log messages
log_message() {
    local level="$1"
    local message="$2"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [$level] $message"
}

# Function to validate directories exist
validate_directories() {
    local dirs=("$MUSIC_DIR" "$DOCUMENTS_DIR" "$DOWNLOAD_DIR" "$PICTURES_DIR" "$VIDEOS_DIR")
    
    for dir in "${dirs[@]}"; do
        if [[ ! -d "$dir" ]]; then
            log_message "ERROR" "Directory does not exist: $dir"
            return 1
        fi
    done
    return 0
}

# Function to move a file safely
move_file() {
    local source_file="$1"
    local destination_dir="$2"
    local filename
    
    filename=$(basename "$source_file")
    local target="${destination_dir}/${filename}"
    
    # Check if file exists at source
    if [[ ! -f "$source_file" ]]; then
        log_message "WARN" "Source file not found: $source_file"
        return 1
    fi
    
    # Check if destination directory exists
    if [[ ! -d "$destination_dir" ]]; then
        log_message "WARN" "Destination directory not found: $destination_dir"
        return 1
    fi
    
    # Handle duplicate files
    if [[ -f "$target" ]]; then
        log_message "WARN" "File already exists: $target (skipping)"
        return 1
    fi
    
    # Attempt to move the file
    if mv "$source_file" "$target"; then
        log_message "INFO" "Moved: $filename → $(basename "$destination_dir")/"
        return 0
    else
        log_message "ERROR" "Failed to move: $filename"
        return 1
    fi
}

# Function to process files by extension
process_files() {
    local source_dir="$1"
    local success_count=0
    local fail_count=0
    
    log_message "INFO" "Starting file organization from: $source_dir"
    
    # Iterate through all files in source directory
    while IFS= read -r -d '' file; do
        # Get file extension (lowercase)
        local extension="${file##*.}"
        extension="${extension,,}"
        
        # Check if extension exists in FILE_TYPES
        if [[ -v FILE_TYPES[$extension] ]]; then
            local destination="${FILE_TYPES[$extension]}"
            if move_file "$file" "$destination"; then
                ((success_count++))
            else
                ((fail_count++))
            fi
        else
            log_message "DEBUG" "Unrecognized file type: $file"
        fi
    done < <(find "$source_dir" -maxdepth 1 -type f -print0)
    
    log_message "INFO" "Processing complete. Success: $success_count, Failed: $fail_count"
}

# Function to add new file type mapping
add_file_type() {
    local extension="$1"
    local destination="$2"
    
    if [[ -z "$extension" || -z "$destination" ]]; then
        log_message "ERROR" "Usage: add_file_type <extension> <destination_path>"
        return 1
    fi
    
    if [[ ! -d "$destination" ]]; then
        log_message "ERROR" "Destination directory does not exist: $destination"
        return 1
    fi
    
    FILE_TYPES["${extension,,}"]="$destination"
    log_message "INFO" "Added file type mapping: $extension → $destination"
}

# Function to list all configured file types
list_file_types() {
    log_message "INFO" "Configured file type mappings:"
    for ext in "${!FILE_TYPES[@]}"; do
        printf "  %-10s → %s\n" "$ext" "${FILE_TYPES[$ext]}"
    done | sort
}

# Main execution
main() {
    # Validate all directories exist
    if ! validate_directories; then
        log_message "ERROR" "Directory validation failed"
        exit 1
    fi
    
    # Process files
    process_files "$DOWNLOAD_DIR"
    
    exit 0
}

# Run main function if script is executed directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi

