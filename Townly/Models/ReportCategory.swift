import Foundation

struct ReportCategory: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let symbol: String

    static let all: [ReportCategory] = [
        ReportCategory(id: "pothole", title: "Pothole Patrol", subtitle: "Fix a road crater", symbol: "road.lanes"),
        ReportCategory(id: "signal", title: "Signal SOS", subtitle: "Report a traffic light", symbol: "trafficlight"),
        ReportCategory(id: "trash", title: "Street Sweep", subtitle: "Clear roadside trash", symbol: "trash"),
        ReportCategory(id: "animal", title: "Care & Clear", subtitle: "Request animal removal", symbol: "pawprint"),
        ReportCategory(id: "sidewalk", title: "Walkway Watch", subtitle: "Report a sidewalk issue", symbol: "figure.walk"),
        ReportCategory(id: "lighting", title: "Light Up", subtitle: "Fix a street light", symbol: "lightbulb.slash")
    ]
}
