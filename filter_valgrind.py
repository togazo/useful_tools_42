#!/usr/bin/env python3

# *****************************************************************************
#
# ログファイルのフィルター
#
# create: 2026/06/30（ChatGPTで生成）
# note: valgrind のログファイルから readline() 関連のものだけ削除する
# 		（ファイルを新規で作成する）
#
# *****************************************************************************

import re
import sys

if len(sys.argv) != 3:
    print(f"Usage: {sys.argv[0]} input.log output.log")
    sys.exit(1)

input_file = sys.argv[1]
output_file = sys.argv[2]

READLINE_PATTERNS = (
    "libreadline",
    "readline",
    "_rl_",
    "history",
    "libhistory",
)

block_start = re.compile(r"^==\d+== \d+ bytes .*")
leak_summary = re.compile(r"^==\d+== LEAK SUMMARY:")

blocks = []
current = []
tail = []

with open(input_file) as f:
    in_tail = False

    for line in f:
        if leak_summary.match(line):
            if current:
                blocks.append(current)
            current = []
            in_tail = True

        if in_tail:
            tail.append(line)
            continue

        if block_start.match(line):
            if current:
                blocks.append(current)
            current = [line]
        else:
            current.append(line)

if current:
    blocks.append(current)

with open(output_file, "w") as out:
    for block in blocks:
        text = "".join(block)

        if any(p in text for p in READLINE_PATTERNS):
            continue
        out.write(text)
    out.writelines(tail)
