#!/bin/bash
# Telefon Görüntü: USB ile takılan Android telefonun ekranını Mac'te açar.
# Kablo çıkıp takıldıkça ekranı kendiliğinden yeniden açar. Görüntüyü scrcpy taşır.
#
# Kullanım: ./telefon-goruntu.command [scrcpy seçenekleri]      örnek: ./telefon-goruntu.command --turn-screen-off
# İsteğe bağlı: SCRCPY_KLASORU=/yol/scrcpy   ANDROID_SERIAL=telefonun-seri-numarası

BEKLE=${BEKLE:-2} # yoklamalar arasındaki saniye
son=
yaz() { [ "$1" = "$son" ] || echo "$1"; son=$1; }

uygun() { [ -x "$1/adb" ] && [ -x "$1/scrcpy" ] && [ -f "$1/scrcpy-server" ]; }

# Ev klasöründeki scrcpy klasörlerinden en yenisi. Betik hiçbirini çalıştırmaz, yalnızca dosya tarihine bakar.
klasorde_bul() {
  find ~ -maxdepth 6 \( -name '.*' -o -name Library -o -name Pictures -o -name Music -o -name Movies -o -name node_modules \) -prune \
    -o -type f -name scrcpy-server -print0 2>/dev/null | xargs -0 stat -f '%m %N' 2>/dev/null | sort -rn | cut -d' ' -f2- |
    while IFS= read -r dosya; do
      yer=$(dirname "$dosya")
      uygun "$yer" && echo "$yer" && break
    done
}

scrcpy_sec() {
  local burasi klasor
  burasi=$(cd "$(dirname "$0")" && pwd)
  if [ -n "$SCRCPY_KLASORU" ]; then klasor=$SCRCPY_KLASORU
  elif uygun "$burasi"; then klasor=$burasi
  elif command -v scrcpy >/dev/null && command -v adb >/dev/null; then
    ADB=$(command -v adb) SCRCPY=$(command -v scrcpy)
    return
  else klasor=$(klasorde_bul); fi
  while ! uygun "$klasor"; do
    echo "scrcpy bulunamadı. Kurmak için: brew install scrcpy && brew install --cask android-platform-tools"
    echo "İndirdiysen klasörünü bu pencereye sürükleyip Enter'a bas:"
    read -r klasor || exit 1
    # Finder'dan sürüklenen yolda boşluklar ters bölüyle gelir, sonda da boşluk kalır.
    klasor=$(printf '%s' "$klasor" | sed -e 's/[[:space:]]*$//' -e 's/\\\(.\)/\1/g')
  done
  ADB=$klasor/adb SCRCPY=$klasor/scrcpy
}

# USB'deki telefonlar, her satırda "seri durum". Öykünücüler ve Wi-Fi bağlantıları listelenmez.
telefonlar() {
  if [ -n "$ANDROID_SERIAL" ]; then "$ADB" devices -l 2>/dev/null | awk -v s="$ANDROID_SERIAL" '$1 == s { print $1, $2 }'
  else "$ADB" devices -l 2>/dev/null | awk '/ usb:/ { print $1, $2 }'; fi
}
durumu() { telefonlar | awk -v s="$1" '$1 == s { print $2 }'; }
model() { "$ADB" devices -l 2>/dev/null | awk -v s="$1" '$1 == s { for (i = 3; i <= NF; i++) if (sub(/^model:/, "", $i)) print $i }' | tr _ ' '; }

# Birden çok telefon takılıysa sorar; seçim, telefon takılı kaldıkça hatırlanır.
secilen=
telefon_sec() {
  local hazir=() seri i no
  while read -r seri; do [ -n "$seri" ] && hazir+=("$seri"); done < <(telefonlar | awk '$2 == "device" { print $1 }')
  for seri in "${hazir[@]}"; do [ "$seri" = "$secilen" ] && return 0; done
  secilen=
  [ ${#hazir[@]} -eq 0 ] && return 1
  if [ ${#hazir[@]} -eq 1 ]; then secilen=${hazir[0]}; return 0; fi
  echo "Birden çok telefon takılı:"
  for i in "${!hazir[@]}"; do echo "  $((i + 1))) $(model "${hazir[$i]}")"; done
  printf "Hangisi açılsın? (numara) "
  read -r no || exit 1
  case $no in '' | *[!0-9]*) return 1 ;; esac
  [ "$no" -ge 1 ] && [ "$no" -le ${#hazir[@]} ] && secilen=${hazir[$((no - 1))]}
}

enter_ya_da_cikarma() {
  while [ "$(durumu "$secilen")" = device ]; do read -r -t 2 && break; done
}

scrcpy_sec
echo "scrcpy: $SCRCPY"
export ADB # scrcpy de aynı adb'yi kullansın
"$ADB" start-server 2>/dev/null

yok=0 hata=0
while :; do
  if telefon_sec; then
    yok=0
    yaz "Telefon bağlandı ($(model "$secilen")), ekran açılıyor."
    basla=$SECONDS
    "$SCRCPY" --serial="$secilen" --stay-awake "$@"
    if [ $? -eq 0 ]; then
      hata=0
      yaz "Pencere kapandı. Yeniden açmak için Enter'a bas ya da kabloyu çıkarıp tak."
      enter_ya_da_cikarma
    elif [ $((SECONDS - basla)) -lt 5 ] && [ $((hata += 1)) -ge 3 ]; then
      hata=0
      yaz "Ekran üç kez açılamadı; nedeni yukarıda yazıyor. Yeniden denemek için Enter'a bas ya da kabloyu çıkarıp tak."
      enter_ya_da_cikarma
    else
      yaz "Bağlantı kesildi. Kablo takılınca ekran yeniden açılacak."
      sleep "$BEKLE"
    fi
    continue
  fi
  case $(telefonlar) in
    *unauthorized*)
      yok=0
      yaz "Telefon izin bekliyor: telefondaki pencerede 'Bu bilgisayara her zaman izin ver'i işaretleyip 'İzin ver'e dokun." ;;
    *offline*)
      yok=0
      yaz "Telefon görünüyor ama yanıt vermiyor. Kabloyu çıkarıp tak; sürerse telefonu yeniden başlat." ;;
    *)
      yok=$((yok + 1))
      if [ $yok -gt 7 ] && ioreg -p IOUSB -l -w0 2>/dev/null | grep -qiE 'SAMSUNG_Android|"USB Product Name" = "[^"]*(Android|Pixel)'; then
        yaz "Telefon takılı ama USB hata ayıklama kapalı görünüyor. Ekranı kırıksa: https://github.com/heyaliriza/telefon-goruntu/blob/main/docs/KIRIK-EKRAN.md"
      elif [ $yok -eq 1 ]; then
        yaz "Telefon bekleniyor. Kabloyu tak. (Durdurmak için Control + C)"
      fi ;;
  esac
  sleep "$BEKLE"
done
