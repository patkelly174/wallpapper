//
//  https://mczachurski.dev
//  Copyright © 2021 Marcin Czachurski and the repository contributors.
//  Licensed under the MIT License.
//

import ArgumentParser
import Foundation
import WallpapperLib

struct WallpapperCLI: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "wallpapper",
        abstract: "Create and inspect macOS dynamic wallpapers.",
        discussion: "Use subcommands for modern usage. Legacy flags (-i/-e) still work.",
        version: WallpapperVersion.current,
        subcommands: [Generate.self, Extract.self, Validate.self]
    )

    @Option(name: .shortAndLong, help: "Input JSON file with wallpaper description (legacy mode).")
    var input: String?

    @Option(name: .shortAndLong, help: "Output file name (legacy mode).")
    var output: String?

    @Option(name: .customShort("e"), help: "Input HEIC file to extract metadata (legacy mode).")
    var extract: String?

    @Flag(name: .customLong("dry-run"), help: "Validate and exit without writing output (legacy mode).")
    var dryRun = false

    @Flag(name: .customLong("skip-image-checks"), help: "Skip verifying image files and sizes (legacy mode).")
    var skipImageChecks = false

    @Flag(name: .customLong("overwrite"), help: "Overwrite the output file if it already exists (legacy mode).")
    var overwrite = false

    mutating func run() throws {
        if let extract = extract {
            try Extract.perform(inputFile: extract, outputFile: output)
            return
        }

        guard let input = input else {
            throw ValidationError("Missing input. Use `wallpapper generate`, `wallpapper extract`, or pass -i / -e for legacy usage.")
        }

        let outputFile = output ?? "output.heic"
        try Generate.perform(
            inputFile: input,
            outputFile: outputFile,
            dryRun: dryRun,
            skipImageChecks: skipImageChecks,
            overwrite: overwrite
        )
    }
}

struct Generate: ParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Generate a dynamic wallpaper HEIC file."
    )

    @Option(name: .shortAndLong, help: "Input JSON file with wallpaper description.")
    var input: String

    @Option(name: .shortAndLong, help: "Output HEIC file name.")
    var output: String = "output.heic"

    @Flag(name: .customLong("dry-run"), help: "Validate and exit without writing output.")
    var dryRun = false

    @Flag(name: .customLong("skip-image-checks"), help: "Skip verifying image files and sizes.")
    var skipImageChecks = false

    @Flag(name: .customLong("overwrite"), help: "Overwrite the output file if it already exists.")
    var overwrite = false

    func run() throws {
        try Self.perform(
            inputFile: input,
            outputFile: output,
            dryRun: dryRun,
            skipImageChecks: skipImageChecks,
            overwrite: overwrite
        )
    }

    static func perform(
        inputFile: String,
        outputFile: String,
        dryRun: Bool,
        skipImageChecks: Bool,
        overwrite: Bool
    ) throws {
        let consoleIO = ConsoleIO()
        let (pictureInfos, baseURL) = try WallpaperIO.loadPictureInfos(inputFile: inputFile, consoleIO: consoleIO)

        let validator = WallpaperValidator()
        let validationResult = validator.validate(
            pictureInfos: pictureInfos,
            baseURL: baseURL,
            checkImages: !skipImageChecks
        )

        let summary = ValidationReporter.report(validationResult, consoleIO: consoleIO)
        if summary.errorCount > 0 {
            throw ExitCode.failure
        }

        if dryRun {
            consoleIO.writeMessage("Dry run succeeded. No output written.", to: .standard)
            return
        }

        if !overwrite && FileManager.default.fileExists(atPath: outputFile) {
            consoleIO.writeMessage("Output file already exists: \(outputFile). Use --overwrite to replace it.", to: .error)
            throw ExitCode.failure
        }

        let wallpaperGenerator = WallpaperGenerator()
        try wallpaperGenerator.generate(pictureInfos: pictureInfos, baseURL: baseURL, outputFileName: outputFile)
    }
}

struct Extract: ParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Extract dynamic wallpaper metadata from a HEIC file."
    )

    @Option(name: .shortAndLong, help: "Input HEIC file to extract metadata.")
    var input: String

    @Option(name: .shortAndLong, help: "Optional output plist file name.")
    var output: String?

    func run() throws {
        try Self.perform(inputFile: input, outputFile: output)
    }

    static func perform(inputFile: String, outputFile: String?) throws {
        let consoleIO = ConsoleIO()
        let fileURL = URL(fileURLWithPath: inputFile)
        consoleIO.writeMessage("Reading HEIC file: '\(fileURL.absoluteString)'...", to: .debug)
        let inputFileContents = try Data(contentsOf: fileURL)

        let dynamicWallpaperExtractor = DynamicWallpaperExtractor()
        try dynamicWallpaperExtractor.extract(imageData: inputFileContents, outputFileName: outputFile)
    }
}

struct Validate: ParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Validate input JSON and referenced image files."
    )

    @Option(name: .shortAndLong, help: "Input JSON file with wallpaper description.")
    var input: String

    @Flag(name: .customLong("skip-image-checks"), help: "Skip verifying image files and sizes.")
    var skipImageChecks = false

    func run() throws {
        let consoleIO = ConsoleIO()
        let (pictureInfos, baseURL) = try WallpaperIO.loadPictureInfos(inputFile: input, consoleIO: consoleIO)

        let validator = WallpaperValidator()
        let validationResult = validator.validate(
            pictureInfos: pictureInfos,
            baseURL: baseURL,
            checkImages: !skipImageChecks
        )

        let summary = ValidationReporter.report(validationResult, consoleIO: consoleIO)
        if summary.errorCount > 0 {
            throw ExitCode.failure
        }
    }
}
