import Darwin
import Foundation

var failureCount = 0

for (name, test) in SuffixRenamerTests.all {
    do {
        try test()
        print("PASS \(name)")
    } catch {
        failureCount += 1
        print("FAIL \(name): \(error)")
    }
}

if failureCount > 0 {
    print("\(failureCount) test(s) failed")
    exit(1)
}

print("All \(SuffixRenamerTests.all.count) tests passed")
