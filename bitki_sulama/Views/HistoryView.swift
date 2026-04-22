//
//  HistoryView.swift
//  bitki_sulama
//
//  Geçmiş kayıtları görüntüleme ekranı
//

import SwiftUI

struct HistoryView: View {
    @StateObject private var viewModel = HistoryViewModel()
    @Environment(\.dismiss) var dismiss
    @State private var selectedTab = 0
    
    var body: some View {
        NavigationView {
            TabView(selection: $selectedTab) {
                // Su Ölçümü Tab
                WateringHistoryTab(viewModel: viewModel)
                    .tabItem {
                        Label("Su Ölçümü", systemImage: "drop.fill")
                    }
                    .tag(0)
                
                // Nem Ölçümü Tab
                MoistureHistoryTab(viewModel: viewModel)
                    .tabItem {
                        Label("Nem Ölçümü", systemImage: "humidity")
                    }
                    .tag(1)
            }
            .navigationTitle("Kayıt Geçmişi")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Su Ölçümü Tab
struct WateringHistoryTab: View {
    @ObservedObject var viewModel: HistoryViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            // Filtre Picker
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "drop.fill")
                        .foregroundColor(.green)
                    Text("Sulama Kayıtları Filtresi")
                        .font(.headline)
                }
                Picker("Sulama Filtresi", selection: $viewModel.selectedWateringFilter) {
                    ForEach(HistoryViewModel.WateringFilter.allCases, id: \.self) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
            }
            .padding()
            .background(Color(.systemGray6))
            
            // İçerik
            List {
                wateringContent
            }
        }
    }
    
    private var wateringContent: some View {
        Group {
            if viewModel.wateringRecords.isEmpty {
                emptyStateView(
                    icon: "drop.fill",
                    title: "Henüz sulama kaydı yok",
                    message: "Sulama yaptığınızda kayıtlar burada görünecek"
                )
            } else {
                // Toplam kayıt sayısı
                HStack {
                    Text("Toplam: \(viewModel.wateringCount) kayıt")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .padding(.vertical, 4)
                
                // Kayıt listesi
                ForEach(viewModel.wateringRecords) { record in
                    HStack {
                        Image(systemName: "drop.fill")
                            .foregroundColor(.green)
                            .font(.title3)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(record.formattedDate)
                                .font(.headline)
                            
                            Text(record.formattedTime)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            Text(record.formattedDuration)
                                .font(.headline)
                                .foregroundColor(.green)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                // Temizle butonu
                Button(action: {
                    viewModel.clearWateringRecords()
                }) {
                    HStack {
                        Spacer()
                        Text("Sulama Kayıtlarını Sil")
                            .foregroundColor(.red)
                        Spacer()
                    }
                }
            }
        }
    }
    
    private func emptyStateView(icon: String, title: String, message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text(title)
                .font(.headline)
                .foregroundColor(.secondary)
            Text(message)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
}

// MARK: - Nem Ölçümü Tab
struct MoistureHistoryTab: View {
    @ObservedObject var viewModel: HistoryViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            // Filtre Picker
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "humidity")
                        .foregroundColor(.blue)
                    Text("Nem Ölçümleri Filtresi")
                        .font(.headline)
                }
                Picker("Nem Filtresi", selection: $viewModel.selectedMoistureFilter) {
                    ForEach(HistoryViewModel.MoistureFilter.allCases, id: \.self) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
            }
            .padding()
            .background(Color(.systemGray6))
            
            // İçerik
            List {
                moistureContent
            }
        }
    }
    
    private var moistureContent: some View {
        Group {
            if viewModel.moistureReadings.isEmpty {
                emptyStateView(
                    icon: "humidity",
                    title: "Henüz nem ölçümü yok",
                    message: "Nem ölçümü yaptığınızda kayıtlar burada görünecek"
                )
            } else {
                // Toplam ölçüm sayısı
                HStack {
                    Text("Toplam: \(viewModel.moistureCount) ölçüm")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .padding(.vertical, 4)
                
                // Ölçüm listesi
                ForEach(viewModel.moistureReadings) { reading in
                    HStack {
                        Image(systemName: "humidity")
                            .foregroundColor(.blue)
                            .font(.title3)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(reading.formattedDate)
                                .font(.headline)
                            
                            Text(reading.formattedTime)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            HStack(spacing: 4) {
                                Text("\(reading.moisturePercent)")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(moistureColor(reading.moisturePercent))
                                Text("%")
                                    .font(.title3)
                                    .foregroundColor(.secondary)
                            }
                            
                            Text("Ham: \(reading.moistureValue)")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                // Temizle butonu
                Button(action: {
                    viewModel.clearMoistureReadings()
                }) {
                    HStack {
                        Spacer()
                        Text("Nem Kayıtlarını Sil")
                            .foregroundColor(.red)
                        Spacer()
                    }
                }
            }
        }
    }
    
    private func emptyStateView(icon: String, title: String, message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text(title)
                .font(.headline)
                .foregroundColor(.secondary)
            Text(message)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
    
    // Nem seviyesine göre renk belirle
    private func moistureColor(_ percent: Int) -> Color {
        if percent < 30 {
            return .red // Çok kuru
        } else if percent < 60 {
            return .orange // Orta
        } else {
            return .green // İyi
        }
    }
}
