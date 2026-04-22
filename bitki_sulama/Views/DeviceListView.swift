//
//  DeviceListView.swift
//  bitki_sulama
//
//  Bluetooth cihaz listesi görünümü
//

import SwiftUI
import CoreBluetooth

struct DeviceListView: View {
    @ObservedObject var viewModel: BluetoothViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            List {
                if viewModel.discoveredDevices.isEmpty {
                    HStack {
                        Spacer()
                        if viewModel.isScanning {
                            ProgressView()
                            Text("Cihazlar aranıyor...")
                                .padding(.leading)
                        } else {
                            Text("Cihaz bulunamadı")
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                    .padding()
                } else {
                    ForEach(viewModel.discoveredDevices, id: \.identifier) { device in
                        Button(action: {
                            viewModel.connect(to: device)
                            dismiss()
                        }) {
                            HStack {
                                // ESP32 cihazı için özel ikon
                                Image(systemName: device.name == "BitkiRobotu" ? "leaf.fill" : "antenna.radiowaves.left.and.right")
                                    .foregroundColor(device.name == "BitkiRobotu" ? .green : .blue)
                                    .font(.title3)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(device.name ?? "Bilinmeyen Cihaz")
                                            .foregroundColor(.primary)
                                            .fontWeight(device.name == "BitkiRobotu" ? .bold : .regular)
                                        
                                        if device.name == "BitkiRobotu" {
                                            Text("ESP32")
                                                .font(.caption2)
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(Color.green.opacity(0.2))
                                                .foregroundColor(.green)
                                                .cornerRadius(4)
                                        }
                                    }
                                    
                                    Text(device.identifier.uuidString)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                
                                if device.name == "BitkiRobotu" {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle("Bluetooth Cihazları")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") {
                        viewModel.stopScanning()
                        dismiss()
                    }
                }
            }
        }
    }
}
