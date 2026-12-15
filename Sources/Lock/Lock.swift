#if hasFeature(Embedded)
    @_staticExclusiveOnly
    public struct Lock<Value: ~Copyable>: ~Copyable {
        @usableFromInline
        let spin = Spin()

        @usableFromInline
        let cell: Cell

        @inlinable
        public init(_ initialValue: consuming sending Value) {
            cell = Cell(initialValue)
        }
    }

    // swift-linter:disable:next unchecked sendable without reason
    // REASON: `spin` guards every access to `cell`: `withLock` and `withLockIfAvailable` reach the value only while it is held.
    // swift-linter:disable:next unconditional unchecked sendable
    // REASON: a lock may hold any value, as the standard library's `Mutex` does: the value is handed in and out as `sending`, and only one thread reaches it at a time.
    extension Lock: @unchecked Sendable where Value: ~Copyable {}

    extension Lock where Value: ~Copyable {
        @inlinable
        public borrowing func withLock<Result: ~Copyable, Failure: Swift.Error>(
            _ body: (inout sending Value) throws(Failure) -> sending Result
        ) throws(Failure) -> sending Result {
            spin.acquire()
            defer { spin.release() }
            return try unsafe body(&cell.address.pointee)
        }

        @inlinable
        // swift-linter:disable:next compound identifier
        // REASON: the name is the one the standard library's `Mutex` gives this operation, so `Lock` has the shape of `Mutex`.
        public borrowing func withLockIfAvailable<Result: ~Copyable, Failure: Swift.Error>(
            _ body: (inout sending Value) throws(Failure) -> sending Result
        ) throws(Failure) -> sending Result? {
            guard spin.attempt() else { return nil }
            defer { spin.release() }
            return try unsafe body(&cell.address.pointee)
        }
    }
#else
    public import Synchronization

    public typealias Lock = Synchronization.Mutex
#endif

extension Lock where Value: ~Copyable {
    @unsafe
    @inlinable
    // swift-linter:disable:next compound identifier
    // REASON: mirrors os.OSAllocatedUnfairLock.withLockUnchecked(_:), the unchecked twin of withLock.
    public borrowing func withLockUnchecked<Result: ~Copyable, Failure: Swift.Error>(
        _ body: (inout Value) throws(Failure) -> Result
    ) throws(Failure) -> Result {
        try withLock { (value: inout sending Value) throws(Failure) -> sending Result in
            // SAFETY: the caller of this unsafe call states that the result does not reach the value outside the lock.
            nonisolated(unsafe) let result = try body(&value)
            return unsafe result
        }
    }
}
