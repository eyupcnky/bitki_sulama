//
//  BluetoothManager.swift
//  bitki_sulama
//
//  ESP32 ile Bluetooth iletişimi için manager sınıfı
//

import Foundation
import CoreBluetooth
import Combine

class BluetoothManager: NSObject, ObservableObject {
    // MARK: - Published Properties
    @Published var isScanning = false
    @Published var discoveredDevices: [CBPeripheral] = []
    @Published var connectedDevice: CBPeripheral?
    @Published var isConnected = false
    @Published var connectionStatus: String = "Bağlantı Yok"
    @Published var receivedData: String = ""
    @Published var moistureValue: Int = 0 // Nem değeri (0-4095 arası)
    
    // MARK: - Bluetooth Properties
    private var centralManager: CBCentralManager!
    private var characteristic: CBCharacteristic?
    
    // ESP32 için servis ve karakteristik UUID'leri
    // ESP32 kodundaki UUID'lerle eşleştirildi
    let serviceUUID = CBUUID(string: "4fafc201-1fb5-459e-8fcc-c5c9c331914b")
    let characteristicUUID = CBUUID(string: "beb5483e-36e1-4688-b7f5-ea07361b26a8")
    
    override init() {
        super.init()
        centralManager = CBCentralManager(delegate: self, queue: nil)
    }
    
    // MARK: - Bluetooth Methods
    
    /// Bluetooth cihazlarını taramaya başla
    func startScanning() {
        guard centralManager.state == .poweredOn else {
            connectionStatus = "Bluetooth kapalı"
            return
        }
        
        isScanning = true
        discoveredDevices.removeAll()
        // ESP32'ler genellikle BLE (Bluetooth Low Energy) kullanır
        centralManager.scanForPeripherals(withServices: nil, options: [CBCentralManagerScanOptionAllowDuplicatesKey: false])
        connectionStatus = "Cihazlar taranıyor..."
    }
    
    /// Taramayı durdur
    func stopScanning() {
        isScanning = false
        centralManager.stopScan()
        connectionStatus = "Tarama durduruldu"
    }
    
    /// Cihaza bağlan
    func connect(to peripheral: CBPeripheral) {
        stopScanning()
        peripheral.delegate = self
        centralManager.connect(peripheral, options: nil)
        connectionStatus = "Bağlanılıyor..."
    }
    
    /// Bağlantıyı kes
    func disconnect() {
        if let peripheral = connectedDevice {
            centralManager.cancelPeripheralConnection(peripheral)
        }
    }
    
    // MARK: - Data Transmission
    
    /// ESP32'ye komut gönder
    func sendCommand(_ command: String) {
        guard let characteristic = characteristic,
              let data = command.data(using: .utf8) else {
            print("Karakteristik bulunamadı veya veri dönüştürülemedi")
            return
        }
        
        connectedDevice?.writeValue(data, for: characteristic, type: .withResponse)
        print("Komut gönderildi: \(command)")
    }
    
    /// Sulama komutu gönder (ESP32 koduna göre "1:DURATION" formatında gönderir)
    func startWatering(duration: Int) {
        // ESP32 koduna süre ile birlikte komut gönder (örn: "1:5" = 5 saniye)
        let command = "1:\(duration)"
        sendCommand(command)
        
        // Sulama kaydını oluştur
        let record = WateringRecord(duration: duration)
        DataManager.shared.saveWateringRecord(record)
        print("Sulama kaydı oluşturuldu: \(duration) saniye")
    }
    
    /// Sulamayı durdur (ESP32 koduna göre "0" gönderir - pompa pin'i HIGH yapılır)
    func stopWatering() {
        // ESP32 kodunda "0" gönderilince pompa hemen kapanır
        sendCommand("0")
    }
    
    /// Nem ölçümü iste (ESP32 koduna göre "2" gönderir)
    func requestMoisture() {
        // ESP32 kodunda "2" gönderilince hemen nem ölçümü yapılıp gönderilir
        sendCommand("2")
    }
}

// MARK: - CBCentralManagerDelegate
extension BluetoothManager: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            connectionStatus = "Bluetooth hazır"
        case .poweredOff:
            connectionStatus = "Bluetooth kapalı"
            isConnected = false
        case .unauthorized:
            connectionStatus = "Bluetooth izni yok"
        case .unsupported:
            connectionStatus = "Bluetooth desteklenmiyor"
        case .resetting:
            connectionStatus = "Bluetooth sıfırlanıyor"
        case .unknown:
            connectionStatus = "Bluetooth durumu bilinmiyor"
        @unknown default:
            connectionStatus = "Bilinmeyen durum"
        }
    }
    
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        // ESP32 cihazlarını filtrele (BitkiRobotu isimli cihazı öncelikle göster)
        if !discoveredDevices.contains(peripheral) {
            // ESP32 kodunda cihaz adı "BitkiRobotu" olarak ayarlanmış
            let deviceName = peripheral.name ?? ""
            
            // "BitkiRobotu" isimli cihazı listenin başına ekle
            if deviceName == "BitkiRobotu" {
                discoveredDevices.insert(peripheral, at: 0)
            } else {
                discoveredDevices.append(peripheral)
            }
        }
    }
    
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        connectedDevice = peripheral
        isConnected = true
        let deviceName = peripheral.name ?? "Bilinmeyen Cihaz"
        connectionStatus = "Bağlandı: \(deviceName)"
        
        // Servisleri keşfet
        peripheral.discoverServices([serviceUUID])
    }
    
    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        connectionStatus = "Bağlantı hatası: \(error?.localizedDescription ?? "Bilinmeyen")"
        isConnected = false
    }
    
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        connectedDevice = nil
        isConnected = false
        characteristic = nil
        
        if let error = error {
            connectionStatus = "Bağlantı kesildi: \(error.localizedDescription)"
        } else {
            connectionStatus = "Bağlantı kesildi"
        }
    }
}

// MARK: - CBPeripheralDelegate
extension BluetoothManager: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard let services = peripheral.services else { return }
        
        for service in services {
            if service.uuid == serviceUUID {
                // Karakteristikleri keşfet
                peripheral.discoverCharacteristics([characteristicUUID], for: service)
            }
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        guard let characteristics = service.characteristics else { return }
        
        for char in characteristics {
            if char.uuid == characteristicUUID {
                characteristic = char
                // Bildirimleri aktif et (ESP32'den veri almak için)
                peripheral.setNotifyValue(true, for: char)
                connectionStatus = "Hazır - Komut gönderebilirsiniz"
            }
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard let data = characteristic.value,
              let string = String(data: data, encoding: .utf8) else { return }
        
        DispatchQueue.main.async {
            self.receivedData = string
            
            // ESP32'den gelen nem değerini parse et (0-4095 arası)
            if let moisture = Int(string.trimmingCharacters(in: .whitespacesAndNewlines)) {
                self.moistureValue = moisture
                print("ESP32'den nem değeri alındı: \(moisture)")
                
                // Nem ölçümünü kaydet
                let reading = MoistureReading(moistureValue: moisture)
                DataManager.shared.saveMoistureReading(reading)
                print("Nem ölçümü kaydedildi: \(reading.moisturePercent)%")
            } else {
                print("ESP32'den veri alındı: \(string)")
            }
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: Error?) {
        if let error = error {
            print("Yazma hatası: \(error.localizedDescription)")
        } else {
            print("Komut başarıyla gönderildi")
        }
    }
}
