import XCTest
@testable import DeviceLookupForIntune

final class ModelsTests: XCTestCase {
    private func decode<T: Decodable>(_ json: String) throws -> T {
        try JSONDecoder().decode(T.self, from: Data(json.utf8))
    }

    func testRunStateToleratesNullsAndMissingFields() throws {
        let state: RunState = try decode(#"{"id":"1","resultMessage":null,"managedDevice":null}"#)
        XCTAssertEqual(state.id, "1")
        XCTAssertNil(state.managedDevice)
    }

    func testRunStateWithExpandedDevice() throws {
        let state: RunState = try decode("""
        {"id":"1","runState":"success","resultMessage":"v1","lastStateUpdateDateTime":"2026-01-01T10:00:00Z",
         "managedDevice":{"id":"d1","deviceName":"Mac","serialNumber":"S1","userPrincipalName":"a@x.com","operatingSystem":"macOS","osVersion":"14.5"}}
        """)
        XCTAssertEqual(state.managedDevice?.id, "d1")
        XCTAssertEqual(state.managedDevice?.userPrincipalName, "a@x.com")
        XCTAssertEqual(state.lastStateUpdateDateTime, "2026-01-01T10:00:00Z")
    }

    func testScriptSummaryNeedsOnlyID() throws {
        let script: ScriptSummary = try decode(#"{"id":"s1"}"#)
        XCTAssertEqual(script.id, "s1")
        XCTAssertNil(script.displayName)
    }

    func testDeviceSortKeysPutMissingValuesFirst() {
        let named = ManagedDevice(id: "1", deviceName: "B", serialNumber: "S", userPrincipalName: nil, operatingSystem: "macOS", osVersion: "14", azureADDeviceId: nil, lastSyncDateTime: "2026-01-02T00:00:00Z")
        let bare = ManagedDevice(id: "2", deviceName: nil, serialNumber: nil, userPrincipalName: nil, operatingSystem: nil, osVersion: nil, azureADDeviceId: nil)
        let byName = [named, bare].sorted(using: [KeyPathComparator(\ManagedDevice.nameSort)])
        XCTAssertEqual(byName.map(\.id), ["2", "1"], "a device without a name sorts by its id")
        let byCheckIn = [named, bare].sorted(using: [KeyPathComparator(\ManagedDevice.lastCheckInSort, order: .reverse)])
        XCTAssertEqual(byCheckIn.map(\.id), ["1", "2"])
        XCTAssertEqual(bare.serialSort, "")
    }
}
