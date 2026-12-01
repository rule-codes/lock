# lock

Use the `Lock` module when a value is shared between threads and every read and write of it must happen one at a time: `Lock<Value>` owns the value, and `withLock` hands the body exclusive `inout` access to it. On hosted platforms the lock is the standard library's `Mutex`; under Embedded Swift, where `Mutex` is missing on `wasm32-unknown-wasip1` and bare metal, it is an `Atomic<Bool>` spin lock, so the same code builds everywhere. Reach for `Mutex` itself when Embedded is not a target.

## Laws

- At most one body runs inside a given lock at a time, and each body sees every write made by the bodies before it.
- The lock is released when the body returns or throws; a typed error passes through as it is.
- `withLock` takes and returns its values as `sending`, so a non-sendable value cannot escape the lock through it. `withLockUnchecked` lifts that and is `@unsafe`: the caller vouches that what it hands out is not used across threads.
- The value may be noncopyable.
- The lock is not reentrant: taking it again from inside its own body deadlocks, and under Embedded spins forever.
- The Embedded spin lock never yields. Hold it only for short updates, and never call out to code that might take the same lock.
