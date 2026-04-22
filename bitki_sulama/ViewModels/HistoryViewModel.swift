//
//  HistoryViewModel.swift
//  bitki_sulama
//
//  Geçmiş kayıtları için ViewModel
//

import Foundation
import Combine

class HistoryViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var selectedMoistureFilter: MoistureFilter = .all
    @Published var selectedWateringFilter: WateringFilter = .all
    
    // MARK: - Dependencies
    private let dataManager: DataManager
    
    // MARK: - Computed Properties
    var moistureReadings: [MoistureReading] {
        let allReadings = dataManager.moistureReadings
        return filterMoistureReadings(allReadings)
    }
    
    var wateringRecords: [WateringRecord] {
        let allRecords = dataManager.wateringRecords
        return filterWateringRecords(allRecords)
    }
    
    var moistureCount: Int {
        moistureReadings.count
    }
    
    var wateringCount: Int {
        wateringRecords.count
    }
    
    // MARK: - Enums
    enum MoistureFilter: String, CaseIterable {
        case all = "Tümü"
        case low = "Düşük (<30%)"
        case medium = "Orta (30-60%)"
        case high = "Yüksek (>60%)"
    }
    
    enum WateringFilter: String, CaseIterable {
        case all = "Tümü"
        case today = "Bugün"
        case week = "Bu Hafta"
        case month = "Bu Ay"
    }
    
    // MARK: - Initialization
    private var cancellables = Set<AnyCancellable>()
    
    init(dataManager: DataManager = DataManager.shared) {
        self.dataManager = dataManager
        
        // DataManager değişikliklerini dinle
        dataManager.$moistureReadings
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
        
        dataManager.$wateringRecords
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Filter Methods
    private func filterMoistureReadings(_ readings: [MoistureReading]) -> [MoistureReading] {
        switch selectedMoistureFilter {
        case .all:
            return readings
        case .low:
            return readings.filter { $0.moisturePercent < 30 }
        case .medium:
            return readings.filter { $0.moisturePercent >= 30 && $0.moisturePercent <= 60 }
        case .high:
            return readings.filter { $0.moisturePercent > 60 }
        }
    }
    
    private func filterWateringRecords(_ records: [WateringRecord]) -> [WateringRecord] {
        let calendar = Calendar.current
        let now = Date()
        
        switch selectedWateringFilter {
        case .all:
            return records
        case .today:
            return records.filter { calendar.isDateInToday($0.date) }
        case .week:
            let weekAgo = calendar.date(byAdding: .day, value: -7, to: now) ?? now
            return records.filter { $0.date >= weekAgo }
        case .month:
            let monthAgo = calendar.date(byAdding: .month, value: -1, to: now) ?? now
            return records.filter { $0.date >= monthAgo }
        }
    }
    
    // MARK: - Actions
    func clearMoistureReadings() {
        dataManager.clearMoistureReadings()
    }
    
    func clearWateringRecords() {
        dataManager.clearWateringRecords()
    }
    
    func clearAllRecords() {
        dataManager.clearAllRecords()
    }
}
