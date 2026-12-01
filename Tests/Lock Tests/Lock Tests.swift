import Lock
import Testing

enum `Lock Tests` {}

extension `Lock Tests` {
    @Suite
    struct Test {
        @Test
        func `the body reads and writes the guarded value`() {
            let lock = Lock(1)
            let read = lock.withLock { value in
                value += 2
                return value
            }
            #expect(read == 3)
            #expect(lock.withLock { $0 } == 3)
        }

        @Test
        func `a typed error passes through and the lock is released`() {
            enum Failure: Swift.Error { case refused }
            let lock = Lock(0)
            #expect(throws: Failure.refused) {
                try lock.withLock { (value: inout Int) throws(Failure) -> Void in
                    value = 7
                    throw .refused
                }
            }
            #expect(lock.withLock { $0 } == 7)
        }

        @Test
        func `concurrent increments are not lost`() async {
            let lock = Lock(0)
            await withTaskGroup(of: Void.self) { group in
                for _ in 0..<8 {
                    group.addTask {
                        for _ in 0..<1_000 {
                            lock.withLock { $0 += 1 }
                        }
                    }
                }
            }
            #expect(lock.withLock { $0 } == 8_000)
        }

        @Test
        func `the unchecked body can hand out a non-sendable value`() {
            final class Box { var count = 0 }
            let lock = Lock(Box())
            let box = unsafe lock.withLockUnchecked { $0 }
            box.count = 4
            #expect(unsafe lock.withLockUnchecked { $0.count } == 4)
        }

        @Test
        func `a noncopyable value can be guarded`() {
            struct Token: ~Copyable { var id: Int }
            let lock = Lock(Token(id: 5))
            #expect(lock.withLock { $0.id } == 5)
        }
    }
}
