import Foundation
import Network

/// A local, read-only bridge to the paired HTTPS gateway. No listening TCP port.
@preconcurrency @MainActor
final class MobileMonitor {
    private let listener: NWListener
    private let lock: FileHandle

    init(store: IslandMonitorStore) throws {
        let files = FileManager.default
        let directory = files.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/CodexQuotaWatch/monitor")
        try files.createDirectory(at: directory, withIntermediateDirectories: true,
                                  attributes: [.posixPermissions: 0o700])
        let socket = directory.appendingPathComponent("status.sock")
        // A second app instance must not remove a live listener's socket.
        let fd = open(directory.appendingPathComponent("lock").path, O_CREAT | O_RDWR | O_CLOEXEC, 0o600)
        guard fd >= 0 else { throw CocoaError(.fileWriteUnknown) }
        lock = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        guard flock(fd, LOCK_EX | LOCK_NB) == 0 else { throw CocoaError(.fileLocking) }
        if (try? files.attributesOfItem(atPath: socket.path)[.type] as? FileAttributeType) == .typeSocket {
            try files.removeItem(at: socket)
        }
        let parameters = NWParameters.tcp
        parameters.requiredLocalEndpoint = .unix(path: socket.path)
        listener = try NWListener(using: parameters)
        listener.newConnectionHandler = { [weak store] connection in
            MainActor.assumeIsolated {
                guard let store, let data = try? JSONEncoder().encode(MobileReadings(store.mobileOverview())) else {
                    connection.cancel()
                    return
                }
                connection.start(queue: .main)
                connection.send(content: data, contentContext: .finalMessage, isComplete: true,
                                completion: .contentProcessed { _ in connection.cancel() })
            }
        }
        listener.start(queue: .main)
    }

    deinit { listener.cancel() }
}

// Explicit projection excludes application names, network interfaces, device
// addresses and user-assigned names. Group identical device types on the client.
private struct MobileReadings: Encodable {
    struct Battery: Encodable {
        var symbol: String
        var percent: Int?
        var parts: [String: Int]
    }

    var sampledAt: TimeInterval?
    var cpu: Double?
    var gpu: Double?
    var memory: Double?
    var memoryUsage: String?
    var frequency: String?
    var temperature: Double?
    var disk: String?
    var network: String?
    var wirelessAt: TimeInterval?
    var wirelessStatus: String
    var devices: [Battery]

    init(_ overview: IslandHoverOverview) {
        let rows = overview.metrics
        func row(_ id: String) -> MonitorMetric? { rows.first { $0.id == id } }

        if !rows.isEmpty, let time = overview.history.readings.last?.time {
            sampledAt = Date(timeIntervalSinceReferenceDate: time).timeIntervalSince1970
        }
        cpu = row("CPU")?.fraction
        gpu = row("GPU")?.fraction
        memory = row("内存")?.fraction
        memoryUsage = row("内存")?.detail
        frequency = overview.hardware.frequency
        temperature = overview.hardware.gpuCelsius
        disk = row("磁盘 I/O")?.value
        network = row("网络")?.value
        wirelessAt = overview.wirelessUpdatedAt?.timeIntervalSince1970
        wirelessStatus = overview.wireless.status
        devices = overview.wireless.devices.prefix(16).map { device in
            var parts: [String: Int] = [:]
            for part in device.batteries where part.label != "设备" { parts[part.label] = part.percent }
            return Battery(symbol: device.symbol, percent: device.batteryPercent, parts: parts)
        }
        if let percent = overview.macBattery {
            devices.insert(Battery(symbol: DeviceIcon.laptop.rawValue, percent: percent, parts: [:]), at: 0)
        }
    }
}
