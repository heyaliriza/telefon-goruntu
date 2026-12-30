<p align="center"><img src="docs/gorseller/kapak.png" alt="Telefon Görüntü: ekranı kırık telefonu Mac'te gör ve kullan"></p>

<p align="center">
  <a href="https://github.com/heyaliriza/telefon-goruntu/actions/workflows/dene.yml"><img src="https://img.shields.io/github/actions/workflow/status/heyaliriza/telefon-goruntu/dene.yml?style=for-the-badge&label=testler" alt="Testler"></a>
  <img src="https://img.shields.io/badge/macOS-2563eb?style=for-the-badge&logo=apple&logoColor=white" alt="macOS">
  <img src="https://img.shields.io/badge/Android-22c55e?style=for-the-badge&logo=android&logoColor=white" alt="Android">
  <img src="https://img.shields.io/badge/Bash-7c3aed?style=for-the-badge&logo=gnubash&logoColor=white" alt="Bash">
  <a href="LICENSE"><img src="https://img.shields.io/badge/lisans-MIT-db2777?style=for-the-badge" alt="MIT"></a>
</p>

<p align="center"><a href="#-kurulum">Kurulum</a> · <a href="#-ekranı-kırık-telefonda-ilk-izin">Kırık ekran</a> · <a href="#-nasıl-çalışır">Nasıl çalışır</a> · <a href="#-sorun-çıkarsa">Sorun çıkarsa</a> · <a href="#-gizlilik-ve-güvenlik">Güvenlik</a> · <a href="#-english">English</a></p>

**Telefon Görüntü**, Android telefonunun ekranını USB kablosuyla Mac'te açar; telefonu fare ve klavyeyle oradan kullanırsın.
İki ekranı da kırılan Galaxy Z Flip4'üm için yazdım. Görüntüyü açık kaynaklı [scrcpy](https://github.com/Genymobile/scrcpy) taşır.
Bu betik kabloyu bekler, ekranı açar, bağlantı kopunca geri getirir ve ne yapman gerektiğini Türkçe söyler.

## ✨ Neler yapar?

| Özellik | Nasıl |
|---|---|
| 🔌 **Takınca açılır** | Pencere açık dursun yeter; kabloyu taktığın anda telefonun ekranı gelir. |
| ⚡ **Kopunca geri gelir** | Kablo gevşerse ya da telefon yeniden başlarsa bekler, bağlanınca yeniden açar. |
| 💬 **Durumu söyler** | İzin mi bekliyor, yanıt mı vermiyor, hata ayıklama mı kapalı: ayrı ayrı yazar. |
| 📱 **Birden çok telefon** | Modellerini listeler, hangisini açacağını sorar. |
| 🔎 **scrcpy'yi bulur** | Homebrew'dan ya da ev klasöründen; birkaç sürüm varsa en yenisini seçer. |
| 🛑 **Takılıp kalmaz** | Ekran üç kez açılamazsa durur ve nedeni ekranda bırakır. |

<p align="center"><img src="docs/gorseller/terminal.png" alt="Terminalde durum yazıları ve yanında telefonun ekranı"></p>

## 🚀 Kurulum

**Gerekenler:** Mac, veri taşıyan bir USB kablosu ve USB hata ayıklaması açık bir Android telefon.

1. scrcpy ve adb'yi [Homebrew](https://brew.sh) ile kur:

   ```bash
   brew install scrcpy && brew install --cask android-platform-tools
   ```

2. Betiği indir ve çalıştır:

   ```bash
   git clone https://github.com/heyaliriza/telefon-goruntu.git && cd telefon-goruntu && ./telefon-goruntu.command
   ```

3. Telefonu tak. İlk seferde telefonda **Bu bilgisayara her zaman izin ver**'i işaretleyip **İzin ver**'e dokun.

Sonraki seferlerde Finder'da `telefon-goruntu.command` dosyasına çift tıklaman yeter.

> [!TIP]
> scrcpy'nin seçenekleri aynen geçer. Kırık ekranın ışığını kapatıp pili korumak için: `./telefon-goruntu.command --turn-screen-off`

## 🩹 Ekranı kırık telefonda ilk izin

