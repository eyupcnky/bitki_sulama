//
//  DataManager.swift
//  bitki_sulama
//
//  Nem ölçümlerini kaydetme ve yükleme
//

import Foundation
import Combine

class DataManager: ObservableObject {
    static let shared = DataManager()
    
    @Published var moistureReadings: [MoistureReading] = []
    @Published var wateringRecords: [WateringRecord] = []
    
    private let moistureKey = "moistureReadings"
    private let wateringKey = "wateringRecords"
    
    private init() {
        loadMoistureReadings()
        loadWateringRecords()
    }
    
    // MARK: - Nem Ölçümleri
    
    // Nem ölçümünü kaydet
    func saveMoistureReading(_ reading: MoistureReading) {
        moistureReadings.insert(reading, at: 0) // En yeni ölçümü başa ekle
        saveMoistureToStorage()
    }
    
    // Tüm nem ölçümlerini kaydet
    private func saveMoistureToStorage() {
        if let encoded = try? JSONEncoder().encode(moistureReadings) {
            UserDefaults.standard.set(encoded, forKey: moistureKey)
        }
    }
    
    // Kaydedilmiş nem ölçümlerini yükle
    private func loadMoistureReadings() {
        if let data = UserDefaults.standard.data(forKey: moistureKey),
           let decoded = try? JSONDecoder().decode([MoistureReading].self, from: data) {
            moistureReadings = decoded
        }
    }
    
    // Tüm nem ölçümlerini sil
    func clearMoistureReadings() {
        moistureReadings.removeAll()
        UserDefaults.standard.removeObject(forKey: moistureKey)
    }
    
    // MARK: - Sulama Kayıtları
    
    // Sulama kaydını kaydet
    func saveWateringRecord(_ record: WateringRecord) {
        wateringRecords.insert(record, at: 0) // En yeni kaydı başa ekle
        saveWateringToStorage()
    }
    
    // Tüm sulama kayıtlarını kaydet
    private func saveWateringToStorage() {
        if let encoded = try? JSONEncoder().encode(wateringRecords) {
            UserDefaults.standard.set(encoded, forKey: wateringKey)
        }
    }
    
    // Kaydedilmiş sulama kayıtlarını yükle
    private func loadWateringRecords() {
        if let data = UserDefaults.standard.data(forKey: wateringKey),
           let decoded = try? JSONDecoder().decode([WateringRecord].self, from: data) {
            wateringRecords = decoded
        }
    }
    
    // Tüm sulama kayıtlarını sil
    func clearWateringRecords() {
        wateringRecords.removeAll()
        UserDefaults.standard.removeObject(forKey: wateringKey)
    }
    
    // MARK: - Genel
    
    // Tüm kayıtları sil
    func clearAllRecords() {
        clearMoistureReadings()
        clearWateringRecords()
    }
}
