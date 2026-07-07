import Foundation
import Combine

@MainActor
final class Store: ObservableObject {
    @Published var items: [NeighborWatchLogItem] = []
    @Published var isPro: Bool = false

    /// Free tier limit is intentionally well above seed data count so a fresh
    /// install never trips the paywall immediately.
    static let freeLimit = 15

    private let fileURL: URL

    init() {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        fileURL = support.appendingPathComponent("neighborwatchlog_items.json")
        load()
    }

    func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode([NeighborWatchLogItem].self, from: data) else {
            items = [
        NeighborWatchLogItem(neighborName: "Maria Chen", favor: "Watered plants, collected mail", date: "Watched"),
        NeighborWatchLogItem(neighborName: "Tom Reyes", favor: "Fed the cat over long weekend", date: "Given"),
        NeighborWatchLogItem(neighborName: "Priya Nair", favor: "Kept an eye on the porch package", date: "Watched")
            ]
            save()
            return
        }
        items = decoded
    }

    func save() {
        guard let data = try? JSONEncoder().encode(items) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    var canAddMore: Bool {
        isPro || items.count < Store.freeLimit
    }

    @discardableResult
    func add(_ item: NeighborWatchLogItem) -> Bool {
        guard canAddMore else { return false }
        items.insert(item, at: 0)
        save()
        return true
    }

    func update(_ item: NeighborWatchLogItem) {
        guard let idx = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[idx] = item
        save()
    }

    func delete(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
        save()
    }

    func delete(_ item: NeighborWatchLogItem) {
        items.removeAll(where: { $0.id == item.id })
        save()
    }
}
