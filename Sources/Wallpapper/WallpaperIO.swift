//
//  https://mczachurski.dev
//  Copyright © 2021 Marcin Czachurski and the repository contributors.
//  Licensed under the MIT License.
//

import Foundation
import WallpapperLib

enum WallpaperIO {
    static func loadPictureInfos(inputFile: String, consoleIO: ConsoleIO) throws -> (pictures: [PictureInfo], baseURL: URL) {
        let fileURL = URL(fileURLWithPath: inputFile)
        consoleIO.writeMessage("Reading JSON file: '\(fileURL.absoluteString)'...", to: .debug)
        let inputFileContents = try Data(contentsOf: fileURL)
        consoleIO.writeMessage("OK.\n", to: .debug)

        let decoder = JSONDecoder()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        decoder.dateDecodingStrategy = .formatted(formatter)

        consoleIO.writeMessage("Decoding JSON file...", to: .debug)
        let pictureInfos = try decoder.decode([PictureInfo].self, from: inputFileContents)
        consoleIO.writeMessage("OK (\(pictureInfos.count) pictures).\n", to: .debug)

        return (pictures: pictureInfos, baseURL: fileURL.deletingLastPathComponent())
    }
}
