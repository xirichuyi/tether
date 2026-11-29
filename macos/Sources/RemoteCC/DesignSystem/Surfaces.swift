import AppKit
import SwiftUI

/// An opaque card floating on the frame, as in the reference design.
struct IslandCard: ViewModifier {
    var color: Color = WorkbenchTheme.canvas
    func body(content: Content) -> some View {
        content
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: WorkbenchTheme.Radius.card, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: WorkbenchTheme.Radius.card, style: .continuous).strokeBorder(
                    WorkbenchTheme.popupBorder))
            .shadow(color: WorkbenchTheme.shadow.opacity(0.10), radius: 7, y: 2)
    }
}

extension View {
    func islandCard(_ color: Color = WorkbenchTheme.canvas) -> some View { modifier(IslandCard(color: color)) }
}

extension View {
    /// Raised popup card for in-app dialogs such as permission requests.
    func workbenchDialogSurface() -> some View {
        self.background(WorkbenchTheme.popup)
            .clipShape(RoundedRectangle(cornerRadius: WorkbenchMetrics.dialogRadius))
            .overlay(
                RoundedRectangle(cornerRadius: WorkbenchMetrics.dialogRadius).strokeBorder(WorkbenchTheme.popupBorder)
            )
            .shadow(color: WorkbenchTheme.shadow.opacity(0.75), radius: 12, y: 4)
    }

    func workbenchPanel() -> some View {
        self
            .foregroundStyle(WorkbenchTheme.ink)
            .tint(WorkbenchTheme.accent)
            .font(WorkbenchMetrics.ui)
            .buttonStyle(WorkbenchButtonStyle())
            .toggleStyle(WorkbenchToggleStyle())
            .textFieldStyle(WorkbenchTextFieldStyle())
            .scrollContentBackground(.hidden)
            .presentationBackground(WorkbenchTheme.popup)
    }
}
