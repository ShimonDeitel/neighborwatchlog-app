import XCTest
@testable import NeighborWatchLog

@MainActor
final class StoreTests: XCTestCase {
    var store: Store!

    override func setUp() {
        super.setUp()
        store = Store()
        store.items = []
        store.isPro = false
    }

    func testAddItem() {
        let item = NeighborWatchLogItem(neighborName: "A", favor: "B", date: "C")
        let added = store.add(item)
        XCTAssertTrue(added)
        XCTAssertEqual(store.items.count, 1)
    }

    func testFreeLimitBlocksAdd() {
        for i in 0..<Store.freeLimit {
            store.add(NeighborWatchLogItem(neighborName: "\(i)", favor: "B", date: "C"))
        }
        XCTAssertEqual(store.items.count, Store.freeLimit)
        let blocked = store.add(NeighborWatchLogItem(neighborName: "over", favor: "B", date: "C"))
        XCTAssertFalse(blocked)
        XCTAssertEqual(store.items.count, Store.freeLimit)
    }

    func testProBypassesLimit() {
        store.isPro = true
        for i in 0..<(Store.freeLimit + 5) {
            store.add(NeighborWatchLogItem(neighborName: "\(i)", favor: "B", date: "C"))
        }
        XCTAssertEqual(store.items.count, Store.freeLimit + 5)
    }

    func testDeleteItem() {
        let item = NeighborWatchLogItem(neighborName: "A", favor: "B", date: "C")
        store.add(item)
        store.delete(item)
        XCTAssertTrue(store.items.isEmpty)
    }

    func testUpdateItem() {
        var item = NeighborWatchLogItem(neighborName: "A", favor: "B", date: "C")
        store.add(item)
        item.neighborName = "Updated"
        store.update(item)
        XCTAssertEqual(store.items.first?.neighborName, "Updated")
    }

    func testCanAddMoreTrueInitially() {
        XCTAssertTrue(store.canAddMore)
    }

    func testDeleteAtOffsets() {
        store.add(NeighborWatchLogItem(neighborName: "A", favor: "B", date: "C"))
        store.add(NeighborWatchLogItem(neighborName: "D", favor: "E", date: "F"))
        store.delete(at: IndexSet(integer: 0))
        XCTAssertEqual(store.items.count, 1)
    }

    func testPersistenceRoundTrip() {
        store.add(NeighborWatchLogItem(neighborName: "Persist", favor: "B", date: "C"))
        let reloaded = Store()
        XCTAssertTrue(reloaded.items.contains(where: { $0.neighborName == "Persist" }))
    }
}
