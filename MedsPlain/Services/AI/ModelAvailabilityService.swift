import Foundation

enum ModelAvailabilityState: Equatable, Sendable {
    case available
    case modelNotReady
    case unavailable(reason: String)
}

protocol ModelAvailabilityServiceProtocol: Sendable {
    func currentState() -> ModelAvailabilityState
    func userFacingMessage(for state: ModelAvailabilityState) -> String
}
