#!/bin/bash
# create-pmaodv-skeleton.sh
# Phase 2.1: Clone src/aodv → src/pmaodv với toàn bộ rename.
# Mục tiêu: PMAODV chạy như AODV (chưa có logic multipath, sẽ add ở 2.2-2.3).
#
# Usage: cd ~/workspace/ns-allinone-3.40/ns-3.40 && bash create-pmaodv-skeleton.sh

set -e

NS3_DIR="${NS3_DIR:-$HOME/workspace/ns-allinone-3.40/ns-3.40}"
cd "$NS3_DIR"

SRC=src/aodv
DST=src/pmaodv

echo "=== Step 1: Cleanup any old src/pmaodv ==="
if [ -d "$DST" ]; then
    BACKUP=~/ns3-backup/pmaodv-old-$(date +%Y%m%d-%H%M%S)
    mkdir -p ~/ns3-backup
    mv "$DST" "$BACKUP"
    echo "  Old $DST moved to $BACKUP"
fi

echo ""
echo "=== Step 2: Copy src/aodv -> src/pmaodv ==="
cp -r "$SRC" "$DST"
echo "  Copied"

echo ""
echo "=== Step 3: Rename files (aodv-* -> pmaodv-*) ==="
cd "$DST"
# Rename file from deepest first to avoid path issue
find . -depth -name "aodv*" | while read -r f; do
    new=$(echo "$f" | sed 's|/aodv|/pmaodv|; s|^aodv|pmaodv|')
    if [ "$f" != "$new" ]; then
        mv "$f" "$new"
        echo "  $f -> $new"
    fi
done

echo ""
echo "=== Step 4: Replace text inside files ==="
# QUAN TRỌNG về order:
#   pmaodv chứa substring "aodv". Nếu replace "Aodv" trước rồi "aodv" sau,
#   sẽ replace luôn "aodv" bên trong "Pmaodv" → "Pmpmaodv" → SAI.
#   Order đúng: lowercase TRƯỚC, sau đó capital.
find . -type f \( -name "*.h" -o -name "*.cc" -o -name "CMakeLists.txt" \) -print0 | \
    xargs -0 sed -i \
        -e 's/aodv/pmaodv/g' \
        -e 's/Aodv/Pmaodv/g' \
        -e 's/AODV/PMAODV/g'

echo "  Replaced inside *.h *.cc CMakeLists.txt"

echo ""
echo "=== Step 5: Verify CMakeLists.txt ==="
head -20 CMakeLists.txt

echo ""
echo "=== Step 6: Verify file list ==="
ls helper/ model/ test/ examples/ 2>/dev/null

echo ""
echo "=== Step 7: Quick sanity check on class names ==="
grep -h "^class Pmaodv" model/*.h helper/*.h | head -5

echo ""
echo "=========================================="
echo "  PMAODV skeleton tạo xong tại $NS3_DIR/$DST"
echo "  Chạy tiếp: ./ns3 build"
echo "=========================================="
