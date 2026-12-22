import SwiftUI
import KeyholdrKit
import AppKit

@MainActor
struct KeyRowView: View {
    let item: KeyItem
    @ObservedObject var securityManager: SecurityManager

    var onEdit: () -> Void
    var onDelete: () -> Void

    @State private var revealedSecret: String? = nil
    @State private var isCopied = false
    @State private var isHovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 12) {
            // Monogram tile
            Text(item.initials)
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundColor(KHTheme.onAccent)
                .frame(width: 32, height: 32)
                .background(KHTheme.accent)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            // Text details
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(item.platform)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(KHTheme.ink)
                        .lineLimit(1)
                        .truncationMode(.tail)

                    // Quiet rotation nudge for secrets older than ~6 months
                    if item.isStale {
                        Text("\(item.localizedCompactAge.uppercased()) · ROTATE?")
                            .font(.khMonoLabel)
                            .tracking(0.5)
                            .foregroundColor(KHTheme.ink40)
                            .help("This secret hasn't changed in \(item.localizedAgeDescription). Consider rotating it.")
                    }
                }

                Text(revealedSecret ?? subtitle)
                    .font(.khMonoSub)
                    .foregroundColor(revealedSecret != nil ? KHTheme.ink : KHTheme.ink40)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }

            Spacer(minLength: 8)

            // Hover-only secondary actions
            if isHovered {
                HStack(spacing: 2) {
                    iconButton(revealedSecret != nil ? "eye.slash" : "eye",
                               help: revealedSecret != nil ? "Hide key" : "Reveal key",
                               action: toggleReveal)
                    iconButton("pencil", help: "Edit details", action: onEdit)
                    iconButton("trash", help: "Delete key", action: onDelete)
                }
                .transition(.opacity)
            }

            // Primary copy action
            Button(action: copyToClipboard) {
                Text(isCopied ? "COPIED" : "COPY")
                    .font(.khMonoLabel)
                    .tracking(0.8)
                    .foregroundColor(isCopied || isHovered ? KHTheme.ink : KHTheme.ink40)
            }
            .buttonStyle(.plain)
            .help("Copy key")
            .accessibilityLabel("Copy key")
        }
        .padding(.vertical, 9)
        .padding(.horizontal, 10)
        .background(isHovered ? KHTheme.ink06 : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .contentShape(Rectangle())
        .overlay(alignment: .trailing) {
            if isCopied && KHTheme.holiday == .midnightSnow && !reduceMotion {
                CopyGlint().padding(.trailing, 6).allowsHitTesting(false)
            }
        }
        .animation(.easeInOut(duration: 0.15), value: isHovered)
        // The hover-only buttons can't be reached with VoiceOver, so expose them as actions.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.platform)
        .accessibilityValue(item.label)
        .accessibilityHint(item.isStale
            ? Text("This secret hasn't changed in \(item.localizedAgeDescription). Consider rotating it.")
            : Text(verbatim: ""))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(named: Text("Copy key"), copyToClipboard)
        .accessibilityAction(named: Text(revealedSecret != nil ? "Hide key" : "Reveal key"), toggleReveal)
        .accessibilityAction(named: Text("Edit details"), onEdit)
        .accessibilityAction(named: Text("Delete key"), onDelete)
        .accessibilityAction(.default, copyToClipboard)
        .onHover { hovering in
            isHovered = hovering
            // Hide the key automatically when hovering away from the row
            if !hovering && revealedSecret != nil {
                revealedSecret = nil
            }
        }
    }

    private var subtitle: String {
        "\(item.label) · ••••••••"
    }

    private func iconButton(_ systemName: String, help: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 11))
                .foregroundColor(KHTheme.ink60)
                .frame(width: 22, height: 22)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(help)
        .accessibilityLabel(help)
    }

    private func toggleReveal() {
        if revealedSecret != nil {
            revealedSecret = nil
        } else {
            Task {
                let success = await securityManager.authenticate(reason: String(localized: "reveal the secret for \(item.platform)", comment: "Touch ID reason; macOS shows it as “Keyholdr is trying to <reason>”"))
                if success {
                    if let secret = KeychainHelper.retrieve(for: item.id, context: securityManager.context) {
                        withAnimation {
                            self.revealedSecret = secret
                        }
                    }
                }
            }
        }
    }

    private func copyToClipboard() {
        Task {
            let success = await securityManager.authenticate(reason: String(localized: "copy the secret for \(item.platform)", comment: "Touch ID reason; macOS shows it as “Keyholdr is trying to <reason>”"))
            if success {
                if let secret = KeychainHelper.retrieve(for: item.id, context: securityManager.context) {
                    let pasteboard = NSPasteboard.general
                    pasteboard.clearContents()
                    pasteboard.setString(secret, forType: .string)

                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        self.isCopied = true
                    }

                    try? await Task.sleep(nanoseconds: 2_000_000_000)

                    withAnimation {
                        self.isCopied = false
                    }
                }
            }
        }
    }
}

/// A short burst of glints from the COPY label — Midnight Snow's "copied" flourish.
private struct CopyGlint: View {
    @State private var out = false

    var body: some View {
        ZStack {
            ForEach(0..<4, id: \.self) { i in
                Image(systemName: "sparkle")
                    .font(.system(size: i.isMultiple(of: 2) ? 8 : 6, weight: .bold))
                    .foregroundColor(KHTheme.ink)
                    .offset(x: out ? CGFloat([-26, -14, -34, -8][i]) : -6,
                            y: out ? CGFloat([-9, 10, 6, -13][i]) : 0)
                    .opacity(out ? 0 : 0.9)
                    .scaleEffect(out ? 0.4 : 1.1)
            }
        }
        .accessibilityHidden(true)
        .onAppear { withAnimation(.easeOut(duration: 0.7)) { out = true } }
    }
}
