import AppKit
import SwiftUI

// Adapted from Winc's theme.rs, view/dialog.rs, view/settings.rs and view/popup_menu.rs.
// Apache-2.0; attribution and the upstream license are bundled in Resources/ThirdParty.
enum WorkbenchMetrics {
    static let row: CGFloat = 28
    static let button: CGFloat = 30
    static let header: CGFloat = 42
    static let status: CGFloat = 28
    static let dialogRadius: CGFloat = 16
    static let ui = Font.system(size: 13.5)
    static let caption = Font.system(size: 12.5)
    /// Serif display type is reserved for empty states and home, echoing the product's editorial identity.
    static let display = Font.system(size: 30, weight: .semibold, design: .serif)
    static let sectionTitle = Font.system(size: 17, weight: .semibold, design: .serif)
    static let sheetTitle = Font.system(size: 16, weight: .semibold, design: .serif)
    // Winc theme.rs: SETTINGS_HEADER / PAD / CONTROL_H and DIALOG_LABEL_GAP.
    // The label column is wider for Chinese server and permission names.
    static let formLabel: CGFloat = 72
    static let formGap: CGFloat = 12
    static let formRowGap: CGFloat = 10
    static let dialogHeader: CGFloat = 52
    static let dialogPadding: CGFloat = 24
    static let settingsNavigation: CGFloat = 180
}
