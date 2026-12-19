import SwiftUI

/// Top bar: app title, hook status, request count, Clear.
struct HeaderView: View {
    let countText: String
    let showsHookWarning: Bool
    let onClear: () -> Void
    @State private var showsHookInfo = false

    private static let hookInfo = """
        Without the hook, apps you run from Xcode don't send network logs to Desknet. They still show in the app filter, but with no requests. Apps that link the Desknet SDK still work.

        To install, choose Hook ▸ Xcode Hook… and click Install, then restart Xcode.

        To uninstall later, for example before deleting Desknet, choose Hook ▸ Xcode Hook… again and click Remove.
        """

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: "point.3.connected.trianglepath.dotted")
                .font(.system(size: 18, weight: .regular))
                .foregroundColor(.secondary)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text("Desknet")
                    .font(.system(size: 17, weight: .bold))
                Text("Network Logger")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.secondary)
            }

            Spacer(minLength: 16)

            if showsHookWarning {
                hookWarning
            }

            CountBadge(text: countText)

            Button("Clear", action: onClear)
                .buttonStyle(.bordered)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .frame(minHeight: 82)
    }

    private var hookWarning: some View {
        Button {
            showsHookInfo.toggle()
        } label: {
            Label("Xcode hook not installed", systemImage: "exclamationmark.triangle.fill")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.orange)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help("Click for details")
        .accessibilityHint("Shows what doesn't work without the hook")
        .popover(isPresented: $showsHookInfo, arrowEdge: .bottom) {
            Text(Self.hookInfo)
                .font(.system(size: 12))
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: 280, alignment: .leading)
                .padding(14)
        }
    }
}

#Preview {
    HeaderView(countText: "12 requests", showsHookWarning: true, onClear: {})
        .frame(width: 800)
        .background(DesknetPalette.windowBackground)
        .preferredColorScheme(.dark)
}
