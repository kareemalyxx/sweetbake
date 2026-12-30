//
//  WidgetDataModels.swift
//  SweetBake
//
//  Shared lightweight Sendable data models and App Group storage between
//  SweetBake and its WidgetKit extension.
//

import Foundation

public struct UpcomingOrderWidgetData: Codable, Sendable, Equatable {
    public let id: String
    public let customerName: String
    public let cakeType: String
    public let deliveryDate: Date
    public let flavor: String
    public let status: String
    public let price: Double
    public let deliveryFee: Double
    public let downPayment: Double
    public let fulfillmentType: String

    public var totalAmount: Double {
        let fee = fulfillmentType.lowercased() == "delivery" ? max(0, deliveryFee) : 0
        return max(0, price) + fee
    }

    public var remainingBalance: Double {
        max(0, totalAmount - max(0, downPayment))
    }

    public var nextStatus: String? {
        switch status {
        case "Pending": return "Baking"
        case "Baking": return "Decorating"
        case "Decorating": return "Delivered"
        default: return nil
        }
    }

    public var nextActionLabel: String? {
        switch status {
        case "Pending": return "Start Bake"
        case "Baking": return "Decorate"
        case "Decorating": return "Mark Done"
        default: return nil
        }
    }

    public init(
        id: String,
        customerName: String,
        cakeType: String,
        deliveryDate: Date,
        flavor: String,
        status: String,
        price: Double,
        deliveryFee: Double = 0,
        downPayment: Double = 0,
        fulfillmentType: String = "Pickup"
    ) {
        self.id = id
        self.customerName = customerName
        self.cakeType = cakeType
        self.deliveryDate = deliveryDate
        self.flavor = flavor
        self.status = status
        self.price = price
        self.deliveryFee = deliveryFee
        self.downPayment = downPayment
        self.fulfillmentType = fulfillmentType
    }

    enum CodingKeys: String, CodingKey {
        case id, customerName, cakeType, deliveryDate, flavor, status, price
        case deliveryFee, downPayment, fulfillmentType
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.customerName = try container.decode(String.self, forKey: .customerName)
        self.cakeType = try container.decode(String.self, forKey: .cakeType)
        self.deliveryDate = try container.decode(Date.self, forKey: .deliveryDate)
        self.flavor = try container.decode(String.self, forKey: .flavor)
        self.status = try container.decode(String.self, forKey: .status)
        self.price = try container.decode(Double.self, forKey: .price)
        self.deliveryFee = try container.decodeIfPresent(Double.self, forKey: .deliveryFee) ?? 0
        self.downPayment = try container.decodeIfPresent(Double.self, forKey: .downPayment) ?? 0
        self.fulfillmentType = try container.decodeIfPresent(String.self, forKey: .fulfillmentType) ?? "Pickup"
    }

    public static let sample = UpcomingOrderWidgetData(
        id: "sample-1",
        customerName: "Eleanor Vance",
        cakeType: "Vintage Heart Cake",
        deliveryDate: Calendar.current.date(byAdding: .hour, value: 4, to: Date()) ?? Date(),
        flavor: "Vanilla Bean, Berry",
        status: "Baking",
        price: 95.0,
        deliveryFee: 15.0,
        downPayment: 40.0,
        fulfillmentType: "Delivery"
    )
}

public struct AddonItemWidgetData: Codable, Identifiable, Sendable, Equatable {
    public let id: String
    public let title: String
    public let category: String
    public let isCompleted: Bool

    public init(id: String, title: String, category: String = "Add-ons", isCompleted: Bool) {
        self.id = id
        self.title = title
        self.category = category
        self.isCompleted = isCompleted
    }

    enum CodingKeys: String, CodingKey {
        case id, title, category, isCompleted
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.title = try container.decode(String.self, forKey: .title)
        self.category = try container.decodeIfPresent(String.self, forKey: .category) ?? "Add-ons"
        self.isCompleted = try container.decode(Bool.self, forKey: .isCompleted)
    }
}

public struct NeededAddonsWidgetData: Codable, Sendable, Equatable {
    public let items: [AddonItemWidgetData]
    public let totalPendingCount: Int

