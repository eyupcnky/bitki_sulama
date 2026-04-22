//
//  BluetoothViewModel.swift
//  bitki_sulama
//
//  Bluetooth işlemleri için ViewModel
//

import Foundation
import CoreBluetooth
import Combine

class BluetoothViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var isScanning = false
    @Published var discoveredDevices: [CBPeripheral] = []
    @Published var connectedDevice: CBPeripheral?
    @Published var isConnected = false
    @Published var connectionStatus: String = "Bağlantı Yok"
    @Published var receivedData: String = ""
    @Published var moistureValue: Int = 0
    
    // MARK: - Dependencies
    private let bluetoothManager: BluetoothManager
    private var cancellables = Set<AnyCancellable>()
    
    init(bluetoothManager: BluetoothManager = BluetoothManager()) {
        self.bluetoothManager = bluetoothManager
        setupBindings()
    }
    
    // MARK: - Setup
    private func setupBindings() {
        // BluetoothManager'dan gelen değişiklikleri dinle
        bluetoothManager.$isScanning
            .receive(on: DispatchQueue.main)
            .assign(to: &$isScanning)
        bluetoothManager.$discoveredDevices
            .receive(on: DispatchQueue.main)
            .assign(to: &$discoveredDevices)
        bluetoothManager.$connectedDevice
            .receive(on: DispatchQueue.main)
            .assign(to: &$connectedDevice)
        bluetoothManager.$isConnected
            .receive(on: DispatchQueue.main)
            .assign(to: &$isConnected)
        bluetoothManager.$connectionStatus
            .receive(on: DispatchQueue.main)
            .assign(to: &$connectionStatus)
        bluetoothManager.$receivedData
            .receive(on: DispatchQueue.main)
            .assign(to: &$receivedData)
        bluetoothManager.$moistureValue
            .receive(on: DispatchQueue.main)
            .assign(to: &$moistureValue)
    }
    
    // MARK: - Public Methods
    func startScanning() {
        bluetoothManager.startScanning()
    }
    
    func stopScanning() {
        bluetoothManager.stopScanning()
    }
    
    func connect(to peripheral: CBPeripheral) {
        bluetoothManager.connect(to: peripheral)
    }
    
    func disconnect() {
        bluetoothManager.disconnect()
    }
    
    func startWatering(duration: Int) {
        bluetoothManager.startWatering(duration: duration)
    }
    
    func stopWatering() {
        bluetoothManager.stopWatering()
    }
    
    func requestMoisture() {
        bluetoothManager.requestMoisture()
    }
}
