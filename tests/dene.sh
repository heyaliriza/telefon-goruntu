#!/bin/bash
# Betiği sahte adb ve scrcpy ile dener; telefon gerekmez.
cd "$(dirname "$0")/.." || exit 1
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
gecen=0 kalan=0

sahte() { # klasör, scrcpy çıkış kodu
  mkdir -p "$1"; touch "$1/scrcpy-server"; echo "$2" > "$1/cikis"
  cat > "$1/adb" <<'A'
#!/bin/bash
d=$(dirname "$0"); [ "$1" = devices ] || exit 0
echo "List of devices attached"; s=$(ls "$d"/durum.* 2>/dev/null | sort -t. -k2 -n | head -1)
[ -n "$s" ] || s=$d/son; cat "$s"
A
  cat > "$1/scrcpy" <<'S'
#!/bin/bash
d=$(dirname "$0"); echo "SCRCPY $*"; s=$(ls "$d"/durum.* 2>/dev/null | sort -t. -k2 -n | head -1); rm -f "$s"; exit "$(cat "$d/cikis")"
S
  chmod +x "$1/adb" "$1/scrcpy"
}
calistir() { # klasör, saniye, girdi, seçenekler...
  local k=$1 sn=$2 girdi=$3 p; shift 3
  { printf "$girdi"; sleep "$sn"; } | BEKLE=0.2 SCRCPY_KLASORU=$k /bin/bash ./telefon-goruntu.command "$@" > "$k/cikti" 2>&1 & p=$!
  sleep "$sn"; pkill -P $p 2>/dev/null; kill $p 2>/dev/null; wait $p 2>/dev/null
}
bekle() { # ad, dosya, aranan ("!" ile başlarsa olmamalı)
  local tamam=1
  case $3 in '!'*) grep -qF -- "${3#!}" "$2" && tamam=0 ;; *) grep -qF -- "$3" "$2" || tamam=0 ;; esac
  if [ $tamam = 1 ]; then gecen=$((gecen + 1)); echo "✓ $1"; else kalan=$((kalan + 1)); echo "✗ $1"; sed 's/^/    /' "$2"; fi
}
A='AAA111 device usb:1-1 product:b4q model:SM_F721B device:b4q transport_id:1'
B='BBB222 device usb:1-2 product:tab model:Tablet_X device:tab transport_id:2'

k=$T/kopma; sahte $k 2; echo "$A" > $k/durum.1; : > $k/son; calistir $k 2 '' --turn-screen-off &
k=$T/iki; sahte $k 0; printf '%s\n%s\n' "$A" "$B" > $k/son; calistir $k 2 '2\n' &
k=$T/kapali; sahte $k 0; echo 'AAA111 offline usb:1-1 transport_id:1' > $k/son; calistir $k 1 '' &
k=$T/izinsiz; sahte $k 0; echo 'AAA111 unauthorized usb:1-1 transport_id:1' > $k/son; calistir $k 1 '' &
k=$T/oykunucu; sahte $k 0; echo 'emulator-5554 device product:sdk model:sdk_phone transport_id:3' > $k/son; calistir $k 1 '' &
k=$T/hatali; sahte $k 1; echo "$A" > $k/son; calistir $k 3 '' &
k=$T/enter; sahte $k 0; echo "$A" > $k/son; calistir $k 2 '\n' &
wait
bekle "telefon modeliyle birlikte açılır" $T/kopma/cikti "Telefon bağlandı (SM F721B)"
bekle "ek seçenekler scrcpy'ye geçer" $T/kopma/cikti "SCRCPY --serial=AAA111 --stay-awake --turn-screen-off"
bekle "kablo çıkınca bekler" $T/kopma/cikti "Bağlantı kesildi"
bekle "iki telefonda sorar" $T/iki/cikti "2) Tablet X"
bekle "seçilen telefon açılır" $T/iki/cikti "SCRCPY --serial=BBB222"
bekle "seçilmeyen telefon açılmaz" $T/iki/cikti "!SCRCPY --serial=AAA111"
bekle "offline ayrı söylenir" $T/kapali/cikti "yanıt vermiyor"
bekle "izin beklediği söylenir" $T/izinsiz/cikti "Telefon izin bekliyor"
bekle "öykünücü telefon sayılmaz" $T/oykunucu/cikti "!SCRCPY"
bekle "üç hatadan sonra durur" $T/hatali/cikti "Ekran üç kez açılamadı"
[ "$(grep -c SCRCPY $T/hatali/cikti)" = 3 ] && { gecen=$((gecen + 1)); echo "✓ sonsuz döngüye girmez"; } || { kalan=$((kalan + 1)); echo "✗ sonsuz döngüye girmez"; }
[ "$(grep -c SCRCPY $T/enter/cikti)" = 2 ] && { gecen=$((gecen + 1)); echo "✓ Enter yeniden açar"; } || { kalan=$((kalan + 1)); echo "✗ Enter yeniden açar"; cat $T/enter/cikti; }

# scrcpy'nin en yeni sürümü seçilir (boşluklu yolda da)
mkdir -p "$T/ev"; sahte "$T/ev/eski" 0; sahte "$T/ev/yeni sürüm" 0; : > "$T/ev/eski/son"; : > "$T/ev/yeni sürüm/son"
touch -t 202601010000 "$T/ev/eski/scrcpy-server"
{ sleep 1; } | HOME=$T/ev PATH=/usr/bin:/bin:/usr/sbin:/sbin BEKLE=0.2 /bin/bash ./telefon-goruntu.command > $T/ev/cikti 2>&1 & p=$!
sleep 1; kill $p 2>/dev/null; wait $p 2>/dev/null
bekle "en yeni scrcpy seçilir" $T/ev/cikti "scrcpy: $T/ev/yeni sürüm/scrcpy"

echo; echo "$gecen geçti, $kalan kaldı"; [ $kalan = 0 ]