    public var completedCount: Int {
        items.filter(\.isCompleted).count
    }

    public var completionFraction: Double {
        guard !items.isEmpty else { return 1.0 }
        return Double(completedCount) / Double(items.count)
    }

    public init(items: [AddonItemWidgetData], totalPendingCount: Int) {
        self.items = items
        self.totalPendingCount = totalPendingCount
    }

    public static let sample = NeededAddonsWidgetData(
        items: [
            AddonItemWidgetData(id: "1", title: "Acrylic Topper (Eleanor)", category: "Add-ons", isCompleted: false),
            AddonItemWidgetData(id: "2", title: "Fresh Edible Flowers", category: "Ingredients", isCompleted: false),
            AddonItemWidgetData(id: "3", title: "Gold Leaf Accents", category: "Add-ons", isCompleted: false),
            AddonItemWidgetData(id: "4", title: "Glitter Candle Pack", category: "Packaging", isCompleted: true)
        ],
        totalPendingCount: 3
    )
}

public struct DailyOverviewWidgetData: Codable, Sendable, Equatable {
    public let todayOrdersCount: Int
    public let weekOrdersCount: Int
    public let deliveredRevenue: Double
    public let pendingRevenue: Double
    public let netProfit: Double
    public let pendingBalanceDue: Double
    public let nextSevenDayCounts: [Int]
    public let nextSevenDayLabels: [String]
    public let lastUpdated: Date

    public var totalRevenue: Double {
        max(0, deliveredRevenue) + max(0, pendingRevenue)
    }

    public var fulfilledFraction: Double {
        guard totalRevenue > 0 else { return 0 }
        return min(1.0, max(0, deliveredRevenue) / totalRevenue)
    }

    public init(
        todayOrdersCount: Int,
        weekOrdersCount: Int,
        deliveredRevenue: Double,
        pendingRevenue: Double,
        netProfit: Double,
        pendingBalanceDue: Double,
        nextSevenDayCounts: [Int],
        nextSevenDayLabels: [String],
        lastUpdated: Date = Date()
    ) {
        self.todayOrdersCount = todayOrdersCount
        self.weekOrdersCount = weekOrdersCount
        self.deliveredRevenue = deliveredRevenue
        self.pendingRevenue = pendingRevenue
        self.netProfit = netProfit
        self.pendingBalanceDue = pendingBalanceDue
        self.nextSevenDayCounts = nextSevenDayCounts
        self.nextSevenDayLabels = nextSevenDayLabels
        self.lastUpdated = lastUpdated
    }

    public static let sample = DailyOverviewWidgetData(
        todayOrdersCount: 2,
        weekOrdersCount: 7,
        deliveredRevenue: 640.0,
        pendingRevenue: 420.0,
        netProfit: 710.0,
        pendingBalanceDue: 265.0,
        nextSevenDayCounts: [2, 1, 0, 2, 1, 1, 0],
        nextSevenDayLabels: ["T", "W", "T", "F", "S", "S", "M"],
        lastUpdated: Date()
    )
}

public enum SweetBakeWidgetStorage {
    public static let appGroupIdentifier = "group.com.sweetbake.studio"
    private static let upcomingOrderKey = "sweetbake_widget_upcoming_order"
    private static let neededAddonsKey = "sweetbake_widget_needed_addons"
    private static let dailyOverviewKey = "sweetbake_widget_daily_overview"
    private static let pendingStatusActionsKey = "sweetbake_widget_pending_status_actions"
    private static let pendingAddonTogglesKey = "sweetbake_widget_pending_addon_toggles"

    private static var sharedDefaults: UserDefaults {
        UserDefaults(suiteName: appGroupIdentifier) ?? .standard
    }

    // MARK: - Upcoming Order

    public static func saveUpcomingOrder(_ order: UpcomingOrderWidgetData?) {
        if let order, let data = try? JSONEncoder().encode(order) {
            sharedDefaults.set(data, forKey: upcomingOrderKey)
        } else {
            sharedDefaults.removeObject(forKey: upcomingOrderKey)
        }
    }

