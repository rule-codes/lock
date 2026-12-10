internal import Synchronization

extension Lock where Value: ~Copyable {
    package struct Spin: ~Copyable, Sendable {
        private let locked = Atomic<Bool>(false)

        package init() {}
    }
}

extension Lock.Spin where Value: ~Copyable {
    package func acquire() {
        while !locked.compareExchange(
            expected: false,
            desired: true,
            successOrdering: .acquiring,
            failureOrdering: .relaxed
        ).exchanged {}
    }

    package func release() {
        locked.store(false, ordering: .releasing)
    }
}
