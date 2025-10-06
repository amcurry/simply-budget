import SwiftUI

extension Color {
    static let ambienceBackgroundLight = Color(red: 247/255, green: 244/255, blue: 238/255)
    static let ambiencePrimaryLight = Color(red: 82/255, green: 63/255, blue: 52/255)
    static let ambienceAccentLight = Color(red: 147/255, green: 124/255, blue: 97/255)

    static let ambienceBackgroundDark = Color(red: 18/255, green: 17/255, blue: 16/255)
    static let ambiencePrimaryDark = Color(red: 230/255, green: 225/255, blue: 220/255)
    static let ambienceAccentDark = Color(red: 160/255, green: 140/255, blue: 110/255)
}

struct AmbienceStyles {
    static func applyAppearance() {
        UITableView.appearance().backgroundColor = UIColor(Color.ambienceBackgroundLight)
        UITableViewCell.appearance().backgroundColor = UIColor(Color.white)
    }
}
