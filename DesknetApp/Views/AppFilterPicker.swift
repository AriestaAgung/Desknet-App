import AppKit
import SwiftUI

/// Scopes the request list without reserving a column for apps.
struct AppFilterPicker: View {
    let rows: [AppRow]
    let selectedID: String
    let hasRunningApps: Bool
    let onSelect: (pid_t?) -> Void
    @State private var isPresented = false

    private var selectedRow: AppRow? { rows.first { $0.id == selectedID } }

    var body: some View {
        let label = "Filter by app: \(selectedRow?.title ?? "All apps")"

        Button {
            isPresented.toggle()
        } label: {
            HStack(spacing: 5) {
                AppFilterIcon(row: selectedRow)
                Image(systemName: "chevron.down")
                    .font(.system(size: 8, weight: .semibold))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(DesknetPalette.controlBackground)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
        .accessibilityValue(isPresented ? "Expanded" : "Collapsed")
        .popover(isPresented: $isPresented, arrowEdge: .bottom) {
            appList
        }
    }

    private var appList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Apps from Xcode")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.secondary)
                .padding(.horizontal, 6)
                .accessibilityAddTraits(.isHeader)

            ScrollView {
                LazyVStack(spacing: 4) {
                    ForEach(rows) { row in
                        AppRowView(row: row, isSelected: row.id == selectedID) {
                            onSelect(row.pid)
                            isPresented = false
                        }
                    }
                }
            }
            .frame(height: CGFloat(min(rows.count, 6) * 52 - (rows.isEmpty ? 0 : 4)))

            if !hasRunningApps {
                Text("Run an app from Xcode to see it here.")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 6)
            }
        }
        .padding(10)
        .frame(width: 300)
    }
}

private struct AppFilterIcon: View {
    let row: AppRow?
    var size: CGFloat = 20

    private var artwork: NSImage? {
        if let url = row?.iconURL, let image = NSImage(contentsOf: url) {
            return image
        }
        guard let pid = row?.pid, let bundleID = row?.bundleID,
            let app = NSRunningApplication(processIdentifier: pid), app.bundleIdentifier == bundleID
        else { return nil }
        return app.icon
    }

    var body: some View {
        Group {
            if let artwork {
                Image(nsImage: artwork)
                    .resizable()
                    .scaledToFit()
            } else {
                Image(systemName: row?.pid == nil ? "square.stack" : "app")
                    .font(.system(size: size * (row?.pid == nil ? 0.80 : 0.58), weight: .medium))
                    .frame(width: size, height: size)
                    .background(row?.pid == nil ? Color.clear : Color.secondary.opacity(0.18))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.23, style: .continuous))
        .accessibilityHidden(true)
    }
}

private struct AppRowView: View {
    let row: AppRow
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 10) {
                AppFilterIcon(row: row, size: 24)
                VStack(alignment: .leading, spacing: 2) {
                    Text(row.title)
                        .font(.system(size: 14, weight: .semibold))
                        .lineLimit(1)
                    Text(row.subtitle)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                StatusDot(color: row.isLive ? .green : Color.secondary.opacity(0.5))
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 10)
            .frame(height: 48)
            .selectableRowStyle(isSelected: isSelected, idleOpacity: 0)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(row.accessibilityLabel)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    AppFilterPicker(
        rows: [
            AppRow(pid: nil, title: "All apps", subtitle: "3 requests", isLive: true),
            AppRow(pid: 101, title: "Ticker", subtitle: "iPhone 17 · 3 requests", isLive: true),
            AppRow(pid: 202, title: "Cleano", subtitle: "My Mac · no logs yet", isLive: false),
        ],
        selectedID: "pid-101", hasRunningApps: true, onSelect: { _ in }
    )
    .padding()
    .preferredColorScheme(.dark)
}
