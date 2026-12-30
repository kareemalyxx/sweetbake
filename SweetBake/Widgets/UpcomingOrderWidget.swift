//
//  UpcomingOrderWidget.swift
//  SweetBakeWidgets
//
//  Interactive Home Screen & Lock Screen widget for the next cake order:
//  - Advance status (Bake -> Decorate -> Delivered) right from the widget
//  - Shows Balance Due, Fulfillment, Multi-Flavor summary, and live countdown
//  - Adapts to Light/Dark, Accented/Tinted Liquid Glass, and Smart Stack relevance
//

import WidgetKit
import SwiftUI
import AppIntents

struct UpcomingOrderEntry: TimelineEntry {
    let date: Date
    let order: UpcomingOrderWidgetData?
    let relevance: TimelineEntryRelevance?
}

struct UpcomingOrderProvider: TimelineProvider {
    func placeholder(in context: Context) -> UpcomingOrderEntry {
        UpcomingOrderEntry(date: .now, order: .sample, relevance: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (UpcomingOrderEntry) -> Void) {
        let order = context.isPreview ? .sample : (SweetBakeWidgetStorage.loadUpcomingOrder() ?? .sample)
        completion(UpcomingOrderEntry(date: .now, order: order, relevance: makeRelevance(for: order)))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<UpcomingOrderEntry>) -> Void) {
        let order = SweetBakeWidgetStorage.loadUpcomingOrder()
        let now = Date()
        let entry = UpcomingOrderEntry(date: now, order: order, relevance: makeRelevance(for: order))
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: now) ?? now
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func makeRelevance(for order: UpcomingOrderWidgetData?) -> TimelineEntryRelevance? {
        guard let order, order.status != "Delivered" else { return nil }
        let hoursLeft = order.deliveryDate.timeIntervalSinceNow / 3600
        if hoursLeft <= 6 {
            return TimelineEntryRelevance(score: 100, duration: 6 * 3600)
        } else if hoursLeft <= 24 {
            return TimelineEntryRelevance(score: 70, duration: 12 * 3600)
        }
        return TimelineEntryRelevance(score: 30, duration: 24 * 3600)
    }
}

// MARK: - Root Entry View

struct UpcomingOrderWidgetView: View {
    @Environment(\.widgetFamily) private var family
    var entry: UpcomingOrderEntry

    var body: some View {
        Group {
            if let order = entry.order {
                switch family {
                case .systemSmall:
                    SmallUpcomingOrderView(order: order)
                case .accessoryCircular:
                    CircularUpcomingOrderView(order: order)
                case .accessoryRectangular:
                    RectangularUpcomingOrderView(order: order)
                case .accessoryInline:
                    InlineUpcomingOrderView(order: order)
                default:
                    MediumUpcomingOrderView(order: order)
                }
            } else {
                EmptyUpcomingOrderView(family: family)
            }
        }
    }
}

// MARK: - Home Screen: Small

private struct SmallUpcomingOrderView: View {
    @Environment(\.widgetRenderingMode) private var renderingMode
    let order: UpcomingOrderWidgetData

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 4) {
                StatusBadge(status: order.status)
                Spacer()
                Image(systemName: order.fulfillmentType.lowercased() == "delivery" ? "box.truck.fill" : "bag.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(renderingMode == .fullColor ? Color("DeepRose", bundle: nil) : .primary)
                    .widgetAccentable()
            }

            Spacer(minLength: 4)

            VStack(alignment: .leading, spacing: 4) {
                Text(order.customerName)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .lineLimit(1)

                Text(order.cakeType)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(order.deliveryDate, style: .time)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .monospacedDigit()
                    Text(order.deliveryDate, style: .relative)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(renderingMode == .fullColor ? Color("DeepRose", bundle: nil) : .secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                if let nextLabel = order.nextActionLabel {
                    Button(intent: AdvanceOrderStatusIntent(orderID: order.id)) {
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(renderingMode == .fullColor ? Color("DeepRose", bundle: nil) : .primary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(nextLabel)
                    .widgetAccentable()
                }
            }
        }
        .padding(4)
        .widgetURL(URL(string: "sweetbake://order/\(order.id)"))
    }
}

// MARK: - Home Screen: Medium (Interactive)

private struct MediumUpcomingOrderView: View {
    @Environment(\.widgetRenderingMode) private var renderingMode
    let order: UpcomingOrderWidgetData

    var body: some View {
        HStack(spacing: 12) {
            // Left schedule rail
            VStack(alignment: .leading, spacing: 8) {
                StatusBadge(status: order.status)

                Spacer()

                VStack(alignment: .leading, spacing: 4) {
                    Text(order.deliveryDate, format: .dateTime.month(.abbreviated).day())
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                    Text(order.deliveryDate, style: .time)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }

                HStack(spacing: 4) {
                    Image(systemName: order.fulfillmentType.lowercased() == "delivery" ? "box.truck.fill" : "bag.fill")
                        .font(.system(size: 11))
                    Text(order.fulfillmentType)
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                }
                .foregroundStyle(renderingMode == .fullColor ? Color("DeepRose", bundle: nil) : .secondary)
                .widgetAccentable()
            }
            .frame(width: 96, alignment: .leading)
            .padding(12)
            .background(
                renderingMode == .fullColor
                    ? Color("BlushPink", bundle: nil).opacity(0.45)
                    : Color.primary.opacity(0.08)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            // Right details + interactive action button
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(order.customerName)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .lineLimit(1)
                    Spacer()
                    Text(order.remainingBalance > 0 ? "Due $\(Int(order.remainingBalance))" : "Paid")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(
                            renderingMode == .fullColor
                                ? (order.remainingBalance > 0 ? Color("DeepRose", bundle: nil) : .green)
                                : .primary
                        )
                        .widgetAccentable()
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(order.cakeType)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    if !order.flavor.isEmpty {
                        Text(order.flavor)
                            .font(.system(size: 11, weight: .regular, design: .rounded))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }

                Spacer(minLength: 4)

                HStack(spacing: 8) {
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 11))
                        Text(order.deliveryDate, style: .relative)
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .lineLimit(1)
                    }
                    .foregroundStyle(.secondary)

                    Spacer(minLength: 4)

                    if let actionLabel = order.nextActionLabel {
                        Button(intent: AdvanceOrderStatusIntent(orderID: order.id)) {
                            HStack(spacing: 4) {
                                Text(actionLabel)
                                    .font(.system(size: 11, weight: .bold, design: .rounded))
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 10, weight: .bold))
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                renderingMode == .fullColor
                                    ? Color("DeepRose", bundle: nil)
                                    : Color.primary.opacity(0.2)
                            )
                            .foregroundStyle(renderingMode == .fullColor ? .white : .primary)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .widgetAccentable()
                    } else {
                        Label("Delivered", systemImage: "checkmark.circle.fill")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundStyle(renderingMode == .fullColor ? .green : .primary)
                    }
                }
            }
        }
        .padding(4)
        .widgetURL(URL(string: "sweetbake://order/\(order.id)"))
    }
}

