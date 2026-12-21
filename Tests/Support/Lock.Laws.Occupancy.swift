#if !hasFeature(Embedded)
    public import Lock

    extension Lock.Laws where Value: ~Copyable {

        @usableFromInline
        final class Occupancy: Sendable {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            @usableFromInline
            let lock: Lock<Value>
            private let inside = Atomic<Int>(0)
            private let overlaps = Atomic<Int>(0)

            @usableFromInline
            init(_ value: consuming sending Value) {
                lock = Lock(value)
            }
        }
    }

    extension Lock.Laws.Occupancy where Value: ~Copyable {

        @usableFromInline
        var overlapped: Bool {
            overlaps.load(ordering: .relaxed) != 0
        }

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
        func contend(_ work: @escaping @Sendable (Lock<Value>.Laws.Occupancy) -> Void) async {
            await withTaskGroup(of: Void.self) { group in
                for _ in 0..<8 {
                    group.addTask { work(self) }
                }
            }
        }
    }
#endif
