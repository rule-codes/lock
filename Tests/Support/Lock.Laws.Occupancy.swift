#if !hasFeature(Embedded)
    internal import Synchronization

    extension Lock.Laws where Value: ~Copyable {

        @usableFromInline
        final class Occupancy: Sendable {
            private let inside = Atomic<Int>(0)
            private let overlaps = Atomic<Int>(0)

            private init() {}
        }
    }

    extension Lock.Laws.Occupancy where Value: ~Copyable {

        @usableFromInline
        func enter() {
            if inside.add(1, ordering: .sequentiallyConsistent).newValue != 1 {
                overlaps.add(1, ordering: .relaxed)
            }
        }

        @usableFromInline
        func leave() {
            inside.subtract(1, ordering: .sequentiallyConsistent)
        }

        @usableFromInline
        static func overlapped(
            _ work: @escaping @Sendable (Lock.Laws.Occupancy) -> Void
        ) async -> Bool {
            let occupancy = Lock.Laws.Occupancy()
            await withTaskGroup(of: Void.self) { group in
                for _ in 0..<8 {
                    group.addTask { work(occupancy) }
                }
            }
            return occupancy.overlaps.load(ordering: .relaxed) != 0
        }
    }
#endif