// MARK: - Lock Screen Accessory Views

private struct CircularUpcomingOrderView: View {
    let order: UpcomingOrderWidgetData

    private var stageProgress: Double {
        switch order.status {
        case "Pending": return 0.25
        case "Baking": return 0.55
        case "Decorating": return 0.85
        case "Delivered": return 1.0
        default: return 0.25
        }
    }

    var body: some View {
        Gauge(value: stageProgress) {
            Image(systemName: "birthday.cake.fill")
        } currentValueLabel: {
            Text(order.deliveryDate, format: .dateTime.hour(.defaultDigits(amPM: .omitted)))
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .monospacedDigit()
        }
        .gaugeStyle(.accessoryCircular)
        .widgetURL(URL(string: "sweetbake://order/\(order.id)"))
    }
}

private struct RectangularUpcomingOrderView: View {
    let order: UpcomingOrderWidgetData

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: "birthday.cake.fill")
                    .font(.system(size: 11))
                Text(order.customerName)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .lineLimit(1)
            }
            Text("\(order.cakeType) • \(order.status)")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            HStack(spacing: 4) {
                Text(order.deliveryDate, style: .time)
                    .monospacedDigit()
                Text("•")
                Text(order.remainingBalance > 0 ? "Due $\(Int(order.remainingBalance))" : "Paid")
                    .monospacedDigit()
            }
            .font(.system(size: 11, weight: .semibold, design: .rounded))
        }
        .widgetURL(URL(string: "sweetbake://order/\(order.id)"))
    }
}

private struct InlineUpcomingOrderView: View {
    let order: UpcomingOrderWidgetData

    var body: some View {
        Label(
            "\(order.customerName) • \(order.deliveryDate.formatted(date: .omitted, time: .shortened))",
            systemImage: "birthday.cake.fill"
        )
        .widgetURL(URL(string: "sweetbake://order/\(order.id)"))
    }
}

// MARK: - Empty & Helper Components

private struct EmptyUpcomingOrderView: View {
    let family: WidgetFamily

    var body: some View {
        switch family {
        case .accessoryInline:
            Label("No pending bakes", systemImage: "checkmark.circle")
        case .accessoryCircular:
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 20))
        default:
            VStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .font(.system(size: 22))
                    .foregroundStyle(Color("PastelRose", bundle: nil))
                    .widgetAccentable()
                Text("No Pending Bakes")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                Text("All orders are fulfilled.")
                    .font(.system(size: 11, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)
        }
    }
}

private struct StatusBadge: View {
    @Environment(\.widgetRenderingMode) private var renderingMode
    let status: String

    var body: some View {
        Text(status.uppercased())
            .font(.system(size: 9, weight: .heavy, design: .rounded))
            .tracking(0.6)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                renderingMode == .fullColor
                    ? Color("DeepRose", bundle: nil).opacity(0.16)
                    : Color.primary.opacity(0.14)
            )
            .foregroundStyle(renderingMode == .fullColor ? Color("DeepRose", bundle: nil) : .primary)
            .clipShape(Capsule())
            .widgetAccentable()
    }
}

// MARK: - Widget Declaration

public struct UpcomingOrderWidget: Widget {
    public static let kind: String = "UpcomingOrderWidget"

    public init() {}

    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: Self.kind, provider: UpcomingOrderProvider()) { entry in
            UpcomingOrderWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    Color("Cream", bundle: nil)
                }
        }
        .configurationDisplayName("Upcoming Cake Order")
        .description("Track your next bake and advance its status straight from the Home Screen.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}
