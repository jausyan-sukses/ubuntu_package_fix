#!/bin/bash

# Script untuk membersihkan repository, fix broken packages, dan cleanup apt
# Aman untuk Ubuntu 22.04 (Jammy)

echo "================================================"
echo "PEMBERSIHAN REPOSITORY DAN FIX BROKEN PACKAGES"
echo "================================================"
echo ""

echo "Script ini akan:"
echo "1. Backup dan hapus repository Ubuntu Focal (20.04)"
echo "2. Fix broken packages dan dependensi"
echo "3. Update dan upgrade sistem"
echo "4. Membersihkan cache dan package yang tidak terpakai"
echo ""
read -p "Lanjutkan? (y/n): " confirm
if [[ $confirm != [yY] ]]; then
    echo "Dibatalkan."
    exit 0
fi

# ================================================
# 1. BACKUP REPOSITORY
# ================================================
echo ""
echo "================================================"
echo "1. BACKUP REPOSITORY"
echo "================================================"

BACKUP_DIR="/etc/apt/backup_$(date +%Y%m%d_%H%M%S)"
sudo mkdir -p "$BACKUP_DIR"

echo "📂 Backup sources.list..."
sudo cp /etc/apt/sources.list "$BACKUP_DIR/" 2>/dev/null
sudo cp -r /etc/apt/sources.list.d "$BACKUP_DIR/" 2>/dev/null

echo "✅ Backup disimpan di: $BACKUP_DIR"

# ================================================
# 2. HAPUS REPOSITORY FOCAL (UBUNTU 20.04)
# ================================================
echo ""
echo "================================================"
echo "2. HAPUS REPOSITORY FOCAL"
echo "================================================"

echo "🔍 Mencari repository focal..."
FOCAL_REPOS=$(grep -r "focal" /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null | grep -v "^#" || true)

if [ -n "$FOCAL_REPOS" ]; then
    echo "📦 Repository focal yang ditemukan:"
    echo "$FOCAL_REPOS"
    echo ""
    
    # Hapus baris focal dari sources.list
    echo "🗑️  Menghapus repository focal dari sources.list..."
    sudo sed -i '/focal/s/^/#/' /etc/apt/sources.list
    
    # Hapus file .list yang mengandung focal di sources.list.d
    echo "🗑️  Menghapus file repository focal..."
    sudo find /etc/apt/sources.list.d/ -name "*.list" -exec grep -l "focal" {} \; | while read file; do
        echo "   - Membackup dan menghapus: $file"
        sudo mv "$file" "$file.disabled"
    done
else
    echo "✅ Tidak ada repository focal yang ditemukan"
fi

# ================================================
# 3. HAPUS PPA YANG BERMASALAH
# ================================================
echo ""
echo "================================================"
echo "3. CEK DAN HAPUS PPA BERMASALAH"
echo "================================================"

# PPA yang sering bermasalah dengan Ubuntu 22.04
PROBLEMATIC_PPAS=(
    "ros"
    "gazebo"
    "osrf"
)

