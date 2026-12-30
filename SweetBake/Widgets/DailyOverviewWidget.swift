//
//  DailyOverviewWidget.swift
//  SweetBakeWidgets
//
//  Glanceable Bakery Command Center Widget:
//  - Shows Today's Bakes, Weekly Rush mini bar chart (Canvas — low memory),
//    Net Profit, Pending Balance Due, and Fulfillment Gauge
//  - One-tap Refresh interactive Button(intent:)
//  - Supports systemSmall, systemMedium, accessoryCircular, and accessoryRectangular
//

import WidgetKit
import SwiftUI
import AppIntents

struct DailyOverviewEntry: TimelineEntry {
    let date: Date
    let data: DailyOverviewWidgetData
}

struct DailyOverviewProvider: TimelineProvider {
    func placeholder(in context: Context) -> DailyOverviewEntry {
        DailyOverviewEntry(date: .now, data: .sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (DailyOverviewEntry) -> Void) {
        let data = context.isPreview ? .sample : SweetBakeWidgetStorage.loadDailyOverview()
        completion(DailyOverviewEntry(date: .now, data: data))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<DailyOverviewEntry>) -> Void) {
        let data = SweetBakeWidgetStorage.loadDailyOverview()
        let now = Date()
        let entry = DailyOverviewEntry(date: now, data: data)
        let nextMidnight = Calendar.current.startOfDay(for: Calendar.current.date(byAdding: .day, value: 1, to: now) ?? now)
        let refresh = Calendar.current.date(byAdding: .hour, value: 2, to: now) ?? nextMidnight
        completion(Timeline(entries: [entry], policy: .after(min(refresh, nextMidnight))))
    }
}

// MARK: - Root Entry View

struct DailyOverviewWidgetView: View {
    @Environment(\.widgetFamily) private var family
    var entry: DailyOverviewEntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallOverviewView(data: entry.data)
        case .accessoryCircular:
            CircularOverviewView(data: entry.data)
        case .accessoryRectangular:
            RectangularOverviewView(data: entry.data)
        default:
            MediumOverviewView(data: entry.data)
        }
    }
}

// MARK: - Home Screen: Small

private struct SmallOverviewView: View {
    @Environment(\.widgetRenderingMode) private var renderingMode
    let data: DailyOverviewWidgetData

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Today")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(.secondary)
                Spacer()
                Button(intent: RefreshSweetBakeWidgetsIntent()) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(renderingMode == .fullColor ? Color("DeepRose", bundle: nil) : .primary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Refresh overview")
                .widgetAccentable()
            }

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(data.todayOrdersCount)")
                    .font(.system(size: 32, weight: .light, design: .rounded))
                    .monospacedDigit()
                Text(data.todayOrdersCount == 1 ? "bake" : "bakes")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 4)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Profit")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("$\(Int(data.netProfit))")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(renderingMode == .fullColor ? Color("DeepRose", bundle: nil) : .primary)
                        .widgetAccentable()
                }

                HStack {
                    Text("Due")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("$\(Int(data.pendingBalanceDue))")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .monospacedDigit()
                }
            }
        }
        .padding(4)
        .widgetURL(URL(string: "sweetbake://finances"))
    }
}

// MARK: - Home Screen: Medium (7-Day Rush Canvas Chart + KPIs)

private struct MediumOverviewView: View {
    @Environment(\.widgetRenderingMode) private var renderingMode
    let data: DailyOverviewWidgetData

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text("SweetBake Pulse")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                Spacer()
                Text("\(data.weekOrdersCount) this week")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                Button(intent: RefreshSweetBakeWidgetsIntent()) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(renderingMode == .fullColor ? Color("DeepRose", bundle: nil) : .primary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Refresh SweetBake Pulse")
                .widgetAccentable()
            }

