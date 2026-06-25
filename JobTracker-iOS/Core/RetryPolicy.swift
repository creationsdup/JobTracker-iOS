import Foundation

/// Retries a throwing async operation when it fails with a *transient* URL error
/// (timeout, connection lost, network down), using exponential backoff.
///
/// Only use this for **idempotent** work (reads, or writes filtered by id). Never wrap a
/// non-idempotent insert: a retry after a partial success would create duplicates.
enum RetryPolicy {
    /// Default delays between attempts, in seconds (so up to 3 attempts total).
    static let defaultDelays: [TimeInterval] = [1, 2]

    static func withNetworkRetry<T>(
        delays: [TimeInterval] = defaultDelays,
        _ operation: () async throws -> T
    ) async throws -> T {
        var lastError: Error?
        for delay in delays {
            do {
                return try await operation()
            } catch {
                guard isTransient(error) else { throw error }
                lastError = error
                try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            }
        }
        // Final attempt — let its error propagate as-is.
        do {
            return try await operation()
        } catch {
            throw lastError ?? error
        }
    }

    private static func isTransient(_ error: Error) -> Bool {
        let nsError = error as NSError
        guard nsError.domain == NSURLErrorDomain else { return false }
        switch nsError.code {
        case NSURLErrorTimedOut,
             NSURLErrorCannotConnectToHost,
             NSURLErrorNetworkConnectionLost,
             NSURLErrorNotConnectedToInternet,
             NSURLErrorDNSLookupFailed:
            return true
        default:
            return false
        }
    }
}
