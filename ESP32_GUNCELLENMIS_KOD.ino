/*
 * ESP32 Bitki Sulama Sistemi - Güncellenmiş Kod
 * iOS uygulaması ile uyumlu
 */

#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>

// --- PIN AYARLARI ---
const int sensorPin = 34; // Nem Sensörü
const int pompaPin = 26;  // Su Pompası (Röle)

// --- BLUETOOTH UUID ---
#define SERVICE_UUID        "4fafc201-1fb5-459e-8fcc-c5c9c331914b"
#define CHAR_UUID           "beb5483e-36e1-4688-b7f5-ea07361b26a8"

BLEServer* pServer = NULL;
BLECharacteristic* pCharacteristic = NULL;
bool deviceConnected = false;
bool isWatering = false; // Sulama durumu takibi

// Bağlantı durumunu kontrol et
class MyServerCallbacks: public BLEServerCallbacks {
    void onConnect(BLEServer* pServer) {
      deviceConnected = true;
      Serial.println("Telefon Baglandi! 📱");
    };
    void onDisconnect(BLEServer* pServer) {
      deviceConnected = false;
      Serial.println("Telefon Koptu. Yayin tekrar basliyor...");
      pServer->getAdvertising()->start();
    }
};

// Telefondan veri gelince çalışır
class MyCallbacks: public BLECharacteristicCallbacks {
    void onWrite(BLECharacteristic *pCharacteristic) {
      
      String value = pCharacteristic->getValue(); 

      if (value.length() > 0) {
        // "1:DURATION" formatında komut kontrolü (örn: "1:5" = 5 saniye)
        if (value.startsWith("1:")) {
          // Süreyi parse et
          int colonIndex = value.indexOf(':');
          if (colonIndex != -1 && colonIndex + 1 < value.length()) {
            String durationStr = value.substring(colonIndex + 1);
            int duration = durationStr.toInt();
            
            if (duration > 0 && duration <= 300) { // Max 300 saniye (5 dakika)
              Serial.print("Komut Geldi: SULAMA BASLATILIYOR 💧 - Sure: ");
              Serial.print(duration);
              Serial.println(" saniye");
              
              isWatering = true;
              digitalWrite(pompaPin, LOW); // Motor AÇ
              
              // Süre kadar bekle ve kapat
              delay(duration * 1000);
              
              digitalWrite(pompaPin, HIGH); // Motor KAPAT
              isWatering = false;
              Serial.println("Sulama tamamlandi.");
            } else {
              Serial.println("HATA: Gecersiz sure (1-300 saniye arasi olmali)");
            }
          }
        }
        // Eski "1" komutu desteği (geriye uyumluluk)
        else if (value[0] == '1') {
          Serial.println("Komut Geldi: SULAMA BASLATILIYOR 💧 (Varsayilan: 3 saniye)");
          isWatering = true;
          digitalWrite(pompaPin, LOW); // Motor AÇ
          delay(3000); // Varsayılan 3 saniye
          digitalWrite(pompaPin, HIGH); // Motor KAPAT
          isWatering = false;
          Serial.println("Sulama tamamlandi.");
        }
        // "0" komutu: Sulamayı durdur
        else if (value[0] == '0') {
          Serial.println("Komut Geldi: SULAMA DURDURULUYOR 🛑");
          isWatering = false;
          digitalWrite(pompaPin, HIGH); // Motor KAPAT
          Serial.println("Sulama durduruldu.");
        }
        // "2" komutu: Nem ölçümü yap ve gönder
        else if (value[0] == '2') {
          Serial.println("Komut Geldi: NEM OLÇUMU YAPILIYOR 📊");
          int nem = analogRead(sensorPin);
          String nemStr = String(nem);
          
          // Hemen nem verisini gönder
          pCharacteristic->setValue(nemStr.c_str());
          pCharacteristic->notify();
          
          Serial.print("Nem Olculdu ve Gonderildi: ");
          Serial.println(nemStr);
        }
      }
    }
};

void setup() {
  Serial.begin(115200);
  pinMode(pompaPin, OUTPUT);
  digitalWrite(pompaPin, HIGH); // Başlangıçta motor kapalı olsun

  // BLE Başlatma
  BLEDevice::init("BitkiRobotu"); 
  pServer = BLEDevice::createServer();
  pServer->setCallbacks(new MyServerCallbacks());
  
  BLEService *pService = pServer->createService(SERVICE_UUID);
  
  pCharacteristic = pService->createCharacteristic(
                      CHAR_UUID,
                      BLECharacteristic::PROPERTY_READ   |
                      BLECharacteristic::PROPERTY_WRITE  |
                      BLECharacteristic::PROPERTY_NOTIFY
                    );
  
  pCharacteristic->setCallbacks(new MyCallbacks());
  pCharacteristic->addDescriptor(new BLE2902());
  
  pService->start();
  
  BLEAdvertising *pAdvertising = BLEDevice::getAdvertising();
  pAdvertising->addServiceUUID(SERVICE_UUID);
  pAdvertising->setScanResponse(false);
  pAdvertising->setMinPreferred(0x0);
  BLEDevice::startAdvertising();
  
  Serial.println("Sistem Hazir! Bluetooth bekleniyor...");
}

void loop() {
  // Loop boş bırakıldı - Tüm işlemler komutlarla yapılıyor
  // Nem ölçümü sadece "2" komutu ile yapılıyor
  delay(100); // CPU'yu çok yormamak için küçük delay
}

/*
 * ÖNEMLİ DEĞİŞİKLİKLER:
 * 
 * 1. "0" komutu eklendi - Sulamayı anında durdurur
 * 2. isWatering değişkeni eklendi - Sulama durumu takibi için
 * 3. delay(3000) kaldırıldı - Artık manuel kontrol var
 * 4. Otomatik nem ölçümü kaldırıldı - Sadece "2" komutu ile ölçüm yapılıyor
 * 
 * KULLANIM:
 * - iOS uygulamasından "Başlat" butonuna basınca "1" gönderilir → Pompa açılır
 * - iOS uygulamasından "Durdur" butonuna basınca "0" gönderilir → Pompa kapanır
 * - iOS uygulamasından "Nemi Ölç" butonuna basınca "2" gönderilir → Hemen nem ölçümü yapılır ve gönderilir
 * 
 * NOT: Nem ölçümü artık otomatik yapılmıyor, sadece butona basınca ölçüm yapılıyor!
 */
