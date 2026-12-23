import XCTest
@testable import VaultWatch

final class ModelCompatibilityTests: XCTestCase {
    func testSpecificEventPrefixesWin() {
        let cases: [(String, SyncEventKind)] = [
            ("Deleting remote file ", .deleteRemote),
            ("Deleting remote folder ", .deleteRemote),
            ("Deleting ", .deleteLocal),
            ("Uploading file ", .upload),
            ("Uploading ", .upload),
        ]
        let id = UUID()
        let date = Date(timeIntervalSince1970: 100)
        for (prefix, kind) in cases {
            let event = SyncEventParser.parse(prefix + "Example.md", vaultID: id, date: date)
            XCTAssertEqual(event?.kind, kind)
            XCTAssertEqual(event?.path, "Example.md")
            XCTAssertEqual(event?.vaultID, id)
            XCTAssertEqual(event?.date, date)
        }
    }

    func testOlderConfigDefaults() throws {
        let json = #"{"vaults":[{"path":"/Vaults/Example"}]}"#
        let settings = try JSONDecoder().decode(AppSettings.self, from: Data(json.utf8))
        XCTAssertEqual(settings.maxConsecutiveFailures, 5)
        XCTAssertEqual(settings.ignoredPaths, [])
        let vault = try XCTUnwrap(settings.vaults.first)
        XCTAssertEqual(vault.name, "Example")
        XCTAssertEqual(vault.path, "/Vaults/Example")
        XCTAssertTrue(vault.continuous)
        XCTAssertTrue(vault.enabled)
        XCTAssertEqual(vault.intervalMinutes, 5)
        XCTAssertEqual(vault.extraArgs, [])
        let empty = try JSONDecoder().decode(AppSettings.self, from: Data("{}".utf8))
        XCTAssertEqual(empty.vaults, [])
    }
}
