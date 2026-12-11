#!/bin/bash
#######################################
#
# External Function Checker
#
# created: 2026/05/20 (TGA powerd by ChatGPT5.5)
# updated: -
# How to use: `./func_checker.sh [exe/lib file] "func1, func2, ..., funcN"` 
#
#######################################

RED_BOLD='\033[1;31m'
GREEN_BOLD='\033[1;32m'
RESET='\033[0m'

if [ $# -ne 2 ]; then
    echo "Usage: $0 [exe/lib file] \"func1,func2,func3\""
    exit 1
fi

TARGET=$1
ALLOW_RAW="$2"

if [ ! -f "$TARGET" ]; then
    echo -e "\n${RED_BOLD}ERROR${RESET}: file not found: $TARGET\n" >&2
    exit 1
fi

ALLOW_LIST=$(
    echo "$ALLOW_RAW" \
    | tr ',[:space:]' '\n' \
    | sed '/^$/d' \
    | sort -u
)

USED_LIST=$(
    nm -u "$TARGET" 2>/dev/null \
    | awk '{print $NF}' \
    | sed 's/@.*//' \
    | grep -vE '^(_|\.|$)' \
    | sort -u
)

NG_LIST=$(comm -23 <(echo "$USED_LIST") <(echo "$ALLOW_LIST"))

echo ""
if [ -z "$NG_LIST" ]; then
    echo -e ">>>>>>>>>> ${GREEN_BOLD}OK${RESET} <<<<<<<<<<\nNo forbidden functions found."
else
    echo -e ">>>>>>>>>> ${RED_BOLD}!!ATTENTION!!${RESET} <<<<<<<<<<\nThe following functions were found:\n"
    echo -e "$NG_LIST"
fi
echo ""
