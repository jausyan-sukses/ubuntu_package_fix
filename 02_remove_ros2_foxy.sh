#!/bin/bash

# Script untuk menghapus ROS2 Foxy dan semua dependensinya
# Aman untuk Ubuntu 22.04

echo "================================================"
echo "HAPUS ROS2 FOXY DAN DEPENDENSINYA"
echo "================================================"
echo ""

echo "⚠️  PERINGATAN: Script ini akan menghapus semua package ROS2 Foxy"
echo "Pastikan Anda sudah backup data penting!"
echo ""
read -p "Lanjutkan? (y/n): " confirm
if [[ $confirm != [yY] ]]; then
    echo "Dibatalkan."
    exit 0
fi

echo ""
echo "🔍 Mencari package ROS2 Foxy yang terinstall..."
ROS2_PACKAGES=$(dpkg -l | grep -E "ros-foxy" | awk '{print $2}')

if [ -z "$ROS2_PACKAGES" ]; then
    echo "✅ Tidak ada package ROS2 Foxy yang ditemukan"
else
    echo "📦 Package ROS2 Foxy yang akan dihapus:"
    echo "$ROS2_PACKAGES"
    echo ""
    
    echo "🗑️  Menghapus package ROS2 Foxy..."
    sudo apt-get remove --purge -y $ROS2_PACKAGES
    
    echo "🗑️  Menghapus package ROS2 yang tidak terpakai..."
    sudo apt-get autoremove -y
fi

echo ""
echo "🔍 Mencari package ros2-related lainnya..."
ROS2_RELATED=$(dpkg -l | grep -iE "ros2|python3-rosdep|python3-rosinstall|python3-colcon" | grep -v "^un" | awk '{print $2}')

if [ -n "$ROS2_RELATED" ]; then
    echo "📦 Package terkait ROS2:"
    echo "$ROS2_RELATED"
    echo ""
    read -p "Hapus juga? (y/n): " confirm_related
    if [[ $confirm_related == [yY] ]]; then
        sudo apt-get remove --purge -y $ROS2_RELATED
    fi
fi

echo ""
echo "🗑️  Menghapus direktori ROS2..."
rm -rf ~/.ros 2>/dev/null
rm -rf ~/ros2_ws 2>/dev/null
rm -rf ~/ros2_foxy 2>/dev/null
sudo rm -rf /opt/ros/foxy 2>/dev/null

echo ""
echo "🗑️  Menghapus konfigurasi ROS2 dari bashrc..."
# Backup bashrc
cp ~/.bashrc ~/.bashrc.backup_$(date +%Y%m%d_%H%M%S)

# Hapus baris yang terkait ROS2
sed -i '/source \/opt\/ros\/foxy/d' ~/.bashrc
sed -i '/ROS_DISTRO=foxy/d' ~/.bashrc
sed -i '/ros2_ws/d' ~/.bashrc

echo ""
echo "🧹 Membersihkan cache apt..."
sudo apt-get clean
sudo apt-get autoclean

echo ""
echo "================================================"
echo "✅ ROS2 Foxy berhasil dihapus!"
echo "================================================"
echo ""
echo "Catatan: Anda mungkin perlu restart terminal untuk"
echo "menerapkan perubahan pada environment variables"
echo "================================================"
