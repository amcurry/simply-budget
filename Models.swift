import Foundation

struct LineItem: Identifiable, Codable {
    var id: UUID = UUID()
    var description: String
    var amount: Double?
    var category: String?
    var subcategory: String?
}

struct ReceiptTransaction: Identifiable, Codable {
    var id: UUID = UUID()
    var date: Date = Date()
    var total: Double = 0
    var note: String?
    var imageUrl: String?
    var extractedText: String?
    var lineItems: [LineItem] = []
}
