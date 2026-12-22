import SwiftUI

struct DisplayModeSubpanel: View, Equatable {
    let disp: DisplayInfo
    let favoriteIDs: [String]
    let showAllModes: Bool
    let isManagingFavorites: Bool

    static func == (lhs: DisplayModeSubpanel, rhs: DisplayModeSubpanel) -> Bool {
        lhs.disp.id == rhs.disp.id &&
        lhs.disp.currentWidth == rhs.disp.currentWidth &&
        lhs.disp.currentHeight == rhs.disp.currentHeight &&
        lhs.disp.isCurrentHiDPI == rhs.disp.isCurrentHiDPI &&
        lhs.disp.currentRefreshRate == rhs.disp.currentRefreshRate &&
        lhs.disp.modes.count == rhs.disp.modes.count &&
        lhs.favoriteIDs == rhs.favoriteIDs &&
        lhs.showAllModes == rhs.showAllModes &&
        lhs.isManagingFavorites == rhs.isManagingFavorites
    }

    private var favoriteModes: [DisplayModeItem] {
        let favSet = Set(favoriteIDs)
        return disp.modes.filter { favSet.contains($0.id) }
    }
    private var nativeModes: [DisplayModeItem] { disp.modes.filter(\.isNative) }
    private var filteredModes: [DisplayModeItem] {
        let modes = disp.modes.filter { !$0.isNative }
        guard !showAllModes, let native = nativeModes.first else { return modes }
        let natRatio = Double(native.width) / Double(max(native.height, 1))
        return modes.filter { abs(Double($0.width) / Double(max($0.height, 1)) - natRatio) < 0.02 }
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(alignment: .leading, spacing: 5) {
                // Favorites section + [★ Manage…] button (matching BetterDisplay Image #1)
                HStack(spacing: 4) {
                    Text(favoriteModes.isEmpty ? "No favorites added." : "Favorite modes:")
                        .font(.system(size: 10.5, weight: .regular))
                        .foregroundColor(CCTheme.textMuted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                    Spacer()
                    Button {
                        DisplayManager.shared.isManagingFavorites.toggle()
                    } label: {
                        HStack(spacing: 3) {
                            Image(systemName: isManagingFavorites ? "checkmark.circle.fill" : "star.circle")
                                .font(.system(size: 10, weight: .medium))
                            Text(isManagingFavorites ? "Done" : "Manage…")
                                .font(.system(size: 10, weight: .medium))
                        }
                        .foregroundColor(isManagingFavorites ? .white : Color.white.opacity(0.88))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2.5)
                        .background(pillCapsuleBackground(isActive: isManagingFavorites))
                        .overlay(pillCapsuleBorder)
                        .animation(CCMotion.toggle, value: isManagingFavorites)
                    }
                    .buttonStyle(CCPillButtonStyle())
                }
                .padding(.top, 34)

                if !favoriteModes.isEmpty {
                    VStack(alignment: .leading, spacing: 5) {
                        ForEach(favoriteModes) { item in modeRow(item) }
                    }
                }

                Text("Default and native modes:")
                    .font(.system(size: 10.5, weight: .regular))
                    .foregroundColor(CCTheme.textMuted)
                    .padding(.top, 2)
                ForEach(nativeModes) { item in modeRow(item) }

                HStack(spacing: 4) {
                    Text("Modes matching default filter:")
                        .font(.system(size: 10.5, weight: .regular))
                        .foregroundColor(CCTheme.textMuted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                    Spacer(minLength: 4)
                    Button {
                        DisplayManager.shared.showAllModesInSubpanel.toggle()
                    } label: {
                        HStack(spacing: 3) {
                            Image(systemName: "line.3.horizontal.decrease.circle")
                                .font(.system(size: 9.5, weight: .medium))
                            Text("Filter: \(showAllModes ? "All" : "Aspect")")
                                .font(.system(size: 10, weight: .medium))
                        }
                        .foregroundColor(showAllModes ? .white : Color.white.opacity(0.88))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2.5)
                        .background(pillCapsuleBackground(isActive: showAllModes))
                        .overlay(pillCapsuleBorder)
                        .animation(CCMotion.toggle, value: showAllModes)
                    }
                    .buttonStyle(CCPillButtonStyle())
                }
                .padding(.top, 2)
                ForEach(filteredModes) { item in modeRow(item) }
            }
            .padding(.trailing, 10)
        }
        .contentMargins(.top, 28, for: .scrollIndicators)
        .frame(maxHeight: .infinity)
    }

    private func pillCapsuleBackground(isActive: Bool) -> some View {
        Capsule()
            .fill(
                isActive
                ? CCTheme.accentGradient
                : LinearGradient(
                    colors: [Color.white.opacity(0.10), Color.white.opacity(0.10)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
    }

    private var pillCapsuleBorder: some View {
        Capsule()
            .strokeBorder(CCTheme.specularBorder(top: 0.24, bottom: 0.06), lineWidth: 0.6)
    }

    private func modeRow(_ item: DisplayModeItem) -> some View {
        let isCurrent = (item.width == disp.currentWidth && item.height == disp.currentHeight && item.isHiDPI == disp.isCurrentHiDPI && item.refreshRate == disp.currentRefreshRate)
        let isFav = favoriteIDs.contains(item.id)
        return Button {
            if isManagingFavorites {
                DisplayManager.shared.toggleFavoriteMode(item, for: disp)
            } else {
                DisplayManager.shared.setDisplayMode(item, for: disp)
            }
        } label: {
            HStack(spacing: 4) {
                Group {
                    if isManagingFavorites {
                        Image(systemName: isFav ? "star.circle.fill" : "plus.circle")
                            .foregroundColor(isFav ? Color.yellow : CCTheme.textMuted)
                    } else if isCurrent {
                        Image(systemName: isFav ? "star.circle.fill" : "checkmark.circle.fill")
                            .foregroundColor(CCTheme.accentBlue)
                    } else if isFav {
                        Image(systemName: "star.circle.fill")
                            .foregroundColor(Color.yellow.opacity(0.85))
                    } else if item.isNative {
                        Image(systemName: "star.circle")
                            .foregroundColor(CCTheme.textMuted)
                    } else {
                        Image(systemName: "circle.dotted")
                            .foregroundColor(CCTheme.textMuted)
                    }
                }
                .font(.system(size: 13.5, weight: .medium))
                .frame(width: 18, height: 18)

                Text(verbatim: "\(item.width) × \(item.height)")
                    .font(.system(size: 11.5, weight: isCurrent ? .medium : .regular))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.9)
                    .foregroundColor(Color.white.opacity(isCurrent ? 0.98 : 0.88))

                Spacer(minLength: 2)

                HStack(spacing: 3) {
                    if item.isHiDPI {
                        Image(systemName: "sparkles")
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundColor(isCurrent ? Color.white.opacity(0.85) : CCTheme.textMuted)
                    }
                    CCModeBadge(text: item.aspectRatioString)
                    CCModeBadge(text: "\(item.refreshRate)Hz")
                    CCModeBadge(text: "\(item.bitDepth)-bit")
                }
            }
            .padding(.horizontal, 5)
            .padding(.vertical, 3.5)
            .background(
                RoundedRectangle(cornerRadius: CCTheme.subRowRadius, style: .continuous)
                    .fill(isCurrent ? CCTheme.accentSelectionFill : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: CCTheme.subRowRadius, style: .continuous)
                    .strokeBorder(
                        isCurrent ? Color.white.opacity(0.18) : Color.clear,
                        lineWidth: 0.6
                    )
            )
            .animation(CCMotion.toggle, value: isCurrent)
            .contentShape(Rectangle())
        }
        .buttonStyle(CCRowButtonStyle(cornerRadius: CCTheme.subRowRadius))
    }
}

struct ImageAdjustmentsSubpanel: View {
    @ObservedObject var manager = DisplayManager.shared
    let disp: DisplayInfo

    var body: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(spacing: 4) {
                slider("Contrast", "circle.lefthalf.filled", \.contrast, -0.5...0.5, badge: true)
                    .padding(.top, 34)
                slider("Gamma", "sparkles", \.gamma, -0.5...0.5, badge: true)
                slider("Gain", "bolt", \.gain, -0.5...0.5, badge: true)
                CCSubpanelDivider()
                slider("Highlight", "sun.max", \.highlight, -0.5...0.5)
                slider("Shadow", "moon", \.shadow, -0.5...0.5)
                CCSubpanelDivider()
                slider("Color Temperature", "thermometer.sun", \.colorTemperature, -0.5...0.5, badge: true)
                slider("Saturation", "circle.lefthalf.filled", \.saturation, -1.0...1.0)
                slider("Vibrance", "slider.horizontal.3", \.vibrance, -1.0...1.0)
                slider("Hue", "circle.dotted", \.hue, -1.0...1.0)
                slider("Sepia", "photo", \.sepia, 0.0...1.0)
                slider("Quantization", "chart.bar.fill", \.quantization, 4.0...256.0, badge: true, neutral: 256.0)
                CCSubpanelDivider()
                slider("Gamma (Red)", "r.circle", \.gammaRed, -0.5...0.5, badge: true)
                slider("Gamma (Green)", "g.circle", \.gammaGreen, -0.5...0.5, badge: true)
                slider("Gamma (Blue)", "b.circle", \.gammaBlue, -0.5...0.5, badge: true)
                CCSubpanelDivider()
                slider("Gain (Red)", "r.circle", \.gainRed, -0.5...0.5, badge: true)
                slider("Gain (Green)", "g.circle", \.gainGreen, -0.5...0.5, badge: true)
                slider("Gain (Blue)", "b.circle", \.gainBlue, -0.5...0.5, badge: true)

                CCSubpanelDivider()

                CCToggleCircleRow(
                    icon: "paintpalette",
                    title: "Enable Color Table Control",
                    isActive: manager.currentAdjustments.enableColorTable,
                    horizontalPadding: 2
                ) {
                    var a = manager.currentAdjustments
                    a.enableColorTable.toggle()
                    manager.currentAdjustments = a
                }

                CCSubpanelDivider()

                CCToggleCircleRow(
                    icon: "pause.circle",
                    title: "Suspend All Adjustments",
                    isActive: manager.currentAdjustments.suspended,
                    horizontalPadding: 2
                ) {
                    var a = manager.currentAdjustments
                    a.suspended.toggle()
                    manager.currentAdjustments = a
                }

                Button {
                    var a = manager.currentAdjustments
                    a.resetColors()
                    manager.currentAdjustments = a
                } label: {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color.white.opacity(0.10))
                            .frame(width: 20, height: 20)
                            .overlay(
                                Circle()
                                    .strokeBorder(
                                        CCTheme.specularBorder(top: 0.24, bottom: 0.06),
                                        lineWidth: 0.6
                                    )
                            )
                            .overlay(
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.system(size: 10.5, weight: .medium))
                                    .foregroundColor(Color.white.opacity(0.85))
                            )
                        Text("Reset All Adjustments")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(CCTheme.textPrimary)
                        Spacer()
                    }
                    .padding(.horizontal, 2)
                    .frame(height: 26)
                    .contentShape(Rectangle())
                }
                .buttonStyle(CCRowButtonStyle())
            }
            .padding(.trailing, 10)
        }
        .contentMargins(.top, 28, for: .scrollIndicators)
        .frame(maxHeight: .infinity)
    }

    private func adjustmentBinding(_ keyPath: WritableKeyPath<ImageAdjustments, Double>) -> Binding<Double> {
        Binding(get: { manager.currentAdjustments[keyPath: keyPath] }, set: { value in
            var a = manager.currentAdjustments; a[keyPath: keyPath] = value; manager.currentAdjustments = a
        })
    }

    private func adjustmentBinding(_ keyPath: WritableKeyPath<ImageAdjustments, Bool>) -> Binding<Bool> {
        Binding(get: { manager.currentAdjustments[keyPath: keyPath] }, set: { value in
            var a = manager.currentAdjustments; a[keyPath: keyPath] = value; manager.currentAdjustments = a
        })
    }

    private func slider(_ title: String, _ icon: String, _ keyPath: WritableKeyPath<ImageAdjustments, Double>, _ range: ClosedRange<Double>, badge: Bool = false, neutral: Double = 0) -> some View {
        let v = manager.currentAdjustments[keyPath: keyPath]
        let span = range.upperBound - range.lowerBound
        let labelText = range.upperBound > 10 ? "\(Int(round(v)))" : "\(Int(round((v / max(span * 0.5, 0.5)) * 100)))%"
        return CCSlider(title: title, icon: icon, hasPaletteBadge: badge, value: adjustmentBinding(keyPath), range: range, neutralValue: neutral, rightLabel: labelText, horizontalPadding: 2)
    }
}

