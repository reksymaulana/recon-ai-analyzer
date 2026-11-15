# Recon AI Analyzer 🤖🕵️‍♂️

**Recon AI Analyzer** adalah skrip berbasis Bash yang memanfaatkan model AI lokal via Ollama untuk menganalisis rekaman hasil reconnaissance seperti output `httpx`, `subfinder`, `amass`, `nmap`, atau file teks biasa berisi subdomain, URL, port, dan endpoint.

Tujuan utamanya adalah mengubah data mentah menjadi ringkasan yang lebih berguna untuk analisis keamanan: menyoroti target berpotensi tinggi, mencatat anomali yang relevan, dan merekomendasikan langkah berikutnya dengan pendekatan yang lebih modern dan actionable.

## ✨ Fitur Utama
- **Offline & private:** data tetap diproses di mesin lokal tanpa dikirim ke layanan cloud.
- **Model yang fleksibel:** bisa memilih model Ollama yang tersedia sesuai kebutuhan.
- **Multi-file support:** menganalisis beberapa file sekaligus untuk melihat gambaran target yang lebih lengkap.
- **Prompt yang lebih modern:** difokuskan pada attack surface, endpoint bernilai tinggi, dan prioritas risiko.
- **Output laporan Markdown:** laporan otomatis disimpan di folder `output/`.

## 🛠️ Persyaratan Sistem
Alat ini membutuhkan **Ollama** untuk menjalankan model AI lokal.

1. Instal Ollama:
   ```bash
   curl -fsSL https://ollama.com/install.sh | sh
   ```

2. Unduh model yang akan dipakai. Model yang umum dipakai saat ini adalah:
   ```bash
   ollama pull llama3.2:latest
   ```

3. (Opsional) untuk melihat laporan dengan rapi di terminal:
   ```bash
   sudo apt update && sudo apt install glow -y
   ```

## 🚀 Cara Penggunaan
1. Clone repo dan masuk ke folder:
   ```bash
   git clone https://github.com/reksymaulana/Recon-AI-Analyzer.git
   cd Recon-AI-Analyzer
   chmod +x analyzer.sh
   ```

2. Jalankan skrip dengan satu atau beberapa file hasil recon:
   ```bash
   ./analyzer.sh ../recon-automation-reksi/output/live.txt
   ./analyzer.sh -m llama3.2:latest ../recon-automation-reksi/output/httpx.txt ../recon-automation-reksi/output/subfinder.txt
   ```

3. Laporan otomatis akan dibuat di folder `output/`.
   ```bash
   glow output/AI_Report_live_hosts_20261115_075240.md
   ```

## 🔄 Perubahan yang Dibuat
- Sistem sekarang mendukung lebih dari satu file input sekaligus.
- Model Ollama dipilih secara lebih fleksibel, dan bila model belum tersedia, skrip akan men-downloadnya secara otomatis.
- Prompt AI diperluas agar lebih fokus pada target bernilai tinggi, anomali yang relevan, dan prioritas aksi.
- Output dibuat lebih konsisten untuk laporan executive/technical summary yang bisa langsung dipakai dalam pengecekan keamanan.
- Penanganan kesalahan ditingkatkan agar lebih jelas saat file tidak ada, Ollama belum terpasang, atau model belum tersedia.

## 🧠 Contoh Output
Laporan yang dihasilkan akan berisi struktur seperti:

```md
# 🤖 AI Reconnaissance Report
**Target Data:** live_hosts.txt
**Date Analyzed:** Sat Nov 15 2026 07:52:40 UTC
**Files Analyzed:** 2 total
**Model Used:** llama3.2:latest

## 1. 🎯 High-Value Targets
- api.example.com - exposed API endpoint with auth challenge
- admin.example.com - admin panel likely accessible and security-sensitive

## 2. ⚠️ Potential Anomalies
- 401/403 on several admin endpoints
- 500 responses on /v1/internal/health

## 3. 🔐 Attack Surface Assessment
- high exposure on externally accessible services
- probable authentication weaknesses and dev/test surfaces

## 4. 🚀 Recommended Next Steps
- validate auth flow on admin and API endpoints
- review exposed development/staging hosts
- prioritize HTTP 500 and 401/403 investigation

## 5. 📌 Risk Summary
- HIGH priority due to exposed admin/API surfaces and abnormal responses.
```