            HStack(spacing: 12) {
                // Left: Lightweight Canvas 7-day mini bar chart
                VStack(alignment: .leading, spacing: 4) {
                    Canvas { context, size in
                        let counts = data.nextSevenDayCounts
                        let maxVal = max(counts.max() ?? 1, 1)
                        let count = max(counts.count, 1)
                        let spacing: CGFloat = 6
                        let barWidth = max(6, (size.width - spacing * CGFloat(count - 1)) / CGFloat(count))
                        let chartHeight = size.height - 16

                        for idx in 0..<count {
                            let val = counts[idx]
                            let ratio = CGFloat(val) / CGFloat(maxVal)
                            let barHeight = val > 0 ? max(8, chartHeight * ratio) : 4
                            let x = CGFloat(idx) * (barWidth + spacing)
                            let y = chartHeight - barHeight
                            let rect = CGRect(x: x, y: y, width: barWidth, height: barHeight)
                            let path = Path(roundedRect: rect, cornerRadius: 4)
                            let color: Color = val > 0
                                ? (renderingMode == .fullColor ? Color("DeepRose", bundle: nil) : .primary)
                                : Color.primary.opacity(0.15)
                            context.fill(path, with: .color(color))
                        }
                    }
                    .frame(height: 52)

                    HStack(spacing: 0) {
                        ForEach(Array(data.nextSevenDayLabels.enumerated()), id: \.offset) { _, label in
                            Text(label)
                                .font(.system(size: 10, weight: .semibold, design: .rounded))
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
                .frame(maxWidth: .infinity)

                Divider().opacity(0.3)

                // Right: Key financials at a glance
                VStack(alignment: .leading, spacing: 8) {
                    MetricRow(
                        label: "Net Profit",
                        value: "$\(Int(data.netProfit))",
                        accent: renderingMode == .fullColor ? Color("DeepRose", bundle: nil) : .primary
                    )
                    MetricRow(
                        label: "Balance Due",
                        value: "$\(Int(data.pendingBalanceDue))",
                        accent: .primary
                    )
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("Fulfilled")
                                .font(.system(size: 10, weight: .semibold, design: .rounded))
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("\(Int(data.fulfilledFraction * 100))%")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .monospacedDigit()
                        }
                        Gauge(value: data.fulfilledFraction) {
                            EmptyView()
                        }
                        .gaugeStyle(.linearCapacity)
                        .tint(renderingMode == .fullColor ? Color("DeepRose", bundle: nil) : .primary)
                    }
                }
                .frame(width: 120)
            }
        }
        .padding(4)
        .widgetURL(URL(string: "sweetbake://finances"))
    }
}

private struct MetricRow: View {
    let label: String
    let value: String
    let accent: Color

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(accent)
        }
    }
}

// MARK: - Lock Screen Accessory Views

private struct CircularOverviewView: View {
    let data: DailyOverviewWidgetData

    var body: some View {
        Gauge(value: data.fulfilledFraction) {
            Text("DONE")
        } currentValueLabel: {
            Text("\(data.todayOrdersCount)")
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .monospacedDigit()
        }
        .gaugeStyle(.accessoryCircular)
        .widgetURL(URL(string: "sweetbake://finances"))
    }
}

private struct RectangularOverviewView: View {
    let data: DailyOverviewWidgetData

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("SweetBake Today")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                Spacer()
                Text("\(data.todayOrdersCount) due")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .monospacedDigit()
            }
            Gauge(value: data.fulfilledFraction) {
                EmptyView()
            }
            .gaugeStyle(.linearCapacity)
            HStack {
                Text("Profit $\(Int(data.netProfit))")
                Spacer()
                Text("Due $\(Int(data.pendingBalanceDue))")
            }
            .font(.system(size: 11, weight: .semibold, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(.secondary)
        }
        .widgetURL(URL(string: "sweetbake://finances"))
    }
}

// MARK: - Widget Declaration

public struct DailyOverviewWidget: Widget {
    public static let kind: String = "DailyOverviewWidget"

    public init() {}

    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: Self.kind, provider: DailyOverviewProvider()) { entry in
            DailyOverviewWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    Color("Cream", bundle: nil)
                }
        }
        .configurationDisplayName("SweetBake Pulse")
        .description("See today's bakes, 7-day rush chart, net profit, and balance due at a glance.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .accessoryCircular,
            .accessoryRectangular
        ])
    }
}