struct TextClaritySubpanel: View {
    @ObservedObject var manager = DisplayManager.shared
    let disp: DisplayInfo

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 6) {
                Image(systemName: disp.isCurrentHiDPI ? "sparkles" : "display")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(disp.isCurrentHiDPI ? CCTheme.accentBlue : CCTheme.textMuted)
                    .frame(width: 18, height: 18, alignment: .center)
                Text("Current framebuffer")
                    .font(.system(size: 11.5, weight: .regular))
                    .foregroundColor(Color.white.opacity(0.85))
                Spacer()
                CCModeBadge(text: disp.isCurrentHiDPI ? "HiDPI 2×" : "LoDPI 1×")
            }
            .padding(.horizontal, 2)
            .padding(.top, 34)

            if !disp.isBuiltin {
                Button {
                    manager.installSystemFlexibleScalingOverride(for: disp)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.down.doc.fill")
                            .font(.system(size: 10, weight: .medium))
                        Text("Install Flexible HiDPI Override…")
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 3.5)
                    .background(
                        Capsule()
                            .fill(CCTheme.accentGradient)
                    )
                    .overlay(
                        Capsule()
                            .strokeBorder(
                                CCTheme.specularBorder(top: 0.36, bottom: 0.08),
                                lineWidth: 0.6
                            )
                    )
                }
                .buttonStyle(CCPillButtonStyle())
                .padding(.horizontal, 2)
            }

            Text("macOS Font Smoothing")
                .font(.system(size: 11.5, weight: .medium))
                .foregroundColor(CCTheme.textPrimary)
                .padding(.horizontal, 2)

            HStack(spacing: 2) {
                ForEach(Array(["Off", "Light", "Medium", "Heavy"].enumerated()), id: \.offset) { level, title in
                    let active = (manager.fontSmoothingLevel == level)
                    Button {
                        manager.setFontSmoothing(level)
                    } label: {
                        Text(title)
                            .font(.system(size: 10.5, weight: active ? .medium : .regular))
                            .foregroundColor(active ? .white : Color.white.opacity(0.76))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 3.5)
                            .background(
                                RoundedRectangle(cornerRadius: CCTheme.segmentRadius, style: .continuous)
                                    .fill(
                                        active
                                        ? CCTheme.accentGradient
                                        : LinearGradient(colors: [.clear, .clear], startPoint: .top, endPoint: .bottom)
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: CCTheme.segmentRadius, style: .continuous)
                                    .strokeBorder(
                                        active
                                        ? CCTheme.specularBorder(top: 0.35, bottom: 0.08)
                                        : LinearGradient(colors: [.clear, .clear], startPoint: .top, endPoint: .bottom),
                                        lineWidth: 0.6
                                    )
                            )
                            .animation(CCMotion.toggle, value: active)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(CCPillButtonStyle(cornerRadius: CCTheme.segmentRadius))
                }
            }
            .padding(2)
            .background(
                RoundedRectangle(cornerRadius: CCTheme.rowRadius, style: .continuous)
                    .fill(CCTheme.cardFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: CCTheme.rowRadius, style: .continuous)
                    .strokeBorder(
                        CCTheme.specularBorder(top: 0.16, bottom: 0.05),
                        lineWidth: 0.6
                    )
            )
            .padding(.horizontal, 2)

            CCSlider(
                title: "Monitor Sharpness (DDC)",
                icon: "viewfinder",
                value: Binding(
                    get: { manager.currentAdjustments.hardwareSharpness },
                    set: { manager.setHardwareSharpness($0) }
                ),
                range: 0.0...1.0,
                neutralValue: 0.5,
                rightLabel: "\(Int(round(manager.currentAdjustments.hardwareSharpness * 100)))%",
                horizontalPadding: 2
            )
            Spacer(minLength: 0)
        }
    }
}

