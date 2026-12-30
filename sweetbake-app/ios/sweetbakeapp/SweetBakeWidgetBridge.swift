//
//  SweetBakeWidgetBridge.swift
//  sweetbakeapp
//
//  React Native native module bridging live orders, prep checklist items, and
//  daily overview metrics into the shared App Group for WidgetKit widgets.
//

import Foundation
import WidgetKit
import React

@objc(SweetBakeWidgetBridge)
class SweetBakeWidgetBridge: NSObject {
  private static let appGroupIdentifier = "group.com.sweetbake.studio"
  private static let upcomingOrderKey = "sweetbake_widget_upcoming_order"
  private static let neededAddonsKey = "sweetbake_widget_needed_addons"
  private static let dailyOverviewKey = "sweetbake_widget_daily_overview"
  private static let pendingStatusActionsKey = "sweetbake_widget_pending_status_actions"
  private static let pendingAddonTogglesKey = "sweetbake_widget_pending_addon_toggles"

  private var sharedDefaults: UserDefaults {
    UserDefaults(suiteName: Self.appGroupIdentifier) ?? .standard
  }

  @objc static func requiresMainQueueSetup() -> Bool {
    false
  }

  @objc(saveWidgetData:neededAddonsJson:dailyOverviewJson:)
  func saveWidgetData(
    _ upcomingOrderJson: String?,
    neededAddonsJson: String?,
    dailyOverviewJson: String?
  ) {
    let defaults = sharedDefaults

    if let json = upcomingOrderJson, let data = json.data(using: .utf8) {
      defaults.set(data, forKey: Self.upcomingOrderKey)
    } else {
      defaults.removeObject(forKey: Self.upcomingOrderKey)
    }

    if let json = neededAddonsJson, let data = json.data(using: .utf8) {
      defaults.set(data, forKey: Self.neededAddonsKey)
    }

    if let json = dailyOverviewJson, let data = json.data(using: .utf8) {
      defaults.set(data, forKey: Self.dailyOverviewKey)
    }

    if #available(iOS 14.0, *) {
      WidgetCenter.shared.reloadAllTimelines()
    }
  }

  @objc(consumePendingActions:rejecter:)
  func consumePendingActions(
    _ resolve: RCTPromiseResolveBlock,
    rejecter reject: RCTPromiseRejectBlock
  ) {
    let defaults = sharedDefaults
    let statusActions = defaults.dictionary(forKey: Self.pendingStatusActionsKey) as? [String: String] ?? [:]
    let addonToggles = defaults.dictionary(forKey: Self.pendingAddonTogglesKey) as? [String: Bool] ?? [:]

    defaults.removeObject(forKey: Self.pendingStatusActionsKey)
    defaults.removeObject(forKey: Self.pendingAddonTogglesKey)

    resolve([
      "statusActions": statusActions,
      "addonToggles": addonToggles,
    ])
  }
}
