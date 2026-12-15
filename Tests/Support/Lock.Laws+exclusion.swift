#if !hasFeature(Embedded)
    public import Lock

    extension Lock.Laws where Value: ~Copyable {

        @inlinable
        public static func exclusion<Observation: Equatable & Sendable>(
            _ make: () -> sending Value,
            update: @escaping @Sendable (inout Value) -> Void,
            observe: @Sendable (borrowing Value) -> Observation
        ) async -> Bool {
            var expected = make()
            for _ in 0..<(8 * 1_000) { update(&expected) }
            let occupancy = Occupancy(make())
            await occupancy.contend { occupancy in
                for _ in 0..<1_000 {
                    occupancy.lock.withLock { value in
                        occupancy.enter()
                        update(&value)
                        occupancy.leave()
                    }
                }
            }
            return !occupancy.overlapped && occupancy.lock.withLock { value in observe(value) } == observe(expected)
        }
    }
#endif
