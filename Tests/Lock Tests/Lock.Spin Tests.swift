import Lock
import Synchronization
import Testing

enum `Lock.Spin Tests` {}

extension `Lock.Spin Tests` {
    @Suite
    struct Test {
        final class Guarded: Sendable {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let spin = Lock<Int>.Spin()
            let inside = Atomic<Int>(0)
            let overlaps = Atomic<Int>(0)
            // SAFETY: `count` is read and written only while `spin` is held, or after every task has ended.
            nonisolated(unsafe) var count = 0
        }

        @Test
        func `a released spin lock can be acquired again`() {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let spin = Lock<Int>.Spin()
            for _ in 0..<3 {
                spin.acquire()
                spin.release()
            }
        }

        @Test
        func `a held spin lock refuses an attempt and a released one grants it`() {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let spin = Lock<Int>.Spin()
            spin.acquire()
            let refused = !spin.attempt()
            spin.release()
            let granted = spin.attempt()
            spin.release()
            #expect(refused)
            #expect(granted)
        }

        @Test(.timeLimit(.minutes(1)))
        func `at most one holder at a time and no write is lost`() async {
            let guarded = Guarded()
            await withTaskGroup(of: Void.self) { group in
                for _ in 0..<8 {
                    group.addTask {
                        for _ in 0..<1_000 {
                            guarded.spin.acquire()
                            if guarded.inside.add(1, ordering: .sequentiallyConsistent).newValue != 1 {
                                guarded.overlaps.add(1, ordering: .relaxed)
                            }
                            unsafe guarded.count += 1
                            guarded.inside.subtract(1, ordering: .sequentiallyConsistent)
                            guarded.spin.release()
                        }
                    }
                }
            }
            #expect(guarded.overlaps.load(ordering: .relaxed) == 0)
            #expect(unsafe guarded.count == 8_000)
        }
    }
}
