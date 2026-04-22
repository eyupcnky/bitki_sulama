"//
//  ContentView.swift
//  bitki_sulama
//
//  Created by Eyyup on 9.01.2026.
//

import SwiftUI
import CoreBluetooth
import Combine

struct ContentView: View {
    @StateObject private var viewModel = BluetoothViewModel()
    @State private var showingDeviceList = false
    @State private var showingHistory = false
    @State private var wateringDuration: String = "3"
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Bağlantı Durumu
                connectionStatusView
                
                // Ana Kontrol Paneli
                if viewModel.isConnected {
                    controlPanel
                } else {
                    connectButton
                }
                
                // Nem Sensörü Göstergesi
                if viewModel.isConnected {
                    moistureView
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Bitki Sulama Sistemi")
            .contentShape(Rectangle())
            .onTapGesture {
                // Ekranın herhangi bir yerine dokunulduğunda klavyeyi kapat
                isTextFieldFocused = false
                hideKeyboard()
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingHistory = true
                    }) {
                        Image(systemName: "clock.arrow.circlepath")
                    }
                }
            }
            .sheet(isPresented: $showingDeviceList) {
                DeviceListView(viewModel: viewModel)
            }
            .sheet(isPresented: $showingHistory) {
                HistoryView()
            }
        }
    }
    
    // MARK: - Connection Status View
    private var connectionStatusView: some View {
        VStack(spacing: 8) {
            HStack {
                Circle()
                    .fill(viewModel.isConnected ? Color.green : Color.red)
                    .frame(width: 12, height: 12)
                Text(viewModel.connectionStatus)
                    .font(.headline)
            }
            
            if let device = viewModel.connectedDevice {
                Text(device.name ?? "Bilinmeyen Cihaz")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Connect Button
    private var connectButton: some View {
        Button(action: {
            showingDeviceList = true
            viewModel.startScanning()
        }) {
            HStack {
                Image(systemName: "antenna.radiowaves.left.and.right")
                Text("Cihaz Ara ve Bağlan")
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Control Panel
    private var controlPanel: some View {
        VStack(spacing: 20) {
            // Sulama Kontrolü
            VStack(alignment: .leading, spacing: 12) {
                Text("Sulama Kontrolü")
                    .font(.headline)
                
                // Süre girişi
                VStack(alignment: .leading, spacing: 8) {
                    Text("Sulama Süresi (saniye)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    HStack {
                        TextField("Süre", text: $wateringDuration)
                            .keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 100)
                            .focused($isTextFieldFocused)
                        
                        Text("saniye")
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        // Hızlı seçim butonları
                        HStack(spacing: 8) {
                            Button("3s") {
                                wateringDuration = "3"
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                            
                            Button("5s") {
                                wateringDuration = "5"
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                            
                            Button("10s") {
                                wateringDuration = "10"
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }
                    }
                }
                
                HStack(spacing: 12) {
                    Button(action: {
                        if let duration = Int(wateringDuration), duration > 0 && duration <= 300 {
                            viewModel.startWatering(duration: duration)
                        }
                    }) {
                        HStack {
                            Image(systemName: "drop.fill")
                            if let duration = Int(wateringDuration), duration > 0 {
                                Text("Başlat (\(duration)s)")
                            } else {
                                Text("Başlat")
                            }
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isValidDuration ? Color.green : Color.gray)
                        .cornerRadius(12)
                    }
                    .disabled(!isValidDuration)
                    
                    Button(action: {
                        viewModel.stopWatering()
                    }) {
                        HStack {
                            Image(systemName: "stop.fill")
                            Text("Durdur")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange)
                        .cornerRadius(12)
                    }
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
            
            // Nem Ölçümü Butonu
            Button(action: {
                viewModel.requestMoisture()
            }) {
                HStack {
                    Image(systemName: "humidity")
                    Text("Nemi Ölç")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .cornerRadius(12)
            }
            
            // Bağlantıyı Kes
            Button(action: {
                viewModel.disconnect()
            }) {
                HStack {
                    Image(systemName: "xmark.circle")
                    Text("Bağlantıyı Kes")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.red)
                .cornerRadius(12)
            }
        }
    }
    
    // MARK: - Moisture View
    private var moistureView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "humidity")
                    .font(.title2)
                    .foregroundColor(.blue)
                Text("Nem Sensörü")
                    .font(.headline)
            }
            
            // Nem değerini yüzdeye çevir (0-4095 -> 0-100)
            // Düşük değer = kuru, Yüksek değer = nemli
            let moisturePercent = 100 - Int((Double(viewModel.moistureValue) / 4095.0) * 100)
            
            VStack(spacing: 8) {
                // Yüzde gösterimi
                HStack {
                    Text("Nem Seviyesi:")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(moisturePercent)%")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(moistureColor(moisturePercent))
                }
                
                // Ham değer
                HStack {
                    Text("Ham Değer:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(viewModel.moistureValue)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .cornerRadius(8)
                        
                        Rectangle()
                            .fill(moistureColor(moisturePercent))
                            .frame(width: geometry.size.width * CGFloat(moisturePercent) / 100)
                            .cornerRadius(8)
                    }
                }
                .frame(height: 20)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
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
    
    // Süre geçerliliğini kontrol et
    private var isValidDuration: Bool {
        if let duration = Int(wateringDuration) {
            return duration > 0 && duration <= 300 // 1-300 saniye arası
        }
        return false
    }
    
    // Klavyeyi kapat
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

#Preview {
    ContentView()
}
