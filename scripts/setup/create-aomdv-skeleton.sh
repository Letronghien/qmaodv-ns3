#!/bin/bash
# Phase 3.1: Clone src/aodv → src/aomdv với toàn bộ rename.
# Sau khi chạy: AOMDV chạy như AODV (chưa modify multipath logic — sẽ làm 3.2-3.5).
#
# Usage: cd ~/workspace/ns-allinone-3.40/ns-3.40 && bash create-aomdv-skeleton.sh

set -e

NS3_DIR="${NS3_DIR:-$HOME/workspace/ns-allinone-3.40/ns-3.40}"
cd "$NS3_DIR"

SRC=src/aodv
DST=src/aomdv

echo "=== Step 1: Cleanup any old src/aomdv ==="
if [ -d "$DST" ]; then
    BACKUP=~/ns3-backup/aomdv-old-$(date +%Y%m%d-%H%M%S)
    mkdir -p ~/ns3-backup
    mv "$DST" "$BACKUP"
    echo "  Old $DST moved to $BACKUP"
fi

echo ""
echo "=== Step 2: Copy src/aodv -> src/aomdv ==="
cp -r "$SRC" "$DST"

echo ""
echo "=== Step 3: Rename files (aodv-* -> aomdv-*) ==="
cd "$DST"
find . -depth -name "aodv*" | while read -r f; do
    new=$(echo "$f" | sed 's|/aodv|/aomdv|; s|^aodv|aomdv|')
    if [ "$f" != "$new" ]; then
        mv "$f" "$new"
        echo "  $f -> $new"
    fi
done

echo ""
echo "=== Step 4: Replace text inside files ==="
# QUAN TRỌNG: lowercase TRƯỚC, capital sau (vì 'aomdv' chứa substring 'aodv',
# nếu replace 'Aodv' trước thì 'aodv' bên trong 'Aomdv' sẽ bị thay nhầm).
find . -type f \( -name "*.h" -o -name "*.cc" -o -name "CMakeLists.txt" \) -print0 | \
    xargs -0 sed -i \
        -e 's/aodv/aomdv/g' \
        -e 's/Aodv/Aomdv/g' \
        -e 's/AODV/AOMDV/g'

echo ""
echo "=== Step 5: Verify ==="
echo "CMakeLists.txt LIBNAME:"
grep "LIBNAME" CMakeLists.txt | head -1

echo ""
echo "Class declarations:"
grep -h "^class Aomdv" model/*.h helper/*.h | head -5

echo ""
echo "=========================================="
echo "  AOMDV skeleton tạo xong tại $NS3_DIR/$DST"
echo "  Run: cd $NS3_DIR && ./ns3 configure ... && ./ns3 build"
echo "=========================================="
