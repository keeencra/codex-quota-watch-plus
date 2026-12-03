import Foundation
import IOKit

enum GPUTemperature {
    // SMC temperature keys vary by chip. Only use keys mapped to GPU sensors.
    // Sensor map: https://github.com/exelban/stats/blob/master/Modules/Sensors/values.swift
    private static let keys: [String] = {
        #if arch(arm64)
        var size = 0
        guard sysctlbyname("machdep.cpu.brand_string", nil, &size, nil, 0) == 0, size > 1 else { return [] }
        var bytes = [CChar](repeating: 0, count: size)
        guard sysctlbyname("machdep.cpu.brand_string", &bytes, &size, nil, 0) == 0 else { return [] }
        let parts = String(cString: bytes).split(separator: " ")
        guard parts.first == "Apple", parts.count >= 2 else { return [] }
        switch parts[1] {
        case "M1": return ["Tg05", "Tg0D", "Tg0L", "Tg0T"]
        case "M2": return ["Tg0f", "Tg0j"]
        case "M3": return ["Tf14", "Tf18", "Tf19", "Tf1A", "Tf24", "Tf28", "Tf29", "Tf2A"]
        case "M4":
            let variant = parts.count == 2 ? ["Tg0G", "Tg0H"] : ["Tg1U", "Tg1k"]
            return variant + ["Tg0K", "Tg0L", "Tg0d", "Tg0e", "Tg0j", "Tg0k"]
        case "M5": return ["Tg0U", "Tg0X", "Tg0d", "Tg0g", "Tg0j", "Tg1Y", "Tg1c", "Tg1g"]
        default: return []
        }
        #else
        return ["TG0D", "TCGC", "TGDD"]
        #endif
    }()

    /// Arithmetic mean in degrees Celsius of valid GPU die sensor readings.
    static func read() -> Double? {
        guard !keys.isEmpty else { return nil }
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSMC"))
        guard service != IO_OBJECT_NULL else { return nil }
        defer { IOObjectRelease(service) }
        var connection: io_connect_t = 0
        guard IOServiceOpen(service, mach_task_self_, 0, &connection) == KERN_SUCCESS else { return nil }
        defer { IOServiceClose(connection) }

        let values = keys.compactMap { temperature(key: $0, connection: connection) }
        return values.isEmpty ? nil : values.reduce(0, +) / Double(values.count)
    }

    private static func temperature(key: String, connection: io_connect_t) -> Double? {
        let code = key.utf8.reduce(UInt32(0)) { ($0 << 8) | UInt32($1) }
        guard let info = readSMC(connection, command: 9, key: code) else { return nil }
        let size = info.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 28, as: UInt32.self) }
        let type = info.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 32, as: UInt32.self) }
        let floatType: UInt32 = 0x666c7420 // flt
        let fixedType: UInt32 = 0x73703738 // sp78
        guard (type == floatType && size == 4) || (type == fixedType && size == 2),
              let output = readSMC(connection, command: 5, key: code, size: size) else { return nil }
        let degrees: Double
        if type == floatType {
            degrees = output.withUnsafeBytes { Double($0.loadUnaligned(fromByteOffset: 48, as: Float.self)) }
        } else {
            let raw = UInt16(output[48]) << 8 | UInt16(output[49])
            degrees = Double(Int16(bitPattern: raw)) / 256
        }
        guard degrees > 0, degrees < 125 else { return nil }
        return degrees
    }

    // AppleSMC's user-client selector 2 accepts an 80-byte SMCParamStruct.
    // Encode its fixed wire offsets explicitly, independently of Swift struct layout.
    private static func readSMC(_ connection: io_connect_t, command: UInt8,
                                key: UInt32, size: UInt32 = 0) -> [UInt8]? {
        var request = [UInt8](repeating: 0, count: 80)
        request.withUnsafeMutableBytes {
            $0.storeBytes(of: key, as: UInt32.self)
            $0.storeBytes(of: size, toByteOffset: 28, as: UInt32.self)
        }
        request[42] = command
        var response = [UInt8](repeating: 0, count: 80)
        var count = response.count
        let result = request.withUnsafeBytes { input in
            response.withUnsafeMutableBytes { output in
                IOConnectCallStructMethod(connection, 2, input.baseAddress, input.count, output.baseAddress, &count)
            }
        }
        guard result == KERN_SUCCESS, count == 80, response[40] == 0 else { return nil }
        return response
    }
}
