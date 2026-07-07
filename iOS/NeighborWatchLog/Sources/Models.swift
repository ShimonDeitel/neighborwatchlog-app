import Foundation

struct NeighborWatchLogItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var neighborName: String
    var favor: String
    var date: String
    var createdAt: Date = Date()
}
