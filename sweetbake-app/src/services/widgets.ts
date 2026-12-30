import { NativeModules, Platform } from 'react-native';
import { CakeOrder, GeneralRequirement, OrderExpense } from '../types';
import { getDeliveryFee } from '../utils/calculations';

const nativeBridge =
  Platform.OS === 'ios' ? NativeModules.SweetBakeWidgetBridge : null;

/**
 * Swift's JSONEncoder default Date encoding is seconds since 2001-01-01 (reference date).
 * Converting JS Date timestamps ensures seamless Codable decoding in WidgetKit.
 */
const APPLE_REFERENCE_OFFSET_SEC = 978307200; // Seconds between 1970-01-01 and 2001-01-01
function toAppleTimestamp(isoOrDate: string | Date): number {
  const ms = typeof isoOrDate === 'string' ? new Date(isoOrDate).getTime() : isoOrDate.getTime();
  return (Number.isFinite(ms) ? ms : Date.now()) / 1000 - APPLE_REFERENCE_OFFSET_SEC;
}

export interface PendingWidgetActions {
  statusActions: Record<string, string>;
  addonToggles: Record<string, boolean>;
}

export const WidgetSyncService = {
  isAvailable(): boolean {
    return Boolean(nativeBridge && typeof nativeBridge.saveWidgetData === 'function');
  },

  syncAll(
    orders: CakeOrder[],
    requirements: GeneralRequirement[],
    expenses: OrderExpense[]
  ): void {
    if (!this.isAvailable()) return;

    try {
      const now = new Date();
      const startOfToday = new Date(now.getFullYear(), now.getMonth(), now.getDate());
      const endOfToday = new Date(startOfToday.getTime() + 24 * 3600 * 1000);
      const sevenDaysOut = new Date(startOfToday.getTime() + 7 * 24 * 3600 * 1000);

      // 1. Upcoming active order (soonest non-Delivered)
      const activeOrders = orders
        .filter((o) => o.status !== 'Delivered')
        .sort((a, b) => new Date(a.deliveryDate).getTime() - new Date(b.deliveryDate).getTime());

      const next = activeOrders[0];
      const upcomingPayload = next
        ? JSON.stringify({
            id: next.id,
            customerName: next.customerName,
            cakeType: next.cakeType,
            deliveryDate: toAppleTimestamp(next.deliveryDate),
            flavor: Array.isArray(next.flavor) ? next.flavor.join(', ') : (next.flavor || ''),
            status: next.status,
            price: typeof next.quotedPrice === 'number' ? next.quotedPrice : 0,
            deliveryFee: getDeliveryFee(next),
            downPayment: typeof next.downPayment === 'number' ? next.downPayment : 0,
            fulfillmentType: next.fulfillmentType || 'Pickup',
          })
        : null;

      // 2. Needed requirements / prep checklist
      const sortedReqs = [...requirements].sort(
        (a, b) => Number(a.isCompleted) - Number(b.isCompleted)
      );
      const pendingCount = requirements.filter((r) => !r.isCompleted).length;
      const addonsPayload = JSON.stringify({
        items: sortedReqs.slice(0, 12).map((r) => ({
          id: r.id,
          title: r.title,
          category: r.category,
          isCompleted: Boolean(r.isCompleted),
        })),
        totalPendingCount: pendingCount,
      });

      // 3. Daily overview ("SweetBake Pulse")
      const todayOrdersCount = activeOrders.filter((o) => {
        const d = new Date(o.deliveryDate);
        return d >= startOfToday && d < endOfToday;
      }).length;

      const weekOrdersCount = activeOrders.filter((o) => {
        const d = new Date(o.deliveryDate);
        return d >= startOfToday && d < sevenDaysOut;
      }).length;

      const monthStart = new Date(now.getFullYear(), now.getMonth(), 1);
      const monthOrders = orders.filter((o) => new Date(o.deliveryDate) >= monthStart);

      const deliveredRevenue = monthOrders
        .filter((o) => o.status === 'Delivered')
        .reduce((sum, o) => sum + (o.quotedPrice || 0), 0);

      const pendingRevenue = monthOrders
        .filter((o) => o.status !== 'Delivered')
        .reduce((sum, o) => sum + (o.quotedPrice || 0), 0);

      const monthExpenses = expenses
        .filter((e) => new Date(e.date || e.createdAt || now.toISOString()) >= monthStart)
        .reduce((sum, e) => sum + (e.amount || 0), 0);

      const pendingBalanceDue = activeOrders.reduce((sum, o) => {
        const total = (o.quotedPrice || 0) + getDeliveryFee(o);
        const remaining =
          typeof o.remainingPayment === 'number'
            ? Math.max(0, o.remainingPayment)
            : Math.max(0, total - (o.downPayment || 0));
        return sum + remaining;
      }, 0);

      const dayLetters = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
      const nextSevenDayCounts: number[] = [];
      const nextSevenDayLabels: string[] = [];

      for (let i = 0; i < 7; i++) {
        const d = new Date(startOfToday.getTime() + i * 24 * 3600 * 1000);
        const dEnd = new Date(d.getTime() + 24 * 3600 * 1000);
        const count = orders.filter((o) => {
          const od = new Date(o.deliveryDate);
          return od >= d && od < dEnd;
        }).length;
        nextSevenDayCounts.push(count);
        nextSevenDayLabels.push(dayLetters[d.getDay()]);
      }

      const overviewPayload = JSON.stringify({
        todayOrdersCount,
        weekOrdersCount,
        deliveredRevenue,
        pendingRevenue,
        netProfit: deliveredRevenue + pendingRevenue - monthExpenses,
        pendingBalanceDue,
        nextSevenDayCounts,
        nextSevenDayLabels,
        lastUpdated: toAppleTimestamp(now),
      });

      nativeBridge.saveWidgetData(upcomingPayload, addonsPayload, overviewPayload);
    } catch (err) {
      console.warn('Widget sync skipped:', err);
    }
  },

  async consumePendingActions(): Promise<PendingWidgetActions> {
    if (!nativeBridge || typeof nativeBridge.consumePendingActions !== 'function') {
      return { statusActions: {}, addonToggles: {} };
    }
    try {
      const result = await nativeBridge.consumePendingActions();
      return {
        statusActions: result?.statusActions || {},
        addonToggles: result?.addonToggles || {},
      };
    } catch {
      return { statusActions: {}, addonToggles: {} };
    }
  },
};
