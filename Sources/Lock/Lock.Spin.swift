public import Synchronization

extension Lock where Value: ~Copyable {
    @usableFromInline
    package struct Spin: ~Copyable, Sendable {
        @usableFromInline
        let locked = Atomic<Bool>(false)

        @inlinable
        package init() {}
    }
}

extension Lock.Spin where Value: ~Copyable {
    @inlinable
    package func acquire() {
        while !locked.compareExchange(
            expected: false,
            desired: true,
            successOrdering: .acquiring,
            failureOrdering: .relaxed
        ).exchanged {}
    }

    @inlinable
    package func attempt() -> Bool {
        locked.compareExchange(
            expected: false,
            desired: true,
            successOrdering: .acquiring,
            failureOrdering: .relaxed
        ).exchanged
    }

    @inlinable
    package func release() {
        locked.store(false, ordering: .releasing)
    }
}
