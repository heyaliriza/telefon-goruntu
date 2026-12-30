# 🩹 Ekranı kırık telefonda USB hata ayıklamayı açmak

Ekran görünmüyor, dokunmatik çalışmıyor ama telefon açılıyor ve ses geliyorsa bu yolu dene. Telefona klavyeyle komut verirsin,
Android'in ekran okuyucusu **TalkBack** de ekrandakileri sana sesli okur.

![Beş adım](gorseller/kirik-ekran.png)

> [!IMPORTANT]
> Yalnızca kendi telefonunda kullan. Ekran kilidi varsa PIN'i ya da şifreyi klavyeyle yazabilmen gerekir; bu yol kilidi aşmaz.

> [!NOTE]
> Adımlar Google'ın ve scrcpy'nin belgelerinden derlendi, baştan sona tek seferde denenmedi. Menü adları Samsung One UI içindir;
> markaya ve sürüme göre değişebilir. Takıldığın yeri [bildirirsen](https://github.com/heyaliriza/telefon-goruntu/issues) düzeltirim.

## 1. Telefona klavye ver

**A) Mac'in klavyesiyle.** Telefonu kabloyla Mac'e tak ve çalıştır:

```bash
scrcpy --otg --shortcut-mod=rctrl
```

Açılan pencere öndeyken bastığın tuşlar telefona gider. Bu mod USB hata ayıklama istemez, ama görüntü de göstermez.

> [!TIP]
> `--shortcut-mod=rctrl` önemli: scrcpy normalde sol <kbd>Alt</kbd>'ı kendine ayırır ve telefona göndermez, TalkBack ise bu tuşu kullanır.
> Mac'te <kbd>Alt</kbd>, <kbd>Option ⌥</kbd> tuşudur. Fare pencereye kilitlenirse sağ <kbd>Control</kbd>'e bas; klavyende yoksa
> komuttaki `rctrl` yerine `rsuper` yaz ve sağ <kbd>⌘</kbd>'yi kullan.

**B) USB klavyeyle.** Kablolu klavyeyi USB-C (OTG) adaptörüyle telefona tak. Bluetooth klavye olmaz, eşleştirmek için ekran gerekir.

## 2. TalkBack'i aç

1. Sesli asistana **"TalkBack ayarlarını aç"** de. Asistan yalnızca ayar sayfasını açar, TalkBack'i kendisi açamaz.
2. <kbd>Tab</kbd>, sonra <kbd>Enter</kbd>: üstteki anahtara basar.
3. İzin penceresi çıkarsa <kbd>Enter</kbd>; olmazsa <kbd>Tab</kbd> ve yine <kbd>Enter</kbd>.
4. Telefon konuşmaya başladıysa tamam. Ses yoksa birkaç kez daha <kbd>Tab</kbd> ve <kbd>Enter</kbd> dene.

## 3. Dinleyerek gez

| Tuşlar | Ne yapar? |
|---|---|
| <kbd>Alt</kbd> + <kbd>→</kbd> / <kbd>←</kbd> | Sonraki / önceki öğe |
| <kbd>Alt</kbd> + <kbd>Enter</kbd> | Seç, aç |
| <kbd>Alt</kbd> + <kbd>Backspace</kbd> | Geri |
| <kbd>Alt</kbd> + <kbd>Ctrl</kbd> + <kbd>H</kbd> | Ana ekran |
| <kbd>Alt</kbd> + <kbd>Ctrl</kbd> + <kbd>N</kbd> | Bildirim paneli |

> [!NOTE]
> TalkBack 16.2 ve sonrasında **gelişmiş tuş düzeni** açık gelebilir. O zaman <kbd>Alt</kbd> yerine <kbd>Windows</kbd>
> (Mac klavyesinde <kbd>⌘</kbd>) kullanılır ve bazı kısayollar değişir.
> Tam liste: [Google'ın TalkBack klavye kısayolları](https://support.google.com/accessibility/android/answer/6110948).

## 4. Geliştirici seçeneklerini ve USB hata ayıklamayı aç

1. Bildirim panelini aç, "Ayarlar"a kadar ilerle ve seç.
2. **Telefon hakkında → Yazılım bilgileri → Yapım numarası**'na gel, yedi kez seç. Ekran kilidi varsa PIN ister.
3. Ayarlar'ın en altındaki **Geliştirici seçenekleri**'ne gir.
4. **USB hata ayıklama**'yı aç ve çıkan soruyu onayla.

> [!TIP]
> Samsung'da anahtar soluk görünüyor ya da açılmıyorsa sebep **Otomatik Engelleyici** olabilir:
> *Ayarlar → Güvenlik ve gizlilik → Otomatik Engelleyici*. Bu bir koruma özelliğidir; işin bitince yeniden aç.

## 5. Mac'e izin ver

1. scrcpy'nin OTG penceresini kapat, telefonu Mac'e bağlı bırak ve `./telefon-goruntu.command` çalıştır.
2. Betik **"Telefon izin bekliyor"** derse telefonda bir izin penceresi açılmıştır. Yeni bir Terminal penceresinde 1. adımdaki
   OTG komutunu çalıştırıp dinleyerek **Bu bilgisayara her zaman izin ver**'i işaretle, sonra **İzin ver**'i seç.
3. Ekran Mac'te açılır. 🎉 Artık TalkBack'i kapatabilirsin.

Bundan sonra kabloyu takman yeter.

## Bittiğinde

Telefonu satacak ya da servise vereceksen önce verilerini yedekle, sonra *Geliştirici seçenekleri → USB hata ayıklama yetkilerini
iptal et* ile bu izni kaldır.
