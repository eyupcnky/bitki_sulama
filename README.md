# ESP32 Bitki Sulama (BLE) – BitkiRobotu

Bu repo, **ESP32 + nem sensörü + röle/pompa** ile çalışan ve **iOS uygulamasından Bluetooth (BLE)** üzerinden kontrol edilen bitki sulama sistemini içerir.

## Özellikler

- **BLE cihaz adı**: `BitkiRobotu`
- **Komutlarla kontrol**:
  - Pompa başlat / durdur
  - İsteğe bağlı **nem ölçümü** (otomatik ölçüm yok)
- **Süreli sulama** desteği: `1:saniye` (1–300 sn)

## Donanım

- ESP32
- Toprak nem sensörü (analog çıkış)
- Röle modülü + su pompası
- Harici güç (pompa için) + ortak GND

## Pinler (koddaki varsayılan)

- **Nem sensörü (analog)**: GPIO **34** (`sensorPin`)
- **Pompa rölesi**: GPIO **26** (`pompaPin`)

Not: Pompa kontrolü **aktif-LOW** olacak şekilde ayarlı:
- `digitalWrite(pompaPin, LOW)` → **Pompa AÇIK**
- `digitalWrite(pompaPin, HIGH)` → **Pompa KAPALI**

## BLE Servis / Karakteristik UUID

- **Service UUID**: `4fafc201-1fb5-459e-8fcc-c5c9c331914b`
- **Characteristic UUID**: `beb5483e-36e1-4688-b7f5-ea07361b26a8`
- Özellikler: **READ / WRITE / NOTIFY**

## Komut Protokolü

iOS uygulaması karakteristiğe yazar; ESP32 gerekirse aynı karakteristik üzerinden **notify** ile yanıt döner.

- **`"1:<SURE_SN>"`**: Süreli sulama başlatır (örn. `"1:5"` → 5 saniye).  
  - Geçerli aralık: **1–300** saniye
- **`"1"`**: Geriye uyumluluk için varsayılan **3 saniye** sulama
- **`"0"`**: Sulamayı durdurur (pompayı kapatır)
- **`"2"`**: Nem ölçer ve ölçümü **notify** ile gönderir (ham ADC değeri)

## Yazılım / Kurulum

### ESP32 (Arduino IDE)

1. Arduino IDE’de ESP32 kart desteğinin kurulu olduğundan emin ol.
2. `ESP32_GUNCELLENMIS_KOD.ino` dosyasını aç.
3. Kütüphaneler:
   - ESP32 BLE kütüphaneleri (`BLEDevice`, `BLEServer`, `BLEUtils`, `BLE2902`) – ESP32 core ile gelir.
4. Doğru kart/port seçip yükle.
5. Seri monitörde `Sistem Hazir! Bluetooth bekleniyor...` mesajını görmelisin.

### iOS Uygulaması (Xcode)

Repo içinde `bitki_sulama.xcodeproj` var. Projeyi Xcode ile açıp,
BLE tarama/bağlanma kısmında cihaz adını `BitkiRobotu` olarak görecek şekilde kullanabilirsin.

## Çalışma Mantığı (Önemli)

- `loop()` kasıtlı olarak “boş”; tüm işlemler BLE komutlarıyla tetikleniyor.
- `1:<süre>` komutu içinde **`delay(süre)`** kullanılıyor. Bu süre boyunca cihaz başka komutlara yanıt veremez.  
  Daha “anında durdur” davranışı istersen (özellikle `"0"` komutu için), `delay` yerine non-blocking zamanlayıcıya (millis tabanlı) geçmek gerekir.

## Sorun Giderme

- **Cihaz görünmüyor**: ESP32 yeniden başlat, telefonun Bluetooth’unu kapat/aç, reklam (advertising) açık mı seri monitörden kontrol et.
- **Pompa ters çalışıyor**: Rölen aktif-LOW/aktif-HIGH tipine göre `LOW/HIGH` mantığını değiştirmen gerekebilir.
- **Nem değeri anlamsız**: Sensörün analog çıkışını GPIO34’e doğru bağladığından ve ortak GND olduğundan emin ol.

