internal import Synchronization

public final class Lock<Value: ~Copyable>: Sendable {
    #if hasFeature(Embedded)
        private let locked = Atomic<Bool>(false)
    #else
        private let mutex = Mutex<Void>(())
    #endif
    // SAFETY: `value` is read and written only while the lock is held, inside `withLock` or `withLockUnchecked`.
    nonisolated(unsafe) private var value: Value

    public init(_ value: consuming sending Value) {
        unsafe self.value = value
    }
}

extension Lock where Value: ~Copyable {
    public func withLock<Result: ~Copyable, Failure: Swift.Error>(
        _ body: (inout sending Value) throws(Failure) -> sending Result
    ) throws(Failure) -> sending Result {
        #if hasFeature(Embedded)
            acquire()
            defer { release() }
            return try unsafe body(&value)
        #else
            return try mutex.withLock { _ throws(Failure) -> sending Result in
                try unsafe body(&value)
            }
        #endif
    }

    @unsafe
    // swift-linter:disable:next compound identifier
    // REASON: mirrors os.OSAllocatedUnfairLock.withLockUnchecked(_:), the unchecked twin of withLock.
    public func withLockUnchecked<Result: ~Copyable, Failure: Swift.Error>(
        _ body: (inout Value) throws(Failure) -> Result
    ) throws(Failure) -> Result {
        #if hasFeature(Embedded)
            acquire()
            defer { release() }
            return try unsafe body(&value)
        #else
            return try mutex.withLock { _ throws(Failure) -> Result in
                try unsafe body(&value)
            }
        #endif
    }
}

#if hasFeature(Embedded)
    extension Lock where Value: ~Copyable {
        private func acquire() {
            while !locked.compareExchange(
                expected: false,
                desired: true,
                successOrdering: .acquiring,
                failureOrdering: .relaxed
            ).exchanged {}
        }

        private func release() {
            locked.store(false, ordering: .releasing)
        }
    }
#endif
