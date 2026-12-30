export interface OrderPriceLike {
  quotedPrice?: number;
  downPayment?: number;
  remainingPayment?: number;
  fulfillmentType?: string;
  deliveryCost?: number;
}

export interface RequirementLike {
  id: string;
  title: string;
  orderId?: string;
}

export interface ExpenseLike {
  id: string;
  requirementId?: string;
  notes?: string;
  orderId?: string;
}

export type TransactionFilter = 'All' | 'Income' | 'Expenses';

export function getDeliveryFee(order: Pick<OrderPriceLike, 'fulfillmentType' | 'deliveryCost'>): number {
  const isDelivery = (order.fulfillmentType || '').toLowerCase() === 'delivery';
  if (!isDelivery) return 0;
  const cost = typeof order.deliveryCost === 'number' && Number.isFinite(order.deliveryCost)
    ? order.deliveryCost
    : 0;
  return cost > 0 ? cost : 0;
}

export function getOrderTotal(order: OrderPriceLike): number {
  const price = typeof order.quotedPrice === 'number' && Number.isFinite(order.quotedPrice)
    ? Math.max(0, order.quotedPrice)
    : 0;
  return price + getDeliveryFee(order);
}

export function getRemainingBalance(order: OrderPriceLike): number {
  if (typeof order.remainingPayment === 'number' && Number.isFinite(order.remainingPayment)) {
    return Math.max(0, order.remainingPayment);
  }
  const down = typeof order.downPayment === 'number' && Number.isFinite(order.downPayment)
    ? Math.max(0, order.downPayment)
    : 0;
  return Math.max(0, getOrderTotal(order) - down);
}

export function parseInstagramInput(raw?: string | null): { handle: string; url: string } {
  const trimmed = (raw || '').trim();
  if (!trimmed) return { handle: '', url: '' };

  let handle = trimmed
    .replace(/^https?:\/\/(www\.)?instagram\.com\//i, '')
    .split(/[?#]/)[0]
    .replace(/^@+/, '')
    .replace(/\/+$/, '')
    .trim();

  if (!handle) return { handle: '', url: '' };
  return { handle, url: `https://www.instagram.com/${handle}/` };
}

export function filterTransactionsByType<T extends { type: 'Income' | 'Expense' }>(
  items: T[],
  filter: TransactionFilter
): T[] {
  if (filter === 'All') return items;
  if (filter === 'Expenses') return items.filter((item) => item.type === 'Expense');
  return items.filter((item) => item.type === 'Income');
}

export function matchesRequirementExpense(expense: ExpenseLike, req: RequirementLike): boolean {
  if (expense.requirementId) {
    return expense.requirementId === req.id;
  }
  if (expense.id.includes(req.id)) {
    return true;
  }
  const sameOrder = !req.orderId || expense.orderId === req.orderId;
  return sameOrder && expense.notes === req.title;
}
