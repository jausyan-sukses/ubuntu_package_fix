# 🧹 Ubuntu System Cleanup Scripts

Script untuk membersihkan sistem Ubuntu 22.04 setelah upgrade dari Ubuntu 20.04, dengan fokus menghapus ROS2 Foxy, Gazebo, dan package yang bermasalah.

## 📋 Deskripsi Masalah

Setelah upgrade Ubuntu 20.04 (Focal) ke 22.04 (Jammy), muncul masalah:
- ❌ CMake versi tidak cocok untuk PX4 Autopilot SITL
- ❌ ROS2 Foxy dan Gazebo error setelah CMake dihapus
- ❌ Package apt crash dan konflik
- ❌ Repository Focal (Ubuntu 20.04) masih tertinggal

## 🎯 Solusi

Script ini akan:
1. ✅ Backup semua konfigurasi sistem
2. 🗑️ Hapus ROS2 Foxy dan dependensinya
3. 🗑️ Hapus Gazebo (semua versi) dan package terkait
4. 🧹 Bersihkan repository Focal yang lama
5. 🔧 Fix broken packages dan dependensi
6. 🔄 Update sistem ke Ubuntu 22.04 yang bersih

## 📁 File Script

```
fix/
├── README.md                    # Dokumentasi ini
├── run_cleanup.sh              # ⭐ SCRIPT UTAMA (jalankan ini)
├── 01_backup_packages.sh       # Backup konfigurasi sistem
├── 02_remove_ros2_foxy.sh      # Hapus ROS2 Foxy
├── 03_remove_gazebo.sh         # Hapus Gazebo
├── 04_cleanup_system.sh        # Bersihkan repository & fix broken packages
└── 05_force_cleanup.sh         # Force remove (jika script biasa gagal)
```

## 🚀 Cara Penggunaan

### Metode 1: Otomatis (RECOMMENDED)

Jalankan script utama yang akan menjalankan semua proses secara berurutan:

```bash
cd /home/el-system/Documents/project/fix
chmod +x *.sh
./run_cleanup.sh
```

Script akan:
- Meminta konfirmasi di setiap langkah
- Membuat backup otomatis
- Menjalankan pembersihan secara berurutan
- Memberikan laporan hasil

### Metode 2: Manual (Step by Step)

Jika ingin kontrol penuh, jalankan satu per satu:

```bash
# Step 1: Backup (WAJIB!)
chmod +x 01_backup_packages.sh
./01_backup_packages.sh

# Step 2: Hapus ROS2 Foxy
chmod +x 02_remove_ros2_foxy.sh
./02_remove_ros2_foxy.sh

# Step 3: Hapus Gazebo
chmod +x 03_remove_gazebo.sh
./03_remove_gazebo.sh

# Step 4: Bersihkan sistem
chmod +x 04_cleanup_system.sh
./04_cleanup_system.sh
```

### Metode 3: Force Cleanup

**⚠️ Hanya jika metode 1 & 2 gagal!**

```bash
chmod +x 05_force_cleanup.sh
./05_force_cleanup.sh
```

## 📊 Detail Script

### 1. `01_backup_packages.sh` - Backup Sistem

**Fungsi:**
- Backup daftar semua package terinstall
- Backup konfigurasi repository
- Mencari package ROS2, Gazebo, dan broken packages
- Mencari repository focal yang tersisa

**Output:**
- Folder backup di `~/system_backup_YYYYMMDD_HHMMSS/`
- File berisi daftar package untuk recovery

### 2. `02_remove_ros2_foxy.sh` - Hapus ROS2 Foxy

**Fungsi:**
- Menghapus semua package `ros-foxy-*`
- Menghapus package terkait ROS2
- Membersihkan direktori ROS2
- Menghapus konfigurasi dari `.bashrc`

**Yang dihapus:**
- Package: ros-foxy-*, python3-rosdep, python3-colcon-*
- Direktori: ~/.ros, ~/ros2_ws, /opt/ros/foxy
- Konfigurasi: source /opt/ros/foxy/setup.bash

### 3. `03_remove_gazebo.sh` - Hapus Gazebo

**Fungsi:**
- Menghapus Gazebo Classic (9, 11, dll)
- Menghapus Ignition/Gazebo Garden/Fortress
- Menghapus library terkait
- Membersihkan direktori dan konfigurasi

**Yang dihapus:**
- Package: gazebo*, ignition*, ign-*, libgazebo*, libignition*
- Direktori: ~/.gazebo, ~/.ignition, /usr/share/gazebo*
- Konfigurasi: GAZEBO_* dari .bashrc

### 4. `04_cleanup_system.sh` - Pembersihan Sistem

**Fungsi:**
- Backup dan hapus repository Focal
- Hapus PPA yang bermasalah
- Fix broken packages
- Update sistem ke Jammy (22.04)
- Cleanup cache dan package tidak terpakai

**Proses:**
1. Backup repository ke `/etc/apt/backup_*/`
2. Disable/hapus repository focal
3. Disable PPA ros, gazebo, osrf
4. Fix dengan dpkg & apt
5. Update & upgrade sistem
6. Verifikasi hasil

### 5. `05_force_cleanup.sh` - Force Remove

**⚠️ Gunakan sebagai last resort!**

**Fungsi:**
- Force remove package dengan status broken
- Hapus paksa semua ROS2 dan Gazebo
- Bersihkan dpkg database
- Fix masalah yang sangat parah

## 🔍 Verifikasi Setelah Cleanup

Setelah menjalankan script, periksa:

```bash
# Cek tidak ada package broken
dpkg -l | grep -E "^iU|^iF"

# Cek ROS2 sudah terhapus
dpkg -l | grep ros

# Cek Gazebo sudah terhapus
dpkg -l | grep gazebo

# Cek tidak ada repository focal
grep -r "focal" /etc/apt/

# Cek sistem update
sudo apt-get update
sudo apt-get upgrade
```

## 🔄 Setelah Cleanup

### 1. Restart Sistem

```bash
sudo reboot
```

### 2. Verifikasi Sistem

```bash
# Update dan upgrade
sudo apt-get update
sudo apt-get upgrade

# Cek versi Ubuntu
lsb_release -a  # Harus menunjukkan 22.04 (Jammy)

# Cek tidak ada error
sudo apt-get check
```

### 3. Install Ulang yang Diperlukan

#### Untuk ROS2 (Versi Humble - Ubuntu 22.04):

```bash
# Add ROS2 Humble repository
sudo apt-get install software-properties-common
sudo add-apt-repository universe
sudo curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key -o /usr/share/keyrings/ros-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(. /etc/os-release && echo $UBUNTU_CODENAME) main" | sudo tee /etc/apt/sources.list.d/ros2.list > /dev/null

sudo apt-get update
sudo apt-get install ros-humble-desktop
```

#### Untuk Gazebo (Garden - Ubuntu 22.04):

```bash
# Install Gazebo Garden
sudo apt-get install gazebo
# atau untuk Ignition:
sudo apt-get install ignition-garden
```

#### Untuk CMake (sesuai kebutuhan PX4):

```bash
# Cek versi CMake yang dibutuhkan PX4
# Jika butuh versi tertentu, install dari source atau snap

# Option 1: Dari apt (versi terbaru Ubuntu 22.04)
sudo apt-get install cmake

# Option 2: Dari Snap (jika butuh versi spesifik)
sudo snap install cmake --classic

# Option 3: Dari source (paling fleksibel)
# Download dari https://cmake.org/download/
```

## 🛡️ Safety & Backup

### File yang di-backup:

1. **Package list**: `~/system_backup_*/installed_packages.txt`
2. **Repository**: `/etc/apt/backup_*/sources.list`
3. **Bashrc**: `~/.bashrc.backup_*`

### Recovery jika ada masalah:

```bash
# Restore repository
sudo cp /etc/apt/backup_*/sources.list /etc/apt/

# Restore package list (untuk referensi)
cat ~/system_backup_*/installed_packages.txt

# Restore bashrc
cp ~/.bashrc.backup_YYYYMMDD_HHMMSS ~/.bashrc
```

## ⚠️ Peringatan Penting

1. **Backup data penting** sebelum menjalankan script
2. **Koneksi internet stabil** diperlukan untuk update
3. **Sudo privileges** diperlukan
4. **Proses memakan waktu** 10-30 menit tergantung sistem
5. **Restart wajib** setelah cleanup selesai

## 🐛 Troubleshooting

### Masalah: Script tidak bisa dijalankan

```bash
# Berikan permission
chmod +x *.sh
```

### Masalah: Masih ada package broken setelah cleanup

```bash
# Jalankan force cleanup
./05_force_cleanup.sh

# Atau manual:
sudo dpkg --configure -a
sudo apt-get install -f
sudo apt-get autoremove --purge
```

### Masalah: Repository masih error setelah cleanup

```bash
# Edit manual sources.list
sudo nano /etc/apt/sources.list

# Pastikan hanya ada repository jammy (22.04)
# Hapus semua baris yang mengandung "focal"

# Update
sudo apt-get update
```

### Masalah: CMake masih bermasalah

```bash
# Cek versi CMake
cmake --version

# Install versi spesifik jika diperlukan
# Untuk PX4, cek requirements di dokumentasi resmi
```

## 📝 Catatan

- ROS2 **Foxy** untuk Ubuntu **20.04** (Focal)
- ROS2 **Humble** untuk Ubuntu **22.04** (Jammy)
- Gazebo **Classic 11** atau **Ignition Garden** untuk Ubuntu 22.04
- PX4 Autopilot SITL memerlukan CMake versi tertentu (cek dokumentasi)

## 📞 Support

Jika masih ada masalah setelah menjalankan semua script:

1. Periksa log di `/tmp/apt_update.log`
2. Periksa backup di `~/system_backup_*/`
3. Coba jalankan manual:
   ```bash
   sudo apt-get update --fix-missing
   sudo apt-get install -f
   sudo dpkg --configure -a
   ```

## ✅ Checklist Akhir

Setelah semua selesai, pastikan:

- [ ] Tidak ada package broken: `dpkg -l | grep -E "^iU|^iF"`
- [ ] ROS2 Foxy terhapus: `dpkg -l | grep ros-foxy`
- [ ] Gazebo terhapus: `dpkg -l | grep gazebo`
- [ ] Tidak ada repository focal: `grep -r focal /etc/apt/`
- [ ] Apt update berjalan tanpa error: `sudo apt-get update`
- [ ] Sistem adalah Ubuntu 22.04: `lsb_release -a`
- [ ] Sudah restart sistem: `sudo reboot`

## 📚 Referensi

- [Ubuntu Release Notes](https://wiki.ubuntu.com/JammyJellyfish/ReleaseNotes)
- [ROS2 Humble Documentation](https://docs.ros.org/en/humble/)
- [PX4 Autopilot Documentation](https://docs.px4.io/)
- [Gazebo Documentation](https://gazebosim.org/)

---

**Dibuat untuk**: Membersihkan sistem Ubuntu 22.04 setelah upgrade dari 20.04  
**Tanggal**: Oktober 2025  
**Status**: Ready to use ✅
