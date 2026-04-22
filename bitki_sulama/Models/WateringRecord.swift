//
//  WateringRecord.swift
//  bitki_sulama
//
//  Sulama kaydı veri modeli
//

import Foundation

struct WateringRecord: Codable, Identifiable {
    let id: UUID
    let date: Date
    let duration: Int? // Süre (saniye) - opsiyonel, başlat/durdur için
    
    init(duration: Int? = nil) {
        self.id = UUID()
        self.date = Date()
        self.duration = duration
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
    
    // Süre formatı
    var formattedDuration: String {
        if let duration = duration {
            return "\(duration) saniye"
        } else {
            return "Manuel kontrol"
        }
    }
}
