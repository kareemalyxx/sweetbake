//
//  NeededAddonsWidget.swift
//  SweetBakeWidgets
//
//  Interactive Checklist Widget:
//  - Check off cake toppers, flowers, ingredients, and packaging without opening the app
//  - Shows live prep progress with native Gauge (.linearCapacity)
//  - Supports systemSmall, systemMedium, systemLarge, and accessoryRectangular
//  - Full Liquid Glass / accented rendering mode support
//

import WidgetKit
import SwiftUI
import AppIntents

struct NeededAddonsEntry: TimelineEntry {
    let date: Date
    let data: NeededAddonsWidgetData
    let relevance: TimelineEntryRelevance?
}

struct NeededAddonsProvider: TimelineProvider {
    func placeholder(in context: Context) -> NeededAddonsEntry {
        NeededAddonsEntry(date: .now, data: .sample, relevance: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (NeededAddonsEntry) -> Void) {
        let data = context.isPreview ? .sample : SweetBakeWidgetStorage.loadNeededAddons()
        completion(NeededAddonsEntry(date: .now, data: data, relevance: makeRelevance(for: data)))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<NeededAddonsEntry>) -> Void) {
        let data = SweetBakeWidgetStorage.loadNeededAddons()
        let now = Date()
        let entry = NeededAddonsEntry(date: now, data: data, relevance: makeRelevance(for: data))
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: now) ?? now
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func makeRelevance(for data: NeededAddonsWidgetData) -> TimelineEntryRelevance? {
        guard data.totalPendingCount > 0 else { return nil }
        return TimelineEntryRelevance(score: Float(min(90, 30 + data.totalPendingCount * 10)), duration: 4 * 3600)
    }
}

// MARK: - Root Entry View

struct NeededAddonsWidgetView: View {
    @Environment(\.widgetFamily) private var family
    var entry: NeededAddonsEntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallAddonsView(data: entry.data)
        case .systemLarge:
            ListAddonsView(data: entry.data, maxRows: 7)
        case .accessoryRectangular:
            RectangularAddonsView(data: entry.data)
        default:
            ListAddonsView(data: entry.data, maxRows: 3)
        }
    }
}

// MARK: - Home Screen: Small (Interactive)

private struct SmallAddonsView: View {
    @Environment(\.widgetRenderingMode) private var renderingMode
    let data: NeededAddonsWidgetData

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Checklist")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                Spacer()
                Text("\(data.totalPendingCount)")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(renderingMode == .fullColor ? Color("DeepRose", bundle: nil) : .primary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(
                        renderingMode == .fullColor
                            ? Color("BlushPink", bundle: nil)
                            : Color.primary.opacity(0.14)
                    )
                    .clipShape(Capsule())
                    .widgetAccentable()
            }

            Gauge(value: data.completionFraction) {
                EmptyView()
            }
            .gaugeStyle(.linearCapacity)
            .tint(renderingMode == .fullColor ? Color("DeepRose", bundle: nil) : .primary)

            Spacer(minLength: 4)

            let pendingItems = data.items.filter { !$0.isCompleted }
            if pendingItems.isEmpty {
                VStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(renderingMode == .fullColor ? .green : .primary)
                    Text("All Prepped")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                }
                .frame(maxWidth: .infinity)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(pendingItems.prefix(2)) { item in
                        InteractiveAddonRow(item: item, compact: true)
                    }
                    if pendingItems.count > 2 {
                        Text("+\(pendingItems.count - 2) more")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundStyle(.secondary)
                            .padding(.leading, 20)
                    }
                }
            }
        }
        .padding(4)
        .widgetURL(URL(string: "sweetbake://checklist?category=addons"))
    }
}

// MARK: - Home Screen: Medium & Large (Interactive)

private struct ListAddonsView: View {
    @Environment(\.widgetRenderingMode) private var renderingMode
    let data: NeededAddonsWidgetData
    let maxRows: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "checklist")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(renderingMode == .fullColor ? Color("DeepRose", bundle: nil) : .primary)
                    .widgetAccentable()

                Text("Prep Checklist")
                    .font(.system(size: 15, weight: .bold, design: .rounded))

                Spacer()

                Text("\(data.totalPendingCount) left")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }

            Gauge(value: data.completionFraction) {
                EmptyView()
            }
            .gaugeStyle(.linearCapacity)
            .tint(renderingMode == .fullColor ? Color("DeepRose", bundle: nil) : .primary)

            if data.items.isEmpty {
                Spacer()
                HStack {
                    Spacer()
                    Label("All toppers, florals & supplies ready!", systemImage: "checkmark.seal.fill")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                Spacer()
            } else {
                // Show pending first, then completed so toggling gives instant visual feedback
                let sorted = data.items.sorted { !$0.isCompleted && $1.isCompleted }
                VStack(spacing: 0) {
                    ForEach(Array(sorted.prefix(maxRows).enumerated()), id: \.element.id) { index, item in
                        InteractiveAddonRow(item: item, compact: false)
                            .padding(.vertical, 4)
                        if index < min(sorted.count, maxRows) - 1 {
                            Divider()
                                .padding(.leading, 28)
                                .opacity(0.3)
                        }
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(4)
        .widgetURL(URL(string: "sweetbake://checklist?category=addons"))
    }
}

// MARK: - Lock Screen Accessory Rectangular

private struct RectangularAddonsView: View {
    let data: NeededAddonsWidgetData

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Prep Checklist")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                Spacer()
                Text("\(data.totalPendingCount) left")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }

            Gauge(value: data.completionFraction) {
                EmptyView()
            }
            .gaugeStyle(.linearCapacity)

            let pending = data.items.filter { !$0.isCompleted }
            if let first = pending.first {
                Text(first.title)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .lineLimit(1)
            } else {
                Text("All items prepped")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .widgetURL(URL(string: "sweetbake://checklist?category=addons"))
    }
}

// MARK: - Interactive Checklist Row

private struct InteractiveAddonRow: View {
    @Environment(\.widgetRenderingMode) private var renderingMode
    let item: AddonItemWidgetData
    let compact: Bool

    var body: some View {
        Button(intent: ToggleAddonCompleteIntent(itemID: item.id)) {
            HStack(spacing: 8) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: compact ? 14 : 18, weight: .semibold))
                    .foregroundStyle(
                        renderingMode == .fullColor
                            ? (item.isCompleted ? .green : Color("DeepRose", bundle: nil))
                            : .primary
                    )
                    .widgetAccentable()

                Text(item.title)
                    .font(.system(size: compact ? 11 : 13, weight: .medium, design: .rounded))
                    .strikethrough(item.isCompleted, color: .secondary)
                    .foregroundStyle(item.isCompleted ? .secondary : .primary)
                    .lineLimit(1)

                Spacer(minLength: 0)

                if !compact {
                    Text(item.category)
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Widget Declaration

public struct NeededAddonsWidget: Widget {
    public static let kind: String = "NeededAddonsWidget"

    public init() {}

    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: Self.kind, provider: NeededAddonsProvider()) { entry in
            NeededAddonsWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    Color("Cream", bundle: nil)
                }
        }
        .configurationDisplayName("Prep Checklist")
        .description("Check off cake toppers, flowers, and supplies directly from your Home Screen.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .accessoryRectangular
        ])
    }
}