struct SystemColorsSubpanel: View {
    @ObservedObject var manager = DisplayManager.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            CCToggleCircleRow(icon: "circle.lefthalf.filled", title: "Enable Dark Mode", isActive: manager.isDarkMode, horizontalPadding: 2) { manager.isDarkMode.toggle(); SystemColorsController.shared.isDarkMode = manager.isDarkMode }
                .padding(.top, 34)
            CCToggleCircleRow(icon: "sun.max.fill", title: "Enable True Tone", isActive: manager.isTrueToneEnabled, horizontalPadding: 2) { manager.isTrueToneEnabled.toggle(); SystemColorsController.shared.isTrueToneEnabled = manager.isTrueToneEnabled }
            CCToggleCircleRow(icon: "sun.max", title: "Enable Night Shift", isActive: manager.isNightShiftEnabled, horizontalPadding: 2) { manager.isNightShiftEnabled.toggle(); SystemColorsController.shared.isNightShiftEnabled = manager.isNightShiftEnabled }
            CCSubpanelDivider()
            CCSlider(
                title: "Night Shift Intensity",
                icon: "sun.max",
                value: Binding(
                    get: { manager.nightShiftStrength },
                    set: { manager.nightShiftStrength = $0; SystemColorsController.shared.nightShiftStrength = Float($0) }
                ),
                range: 0.0...1.0,
                rightLabel: "\(Int(round(manager.nightShiftStrength * 100)))%",
                showResetButton: false,
                horizontalPadding: 2
            )
            Spacer(minLength: 0)
        }
    }
}
