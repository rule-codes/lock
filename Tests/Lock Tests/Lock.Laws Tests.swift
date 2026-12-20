import Lock_Test_Support
import Testing

enum `Lock.Laws Tests` {}

extension `Lock.Laws Tests` {
    @Suite
    struct `Every lock keeps the laws of Lock` {}

    struct Token: ~Copyable {
        var id: Int
    }

    enum Failure: Swift.Error, Equatable {
        case refused
    }
}

extension `Lock.Laws Tests`.`Every lock keeps the laws of Lock` {
    typealias Token = `Lock.Laws Tests`.Token
    typealias Failure = `Lock.Laws Tests`.Failure

    @Test(arguments: [Int.min + 2, -1, 0, 1, 7])
    func `a body sees the writes of the body before it`(value: Int) {
        let integer = Lock<Int>.Laws.visibility({ value }, update: { $0 -= 2 }, observe: { $0 })
        let token = Lock<Token>.Laws.visibility({ Token(id: value) }, update: { $0.id -= 2 }, observe: { $0.id })
        let array = Lock<[Int]>.Laws.visibility({ [value] }, update: { $0.append(value) }, observe: { $0 })
        #expect(integer)
        #expect(token)
        #expect(array)
    }

    @Test(arguments: [-1, 0, 7])
    func `a typed error passes through, its write stays and the lock is released`(value: Int) {
        let integer = Lock<Int>.Laws.failure({ value }, update: { $0 = 7 }, throwing: Failure.refused, observe: { $0 })
        let token = Lock<Token>.Laws.failure(
            { Token(id: value) },
            update: { $0.id += 1 },
            throwing: Failure.refused,
            observe: { $0.id }
        )
        #expect(integer)
        #expect(token)
    }

    @Test(arguments: [-1, 0, 7])
    func `the unchecked body sees and writes the same value`(value: Int) {
        let integer = Lock<Int>.Laws.unchecked({ value }, update: { $0 *= 3 }, observe: { $0 })
        let token = Lock<Token>.Laws.unchecked({ Token(id: value) }, update: { $0.id *= 3 }, observe: { $0.id })
        #expect(integer)
        #expect(token)
    }

    @Test
    func `a held lock refuses a body that asks only if it is available`() {
        #expect(Lock<Int>.Laws.availability { 7 })
        #expect(Lock<Token>.Laws.availability { Token(id: 7) })
    }

    @Test(.timeLimit(.minutes(1)))
    func `at most one body runs at a time and no write is lost`() async {
        let integer = await Lock<Int>.Laws.exclusion({ 0 }, update: { $0 += 1 }, observe: { $0 })
        let token = await Lock<Token>.Laws.exclusion({ Token(id: 0) }, update: { $0.id += 1 }, observe: { $0.id })
        #expect(integer)
        #expect(token)
    }
}
