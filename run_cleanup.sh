#!/bin/bash

# MASTER SCRIPT - Pembersihan Sistem Ubuntu 22.04
# Menjalankan semua script pembersihan secara berurutan

echo "========================================================"
echo "  MASTER SCRIPT - PEMBERSIHAN SISTEM UBUNTU 22.04"
echo "========================================================"
echo ""
echo "Script ini akan menjalankan pembersihan lengkap:"
echo ""
echo "  1. ✅ Backup daftar package"
echo "  2. 🗑️  Hapus ROS2 Foxy"
echo "  3. 🗑️  Hapus Gazebo"
echo "  4. 🧹 Bersihkan repository & fix broken packages"
echo ""
echo "⚠️  PENTING:"
echo "   - Proses ini akan memakan waktu beberapa menit"
echo "   - Pastikan koneksi internet stabil"
echo "   - Backup data penting telah dilakukan"
echo "   - Anda memerlukan sudo privileges"
echo ""
read -p "Apakah Anda yakin ingin melanjutkan? (y/n): " confirm

if [[ $confirm != [yY] ]]; then
    echo "Dibatalkan."
    exit 0
fi

# Dapatkan direktori script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Fungsi untuk menjalankan script dengan pengecekan
run_script() {
    local script_name=$1
    local script_path="$SCRIPT_DIR/$script_name"
    
    echo ""
    echo "========================================================"
    echo "MENJALANKAN: $script_name"
    echo "========================================================"
    echo ""
    
    if [ ! -f "$script_path" ]; then
        echo "❌ Error: Script $script_name tidak ditemukan!"
        echo "   Path: $script_path"
        return 1
    fi
    
    if [ ! -x "$script_path" ]; then
        echo "🔧 Memberikan permission execute ke script..."
        chmod +x "$script_path"
    fi
    
    bash "$script_path"
    local exit_code=$?
    
    if [ $exit_code -eq 0 ]; then
        echo ""
        echo "✅ $script_name selesai dengan sukses"
    else
        echo ""
        echo "⚠️  $script_name selesai dengan error (exit code: $exit_code)"
        read -p "Lanjutkan ke script berikutnya? (y/n): " continue_confirm
        if [[ $continue_confirm != [yY] ]]; then
            echo "Proses dihentikan."
            exit $exit_code
        fi
    fi
    
    echo ""
    read -p "Tekan Enter untuk melanjutkan..."
}

# ================================================
# MULAI PROSES PEMBERSIHAN
# ================================================

START_TIME=$(date +%s)

echo ""
echo "🚀 Memulai proses pembersihan sistem..."
echo "Waktu mulai: $(date)"
echo ""

# Step 1: Backup
run_script "01_backup_packages.sh"

# Step 2: Hapus ROS2 Foxy
echo ""
read -p "Lanjut ke penghapusan ROS2 Foxy? (y/n): " continue_ros2
if [[ $continue_ros2 == [yY] ]]; then
    run_script "02_remove_ros2_foxy.sh"
else
    echo "⏭️  Melewati penghapusan ROS2 Foxy"
fi

# Step 3: Hapus Gazebo
echo ""
read -p "Lanjut ke penghapusan Gazebo? (y/n): " continue_gazebo
if [[ $continue_gazebo == [yY] ]]; then
    run_script "03_remove_gazebo.sh"
else
    echo "⏭️  Melewati penghapusan Gazebo"
fi

# Step 4: Cleanup sistem
echo ""
read -p "Lanjut ke pembersihan sistem? (y/n): " continue_cleanup
if [[ $continue_cleanup == [yY] ]]; then
    run_script "04_cleanup_system.sh"
else
    echo "⏭️  Melewati pembersihan sistem"
fi

# ================================================
# SELESAI
# ================================================

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
MINUTES=$((DURATION / 60))
SECONDS=$((DURATION % 60))

echo ""
echo "========================================================"
echo "  ✅ SEMUA PROSES PEMBERSIHAN SELESAI!"
echo "========================================================"
echo ""
echo "Waktu selesai: $(date)"
echo "Total waktu: ${MINUTES} menit ${SECONDS} detik"
echo ""
echo "========================================================"
echo "LANGKAH SELANJUTNYA:"
echo "========================================================"
echo ""
echo "1. 🔍 Periksa hasil backup di ~/system_backup_*"
echo ""
echo "2. 🔄 RESTART sistem untuk memastikan semua perubahan diterapkan:"
echo "   sudo reboot"
echo ""
echo "3. ✅ Setelah restart, verifikasi sistem:"
echo "   sudo apt-get update"
echo "   sudo apt-get upgrade"
echo "   dpkg -l | grep -E 'ros-foxy|gazebo'"
echo ""
echo "4. 📦 Install ulang yang diperlukan:"
echo "   - Untuk PX4 SITL: Install CMake versi yang sesuai"
echo "   - Untuk ROS2: Install ROS2 Humble (untuk Ubuntu 22.04)"
echo "   - Untuk Gazebo: Install Gazebo Garden (untuk Ubuntu 22.04)"
echo ""
echo "========================================================"
echo "TIPS:"
echo "========================================================"
echo ""
echo "- ROS2 Humble adalah versi yang tepat untuk Ubuntu 22.04"
echo "- Gazebo Garden/Ignition adalah versi terbaru untuk Ubuntu 22.04"
echo "- Untuk PX4, pastikan check requirements CMake yang benar"
echo ""
echo "Jika ada masalah, file backup tersimpan di:"
echo "- Repository: /etc/apt/backup_*"
echo "- Package list: ~/system_backup_*"
echo ""
echo "========================================================"
