//
//  https://mczachurski.dev
//  Copyright © 2021 Marcin Czachurski and the repository contributors.
//  Licensed under the MIT License.
//

import Foundation
import WallpapperLib

struct ValidationSummary {
    let errorCount: Int
    let warningCount: Int
}

enum ValidationReporter {
    static func report(_ result: ValidationResult, consoleIO: ConsoleIO) -> ValidationSummary {
        var errorCount = 0
        var warningCount = 0

        for message in result.messages {
            switch message.level {
            case .error:
                errorCount += 1
                consoleIO.writeMessage("Validation error: \(message.message)", to: .error)
            case .warning:
                warningCount += 1
                consoleIO.writeMessage("Validation warning: \(message.message)", to: .standard)
            }
        }

        if result.messages.isEmpty {
            consoleIO.writeMessage("Validation passed.", to: .standard)
        } else {
            consoleIO.writeMessage("Validation completed with \(errorCount) error(s), \(warningCount) warning(s).", to: .standard)
        }

        return ValidationSummary(errorCount: errorCount, warningCount: warningCount)
    }
}
