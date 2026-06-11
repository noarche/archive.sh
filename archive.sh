#!/bin/bash

# Bright color definitions
RED="\e[1;31m"
GREEN="\e[1;32m"
YELLOW="\e[1;33m"
BLUE="\e[1;34m"
MAGENTA="\e[1;35m"
CYAN="\e[1;36m"
RESET="\e[0m"

echo -e "${BLUE}Recent Bugfixs: Correct dir structure inside archive${RESET}"
echo -e "${BLUE}Recent Features: Cleans up original directory when archiving${RESET}"
echo -e "${BLUE}Version 1.3${RESET}"
echo -e "${BLUE}Build Date 6/9/2026${RESET}"
echo -e "${BLUE}Stable Release${RESET}"
echo -e "${RED}=== TAR + XZ ARCHIVER ===${RESET}"

# Check for --extract argument
if [ "$1" = "--extract" ]; then
    echo -e "${MAGENTA}Enter the full path of the .tar.xz archive to extract:${RESET}"
    read -r ARCHIVE

    # Validate archive file
    if [ ! -f "$ARCHIVE" ]; then
        echo -e "${RED}Error: Archive file does not exist.${RESET}"
        exit 1
    fi

    echo -e "${BLUE}Extracting xz archive: ${ARCHIVE}${RESET}"
    # Decompress xz (xz automatically removes the .xz file on success, but we verify)
    xz -d -v "$ARCHIVE"
    if [ $? -ne 0 ]; then
        echo -e "${RED}Failed to extract xz archive.${RESET}"
        exit 1
    fi

    # Derive the .tar filename by removing the .xz extension
    TAR_FILE="${ARCHIVE%.xz}"

    echo -e "${BLUE}Extracting tar archive: ${TAR_FILE}${RESET}"
    tar -xvf "$TAR_FILE"
    if [ $? -ne 0 ]; then
        echo -e "${RED}Failed to extract tar archive.${RESET}"
        exit 1
    fi

    echo -e "${GREEN}Extraction complete!${RESET}"
    
    echo -e "${BLUE}Cleaning up intermediate files...${RESET}"
    # Explicitly delete the .tar file and ensure the .xz file is gone
    rm -f "$TAR_FILE"
    rm -f "$ARCHIVE"
    echo -e "${GREEN}Cleanup complete. Deleted ${TAR_FILE} and ${ARCHIVE}.${RESET}"
    exit 0
fi

# Prompt user for directory
echo -e "${MAGENTA}Enter the full path of the directory to archive:${RESET}"
read -r DIR

# Validate directory
if [ ! -d "$DIR" ]; then
    echo -e "${RED}Error: Directory does not exist.${RESET}"
    exit 1
fi

# Get directory name and parent
DIR_NAME=$(basename "$DIR")
DIR_PARENT=$(dirname "$DIR")

TAR_FILE="${DIR_NAME}.tar"
XZ_FILE="${TAR_FILE}.xz"

echo -e "${BLUE}Creating tar archive: ${TAR_FILE}${RESET}"

# Create tar archive (verbose)
tar -cvf "$TAR_FILE" -C "$DIR_PARENT" "$DIR_NAME"
if [ $? -ne 0 ]; then
    echo -e "${RED}Failed to create tar archive.${RESET}"
    exit 1
fi

echo -e "${GREEN}Tar archive created successfully!${RESET}"

echo -e "${MAGENTA}Compressing with xz: ${XZ_FILE}${RESET}"

# Compress with xz (verbose)
xz -v "$TAR_FILE"
if [ $? -ne 0 ]; then
    echo -e "${RED}Failed to compress archive.${RESET}"
    exit 1
fi

echo -e "${GREEN}Compression complete!${RESET}"
echo -e "${CYAN}Final file: ${XZ_FILE}${RESET}"

# Delete the original directory after successful archiving
echo -e "${MAGENTA}Deleting original directory: ${DIR}${RESET}"
rm -rf "$DIR"
if [ $? -eq 0 ]; then
    echo -e "${GREEN}Original directory deleted successfully!${RESET}"
else
    echo -e "${RED}Warning: Failed to delete original directory. Please check permissions.${RESET}"
fi