for ppa in "${PROBLEMATIC_PPAS[@]}"; do
    if ls /etc/apt/sources.list.d/*${ppa}*.list 2>/dev/null; then
        echo "🔍 Ditemukan PPA terkait $ppa"
        sudo find /etc/apt/sources.list.d/ -name "*${ppa}*.list" -exec mv {} {}.disabled \;
    fi
done

# ================================================
# 4. UPDATE REPOSITORY
# ================================================
echo ""
echo "================================================"
echo "4. UPDATE REPOSITORY"
echo "================================================"

echo "🔄 Update daftar package..."
sudo apt-get update 2>&1 | tee /tmp/apt_update.log

# Cek error saat update
if grep -q "Failed" /tmp/apt_update.log || grep -q "Error" /tmp/apt_update.log; then
    echo "⚠️  Ada error saat update. Lihat detail di /tmp/apt_update.log"
    echo "Mencoba fix..."
fi

# ================================================
# 5. FIX BROKEN PACKAGES
# ================================================
echo ""
echo "================================================"
echo "5. FIX BROKEN PACKAGES"
echo "================================================"

echo "🔧 Memperbaiki broken packages..."
sudo dpkg --configure -a

echo "🔧 Fix missing dependencies..."
sudo apt-get install -f -y

echo "🔧 Memperbaiki broken installations..."
sudo apt --fix-broken install -y

# Cek apakah masih ada package yang broken
BROKEN=$(dpkg -l | grep -E "^iU|^iF" || true)
if [ -n "$BROKEN" ]; then
    echo "⚠️  Package yang masih broken:"
    echo "$BROKEN"
    echo ""
    echo "Mencoba force remove..."
    
    BROKEN_PACKAGES=$(echo "$BROKEN" | awk '{print $2}')
    for pkg in $BROKEN_PACKAGES; do
        echo "   - Force remove: $pkg"
        sudo dpkg --remove --force-remove-reinstreq "$pkg" 2>/dev/null || true
    done
    
    sudo apt-get install -f -y
fi

# ================================================
# 6. CLEANUP
# ================================================
echo ""
echo "================================================"
echo "6. CLEANUP SISTEM"
echo "================================================"

echo "🧹 Menghapus package yang tidak terpakai..."
sudo apt-get autoremove -y

echo "🧹 Membersihkan cache apt..."
sudo apt-get autoclean
sudo apt-get clean

echo "🧹 Membersihkan package yang tidak diperlukan..."
sudo apt-get autoremove --purge -y

# Bersihkan file .deb lama
echo "🧹 Membersihkan file .deb lama..."
sudo rm -rf /var/cache/apt/archives/*.deb 2>/dev/null

# ================================================
# 7. UPDATE DAN UPGRADE SISTEM
# ================================================
echo ""
echo "================================================"
echo "7. UPDATE DAN UPGRADE SISTEM"
echo "================================================"

echo "🔄 Update repository..."
sudo apt-get update

echo "📦 Upgrade packages..."
sudo apt-get upgrade -y

echo "📦 Dist-upgrade untuk Ubuntu 22.04..."
sudo apt-get dist-upgrade -y

# ================================================
# 8. VERIFIKASI SISTEM
# ================================================
echo ""
echo "================================================"
echo "8. VERIFIKASI SISTEM"
echo "================================================"

echo "🔍 Cek broken packages..."
BROKEN_FINAL=$(dpkg -l | grep -E "^iU|^iF" || true)
if [ -n "$BROKEN_FINAL" ]; then
    echo "⚠️  Masih ada package broken:"
    echo "$BROKEN_FINAL"
else
    echo "✅ Tidak ada package broken"
fi

echo ""
echo "🔍 Cek repository focal..."
FOCAL_FINAL=$(grep -r "focal" /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null | grep -v "^#" | grep -v ".disabled" || true)
if [ -n "$FOCAL_FINAL" ]; then
    echo "⚠️  Masih ada repository focal:"
    echo "$FOCAL_FINAL"
else
    echo "✅ Tidak ada repository focal"
fi

echo ""
echo "📊 Informasi sistem:"
echo "   - Ubuntu version: $(lsb_release -d | cut -f2)"
echo "   - Codename: $(lsb_release -c | cut -f2)"
echo "   - Total packages: $(dpkg -l | grep "^ii" | wc -l)"

# ================================================
# SELESAI
# ================================================
echo ""
echo "================================================"
echo "✅ PEMBERSIHAN SELESAI!"
echo "================================================"
echo ""
echo "Backup repository disimpan di: $BACKUP_DIR"
echo "Log apt update disimpan di: /tmp/apt_update.log"
echo ""
echo "Disarankan untuk:"
echo "1. Restart sistem: sudo reboot"
echo "2. Setelah restart, jalankan: sudo apt-get update && sudo apt-get upgrade"
echo "================================================"
