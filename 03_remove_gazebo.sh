#!/bin/bash

# Script untuk menghapus Gazebo dan semua package terkait
# Aman untuk Ubuntu 22.04

echo "================================================"
echo "HAPUS GAZEBO DAN SEMUA PACKAGE TERKAIT"
echo "================================================"
echo ""

echo "⚠️  PERINGATAN: Script ini akan menghapus:"
echo "   - Gazebo Classic (gazebo9, gazebo11, dll)"
echo "   - Ignition Gazebo (Garden, Fortress, dll)"
echo "   - Semua library dan plugin terkait"
echo ""
read -p "Lanjutkan? (y/n): " confirm
if [[ $confirm != [yY] ]]; then
    echo "Dibatalkan."
    exit 0
fi

echo ""
echo "🔍 Mencari package Gazebo Classic yang terinstall..."
GAZEBO_PACKAGES=$(dpkg -l | grep -E "^ii.*gazebo" | awk '{print $2}')

if [ -n "$GAZEBO_PACKAGES" ]; then
    echo "📦 Package Gazebo Classic yang akan dihapus:"
    echo "$GAZEBO_PACKAGES"
    echo ""
    echo "🗑️  Menghapus Gazebo Classic..."
    sudo apt-get remove --purge -y $GAZEBO_PACKAGES
else
    echo "✅ Tidak ada Gazebo Classic yang ditemukan"
fi

echo ""
echo "🔍 Mencari package Ignition yang terinstall..."
IGNITION_PACKAGES=$(dpkg -l | grep -E "^ii.*(ignition|ign-)" | awk '{print $2}')

if [ -n "$IGNITION_PACKAGES" ]; then
    echo "📦 Package Ignition yang akan dihapus:"
    echo "$IGNITION_PACKAGES"
    echo ""
    echo "🗑️  Menghapus Ignition..."
    sudo apt-get remove --purge -y $IGNITION_PACKAGES
else
    echo "✅ Tidak ada Ignition yang ditemukan"
fi

echo ""
echo "🔍 Mencari library terkait Gazebo..."
GAZEBO_LIBS=$(dpkg -l | grep -E "^ii.*(libgazebo|libignition|libsdformat|libogre)" | awk '{print $2}')

if [ -n "$GAZEBO_LIBS" ]; then
    echo "📦 Library terkait:"
    echo "$GAZEBO_LIBS"
    echo ""
    read -p "Hapus library ini? (y/n): " confirm_libs
    if [[ $confirm_libs == [yY] ]]; then
        sudo apt-get remove --purge -y $GAZEBO_LIBS
    fi
fi

echo ""
echo "🗑️  Menghapus package yang tidak terpakai..."
sudo apt-get autoremove -y

echo ""
echo "🗑️  Menghapus direktori Gazebo dan Ignition..."
rm -rf ~/.gazebo 2>/dev/null
rm -rf ~/.ignition 2>/dev/null
sudo rm -rf /usr/share/gazebo* 2>/dev/null
sudo rm -rf /usr/lib/x86_64-linux-gnu/gazebo* 2>/dev/null

echo ""
echo "🗑️  Menghapus konfigurasi Gazebo dari bashrc..."
# Backup bashrc jika belum
if [ ! -f ~/.bashrc.backup_gazebo ]; then
    cp ~/.bashrc ~/.bashrc.backup_gazebo
fi

# Hapus baris yang terkait Gazebo
sed -i '/GAZEBO/d' ~/.bashrc
sed -i '/gazebo/d' ~/.bashrc
sed -i '/ignition/d' ~/.bashrc

echo ""
echo "🧹 Membersihkan cache apt..."
sudo apt-get clean
sudo apt-get autoclean

echo ""
echo "================================================"
echo "✅ Gazebo dan package terkait berhasil dihapus!"
echo "================================================"
