#!/bin/bash

# Script untuk backup daftar package yang terinstall
# Dibuat untuk keamanan sebelum pembersihan sistem

echo "================================================"
echo "BACKUP DAFTAR PACKAGE TERINSTALL"
echo "================================================"
echo ""

BACKUP_DIR="$HOME/system_backup_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

echo "📦 Membuat backup di: $BACKUP_DIR"
echo ""

# Backup daftar semua package yang terinstall
echo "1. Backup daftar package apt..."
dpkg --get-selections > "$BACKUP_DIR/installed_packages.txt"

# Backup daftar repository
echo "2. Backup daftar repository..."
cp -r /etc/apt/sources.list "$BACKUP_DIR/sources.list.backup" 2>/dev/null
cp -r /etc/apt/sources.list.d "$BACKUP_DIR/sources.list.d.backup" 2>/dev/null

# Backup daftar PPA
echo "3. Backup daftar PPA..."
grep -r --include '*.list' '^deb ' /etc/apt/ > "$BACKUP_DIR/all_repos.txt" 2>/dev/null

# Cek package ROS2 yang terinstall
echo "4. Mencari package ROS2 yang terinstall..."
dpkg -l | grep -E "ros-foxy|ros2" > "$BACKUP_DIR/ros2_packages.txt"

# Cek package Gazebo yang terinstall
echo "5. Mencari package Gazebo yang terinstall..."
dpkg -l | grep -E "gazebo|ignition" > "$BACKUP_DIR/gazebo_packages.txt"

# Cek package yang broken/error
echo "6. Mencari package yang broken..."
dpkg -l | grep -E "^iU|^iF" > "$BACKUP_DIR/broken_packages.txt"

# Cek repository focal yang masih ada
echo "7. Mencari repository focal (Ubuntu 20.04)..."
grep -r "focal" /etc/apt/ 2>/dev/null > "$BACKUP_DIR/focal_repos.txt"

echo ""
echo "✅ Backup selesai!"
echo "📂 Lokasi backup: $BACKUP_DIR"
echo ""
echo "Isi backup:"
ls -lh "$BACKUP_DIR"

echo ""
echo "================================================"
echo "RINGKASAN SISTEM"
echo "================================================"

echo ""
echo "📊 Package ROS2 Foxy yang ditemukan:"
cat "$BACKUP_DIR/ros2_packages.txt" | wc -l
echo ""

echo "📊 Package Gazebo yang ditemukan:"
cat "$BACKUP_DIR/gazebo_packages.txt" | wc -l
echo ""

echo "📊 Package broken yang ditemukan:"
cat "$BACKUP_DIR/broken_packages.txt" | wc -l
echo ""

echo "📊 Repository focal yang ditemukan:"
cat "$BACKUP_DIR/focal_repos.txt" | wc -l
echo ""

echo "================================================"
echo "Anda dapat melihat detail di folder backup"
echo "================================================"
