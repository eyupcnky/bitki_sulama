//
//  MoistureReading.swift
//  bitki_sulama
//
//  Nem ölçümü veri modeli
//

import Foundation

struct MoistureReading: Codable, Identifiable {
    let id: UUID
    let date: Date
    let moistureValue: Int // Ham değer (0-4095)
    let moisturePercent: Int // Yüzde değer (0-100)
    
    init(moistureValue: Int) {
        self.id = UUID()
        self.date = Date()
        self.moistureValue = moistureValue
        // 0-4095 arası değeri 0-100 yüzdeye çevir
        self.moisturePercent = 100 - Int((Double(moistureValue) / 4095.0) * 100)
    }
    
    // Tarih formatı için
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: date)
    }
    
    // Sadece saat için
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: date)
    }
}
