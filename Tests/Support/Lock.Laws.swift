public import Lock

extension Lock where Value: ~Copyable {

    @frozen
    public enum Laws {}
}

extension Lock.Laws where Value: ~Copyable {

    @inlinable
    public static func visibility<Observation: Equatable & Sendable>(
        _ make: () -> sending Value,
        update: @Sendable (inout Value) -> Void,
        observe: @Sendable (borrowing Value) -> Observation
    ) -> Bool {
        var expected = make()
        update(&expected)
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let lock = Lock(make())
        lock.withLock { value in update(&value) }
        return lock.withLock { value in observe(value) } == observe(expected)
    }

    @inlinable
    public static func failure<Failure: Swift.Error & Equatable, Observation: Equatable & Sendable>(
        _ make: () -> sending Value,
        update: @Sendable (inout Value) -> Void,
        throwing failure: Failure,
        observe: @Sendable (borrowing Value) -> Observation
    ) -> Bool {
        var expected = make()
        update(&expected)
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let lock = Lock(make())
        do throws(Failure) {
            try lock.withLock { (value: inout sending Value) throws(Failure) in
                update(&value)
                throw failure
            }
            return false
        } catch {
            return error == failure && lock.withLock { value in observe(value) } == observe(expected)
        }
    }

    @inlinable
    public static func unchecked<Observation: Equatable & Sendable>(
        _ make: () -> sending Value,
        update: @Sendable (inout Value) -> Void,
        observe: @Sendable (borrowing Value) -> Observation
    ) -> Bool {
        var expected = make()
        update(&expected)
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let lock = Lock(make())
        unsafe lock.unchecked { value in update(&value) }
        return unsafe lock.unchecked { value in observe(value) } == observe(expected)
            && lock.withLock { value in observe(value) } == observe(expected)
    }

    @inlinable
    public static func availability(_ make: () -> sending Value) -> Bool {
        // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
        let lock = Lock(make())
        let refused = lock.withLock { _ in lock.attempt { _ in true } == nil }
        let granted = lock.attempt { _ in true } == true
        return refused && granted
    }
}
