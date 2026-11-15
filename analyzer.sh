#!/usr/bin/env bash

set -u

usage() {
  cat <<'USAGE'
Penggunaan: ./analyzer.sh [opsi] <file_recon_1> [file_recon_2 ...]

Opsi:
  -m, --model MODEL   Model Ollama yang dipakai (default: $OLLAMA_MODEL atau llama3.2:latest)
  -n, --limit N       Batasi jumlah baris per file yang dibaca (default: 250)
  -h, --help          Tampilkan bantuan

Contoh:
  ./analyzer.sh -m llama3.2:latest ../recon/output/live_hosts.txt
  ./analyzer.sh ../recon/output/httpx.txt ../recon/output/subfinder.txt
USAGE
}

MODEL_NAME="${OLLAMA_MODEL:-llama3.2:latest}"
MAX_LINES=250
FILES=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    -m|--model)
      if [[ $# -lt 2 ]]; then
        echo "Error: Opsi --model membutuhkan nilai model."
        usage
        exit 1
      fi
      MODEL_NAME="$2"
      shift 2
      ;;
    -n|--limit)
      if [[ $# -lt 2 ]]; then
        echo "Error: Opsi --limit membutuhkan angka."
        usage
        exit 1
      fi
      MAX_LINES="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --)
      shift
      break
      ;;
    -*)
      echo "Error: Opsi tidak dikenal: $1"
      usage
      exit 1
      ;;
    *)
      FILES+=("$1")
      shift
      ;;
  esac
done

if [[ ${#FILES[@]} -eq 0 ]]; then
  echo "Error: Silakan sertakan minimal satu file hasil recon."
  usage
  exit 1
fi

for FILE_TARGET in "${FILES[@]}"; do
  if [[ ! -f "$FILE_TARGET" ]]; then
    echo "Error: File '$FILE_TARGET' tidak ditemukan!"
    exit 1
  fi
done

if ! command -v ollama >/dev/null 2>&1; then
  echo "Error: Ollama belum terinstal."
  echo "Instal dengan: curl -fsSL https://ollama.com/install.sh | sh"
  exit 1
fi

if ! ollama list >/dev/null 2>&1; then
  echo "Error: Ollama tidak dapat dijalankan. Pastikan daemon Ollama aktif."
  exit 1
fi

MODEL_AVAILABLE=$(ollama list 2>/dev/null | awk 'NR>1 {print $1}' | grep -Fx "$MODEL_NAME" || true)
if [[ -z "$MODEL_AVAILABLE" ]]; then
  echo "[+] Model '$MODEL_NAME' belum ada di mesin lokal. Menarik model tersebut..."
  if ! ollama pull "$MODEL_NAME"; then
    echo "Error: Gagal menarik model '$MODEL_NAME'."
    echo "Coba model lain, misalnya: llama3.2:latest, qwen3:8b, mistral:7b"
    exit 1
  fi
fi

DIR_OUTPUT="output"
mkdir -p "$DIR_OUTPUT"

NAMA_ASLI=$(basename "${FILES[0]}" | cut -d. -f1)
WAKTU=$(date +"%Y%m%d_%H%M%S")
FILE_LAPORAN="$DIR_OUTPUT/AI_Report_${NAMA_ASLI}_${WAKTU}.md"

echo "[+] Membaca data recon dari ${#FILES[@]} file..."
DATA_RAW=""
for FILE_TARGET in "${FILES[@]}"; do
  RAW_CHUNK=$(sed -E 's/\r$//' "$FILE_TARGET" | head -n "$MAX_LINES")
  if [[ -n "$RAW_CHUNK" ]]; then
    DATA_RAW+=$'\n--- FILE: '"$(basename "$FILE_TARGET")"$' ---\n'"$RAW_CHUNK"$'\n'
  fi
done

if [[ -z "${DATA_RAW//[$' \t\n\r']/}" ]]; then
  echo "Error: Tidak ada data valid yang bisa dianalisis. File mungkin kosong."
  exit 1
fi

TARGET_LABEL="${FILES[0]##*/}"
if [[ ${#FILES[@]} -gt 1 ]]; then
  TARGET_LABEL="${FILES[0]##*/} + $((${#FILES[@]} - 1)) file lainnya"
fi

PROMPT=$(cat <<EOF
You are an expert cybersecurity analyst and red-team consultant. Analyze the following reconnaissance output and find the most actionable, high-risk exposure points.

Focus on evidence-based findings such as:
- externally exposed services and misconfigured auth flows
- admin, api, portal, dev, staging, or internal endpoints
- suspicious HTTP status patterns such as 401, 403, 404, 500, 502, 503
- unusual ports, subdomains, or endpoints that appear to be production-facing
- high-value targets that may enable lateral movement or data exposure

Ignore generic noise, duplicates, and obviously irrelevant entries.

Reconnaissance data:
$DATA_RAW

Return a professional report in Markdown using ONLY the structure below exactly:

# 🤖 AI Reconnaissance Report
**Target Data:** $TARGET_LABEL
**Date Analyzed:** $(date)
**Files Analyzed:** ${#FILES[@]} total
**Model Used:** $MODEL_NAME

## 1. 🎯 High-Value Targets
- Give 5 or fewer bullet points summarizing the most important domains, subdomains, URLs, or services. Mention why they are valuable.

## 2. ⚠️ Potential Anomalies
- Highlight security-relevant patterns, status codes, or suspicious endpoints. Keep them concise and evidence-based.

## 3. 🔐 Attack Surface Assessment
- Summarize the likely exposure and business impact in 3 bullet points.

## 4. 🚀 Recommended Next Steps
- Suggest 3 actionable next steps for a red team or security engineer.

## 5. 📌 Risk Summary
- Give a short overall risk statement with HIGH / MEDIUM / LOW priority.

Keep the tone professional, technical, and direct. Avoid fluff, speculation, and generic filler.
EOF
)

echo -e "[+] AI Lokal sedang bekerja menyusun laporan dengan model '$MODEL_NAME'..."
echo -e "[+] Mohon tunggu beberapa saat...\n"

if ! printf '%s\n' "$PROMPT" | ollama run "$MODEL_NAME" > "$FILE_LAPORAN" 2>/dev/null; then
  echo "Error: Analisis gagal dijalankan oleh Ollama."
  echo "Periksa model '$MODEL_NAME' dengan perintah: ollama list"
  exit 1
fi

if command -v glow >/dev/null 2>&1; then
  echo -e "================================================================================="
  echo -e "[+] Analisis Selesai! 🎉"
  echo -e "[+] Laporan Anda telah disimpan di: $FILE_LAPORAN"
  echo -e "[!] Untuk dibaca dengan rapi: glow $FILE_LAPORAN"
else
  echo -e "================================================================================="
  echo -e "[+] Analisis Selesai! 🎉"
  echo -e "[+] Laporan Anda telah disimpan di: $FILE_LAPORAN"
  echo -e "[!] Instal glow untuk tampilan markdown yang lebih rapi: sudo apt install glow -y"
fi
