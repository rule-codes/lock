#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Lock
    import Testing

    extension Allocations {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        static let lock = Lock<Int>(0)

        @Test
        func `Lock.attempt(_:) runs its body while the lock is free`() {
            Self.record("Lock.attempt(_:)", expected: 0) {
                Benchmark.consume(
                    Self.lock.attempt { value in
                        value += 1
                        return value
                    }
                )
            }
        }

        @Test
        func `Lock.unchecked(_:) runs its body under the lock`() {
            Self.record("Lock.unchecked(_:)", expected: 0) {
                Benchmark.consume(
                    unsafe Self.lock.unchecked { value in
                        value += 1
                        return value
                    }
                )
            }
        }
    }
#endif
