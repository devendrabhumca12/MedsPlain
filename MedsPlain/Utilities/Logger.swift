import Foundation
import os

enum MPLogger {
    private static let subsystem = "com.medsplain.app"

    static let analysis = Logger(subsystem: subsystem, category: "analysis")
    static let storage = Logger(subsystem: subsystem, category: "storage")
    static let ai = Logger(subsystem: subsystem, category: "ai")
}
