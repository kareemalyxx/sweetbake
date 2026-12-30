//
//  SweetBakeWidgetIntents.swift
//  SweetBakeWidgets
//
//  iOS 17+ interactive App Intents so bakers can advance orders, check off
//  needed add-ons, and refresh dashboard metrics without opening the app.
//

import AppIntents
import WidgetKit

@available(iOS 17.0, *)
public struct AdvanceOrderStatusIntent: AppIntent {
    public static var title: LocalizedStringResource = "Advance Order Status"
    public static var description = IntentDescription("Moves the upcoming cake order to the next production stage.")

    @Parameter(title: "Order ID")
    public var orderID: String

    public init() {
        self.orderID = ""
    }

    public init(orderID: String) {
        self.orderID = orderID
    }

    public func perform() async throws -> some IntentResult {
        SweetBakeWidgetStorage.advanceUpcomingOrderStatus(orderID: orderID)
        WidgetCenter.shared.reloadTimelines(ofKind: UpcomingOrderWidget.kind)
        WidgetCenter.shared.reloadTimelines(ofKind: DailyOverviewWidget.kind)
        return .result()
    }
}

@available(iOS 17.0, *)
public struct ToggleAddonCompleteIntent: AppIntent {
    public static var title: LocalizedStringResource = "Toggle Add-on Item"
    public static var description = IntentDescription("Checks or unchecks a cake add-on requirement directly from the widget.")

    @Parameter(title: "Item ID")
    public var itemID: String

    public init() {
        self.itemID = ""
    }

    public init(itemID: String) {
        self.itemID = itemID
    }

    public func perform() async throws -> some IntentResult {
        SweetBakeWidgetStorage.toggleAddonItem(itemID: itemID)
        WidgetCenter.shared.reloadTimelines(ofKind: NeededAddonsWidget.kind)
        return .result()
    }
}

@available(iOS 17.0, *)
public struct RefreshSweetBakeWidgetsIntent: AppIntent {
    public static var title: LocalizedStringResource = "Refresh SweetBake Widgets"
    public static var description = IntentDescription("Reloads all SweetBake widget timelines with the latest cached bakery data.")

    public init() {}

    public func perform() async throws -> some IntentResult {
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
