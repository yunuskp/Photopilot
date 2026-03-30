struct AsyncViewState {
    var isLoading = false
    var errorMessage: String?

    mutating func beginLoading(clearError: Bool = true) -> Bool {
        guard !isLoading else { return false }
        isLoading = true
        if clearError {
            errorMessage = nil
        }
        return true
    }

    mutating func finishLoading() {
        isLoading = false
    }

    mutating func fail(with message: String?) {
        errorMessage = message
    }

    mutating func clearError() {
        errorMessage = nil
    }
}
