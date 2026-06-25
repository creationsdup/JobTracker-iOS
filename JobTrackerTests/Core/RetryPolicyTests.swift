import XCTest
@testable import JobTracker

final class RetryPolicyTests: XCTestCase {
    /// Mutable attempt counter shared with the operation closure.
    private final class Counter {
        var count = 0
    }

    func testReturnsImmediatelyOnSuccess() async throws {
        let counter = Counter()
        let value = try await RetryPolicy.withNetworkRetry(delays: [0, 0]) {
            counter.count += 1
            return 42
        }
        XCTAssertEqual(value, 42)
        XCTAssertEqual(counter.count, 1)
    }

    func testRetriesTransientErrorThenSucceeds() async throws {
        let counter = Counter()
        let value = try await RetryPolicy.withNetworkRetry(delays: [0, 0]) {
            counter.count += 1
            if counter.count < 3 {
                throw URLError(.networkConnectionLost)
            }
            return "ok"
        }
        XCTAssertEqual(value, "ok")
        XCTAssertEqual(counter.count, 3)
    }

    func testDoesNotRetryNonTransientError() async {
        let counter = Counter()
        do {
            _ = try await RetryPolicy.withNetworkRetry(delays: [0, 0]) {
                counter.count += 1
                throw URLError(.badURL)
            }
            XCTFail("Expected the non-transient error to propagate")
        } catch {
            XCTAssertEqual((error as? URLError)?.code, .badURL)
        }
        XCTAssertEqual(counter.count, 1, "A non-transient error must not be retried")
    }

    func testGivesUpAfterExhaustingAttempts() async {
        let counter = Counter()
        do {
            _ = try await RetryPolicy.withNetworkRetry(delays: [0, 0]) {
                counter.count += 1
                throw URLError(.timedOut)
            }
            XCTFail("Expected the persistent error to propagate")
        } catch {
            XCTAssertEqual((error as? URLError)?.code, .timedOut)
        }
        // Two retry delays + one final attempt = 3 total.
        XCTAssertEqual(counter.count, 3)
    }
}