İşin zor kısmı burası: USB hata ayıklamayı açmak için ekrana dokunmak gerekir, ama ekran yok.
Çözüm, telefona klavye verip onu konuşturmak.

<p align="center"><img src="docs/gorseller/kirik-ekran.png" alt="Ekranı görmeden ilk izni vermenin beş adımı"></p>

📖 Tuş tuş anlatım: **[Kırık ekran kılavuzu](docs/KIRIK-EKRAN.md)**

## 🧭 Nasıl çalışır?

```mermaid
flowchart TB
    A[🔎 scrcpy bulunur] --> B{🔌 Telefon takılı mı?}
    B -- hayır --> C[💬 Durumu yaz, 2 sn bekle]
    C --> B
    B -- evet --> D[📱 Ekranı aç]
    D -- kablo koptu --> B
    D -- pencere kapandı --> E[⏸️ Enter ya da kablo beklenir]
    E --> B

    classDef mavi fill:#2563eb,stroke:#1e3a8a,color:#fff
    classDef sari fill:#fbbf24,stroke:#b45309,color:#2b1c00
    classDef yesil fill:#22c55e,stroke:#15803d,color:#04210f
    class A,B mavi
    class C,E sari
    class D yesil
```

<p align="center"><img src="docs/gorseller/durumlar.png" alt="Betiğin tanıdığı altı durum"></p>

Tek dosyalık bir Bash betiğidir. Telefona uygulama kurmaz; scrcpy küçük sunucusunu geçici olarak kopyalar.

## 🆘 Sorun çıkarsa

| Ne görüyorsun? | Ne yapmalı? |
|---|---|
| **Telefon bekleniyor** ama kablo takılı | Kablo yalnızca şarj ediyor olabilir, veri taşıyan bir kablo dene. |
| **USB hata ayıklama kapalı görünüyor** | [Kırık ekran kılavuzundaki](docs/KIRIK-EKRAN.md) adımlarla aç. |
| **Yanıt vermiyor** | Kabloyu çıkarıp tak; sürerse telefonu yeniden başlat. |
| `adb server version … doesn't match` | Android Studio başka bir adb kullanıyor. Zararsızdır, ama iki adb birbirini kapatabilir. |
| macOS dosyayı açmıyor | Terminal'den `bash telefon-goruntu.command` ile çalıştır. |

## 🔒 Gizlilik ve güvenlik

- Betik internete bağlanmaz, hiçbir şey kaydetmez. Görüntü kablodan Mac'ine gelir.
- **Her zaman izin ver** dediğin Mac, telefona tam erişir. Bunu yalnızca kendi telefonunda ve kendi Mac'inde yap.
- İşin bitince telefonda *Geliştirici seçenekleri → USB hata ayıklama yetkilerini iptal et* ile izni geri alabilirsin.
- Ekran kilidini aşmaz: PIN'i ya da deseni bilmen gerekir.

## 🧪 Durum

| Ne denendi? | Sonuç |
|---|:---:|
| Betik, sahte telefonlarla (13 test) | ✅ |
| Seçenekler, scrcpy 5.2 ile | ✅ |
| Bu sürüm, gerçek telefonla | ⏳ henüz denenmedi |

Testleri kendin çalıştırabilirsin, telefon gerekmez: `./tests/dene.sh`

## 🌍 English

**Telefon Görüntü** ("Phone Screen") is a small macOS script that shows your Android phone's screen on your Mac over USB, using
[scrcpy](https://github.com/Genymobile/scrcpy). I wrote it for a Galaxy Z Flip4 with two broken displays. It waits for the cable, opens the
screen, reopens it after a disconnect, asks which phone to use when several are plugged in, and explains (in Turkish) what is wrong when it can't
connect. Run `./telefon-goruntu.command`; any scrcpy options you add are passed through.

## Lisans

[MIT](LICENSE). scrcpy ayrı bir projedir (Genymobile, Apache-2.0) ve bu depoda yer almaz. Görseller temsili çizimlerdir.
Galaxy ve Android sahiplerinin markalarıdır; bu projenin Samsung, Google ya da Genymobile ile bağı yoktur.

<p align="center"><a href="https://heyaliriza.com/projeler/telefon-goruntu"><b>heyaliriza.com</b></a> · Türkiye'de 💙 ile yapıldı</p>
