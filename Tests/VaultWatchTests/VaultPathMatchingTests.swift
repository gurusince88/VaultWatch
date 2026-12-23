import XCTest
@testable import VaultWatch

final class VaultPathMatchingTests: XCTestCase {
    func testSiblingAndNestedVaultsDoNotMatch() {
        let text = "101 /usr/local/bin/ob sync --path /Vaults/Notes Archive\n102 /usr/local/bin/ob sync --path /Vaults/Notes/Work"
        XCTAssertEqual(VaultSupervisor.externalSyncPIDs(in: text, for: "/Vaults/Notes", excludingPID: 999), [])
    }
    func testExactPathAndCommandForms() {
        let cases: [(String, String, [Int32])] = [
            ("ob sync --path /Vaults/Notes", "/Vaults/Notes", [101]),
            ("/usr/local/bin/ob sync --continuous --path /Vaults/Notes", "/Vaults/Notes", [101]),
            ("ob sync --path /Vaults/Notes --continuous", "/Vaults/Notes", [101]),
            ("ob sync --path /Vaults/Notes Archive --continuous", "/Vaults/Notes Archive", [101]),
            ("ob sync --path /Vaults/Notes/", "/Vaults/Notes/", [101]),
            ("ob sync --path /Vaults/Notes/", "/Vaults/Notes", [101]),
            ("ob sync-status --path /Vaults/Notes", "/Vaults/Notes", []),
            ("node /opt/lib/obsidian-headless/cli.js sync --path /Vaults/Notes", "/Vaults/Notes", [101]),
            ("/usr/bin/node /opt/bin/ob sync --path /Vaults/Notes", "/Vaults/Notes", [101]),
            ("ob sync --path /Vaults/Notes - Work --continuous", "/Vaults/Notes", []),
            ("ob sync --path /Vaults/Notes - Work --continuous", "/Vaults/Notes - Work", [101]),
            ("ob sync --path /Vaults/Notes --continuous", "/Vaults/Notes - Work", []),
            ("node /opt/Example/Library/Application Support/fnm/versions/v22/bin/ob sync --path /Vaults/Notes", "/Vaults/Notes", [101]),
            ("node --no-warnings /opt/bin/ob sync --path /Vaults/Notes", "/Vaults/Notes", [101]),
            ("/opt/Application Support/node /opt/bin/ob sync --path=/Vaults/Notes/ --continuous", "/Vaults/Notes", [101]),
            ("ob sync --path=/Vaults/Notes --continuous", "/Vaults/Notes///", [101]),
            ("ob sync --path /", "/", [101]),
            ("ob sync --path /Vaults/Notes --continuous-notes", "/Vaults/Notes --continuous-notes", [101]),
            ("echo ob sync --path /Vaults/Notes", "/Vaults/Notes", []),
        ]
        for (command, path, expected) in cases {
            XCTAssertEqual(VaultSupervisor.externalSyncPIDs(in: "  101 " + command, for: path, excludingPID: 999), expected, command)
        }
    }

    func testWrapperAndSearchProcessesDoNotMatch() {
        let commands = [
            "/bin/sh -c /opt/bin/ob sync --path /Vaults/Notes",
            "/usr/bin/caffeinate -i /opt/bin/ob sync --path /Vaults/Notes",
            "/usr/bin/grep -r /opt/bin/ob sync --path /Vaults/Notes",
            "/usr/bin/grep /opt/bin/ob sync --path /Vaults/Notes",
            "/bin/sh -c /opt/bin/node /opt/bin/ob sync --path /Vaults/Notes",
            "node /opt/wrapper.js /opt/bin/ob sync --path /Vaults/Notes",
            "node /opt/wrapper.js /opt/obsidian-headless/cli.js sync --path /Vaults/Notes",
        ]
        for command in commands {
            XCTAssertEqual(VaultSupervisor.externalSyncPIDs(in: "101 " + command,
                           for: "/Vaults/Notes", excludingPID: 999), [], command)
        }
    }

    func testNodeScriptStopsAtSubcommandBeforeSyncInVaultName() {
        let command = "101 node /opt/lib/node_modules/obsidian-headless/cli.js sync --path /Vaults/My sync notes --continuous"
        XCTAssertEqual(VaultSupervisor.externalSyncPIDs(in: command,
                       for: "/Vaults/My sync notes", excludingPID: 999), [101])
    }

    func testOwnPIDAndMalformedLinesAreIgnored() {
        let text = "999 ob sync --path /Vaults/Notes\ninvalid\n101 ob sync --path /Vaults/Notes\n102 ob sync --path /Vaults/Notes"
        XCTAssertEqual(VaultSupervisor.externalSyncPIDs(in: text, for: "/Vaults/Notes", excludingPID: 999), [101, 102])
    }
}
