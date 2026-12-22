import AppKit
import SwiftUI

enum PopoverLayoutMetrics {
    static let width: CGFloat = 292
    static let shadowHorizontalInset: CGFloat = 18
    static let shadowTopInset: CGFloat = 8
    static let shadowBottomInset: CGFloat = 28
    static var panelWidth: CGFloat { width + shadowHorizontalInset * 2 }

    static let outerPadding: CGFloat = 6
    static let headerGap: CGFloat = 6
    static let dividerHeight: CGFloat = 10
    static let footerHeight: CGFloat = 26

    static var screenHeight: CGFloat {
        NSScreen.main?.visibleFrame.height ?? 1050.0
    }

    static func expandedBodyHeight(for sub: DisplayManager.ActiveSubmenu) -> CGFloat {
        switch sub {
        case .imageAdjustments:
            return min(max(round(screenHeight * 0.42), 310), 460)
        case .displayMode:
            return min(max(round(screenHeight * 0.32), 230), 340)
        case .textClarity:
            return 146
        case .systemColors:
            return 152
        case .none, .screenRotation:
            return 0
        }
    }

    static func headerHeight(for manager: DisplayManager) -> CGFloat {
        let dispRows = CGFloat(max(manager.displays.count, 1))
        return dispRows * 28.0 + (dispRows > 1 ? (dispRows - 1) * 3.0 : 0) + 6.0
    }

    static func slidersBlockHeight(for disp: DisplayInfo?) -> CGFloat {
        let hasRes = !(disp?.sliderModes.isEmpty ?? true)
        return (hasRes ? 78.0 : 36.0) + 10.0 + 6.0
    }

    static func middleHeight(for sub: DisplayManager.ActiveSubmenu, disp: DisplayInfo?) -> CGFloat {
        switch sub {
        case .none, .screenRotation:
            return slidersBlockHeight(for: disp) + 84.0 + 58.0
        case .systemColors:
            return 0
        case .displayMode, .imageAdjustments, .textClarity:
            return expandedBodyHeight(for: sub) + 34.0
        }
    }

    static func toolsHeight(for sub: DisplayManager.ActiveSubmenu) -> CGFloat {
        switch sub {
        case .systemColors:
            return (expandedBodyHeight(for: .systemColors) + 34.0) + dividerHeight + footerHeight
        case .displayMode, .imageAdjustments, .textClarity:
            return dividerHeight + footerHeight
        case .none, .screenRotation:
            return dividerHeight + 28.0 + 56.0 + dividerHeight + footerHeight
        }
    }

    static func totalCardHeight(for manager: DisplayManager, submenu: DisplayManager.ActiveSubmenu? = nil) -> CGFloat {
        let sub = submenu ?? manager.activeSubmenu
        return outerPadding * 2
            + headerHeight(for: manager)
            + headerGap
            + middleHeight(for: sub, disp: manager.selectedDisplay)
            + toolsHeight(for: sub)
    }

    static func maxPanelHeight(for manager: DisplayManager) -> CGFloat {
        let candidates: [DisplayManager.ActiveSubmenu] = [.none, .displayMode, .imageAdjustments, .textClarity, .systemColors]
        let maxCard = candidates.map { totalCardHeight(for: manager, submenu: $0) }.max() ?? 400
        return min(maxCard + shadowTopInset + shadowBottomInset, screenHeight - 12)
    }
}

struct MenuPopoverView: View {
    @ObservedObject var manager = DisplayManager.shared

    private func expandedBodyHeight(for sub: DisplayManager.ActiveSubmenu) -> CGFloat {
        PopoverLayoutMetrics.expandedBodyHeight(for: sub)
    }

    private var targetMiddleHeight: CGFloat {
        PopoverLayoutMetrics.middleHeight(for: manager.activeSubmenu, disp: manager.selectedDisplay)
    }

    private var targetCardHeight: CGFloat {
        PopoverLayoutMetrics.totalCardHeight(for: manager)
    }

    var body: some View {
        ZStack(alignment: .top) {
            cardView
                .padding(.top, PopoverLayoutMetrics.shadowTopInset)
                .padding(.horizontal, PopoverLayoutMetrics.shadowHorizontalInset)
        }
        .frame(
            width: PopoverLayoutMetrics.panelWidth,
            height: PopoverLayoutMetrics.maxPanelHeight(for: manager),
            alignment: .top
        )
        .onChange(of: manager.displays.count) { _, _ in
            AppDelegate.shared?.refreshPanelFrame()
        }
    }

