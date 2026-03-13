# Recon AI Analyzer 🤖🕵️‍♂️

**Recon AI Analyzer** adalah skrip berbasis Bash yang mengintegrasikan *Local LLM* (Large Language Model) secara **offline** untuk menganalisis data mentah hasil *reconnaissance*, seperti output `Httpx`, `Subfinder` atau Sejenisnya. 

Alat ini bertindak sebagai asisten *cybersecurity* yang akan otomatis memfilter *noise*, menyoroti target bernilai tinggi (*High-Value Targets*) dan menyusun laporan eksekutif berformat Markdown (*md*) langsung di lokal tanpa mengirimkan data target klien ke internet (*aman dari pelanggaran NDA*).

## ✨ Fitur Utama
- **Offline & Private :** Menggunakan model AI lokal. Data *pentest* tersimpan di lokal.
- **Silent Execution :** AI bekerja di latar belakang tanpa memenuhi terminal ketika selesai dijalankan.
- **Auto-Reporting :** Otomatis menghasilkan laporan berformat `.md` yang rapi di dalam folder `output/`.

## 🛠️ Persyaratan Sistem
Alat ini membutuhkan **Ollama** untuk menjalankan model AI.
1. Instal Ollama :
   ```
   curl -fsSL [https://ollama.com/install.sh](https://ollama.com/install.sh) | sh
   ```

2. Unduh Model Phi-3 Mini :
    ```
    ollama run phi3:mini
    ```

3. (Opsional) Instal glow :
    <br>Untuk membaca file Markdown dengan rapi di terminal.
    ```
    sudo apt update && sudo apt install glow -y
    ```

## 🚀 Cara Penggunaan
1. Clone repositori ini :
    ```
    git clone [https://github.com/reksymaulana/Recon-AI-Analyzer.git](https://github.com/reksymaulana/Recon-AI-Analyzer.git)
    
    cd Recon-AI-Analyzer

    chmod +x analyzer.sh
    ```

2. Jalankan skrip dengan menyertakan file target, misalnya log `Httpx` atau `Subfinder` :
    ```
    ./analyzer.sh ../recon-automation-reksi/output/live.txt
    ```

3. Baca hasil laporannya yang tersimpan di folder `output/`:
    ```
    glow output/AI_Report_live_hosts_20240313_153000.md
    ```