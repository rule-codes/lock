# lock

Use the Lock module when a value is shared between threads and every read and write of it must happen one at a time: Lock<Value> owns the value, and withLock hands the body exclusive inout access to it.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/lock", branch: "main")`
- `.product(name: "Lock", package: "lock")`
- `.product(name: "Lock Test Support", package: "lock")`

## Products

- `Lock` (library)
- `Lock Test Support` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Lock

- `Lock` (typealias)

### Lock_Test_Support

- `Mutex.Laws` (enum)

## Laws

- `Lock.Laws.availability(_:)`
- `Lock.Laws.exclusion(_:update:observe:)`
- `Lock.Laws.failure(_:update:throwing:observe:)`
- `Lock.Laws.unchecked(_:update:observe:)`
- `Lock.Laws.visibility(_:update:observe:)`
