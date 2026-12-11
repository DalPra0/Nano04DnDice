import Foundation

/// Damage written as "2d6". Anything else, or an absurd size, is not rollable.
struct DiceNotation {
    let quantity: Int
    let sides: Int
    
    init?(_ text: String) {
        let parts = text.trimmingCharacters(in: .whitespaces)
            .lowercased()
            .split(separator: "d", omittingEmptySubsequences: false)
        guard parts.count == 2,
              let quantity = Int(parts[0]), (1...20).contains(quantity),
              let sides = Int(parts[1]), (2...100).contains(sides) else { return nil }
        self.quantity = quantity
        self.sides = sides
    }
}
