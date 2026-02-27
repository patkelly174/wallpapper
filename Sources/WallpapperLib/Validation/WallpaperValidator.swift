//
//  https://mczachurski.dev
//  Copyright © 2021 Marcin Czachurski and the repository contributors.
//  Licensed under the MIT License.
//

import CoreGraphics
import Foundation
import ImageIO

public struct ValidationMessage: Equatable {
    public enum Level: String {
        case error
        case warning
    }

    public let level: Level
    public let message: String

    public init(level: Level, message: String) {
        self.level = level
        self.message = message
    }
}

public struct ValidationResult {
    public let messages: [ValidationMessage]

    public init(messages: [ValidationMessage]) {
        self.messages = messages
    }

    public var hasErrors: Bool {
        messages.contains { $0.level == .error }
    }
}

public final class WallpaperValidator {
    public init() {
    }

    public func validate(pictureInfos: [PictureInfo], baseURL: URL, checkImages: Bool = true) -> ValidationResult {
        var messages: [ValidationMessage] = []

        func addError(_ message: String) {
            messages.append(ValidationMessage(level: .error, message: message))
        }

        func addWarning(_ message: String) {
            messages.append(ValidationMessage(level: .warning, message: message))
        }

        if pictureInfos.isEmpty {
            addError("Input JSON is empty.")
            return ValidationResult(messages: messages)
        }

        let primaryIndices = pictureInfos.enumerated()
            .filter { $0.element.isPrimary == true }
            .map { $0.offset + 1 }

        if primaryIndices.isEmpty {
            addError("Exactly one item must set isPrimary: true.")
        } else if primaryIndices.count > 1 {
            addError("Multiple items set isPrimary: true (indices: \(primaryIndices.map(String.init).joined(separator: ", "))). Exactly one is required.")
        }

        let lightIndices = pictureInfos.enumerated()
            .filter { $0.element.isForLight == true }
            .map { $0.offset + 1 }

        if lightIndices.count > 1 {
            addError("Multiple items set isForLight: true (indices: \(lightIndices.map(String.init).joined(separator: ", "))). Only one is allowed.")
        }

        let darkIndices = pictureInfos.enumerated()
            .filter { $0.element.isForDark == true }
            .map { $0.offset + 1 }

        if darkIndices.count > 1 {
            addError("Multiple items set isForDark: true (indices: \(darkIndices.map(String.init).joined(separator: ", "))). Only one is allowed.")
        }

        let hasSolar = pictureInfos.contains { $0.altitude != nil || $0.azimuth != nil }
        let hasTime = pictureInfos.contains { $0.time != nil }

        if hasSolar && hasTime {
            addError("Cannot mix solar (altitude/azimuth) and time-based entries in the same JSON file.")
        }

        if hasSolar {
            for (index, item) in pictureInfos.enumerated() {
                let hasAltitude = item.altitude != nil
                let hasAzimuth = item.azimuth != nil
                if hasAltitude != hasAzimuth {
                    addError("Item \(index + 1) must include both altitude and azimuth.")
                }
            }
        }

        if hasTime {
            for (index, item) in pictureInfos.enumerated() {
                if item.time == nil {
                    addError("Item \(index + 1) must include time for time-based wallpapers.")
                }
            }

            let times = pictureInfos.compactMap { $0.time }
            if times != times.sorted() {
                addWarning("Time entries are not in chronological order; they will be used as-is.")
            }
        }

        if !hasSolar && !hasTime {
            if lightIndices.count != 1 {
                addError("Appearance wallpapers require exactly one item with isForLight: true.")
            }

            if darkIndices.count != 1 {
                addError("Appearance wallpapers require exactly one item with isForDark: true.")
            }
        }

        var uniqueFileNames: [String] = []
        var seenFileNames = Set<String>()
        for info in pictureInfos {
            if seenFileNames.insert(info.fileName).inserted {
                uniqueFileNames.append(info.fileName)
            }
        }

        var fileURLs: [String: URL] = [:]
        for fileName in uniqueFileNames {
            let resolvedURL = URL(fileURLWithPath: fileName, relativeTo: baseURL).standardizedFileURL
            if !FileManager.default.fileExists(atPath: resolvedURL.path) {
                addError("Missing image file: \(fileName)")
                continue
            }
            fileURLs[fileName] = resolvedURL
        }

        if checkImages {
            var referenceSize: (width: Int, height: Int)?
            for fileName in uniqueFileNames {
                guard let fileURL = fileURLs[fileName] else {
                    continue
                }

                guard let size = imagePixelSize(for: fileURL) else {
                    addError("Unable to read image size: \(fileName)")
                    continue
                }

                if let referenceSize = referenceSize {
                    if size.width != referenceSize.width || size.height != referenceSize.height {
                        addError("Image sizes must match. '\(fileName)' is \(size.width)x\(size.height), expected \(referenceSize.width)x\(referenceSize.height).")
                    }
                } else {
                    referenceSize = size
                }
            }
        }

        return ValidationResult(messages: messages)
    }

    private func imagePixelSize(for url: URL) -> (width: Int, height: Int)? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else {
            return nil
        }

        guard let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] else {
            return nil
        }

        guard let widthNumber = properties[kCGImagePropertyPixelWidth] as? NSNumber,
              let heightNumber = properties[kCGImagePropertyPixelHeight] as? NSNumber else {
            return nil
        }

        return (widthNumber.intValue, heightNumber.intValue)
    }
}