    private var cardView: some View {
        VStack(spacing: 0) {
            displayHeaderCard
                .padding(.bottom, PopoverLayoutMetrics.headerGap)

            if let disp = manager.selectedDisplay {
                middleContent(for: disp)
            }

            toolsSection
        }
        .padding(PopoverLayoutMetrics.outerPadding)
        .frame(width: PopoverLayoutMetrics.width, height: targetCardHeight, alignment: .top)
        .clipped()
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: CCTheme.shellRadius, style: .continuous)
                    .fill(CCTheme.shellFill)
                    .glassEffect(.regular, in: RoundedRectangle(cornerRadius: CCTheme.shellRadius, style: .continuous))
                RoundedRectangle(cornerRadius: CCTheme.shellRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.06), Color.clear, Color.black.opacity(0.14)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: CCTheme.shellRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: CCTheme.shellRadius, style: .continuous)
                .strokeBorder(CCTheme.specularBorder(top: 0.26, bottom: 0.06), lineWidth: 0.8)
                .allowsHitTesting(false)
        )
        .shadow(color: Color.black.opacity(0.42), radius: 16, x: 0, y: 10)
        .scaleEffect(
            manager.isPopoverPresented ? 1.0 : (CCMotion.reduceMotion ? 1.0 : 0.96),
            anchor: UnitPoint(x: manager.popoverOriginX, y: 0.0)
        )
        .opacity(manager.isPopoverPresented ? 1.0 : 0.0)
    }

    private var displayHeaderCard: some View {
        VStack(spacing: 3) {
            ForEach(manager.displays) { disp in
                let isSelected = disp.uuid == manager.selectedDisplay?.uuid
                Button {
                    manager.selectedDisplayUUID = disp.uuid
                    manager.draggingSliderIndex = nil
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: disp.isBuiltin ? "laptopcomputer" : "display")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(isSelected ? CCTheme.accentBlue : Color.white.opacity(0.70))
                            .frame(width: 18, height: 18, alignment: .center)

                        Text(disp.isBuiltin ? "Built-in Display" : disp.name)
                            .font(.system(size: 11.5, weight: isSelected ? .medium : .regular))
                            .tracking(-0.05)
                            .foregroundColor(Color.white.opacity(isSelected ? 0.96 : 0.86))
                            .lineLimit(1)
                            .minimumScaleFactor(0.92)

                        if disp.isMain {
                            Text("M")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundColor(Color.white.opacity(0.84))
                                .frame(width: 16, height: 16)
                                .background(Circle().fill(Color.white.opacity(0.14)))
                                .overlay(
                                    Circle()
                                        .strokeBorder(
                                            CCTheme.specularBorder(top: 0.26, bottom: 0.06),
                                            lineWidth: 0.6
                                        )
                                )
                        }

                        Spacer(minLength: 2)

                        HStack(spacing: 3) {
                            Text(verbatim: "\(disp.currentWidth)×\(disp.currentHeight)")
                                .font(.system(size: 10.5, weight: .regular))
                                .monospacedDigit()
                                .foregroundColor(Color.white.opacity(isSelected ? 0.84 : 0.62))
                                .lineLimit(1)

                            if disp.isCurrentHiDPI {
                                CCModeBadge(text: "HiDPI")
                            }
                        }
                        .layoutPriority(1)
                    }
                    .padding(.horizontal, 4)
                    .frame(height: 28)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: CCTheme.rowRadius, style: .continuous)
                                .fill(CCTheme.accentSelectionFill)
                                .overlay(
                                    RoundedRectangle(cornerRadius: CCTheme.rowRadius, style: .continuous)
                                        .strokeBorder(
                                            CCTheme.specularBorder(top: 0.24, bottom: 0.06),
                                            lineWidth: 0.7
                                        )
                                )
                        }
                    }
                    .animation(CCMotion.toggle, value: isSelected)
                    .contentShape(Rectangle())
                }
                .buttonStyle(CCRowButtonStyle(cornerRadius: CCTheme.rowRadius))
            }
        }
        .padding(3)
        .background(
            RoundedRectangle(cornerRadius: CCTheme.cardRadius, style: .continuous)
                .fill(CCTheme.cardFill)
        )
        .overlay(
            RoundedRectangle(cornerRadius: CCTheme.cardRadius, style: .continuous)
                .strokeBorder(
                    CCTheme.specularBorder(top: 0.24, bottom: 0.06, diagonal: true),
                    lineWidth: 0.8
                )
                .allowsHitTesting(false)
        )
    }

    private func toggleSubmenu(_ target: DisplayManager.ActiveSubmenu) {
        let collapsing = manager.activeSubmenu == target
        let next: DisplayManager.ActiveSubmenu = collapsing ? .none : target
        withAnimation(collapsing ? CCMotion.collapse : CCMotion.expand) {
            manager.activeSubmenu = next
        }
    }

    private func middleContent(for disp: DisplayInfo) -> some View {
        let adj = manager.currentAdjustments
        let sub = manager.activeSubmenu
        let isMainIdle = (sub == .none)
        return VStack(alignment: .leading, spacing: 0) {
            // 1. Sliders block: collapses upward via pure height clipping (no opacity transition = no Liquid Glass glow!)
            VStack(alignment: .leading, spacing: 6) {
                CCSlider(
                    title: "Brightness (Combined)",
                    icon: "sun.max.fill",
                    value: Binding(
                        get: { manager.currentAdjustments.combinedBrightness },
                        set: { manager.setCombinedBrightness($0) }
                    ),
                    range: 0.05...1.0,
                    rightLabel: "\(Int(round(adj.combinedBrightness * 100)))%",
                    showResetButton: false
                )

                if !disp.sliderModes.isEmpty {
                    let currentIdx = disp.sliderModes.firstIndex(where: {
                        $0.width == disp.currentWidth && $0.height == disp.currentHeight && $0.isHiDPI == disp.isCurrentHiDPI
                    }) ?? disp.sliderModes.firstIndex(where: {
                        $0.width == disp.currentWidth && $0.height == disp.currentHeight
                    }) ?? (disp.sliderModes.count - 1)
                    let previewIdx = max(0, min(disp.sliderModes.count - 1, Int(round(manager.draggingSliderIndex ?? Double(currentIdx)))))
                    let previewMode = disp.sliderModes[previewIdx]
                    let previewPct = Int(round(Double(previewMode.width) / Double(max(disp.nativeWidth, 1)) * 100))

                    CCSlider(
                        title: "Resolution",
                        icon: "arrow.up.left.and.arrow.down.right",
                        value: Binding(
                            get: { manager.draggingSliderIndex ?? Double(currentIdx) },
                            set: { manager.draggingSliderIndex = $0 }
                        ),
                        range: 0...Double(max(1, disp.sliderModes.count - 1)),
                        rightLabel: "\(previewMode.width) × \(previewMode.height) · \(previewPct)%",
                        showResetButton: false,
                        onEditingChanged: { editing in
                            if !editing, let finalValue = manager.draggingSliderIndex {
                                let targetIdx = max(0, min(disp.sliderModes.count - 1, Int(round(finalValue))))
                                manager.draggingSliderIndex = nil
                                let targetMode = disp.sliderModes[targetIdx]
                                if targetMode.width != disp.currentWidth || targetMode.height != disp.currentHeight || targetMode.isHiDPI != disp.isCurrentHiDPI {
                                    manager.setDisplayMode(targetMode, for: disp)
                                }
                            }
                        }
                    )
                }
            }
            .padding(.vertical, 5)
            .background(
                RoundedRectangle(cornerRadius: CCTheme.cardRadius, style: .continuous)
                    .fill(CCTheme.cardFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: CCTheme.cardRadius, style: .continuous)
                    .strokeBorder(
                        CCTheme.specularBorder(top: 0.24, bottom: 0.06, diagonal: true),
                        lineWidth: 0.8
                    )
                    .allowsHitTesting(false)
            )
            .padding(.bottom, 6)
            .fixedSize(horizontal: false, vertical: true)
            .geometryGroup()
            .exitFade(visible: isMainIdle)
            .frame(height: isMainIdle ? nil : 0, alignment: .top)
            .clipped()

            // 2. Expandable sections: header slides UP to top while body fades in & unrolls DOWNWARD without morphing
            CCExpandableSection(
                icon: "rectangle.stack",
                title: "Display Mode",
                isExpanded: sub == .displayMode,
                isHidden: !isMainIdle && sub != .displayMode,
                expandedBodyHeight: expandedBodyHeight(for: .displayMode),
                onToggle: { toggleSubmenu(.displayMode) }
            ) {
                DisplayModeSubpanel(
                    disp: disp,
                    favoriteIDs: manager.favoriteModeIDsByUUID[disp.uuid] ?? [],
                    showAllModes: manager.showAllModesInSubpanel,
                    isManagingFavorites: manager.isManagingFavorites
                )
                .equatable()
            }

            CCExpandableSection(
                icon: "slider.horizontal.below.square.and.square.filled",
                title: "Image Adjustments",
                subtitle: !adj.isLUTNeutral || adj.needsCompositorOverlay ? "Active" : nil,
                isExpanded: sub == .imageAdjustments,
                isHidden: !isMainIdle && sub != .imageAdjustments,
                expandedBodyHeight: expandedBodyHeight(for: .imageAdjustments),
                onToggle: { toggleSubmenu(.imageAdjustments) }
            ) {
                ImageAdjustmentsSubpanel(disp: disp)
            }

            CCExpandableSection(
                icon: "textformat.alt",
                title: "Flexible Scaling & Text Clarity",
                subtitle: disp.isCurrentHiDPI ? "HiDPI" : "LoDPI",
                isExpanded: sub == .textClarity,
                isHidden: !isMainIdle && sub != .textClarity,
                expandedBodyHeight: expandedBodyHeight(for: .textClarity),
                onToggle: { toggleSubmenu(.textClarity) }
            ) {
                TextClaritySubpanel(disp: disp)
            }

            // 3. Circle-badge toggles: fixed vertical layout inside outer clip frame so they never squish
            VStack(alignment: .leading, spacing: 2) {
                CCToggleCircleRow(icon: "sparkles", title: "High Resolution (HiDPI)", isActive: disp.isCurrentHiDPI) {
                    manager.toggleHiDPIForCurrentResolution()
                }
                CCToggleCircleRow(title: "Set as Main Display", isActive: disp.isMain, badgeText: "M") {
                    manager.setAsMainDisplay(disp)
                }
            }
            .padding(.top, 4)
            .fixedSize(horizontal: false, vertical: true)
            .geometryGroup()
            .exitFade(visible: isMainIdle)
            .frame(height: isMainIdle ? nil : 0, alignment: .top)
            .clipped()
        }
        .frame(height: targetMiddleHeight, alignment: .top)
        .clipped()
    }

    private var toolsSection: some View {
        let sub = manager.activeSubmenu
        let isSysColors = (sub == .systemColors)
        let isMiddleExpanded = (sub == .displayMode || sub == .imageAdjustments || sub == .textClarity)
        return VStack(alignment: .leading, spacing: 0) {
            CCSectionDivider()
                .exitFade(visible: !isSysColors)
                .frame(height: isSysColors ? 0 : PopoverLayoutMetrics.dividerHeight, alignment: .top)
                .clipped()

            CCExpandableSection(
                icon: "circle.lefthalf.filled",
                title: "System Colors",
                isExpanded: isSysColors,
                isHidden: isMiddleExpanded,
                expandedBodyHeight: expandedBodyHeight(for: .systemColors),
                onToggle: { toggleSubmenu(.systemColors) }
            ) {
                SystemColorsSubpanel()
            }

            VStack(alignment: .leading, spacing: 2) {
                CCSwitchRow(
                    icon: "power",
                    title: "Launch at Login",
                    isOn: manager.launchAtLogin
                ) {
                    manager.setLaunchAtLogin(!manager.launchAtLogin)
                }
                CCMenuRow(icon: "arrow.counterclockwise", title: "Reset All Adjustments", subtitle: "⌘⌥⇧R") {
                    manager.resetAllDisplays()
                }
            }
            .padding(.top, 2)
            .fixedSize(horizontal: false, vertical: true)
            .geometryGroup()
            .exitFade(visible: !(isSysColors || isMiddleExpanded))
            .frame(height: (isSysColors || isMiddleExpanded) ? 0 : nil, alignment: .top)
            .clipped()

            CCSectionDivider()
                .exitFade(visible: !isMiddleExpanded)
                .frame(height: isMiddleExpanded ? 0 : PopoverLayoutMetrics.dividerHeight, alignment: .top)
                .clipped()

            CCFooterBar(
                status: manager.statusMessage,
                onRefresh: { manager.refreshDisplays() },
                onQuit: { NSApplication.shared.terminate(nil) }
            )
        }
    }
}