    public static func loadUpcomingOrder() -> UpcomingOrderWidgetData? {
        guard let data = sharedDefaults.data(forKey: upcomingOrderKey),
              let order = try? JSONDecoder().decode(UpcomingOrderWidgetData.self, from: data) else {
            return nil
        }
        return order
    }

    /// Advances the cached upcoming order's status and records the change so the main app syncs it on launch.
    @discardableResult
    public static func advanceUpcomingOrderStatus(orderID: String) -> UpcomingOrderWidgetData? {
        guard let current = loadUpcomingOrder(),
              current.id == orderID,
              let next = current.nextStatus else {
            return loadUpcomingOrder()
        }

        let updated = UpcomingOrderWidgetData(
            id: current.id,
            customerName: current.customerName,
            cakeType: current.cakeType,
            deliveryDate: current.deliveryDate,
            flavor: current.flavor,
            status: next,
            price: current.price,
            deliveryFee: current.deliveryFee,
            downPayment: current.downPayment,
            fulfillmentType: current.fulfillmentType
        )
        saveUpcomingOrder(updated)

        var pending = sharedDefaults.dictionary(forKey: pendingStatusActionsKey) as? [String: String] ?? [:]
        pending[orderID] = next
        sharedDefaults.set(pending, forKey: pendingStatusActionsKey)
        return updated
    }

    public static func consumePendingStatusActions() -> [String: String] {
        let pending = sharedDefaults.dictionary(forKey: pendingStatusActionsKey) as? [String: String] ?? [:]
        sharedDefaults.removeObject(forKey: pendingStatusActionsKey)
        return pending
    }

    // MARK: - Needed Add-ons

    public static func saveNeededAddons(_ data: NeededAddonsWidgetData) {
        if let encoded = try? JSONEncoder().encode(data) {
            sharedDefaults.set(encoded, forKey: neededAddonsKey)
        }
    }

    public static func loadNeededAddons() -> NeededAddonsWidgetData {
        guard let data = sharedDefaults.data(forKey: neededAddonsKey),
              let decoded = try? JSONDecoder().decode(NeededAddonsWidgetData.self, from: data) else {
            return NeededAddonsWidgetData.sample
        }
        return decoded
    }

    /// Toggles an add-on checklist item directly from the widget and queues it for main-app Firestore sync.
    @discardableResult
    public static func toggleAddonItem(itemID: String) -> NeededAddonsWidgetData {
        let current = loadNeededAddons()
        var newState: Bool?
        let updatedItems = current.items.map { item -> AddonItemWidgetData in
            guard item.id == itemID else { return item }
            let toggled = !item.isCompleted
            newState = toggled
            return AddonItemWidgetData(
                id: item.id,
                title: item.title,
                category: item.category,
                isCompleted: toggled
            )
        }
        let pendingCount = updatedItems.filter { !$0.isCompleted }.count
        let updated = NeededAddonsWidgetData(items: updatedItems, totalPendingCount: pendingCount)
        saveNeededAddons(updated)

        if let newState {
            var pending = sharedDefaults.dictionary(forKey: pendingAddonTogglesKey) as? [String: Bool] ?? [:]
            pending[itemID] = newState
            sharedDefaults.set(pending, forKey: pendingAddonTogglesKey)
        }
        return updated
    }

    public static func consumePendingAddonToggles() -> [String: Bool] {
        let pending = sharedDefaults.dictionary(forKey: pendingAddonTogglesKey) as? [String: Bool] ?? [:]
        sharedDefaults.removeObject(forKey: pendingAddonTogglesKey)
        return pending
    }

    // MARK: - Daily Overview

    public static func saveDailyOverview(_ data: DailyOverviewWidgetData) {
        if let encoded = try? JSONEncoder().encode(data) {
            sharedDefaults.set(encoded, forKey: dailyOverviewKey)
        }
    }

    public static func loadDailyOverview() -> DailyOverviewWidgetData {
        guard let data = sharedDefaults.data(forKey: dailyOverviewKey),
              let decoded = try? JSONDecoder().decode(DailyOverviewWidgetData.self, from: data) else {
            return DailyOverviewWidgetData.sample
        }
        return decoded
    }
}
