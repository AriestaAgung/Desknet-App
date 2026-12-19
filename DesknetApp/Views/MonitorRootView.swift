import SwiftUI

/// Desknet's macOS monitor: header, request list with app filter, and details.
struct MonitorRootView: View {
    @Bindable var viewModel: MonitorViewModel

    var body: some View {
        VStack(spacing: 0) {
            HeaderView(
                countText: viewModel.requestCountText,
                showsHookWarning: !viewModel.isHookInstalled,
                onClear: viewModel.clear
            )
            Divider()
            HSplitView {
                RequestListView(
                    query: $viewModel.query,
                    appFilter: AppFilterPicker(
                        rows: viewModel.appRows,
                        selectedID: viewModel.selectedAppRowID,
                        hasRunningApps: viewModel.hasRunningApps,
                        onSelect: viewModel.select(pid:)
                    ),
                    rows: viewModel.requestRows,
                    selectedID: viewModel.selectedEntryID,
                    onSelect: viewModel.select(entry:)
                )
                .frame(minWidth: 280, idealWidth: 340, maxWidth: 420)
                RequestDetailView(
                    detail: viewModel.detail,
                    emptyText: viewModel.emptyStateText,
                    isExpanded: sectionBinding,
                    onCopy: viewModel.copy
                )
                .frame(minWidth: 420, maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DesknetPalette.windowBackground)
        .preferredColorScheme(.dark)
    }

    private func sectionBinding(_ section: DetailSection) -> Binding<Bool> {
        Binding(
            get: { viewModel.isSectionExpanded(section) },
            set: { viewModel.setSection(section, expanded: $0) }
        )
    }
}
