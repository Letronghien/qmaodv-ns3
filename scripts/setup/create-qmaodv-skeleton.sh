#!/bin/bash
# create-qmaodv-skeleton.sh
# Clone src/aodv → src/qmaodv with full rename pass.
# Mirrors create-pmaodv-skeleton.sh exactly so the integration patches share
# the same shape and the module compiles as a no-op clone of AODV before the
# Q-learning patches are applied on top.
#
# Usage: cd ~/workspace/ns-allinone-3.40/ns-3.40 && bash create-qmaodv-skeleton.sh

set -e

NS3_DIR="${NS3_DIR:-$HOME/workspace/ns-allinone-3.40/ns-3.40}"
cd "$NS3_DIR"

SRC=src/aodv
DST=src/qmaodv

echo "=== Step 1: Cleanup any old src/qmaodv ==="
if [ -d "$DST" ]; then
    BACKUP=~/ns3-backup/qmaodv-old-$(date +%Y%m%d-%H%M%S)
    mkdir -p ~/ns3-backup
    mv "$DST" "$BACKUP"
    echo "  Old $DST moved to $BACKUP"
fi

echo ""
echo "=== Step 2: Copy src/aodv -> src/qmaodv ==="
cp -r "$SRC" "$DST"
echo "  Copied"

echo ""
echo "=== Step 3: Rename files (aodv-* -> qmaodv-*) ==="
cd "$DST"
# Rename deepest-first to avoid path collision.
find . -depth -name "aodv*" | while read -r f; do
    new=$(echo "$f" | sed 's|/aodv|/qmaodv|; s|^aodv|qmaodv|')
    if [ "$f" != "$new" ]; then
        mv "$f" "$new"
        echo "  $f -> $new"
    fi
done

echo ""
echo "=== Step 4: Replace text inside files ==="
# QUAN TRỌNG về order:
#   'qmaodv' chứa 'aodv'. Nếu replace 'aodv' (lowercase) trước khi đổi tên
#   thư mục/file thì OK; nhưng phải replace lowercase TRƯỚC viết hoa để
#   không phá hỏng 'Qmaodv' thành 'Qmqmaodv'.
find . -type f \( -name "*.h" -o -name "*.cc" -o -name "CMakeLists.txt" \) -print0 | \
    xargs -0 sed -i \
        -e 's/aodv/qmaodv/g' \
        -e 's/Aodv/Qmaodv/g' \
        -e 's/AODV/QMAODV/g'

echo "  Replaced inside *.h *.cc CMakeLists.txt"

echo ""
echo "=== Step 5: Verify CMakeLists.txt ==="
head -20 CMakeLists.txt

echo ""
echo "=== Step 6: Verify file list ==="
ls helper/ model/ test/ examples/ 2>/dev/null

echo ""
echo "=== Step 7: Quick sanity check on class names ==="
grep -h "^class Qmaodv" model/*.h helper/*.h | head -5

echo ""
echo "=========================================="
echo "  QMAODV skeleton created at $NS3_DIR/$DST"
echo "  Next: bash apply-qmaodv-2.2.sh  (copy q-table + add to CMakeLists)"
echo "        python3 apply-qmaodv-2.3a.py ... 2.3d.py"
echo "        python3 apply-qmaodv-fix-level-1.py / -2.py"
echo "=========================================="
