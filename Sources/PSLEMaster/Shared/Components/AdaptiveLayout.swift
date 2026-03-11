import SwiftUI

public enum DeviceType {
    case phone, pad

    public static var current: DeviceType {
        #if os(iOS)
        return UIDevice.current.userInterfaceIdiom == .pad ? .pad : .phone
        #else
        return .pad
        #endif
    }
}

public struct AdaptiveColumns {
    public static func grid(for device: DeviceType) -> [GridItem] {
        switch device {
        case .phone: return [GridItem(.flexible())]
        case .pad: return [GridItem(.flexible()), GridItem(.flexible())]
        }
    }

    public static func tripleGrid(for device: DeviceType) -> [GridItem] {
        switch device {
        case .phone: return [GridItem(.flexible())]
        case .pad: return [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
        }
    }
}
