//
//  https://mczachurski.dev
//  Copyright © 2021 Marcin Czachurski and the repository contributors.
//  Licensed under the MIT License.
//

import ArgumentParser
import Foundation
import WallpapperLib

struct WallpapperExifCLI: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "wallpapper-exif",
        abstract: "Generate solar coordinates JSON from image EXIF data.",
        version: WallpapperVersion.current
    )

    @Argument(help: "One or more image files.")
    var files: [String] = []

    func run() throws {
        if files.isEmpty {
            throw ValidationError("Missing input image files.")
        }

        let consoleIO = ConsoleIO()
        var wallpapperItems: [WallpapperItem] = []

        for inputFileName in files {
            let fileURL = URL(fileURLWithPath: inputFileName)
            consoleIO.writeMessage("Reading file: '\(fileURL.absoluteString)'...", to: .debug)
            let inputFileContents = try Data(contentsOf: fileURL)
            consoleIO.writeMessage("OK.\n", to: .debug)

            consoleIO.writeMessage("Extracting Exif information...", to: .debug)
            let locationExtractor = LocationExtractor()
            let imageLocation = try locationExtractor.extract(imageData: inputFileContents)
            consoleIO.writeMessage("OK.\n", to: .debug)

            consoleIO.writeMessage("Calculating Sun position...", to: .debug)
            let sunCalculations = SunCalculations(imageLocation: imageLocation)
            let position = sunCalculations.getSunPosition()
            consoleIO.writeMessage("OK.\n", to: .debug)

            let wallpapperItem = WallpapperItem(fileName: inputFileName, altitude: position.altitude, azimuth: position.azimuth)
            wallpapperItems.append(wallpapperItem)
        }

        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted

        let jsonData = try encoder.encode(wallpapperItems)
        guard let jsonString = String(data: jsonData, encoding: .utf8) else {
            throw ValidationError("Error during converting object into string.")
        }

        consoleIO.writeMessage("Output:", to: .standard)
        consoleIO.writeMessage(jsonString, to: .standard)
    }
}
