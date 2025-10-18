# 🇮🇩 PANDUAN SINGKAT - Pembersihan Sistem Ubuntu

## 🎯 Untuk Apa Script Ini?

Membersihkan sistem Ubuntu 22.04 Anda dari:
- ❌ ROS2 Foxy (versi lama untuk Ubuntu 20.04)
- ❌ Gazebo yang error
- ❌ Package yang crash/broken
- ❌ Repository Ubuntu Focal (20.04) yang lama

## 🚀 CARA PAKAI (MUDAH!)

### Langkah 1: Buka Terminal

```bash
cd /home/el-system/Documents/project/fix
```

### Langkah 2: Jalankan Script Utama

```bash
./run_cleanup.sh
```

**Itu saja!** Script akan:
- ✅ Backup otomatis
- ✅ Tanya konfirmasi di setiap langkah
- ✅ Hapus ROS2 Foxy
- ✅ Hapus Gazebo
- ✅ Bersihkan sistem
- ✅ Fix broken packages

### Langkah 3: Restart Komputer

```bash
sudo reboot
```

## ⚠️ PENTING SEBELUM MULAI

1. **Backup data penting** (dokumen, project, dll)
2. **Koneksi internet** harus stabil
3. **Password sudo** harus ready
4. **Waktu**: Butuh 10-30 menit
5. **Jangan ganggu** saat proses berjalan

## 📋 Daftar Script

| File | Fungsi |
|------|--------|
| `run_cleanup.sh` | **⭐ JALANKAN INI** - Script utama |
| `01_backup_packages.sh` | Backup sistem |
| `02_remove_ros2_foxy.sh` | Hapus ROS2 Foxy |
| `03_remove_gazebo.sh` | Hapus Gazebo |
| `04_cleanup_system.sh` | Bersihkan repository |
| `05_force_cleanup.sh` | Untuk kasus ekstrem |
| `README.md` | Dokumentasi lengkap |

## 🔧 Jika Ada Masalah

### Problem: Script tidak bisa jalan
```bash
chmod +x *.sh
./run_cleanup.sh
```

### Problem: Masih error setelah cleanup
```bash
# Jalankan force cleanup
./05_force_cleanup.sh

# Lalu restart
sudo reboot
```

### Problem: Apt masih error
```bash
sudo dpkg --configure -a
sudo apt-get install -f
sudo apt-get update
```

## ✅ Setelah Selesai

Cek apakah sudah bersih:

```bash
# Cek Ubuntu version
lsb_release -a

# Cek ROS2 sudah terhapus
dpkg -l | grep ros

# Cek Gazebo sudah terhapus
dpkg -l | grep gazebo

# Update sistem
sudo apt-get update
sudo apt-get upgrade
```

## 🔄 Install Ulang yang Benar

### Untuk Ubuntu 22.04, gunakan versi yang tepat:

**ROS2** → Install **Humble** (bukan Foxy!)
```bash
# Tutorial: https://docs.ros.org/en/humble/Installation.html
```

**Gazebo** → Install **Garden** atau **Classic 11**
```bash
sudo apt-get install gazebo
```

**CMake** → Install versi yang sesuai PX4
```bash
sudo apt-get install cmake
# atau cek requirements PX4
```

## 📞 Butuh Bantuan?

1. Baca `README.md` untuk detail lengkap
2. Cek folder backup di `~/system_backup_*`
3. Lihat log error di `/tmp/apt_update.log`

## 💡 Tips

- **Jangan** install ROS2 Foxy di Ubuntu 22.04 (tidak compatible!)
- **Gunakan** ROS2 Humble untuk Ubuntu 22.04
- **Check** requirements PX4 sebelum install CMake
- **Restart** wajib setelah cleanup

---

**Pertanyaan?** Lihat `README.md` untuk dokumentasi lengkap!
