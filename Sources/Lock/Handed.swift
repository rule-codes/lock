// SAFETY: a value of this type is handed out of a lock only by `unchecked`, whose caller states that the value does not reach the lock's value outside the lock.
@usableFromInline
struct Handed<Value: ~Copyable>: ~Copyable, @unchecked Sendable {
    @usableFromInline
    let value: Value

    @usableFromInline
    init(_ value: consuming Value) {
        self.value = value
    }
}
