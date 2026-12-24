#!/system/bin/sh
# 12 GB effective RAM on lagos (3.66 GB physical + 2 GB zram + 6 GB swapfile).
# KernelSU module service.sh - runs late at boot.
#
# Why manual zram: the vendor init sometimes loads zram.ko without zsmalloc.ko
# (dmesg: "zram: Unknown symbol zs_map_object"), so zram0 silently disappears.
# We load both modules from /system/lib/modules and set up zram ourselves, then
# enable the 6 GB /data/swapfile. Result: MemTotal 3813848 kB + SwapTotal
# 8389064 kB = 12,202,912 kB (~12 GB), matching stock's "RAM boost 8 GB" readout.

SWAPFILE=/data/swapfile
SIZE=6G
SIZE_BYTES=6442450944
ZRAM_BYTES=2147483648

# wait for /data to be genuinely ready
until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 2; done
sleep 10

# 1) 2 GB zram
if ! grep -q "^/dev/block/zram0 " /proc/swaps 2>/dev/null; then
    insmod /system/lib/modules/zsmalloc.ko 2>/dev/null
    insmod /system/lib/modules/zram.ko 2>/dev/null
    sleep 1
    if [ -e /sys/block/zram0/disksize ]; then
        echo "$ZRAM_BYTES" > /sys/block/zram0/disksize 2>/dev/null
        mkswap /dev/block/zram0 >/dev/null 2>&1
        swapon /dev/block/zram0 2>/dev/null
    fi
fi

# 2) 6 GB swapfile
if ! grep -q "^${SWAPFILE} " /proc/swaps 2>/dev/null; then
    # (re)create only if missing or wrong size
    if [ ! -f "$SWAPFILE" ] || [ "$(stat -c%s "$SWAPFILE" 2>/dev/null)" != "$SIZE_BYTES" ]; then
        swapoff "$SWAPFILE" 2>/dev/null
        rm -f "$SWAPFILE"
        fallocate -l "$SIZE" "$SWAPFILE" || exit 1
        chmod 0600 "$SWAPFILE"
        chown root:root "$SWAPFILE"
        mkswap "$SWAPFILE" >/dev/null 2>&1
    fi
    swapon "$SWAPFILE" 2>/dev/null
fi

# keep swappiness high so the swap actually gets used on this 4GB device
echo 160 > /proc/sys/vm/swappiness 2>/dev/null
