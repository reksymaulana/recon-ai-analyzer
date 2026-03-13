#!/bin/bash

# 1. Validasi Input
if [ -z "$1" ]; then
    echo -e "Penggunaan: ./analyzer.sh <file_hasil_recon.txt>"
    echo -e "Contoh    : ./analyzer.sh live_hosts.txt"
    exit 1
fi

FILE_TARGET=$1

if [ ! -f "$FILE_TARGET" ]; then
    echo "Error: File '$FILE_TARGET' tidak ditemukan!"
    exit 1
fi

# 2. Persiapan Folder & Nama File Laporan
DIR_OUTPUT="output"
if [ ! -d "$DIR_OUTPUT" ]; then
    mkdir -p "$DIR_OUTPUT"
fi

NAMA_ASLI=$(basename "$FILE_TARGET" | cut -d. -f1)
WAKTU=$(date +"%Y%m%d_%H%M%S")
FILE_LAPORAN="$DIR_OUTPUT/AI_Report_${NAMA_ASLI}_${WAKTU}.md"

# 3. Ekstraksi Data (Dibatasi 150 baris untuk efisiensi CPU)
echo -e "[+] Membaca data recon dari '$FILE_TARGET'..."
DATA_RAW=$(head -n 150 "$FILE_TARGET")

if [ -z "$DATA_RAW" ]; then
    echo "Error: File '$FILE_TARGET' kosong."
    exit 1
fi

# 4. Prompt Instruksi AI (Bahasa Inggris untuk akurasi teknis)
PROMPT="You are an expert Cybersecurity Consultant and Penetration Tester. I am providing you with raw reconnaissance data from a target. Here is the data:

$DATA_RAW

Based on this data, provide a professional Executive Summary formatted exactly like this in Markdown:

# 🤖 AI Reconnaissance Report
**Target Data:** $NAMA_ASLI
**Date Analyzed:** $(date)

## 1. 🎯 High-Value Targets
(Identify interesting endpoints, subdomains, or URLs based on keywords like 'api', 'admin', 'dev', 'portal', etc. Use bullet points).

## 2. ⚠️ Potential Anomalies
(Highlight interesting HTTP status codes like 401, 403, 404, or 500, or unusual open ports. Use bullet points).

## 3. 🚀 Next Attack Vectors
(Suggest 3 actionable next steps for the red team based on these findings. Use bullet points).

Keep the language professional, direct, and highly technical."

# 5. Eksekusi AI (Silent Mode)
echo -e "[+] AI Lokal (Phi-3) sedang bekerja menyusun laporan (Silent Mode)..."
echo -e "[+] Mohon tunggu beberapa saat...\n"

ollama run phi3:mini "$PROMPT" > "$FILE_LAPORAN" 2>/dev/null

# 6. Penyelesaian
echo -e "================================================================================="
echo -e "[+] Analisis Selesai! 🎉"
echo -e "[+] Laporan Anda telah disimpan di: $FILE_LAPORAN"
echo -e "[!] Tip: Gunakan perintah 'glow $FILE_LAPORAN' untuk membacanya dengan rapi."