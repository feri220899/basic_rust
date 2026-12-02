#!/usr/bin/env bash
# Cek latihan di src/bin/ lalu update checklist & progres di BELAJAR_RUST.md
#
#   ./cek.sh              cek semua latihan
#   ./cek.sh l04_2 l05_1  cek latihan tertentu (tampilkan detail error)
#   ./cek.sh bab 4        cek semua latihan di Bab 4 (bab 22 = proyek)

set -uo pipefail
cd "$(dirname "$0")" || exit 1

DOK="BELAJAR_RUST.html"
[[ -f $DOK ]] || { echo "File $DOK tidak ditemukan"; exit 1; }
command -v cargo >/dev/null || { echo "cargo tidak ditemukan di PATH"; exit 1; }

HIJAU=$'\e[32m'; MERAH=$'\e[31m'; KUNING=$'\e[33m'; ABU=$'\e[90m'; TEBAL=$'\e[1m'; RESET=$'\e[0m'

mapfile -t SEMUA < <(grep -oE '<li class="latihan" data-id="[a-z0-9_]+"' "$DOK" | sed -E 's/.*data-id="([a-z0-9_]+)"/\1/')

DETAIL=0
TARGET=()
if [[ $# -eq 0 ]]; then
    TARGET=("${SEMUA[@]}")
elif [[ $1 == "bab" ]]; then
    [[ ${2:-} =~ ^[0-9]+$ ]] || { echo "Pemakaian: ./cek.sh bab <nomor>"; exit 1; }
    n=$(printf '%02d' "$((10#$2))")
    if [[ $n == "22" ]]; then prefix="p"; else prefix="l${n}_"; fi
    for id in "${SEMUA[@]}"; do
        [[ $id == "$prefix"* ]] && TARGET+=("$id")
    done
    [[ ${#TARGET[@]} -gt 0 ]] || { echo "Tidak ada latihan untuk bab $2"; exit 1; }
    DETAIL=1
else
    for id in "$@"; do
        if printf '%s\n' "${SEMUA[@]}" | grep -qx "$id"; then
            TARGET+=("$id")
        else
            echo "${KUNING}ID '$id' tidak ada di $DOK${RESET}"
        fi
    done
    DETAIL=1
fi

LOG=$(mktemp)
trap 'rm -f "$LOG"' EXIT

n_lulus=0; n_gagal=0; n_todo=0; n_belum=0

tandai() {
    local centang=""
    [[ $2 == "x" ]] && centang=" checked"
    sed -i -E "s/(<li class=\"latihan\" data-id=\"$1\"><input type=\"checkbox\" disabled)( checked)?>/\1$centang>/" "$DOK"
}

for id in "${TARGET[@]}"; do
    file="src/bin/$id.rs"
    if [[ ! -f $file ]]; then
        tandai "$id" " "
        n_belum=$((n_belum + 1))
        [[ $DETAIL -eq 1 ]] && echo "⬜ ${ABU}$id  belum dibuat ($file)${RESET}"
        continue
    fi

    if grep -q 'todo!(' "$file"; then
        tandai "$id" " "
        n_todo=$((n_todo + 1))
        echo "📝 ${KUNING}$id  masih ada todo!() (baris: $(grep -n 'todo!(' "$file" | cut -d: -f1 | paste -sd, -))${RESET}"
        continue
    fi

    printf '⏳ %s ...\r' "$id"
    if cargo test --quiet --bin "$id" >"$LOG" 2>&1; then
        tandai "$id" "x"
        n_lulus=$((n_lulus + 1))
        echo "✅ ${HIJAU}$id  lulus${RESET}      "
    else
        tandai "$id" " "
        n_gagal=$((n_gagal + 1))
        if grep -q 'test result' "$LOG"; then
            jenis="test"
            echo "❌ ${MERAH}$id  ada test yang gagal${RESET}      "
        else
            jenis="compile"
            echo "❌ ${MERAH}$id  gagal compile${RESET}      "
        fi
        if [[ $DETAIL -eq 1 ]]; then
            echo "${ABU}---------------------------------------------${RESET}"
            if [[ $jenis == "test" ]]; then
                awk '/^failures:/{f=1} f{print} /^test result/{exit}' "$LOG"
            else
                grep -v '^warning\|^ *= note: `#\[warn' "$LOG" | awk '/^error/{f=1} f{print}' | head -n 80
            fi
            echo "${ABU}---------------------------------------------${RESET}"
        else
            echo "   ${ABU}detail: ./cek.sh $id${RESET}"
        fi
    fi
done

total=${#SEMUA[@]}
selesai=$(grep -cE '<li class="latihan" data-id="[a-z0-9_]+"><input type="checkbox" disabled checked>' "$DOK")
persen=$((selesai * 100 / total))
isi=$((selesai * 20 / total))
bar=""
for ((i = 0; i < 20; i++)); do
    if ((i < isi)); then bar+="█"; else bar+="░"; fi
done
sed -i -E "s|<!-- PROGRES -->.*<!-- /PROGRES -->|<!-- PROGRES --><p class=\"progres\"><strong>Progres: $selesai/$total latihan ($persen%)</strong> <progress max=\"$total\" value=\"$selesai\"></progress> <code>$bar</code></p><!-- /PROGRES -->|" "$DOK"

echo
echo "${TEBAL}Dicek:${RESET} ${#TARGET[@]}  ✅ $n_lulus  ❌ $n_gagal  📝 $n_todo  ⬜ $n_belum"
echo "${TEBAL}Progres total:${RESET} $selesai/$total ($persen%)  $bar"
