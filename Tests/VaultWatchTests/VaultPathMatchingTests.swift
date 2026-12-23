import XCTest
@testable import VaultWatch

final class VaultPathMatchingTests: XCTestCase {
    func testSiblingAndNestedVaultsDoNotMatch() {
        let text = "101 /usr/local/bin/ob sync --path /Vaults/Notes Archive\n102 /usr/local/bin/ob sync --path /Vaults/Notes/Work"
        XCTAssertEqual(VaultSupervisor.externalSyncPIDs(in: text, for: "/Vaults/Notes", excludingPID: 999), [])
    }
}
