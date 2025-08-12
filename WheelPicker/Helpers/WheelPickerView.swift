//
//  WheelPickerView.swift
//  WheelPicker
//
//  Created by Maxim Dmitrochenko on 8/12/25.
//

import SwiftUI

struct WheelPickerView<Label: View>: View {
    var range: ClosedRange<Int>
    @Binding var selectedValue: Int
    var config: WheelPickerConfig = .init()
    @ViewBuilder var label: (Int) -> Label
    @State private var activePosition: Int?
    var body: some View {
        GeometryReader {
            let size = $0.size
            /// Removing line-width from the width
            let width = size.width - (config.strokeStyle.lineWidth)
            let dia = min(max(width, size.height), width)
            let radius = dia / 2

            WheelPath(size, radius: radius)
                .stroke(config.strokeColor, style: config.strokeStyle)
                .overlay {
                    WheelPickerScrollView(size: size, radius: radius)
                }
                .compositingGroup()
                /// Removing line-width from the height (Using Offset)
                .offset(y: -config.strokeStyle.lineWidth / 2)
        }
        .frame(height: config.height)
        /// Setting up initial data and publishing data changes to the selectedValue property
        .task {
            guard activePosition == nil else { return }
            activePosition = selectedValue
        }
        .onChange(of: activePosition) { oldValue, newValue in
            if let newValue, selectedValue != newValue {
                selectedValue = newValue
            }
        }
        .onChange(of: selectedValue) { oldValue, newValue in
            if activePosition != newValue {
                withAnimation(.easeInOut(duration: 1)) {
                    activePosition = newValue
                }
            }
        }
        .onScrollPhaseChange { oldPhase, newPhase in
            if newPhase == .idle {
                Task {
                    activePosition = nil
                    try? await Task.sleep(for: .seconds(0))
                    activePosition = selectedValue
                }
            }
        }
    }

    /// Wheel Picker (Using ScrollView)
    @ViewBuilder
    func WheelPickerScrollView(size: CGSize, radius: CGFloat) -> some View {
        /// Clipping and limiting interaction only within its shape
        /// While limiting interaction is optional!
        let wheelShape = WheelPath(size, radius: radius)
            .strokedPath(config.strokeStyle)

        ScrollView(.horizontal) {
            LazyHStack(spacing: 0) {
                ForEach(ticks, id: \.self) { tick in
                    TickView(tick, size: size, radius: radius)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                }
            }
            .scrollTargetLayout()
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled(true)
        ///Starting and ending at the center
        .safeAreaPadding(.horizontal, (size.width - 8) / 2)
        .scrollTargetBehavior(.viewAligned(limitBehavior: .alwaysByOne))
        .scrollPosition(id: $activePosition, anchor: .center)
        .clipShape(wheelShape)
        .contentShape(wheelShape)
        /// Center Mark and Label Preview
        .overlay(alignment: .bottom) {
            let strokeWidth = config.strokeStyle.lineWidth
            let halfStrokeWidth = strokeWidth / 2

            VStack(spacing: -5) {
                Capsule()
                    .fill(config.activeTint)
                    .frame(width: 6, height: strokeWidth)

                Circle()
                    .fill(config.activeTint)
                    .frame(width: 12, height: 12)
            }
            .offset(y: -radius + halfStrokeWidth + 5)
        }
        .overlay(alignment: .bottom) {
            if let activePosition {
                label(activePosition)
                    .frame(
                        maxWidth: radius
                    )
            }
        }
    }

    @ViewBuilder
    func TickView(_ value: Int, size: CGSize, radius: CGFloat) -> some View {
        let strokeWidth = config.strokeStyle.lineWidth
        let halfStrokeWidth = strokeWidth / 2
        /// Larger tick for the frequency
        let isLargeTick =
            (ticks.firstIndex(of: value) ?? 0) % config.largeTickFrequency == 0

        GeometryReader { proxy in
            /// Rotating the tick to match the Stroke border shape!
            let minX = proxy.frame(in: .scrollView(axis: .horizontal)).minX
            let midX = proxy.frame(in: .scrollView(axis: .horizontal)).midX
            let halfWidth = size.width / 2

            /// Left-Right
            let progress = max(min(midX / halfWidth, 1), -1)
            /// -180...180
            let rotation = Angle(degrees: progress * 180)

            Capsule()
                .fill(config.inactiveTint)
                .offset(y: -radius + halfStrokeWidth)
                .rotationEffect(rotation, anchor: .bottom)
                .offset(x: -minX)
        }
        .frame(
            width: 3,
            height: isLargeTick ? (strokeWidth - 10) : halfStrokeWidth
        )
        .frame(width: 8, alignment: .leading)
    }

    /// Wheel Shape
    func WheelPath(_ size: CGSize, radius: CGFloat) -> Path {
        return Path { path in
            path.addArc(
                /// Bottom Center
                center: .init(x: size.width / 2, y: size.height),
                radius: radius,
                startAngle: .degrees(180),
                endAngle: .degrees(0),
                clockwise: false
            )
        }
    }

    /// Converting Range into Array of Int
    var ticks: [Int] {
        stride(from: range.lowerBound, through: range.upperBound, by: 1)
            .compactMap({ $0 })
    }

    // MARK: Config
    struct WheelPickerConfig {
        var activeTint: Color = .primary
        var inactiveTint: Color = Color.gray
        var largeTickFrequency: Int = 5
        var strokeStyle: StrokeStyle = .init(
            lineWidth: 50,
            lineCap: .round,
            lineJoin: .round
        )
        var strokeColor: Color = .black.opacity(0.1)
        var height: CGFloat = 200
        var labelScale: CGFloat = 2.0
    }
}

#Preview {
    ContentView()
}
