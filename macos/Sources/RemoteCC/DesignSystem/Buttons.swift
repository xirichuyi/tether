import AppKit
import SwiftUI

struct SidebarNavigationStyle: ButtonStyle {
    var selected = false
    func makeBody(configuration: Configuration) -> some View {
        SidebarNavigationBody(configuration: configuration, selected: selected)
    }
}

private struct SidebarNavigationBody: View {
    let configuration: ButtonStyleConfiguration
    let selected: Bool
    @State private var hovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        configuration.label
            .foregroundStyle(WorkbenchTheme.sidebarInk)
            .padding(.horizontal, 9).padding(.vertical, 4).frame(minHeight: WorkbenchMetrics.row)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(RoundedRectangle(cornerRadius: WorkbenchTheme.Radius.small))
            .background(
                selected ? WorkbenchTheme.selected : hovered ? WorkbenchTheme.hover : .clear,
                in: RoundedRectangle(cornerRadius: WorkbenchTheme.Radius.small)
            )
            .overlay(alignment: .leading) {
                RoundedRectangle(cornerRadius: 1)
                    .fill(selected ? WorkbenchTheme.accent : .clear)
                    .frame(width: 2)
                    .padding(.vertical, 5)
                    .padding(.leading, 1)
            }
            .opacity(configuration.isPressed ? 0.7 : 1)
            .onHover { hovered = $0 }
            .animation(Motion.animation(Motion.hover, reduce: reduceMotion), value: hovered)
    }
}

/// An editorial index row: hairline separation, sharp hover feedback and no card chrome.
struct WorkbenchIndexRowStyle: ButtonStyle {
    var separatorInset: CGFloat = 6
    func makeBody(configuration: Configuration) -> some View {
        WorkbenchIndexRowBody(configuration: configuration, separatorInset: separatorInset)
    }
}

private struct WorkbenchIndexRowBody: View {
    let configuration: ButtonStyleConfiguration
    let separatorInset: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hovered = false

    var body: some View {
        configuration.label
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 6).padding(.vertical, 10)
            .contentShape(Rectangle())
            .background(hovered ? WorkbenchTheme.hover : .clear)
            .overlay(alignment: .bottom) {
                Rectangle().fill(WorkbenchTheme.separator).frame(height: 1).padding(.leading, separatorInset)
            }
            .opacity(configuration.isPressed ? 0.68 : 1)
            .onHover { hovered = $0 }
            .animation(Motion.animation(Motion.hover, reduce: reduceMotion), value: hovered)
    }
}

/// A lightweight card action with visible hover and pressed feedback.
struct WorkbenchCardButtonStyle: ButtonStyle {
    var prominent = false
    func makeBody(configuration: Configuration) -> some View {
        WorkbenchCardButtonBody(configuration: configuration, prominent: prominent)
    }
}

private struct WorkbenchCardButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let prominent: Bool
    @Environment(\.isEnabled) private var enabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hovered = false

    var body: some View {
        configuration.label
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                prominent
                    ? WorkbenchTheme.selected
                    : hovered && enabled ? WorkbenchTheme.hover : WorkbenchTheme.surface.opacity(0.62),
                in: RoundedRectangle(cornerRadius: WorkbenchTheme.Radius.medium)
            )
            .overlay(
                RoundedRectangle(cornerRadius: WorkbenchTheme.Radius.medium).strokeBorder(
                    prominent || (hovered && enabled)
                        ? WorkbenchTheme.accent.opacity(prominent ? 0.28 : 0.2)
                        : WorkbenchTheme.border.opacity(0.7)
                )
            )
            .opacity(!enabled ? 0.45 : configuration.isPressed ? 0.78 : 1)
            .onHover { hovered = $0 }
            .animation(Motion.animation(Motion.hover, reduce: reduceMotion), value: hovered)
    }
}

struct ComposerActionStyle: ButtonStyle {
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(enabled ? WorkbenchTheme.onInk : WorkbenchTheme.inkDim)
            .frame(width: 30, height: 30)
            .background(
                enabled ? WorkbenchTheme.primaryButton : WorkbenchTheme.hover,
                in: RoundedRectangle(cornerRadius: WorkbenchTheme.Radius.large)
            )
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

struct WorkbenchButtonStyle: ButtonStyle {
    var prominent = false
    func makeBody(configuration: Configuration) -> some View {
        WorkbenchButtonBody(configuration: configuration, prominent: prominent)
    }
}

private struct WorkbenchButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let prominent: Bool
    @Environment(\.isEnabled) private var enabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hovered = false
    var body: some View {
        configuration.label
            .font(WorkbenchMetrics.ui)
            .padding(.horizontal, 12).frame(minHeight: WorkbenchMetrics.button)
            .foregroundStyle(
                prominent
                    ? WorkbenchTheme.onInk
                    : configuration.role == .destructive ? WorkbenchTheme.error : WorkbenchTheme.ink
            )
            .background(
                prominent
                    ? (configuration.role == .destructive ? WorkbenchTheme.error : WorkbenchTheme.primaryButton)
                    : hovered && enabled ? WorkbenchTheme.hover : WorkbenchTheme.surface,
                in: RoundedRectangle(cornerRadius: WorkbenchTheme.Radius.medium)
            )
            .overlay(
                RoundedRectangle(cornerRadius: WorkbenchTheme.Radius.medium).strokeBorder(
                    prominent ? .clear : WorkbenchTheme.border)
            )
            .opacity(!enabled ? 0.4 : configuration.isPressed ? 0.72 : 1)
            .onHover { hovered = $0 }
            .animation(Motion.animation(Motion.hover, reduce: reduceMotion), value: hovered)
    }
}

/// Quiet actions retain a consistent hit area without a permanent button border.
struct QuietButtonStyle: ButtonStyle {
    var height: CGFloat = WorkbenchMetrics.button
    func makeBody(configuration: Configuration) -> some View {
        QuietButtonBody(configuration: configuration, height: height)
    }
}
private struct QuietButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let height: CGFloat
    @Environment(\.isEnabled) private var enabled
    @State private var hovered = false
    var body: some View {
        configuration.label
            .font(WorkbenchMetrics.ui)
            .padding(.horizontal, 7).frame(minHeight: height)
            .contentShape(RoundedRectangle(cornerRadius: WorkbenchTheme.Radius.small))
            .background(
                enabled
                    ? (configuration.isPressed
                        ? WorkbenchTheme.ink.opacity(0.10) : hovered ? WorkbenchTheme.hover : .clear) : .clear,
                in: RoundedRectangle(cornerRadius: WorkbenchTheme.Radius.small)
            )
            .opacity(enabled ? 1 : 0.35)
            .onHover { hovered = $0 }
    }
}
