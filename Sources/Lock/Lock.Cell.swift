#if hasFeature(Embedded)
    extension Lock where Value: ~Copyable {
        @usableFromInline
        @_rawLayout(like: Value, movesAsLike)
        package struct Cell: ~Copyable {
            @inlinable
            package init(_ initialValue: consuming Value) {
                unsafe address.initialize(to: initialValue)
            }

            @inlinable
            deinit {
                unsafe address.deinitialize(count: 1)
            }
        }
    }

    extension Lock.Cell where Value: ~Copyable {
        @inlinable
        package var address: UnsafeMutablePointer<Value> {
            withUnsafePointer(to: self) { base in
                unsafe UnsafeMutablePointer(mutating: UnsafeRawPointer(base).assumingMemoryBound(to: Value.self))
            }
        }
    }
#endif
