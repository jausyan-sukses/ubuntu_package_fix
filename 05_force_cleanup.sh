#!/bin/bash

# Script untuk force remove package yang sangat bermasalah
# Gunakan script ini jika script cleanup biasa gagal

echo "================================================"
echo "FORCE REMOVE BROKEN PACKAGES"
echo "================================================"
echo ""
echo "⚠️  PERINGATAN: Script ini menggunakan metode force"
echo "Gunakan hanya jika script cleanup biasa gagal!"
echo ""
read -p "Apakah Anda yakin? (y/n): " confirm
if [[ $confirm != [yY] ]]; then
    echo "Dibatalkan."
    exit 0
fi

echo ""
echo "🔍 Mencari package yang broken atau half-installed..."

# Cari package dengan status bermasalah
BROKEN_PACKAGES=$(dpkg -l | grep -E "^iU|^iF|^iH|^ri" | awk '{print $2}')

if [ -z "$BROKEN_PACKAGES" ]; then
    echo "✅ Tidak ada package broken yang ditemukan"
    exit 0
fi

echo "📦 Package bermasalah yang ditemukan:"
echo "$BROKEN_PACKAGES"
echo ""

# Force remove setiap package
for package in $BROKEN_PACKAGES; do
    echo "🗑️  Force removing: $package"
    
    # Coba berbagai metode force remove
    sudo dpkg --remove --force-remove-reinstreq "$package" 2>/dev/null || \
    sudo dpkg --purge --force-all "$package" 2>/dev/null || \
    sudo apt-get remove --purge -y "$package" 2>/dev/null || \
    echo "   ⚠️  Gagal remove $package, akan dicoba lagi nanti"
done

echo ""
echo "🔧 Membersihkan dpkg database..."
sudo dpkg --configure -a
sudo apt-get install -f -y

echo ""
echo "🗑️  Force remove package ROS2 dan Gazebo yang tersisa..."

# Force remove ROS2
echo "Checking ROS2 packages..."
dpkg -l | grep -i ros | awk '{print $2}' | while read pkg; do
    echo "   Removing: $pkg"
    sudo dpkg --remove --force-all "$pkg" 2>/dev/null || true
done

# Force remove Gazebo
echo "Checking Gazebo packages..."
dpkg -l | grep -i gazebo | awk '{print $2}' | while read pkg; do
    echo "   Removing: $pkg"
    sudo dpkg --remove --force-all "$pkg" 2>/dev/null || true
done

# Force remove Ignition
echo "Checking Ignition packages..."
dpkg -l | grep -i ignition | awk '{print $2}' | while read pkg; do
    echo "   Removing: $pkg"
    sudo dpkg --remove --force-all "$pkg" 2>/dev/null || true
done

echo ""
echo "🔧 Final cleanup..."
sudo dpkg --configure -a
sudo apt-get install -f -y
sudo apt-get autoremove --purge -y
sudo apt-get autoclean
sudo apt-get clean

# Bersihkan file info dpkg yang rusak
echo ""
echo "🗑️  Membersihkan dpkg info files..."
sudo rm -rf /var/lib/dpkg/info/ros-* 2>/dev/null
sudo rm -rf /var/lib/dpkg/info/gazebo* 2>/dev/null
sudo rm -rf /var/lib/dpkg/info/ignition* 2>/dev/null

echo ""
echo "🔧 Update dpkg database..."
sudo dpkg --configure -a

echo ""
echo "================================================"
echo "VERIFIKASI HASIL"
echo "================================================"

echo ""
echo "🔍 Package broken yang tersisa:"
REMAINING=$(dpkg -l | grep -E "^iU|^iF|^iH|^ri" || true)
if [ -z "$REMAINING" ]; then
    echo "✅ Tidak ada package broken!"
else
    echo "⚠️  Masih ada:"
    echo "$REMAINING"
    echo ""
    echo "Jika masih ada package broken, coba:"
    echo "1. Edit manual: sudo nano /var/lib/dpkg/status"
    echo "2. Cari package bermasalah dan hapus entry-nya"
    echo "3. Jalankan: sudo dpkg --configure -a"
fi

echo ""
echo "🔍 ROS2 packages yang tersisa:"
ROS_LEFT=$(dpkg -l | grep -i ros || true)
if [ -z "$ROS_LEFT" ]; then
    echo "✅ Tidak ada ROS2 package!"
else
    echo "⚠️  Masih ada:"
    echo "$ROS_LEFT"
fi

echo ""
echo "🔍 Gazebo packages yang tersisa:"
GAZEBO_LEFT=$(dpkg -l | grep -iE "gazebo|ignition" || true)
if [ -z "$GAZEBO_LEFT" ]; then
    echo "✅ Tidak ada Gazebo package!"
else
    echo "⚠️  Masih ada:"
    echo "$GAZEBO_LEFT"
fi

echo ""
echo "================================================"
echo "✅ Force cleanup selesai!"
echo "================================================"
echo ""
echo "Jika masih ada masalah, restart sistem dan jalankan:"
echo "sudo apt-get update && sudo apt-get upgrade"
echo "================================================"
