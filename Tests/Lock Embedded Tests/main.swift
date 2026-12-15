import Lock
import Lock_Test_Support

precondition(Lock<Int>.Laws.visibility({ 7 }, update: { $0 -= 2 }, observe: { $0 }))
precondition(Lock<Token>.Laws.visibility({ Token(id: 7) }, update: { $0.id -= 2 }, observe: { $0.id }))
precondition(Lock<[Int]>.Laws.visibility({ [7] }, update: { $0.append(7) }, observe: { $0 }))
precondition(Lock<Int>.Laws.failure({ 7 }, update: { $0 = 1 }, throwing: Failure.refused, observe: { $0 }))
precondition(Lock<Token>.Laws.failure({ Token(id: 7) }, update: { $0.id += 1 }, throwing: Failure.refused, observe: { $0.id }))
precondition(Lock<Int>.Laws.unchecked({ 7 }, update: { $0 *= 3 }, observe: { $0 }))
precondition(Lock<Token>.Laws.unchecked({ Token(id: 7) }, update: { $0.id *= 3 }, observe: { $0.id }))
precondition(Lock<Int>.Laws.availability { 7 })
precondition(Lock<Token>.Laws.availability { Token(id: 7) })
