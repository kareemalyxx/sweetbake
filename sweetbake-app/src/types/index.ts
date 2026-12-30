export type OrderStatus = 'Pending' | 'Baking' | 'Decorating' | 'Delivered';

export type FulfillmentType = 'Pickup' | 'Delivery';

export type ReminderTiming = 'on_time' | '15_min' | '1_hour' | '2_hours' | '1_day';

export interface OrderExpense {
  id: string;
  orderId?: string; // Linked order ID (optional for general bakery expenses, populated when linked to an order)
  requirementId?: string; // Linked checklist requirement ID for deterministic undo/removal
  amount: number; // Amount paid
  notes: string; // Description/purpose (e.g., 'Specialty fondant', 'Edible flowers')
  date: string; // When expense was paid (ISO string)
  createdAt?: string; // ISO string creation timestamp
}

export interface CakeOrder {
  id: string;
  customerId?: string; // Foreign key referencing SavedCustomer
  courierId?: string; // Foreign key referencing SavedCourier
  customerName: string;
  customerPhone?: string; // Client phone number for WhatsApp reminders & updates
  customerInstagram?: string; // Client Instagram username or handle (e.g. @username or username)
  deliveryDate: string; // ISO String
  cakeType: string;
  shape: string;
  cakeSize?: string; // Cake size: M, L, XL or custom
  flavor: string | string[]; // Array of flavors (also accepts legacy string on read)
  addons?: string[]; // Multiselection for custom addons (completion tracked in requirements)
  customRequirements: string;
  status: OrderStatus;
  quotedPrice: number;
  downPayment?: number; // Down payment paid in advance
  remainingPayment?: number; // Calculated: quotedPrice - downPayment
  expenses?: OrderExpense[]; // Expenses incurred for this order
  fulfillmentType?: FulfillmentType; // 'Pickup' | 'Delivery'
  location?: string; // Delivery address or Pickup location notes
  deliveryCost?: number; // Cost charged or paid for delivery
  deliveryPerson?: string; // Delivery person name or logistics company
  deliveryPhone?: string; // Contact phone number for delivery driver/company
  deliveryHandoverTime?: string; // When to hand the cake over to driver (ISO string or time note)
  reminderEnabled?: boolean; // In-app reminder active
  reminders?: Record<string, string>; // Map of reminder label -> trigger timestamp ISO string (e.g. {"1_hour": "...", "Custom Alert 1": "..."})
  referenceImages: string[]; // Base64 or local file URIs
  createdAt: string;
}

export type RequirementCategory = 'Ingredients' | 'Packaging' | 'Tools' | 'Add-ons';

export interface GeneralRequirement {
  id: string;
  reqId?: string; // Explicit reqId property stored in document
  title: string;
  category: RequirementCategory;
  isCompleted: boolean;
  orderId?: string; // Optional link to specific cake commission
  expenseAmount?: number; // Cost recorded when requirement is completed
  expenseDate?: string; // ISO string when the expense occurred
  createdAt: string;
}

export interface SavedCustomer {
  id: string;
  name: string;
  phone?: string;
  instagram?: string;
  defaultLocation?: string;
  orderCount?: number;
  totalSpent?: number; // Total amount paid across all orders
  lastOrderId?: string;
  lastOrderDate?: string; // ISO string
  createdAt: string;
  updatedAt?: string;
}

export interface SavedCourier {
  id: string;
  name: string;
  phone?: string;
  deliveryCount?: number;
  totalEarned?: number; // Total delivery fees paid across all orders
  lastDeliveryOrderId?: string;
  lastDeliveryDate?: string; // ISO string
  createdAt: string;
  updatedAt?: string;
}

export interface BakeryConfig {
  cakeTypes?: string[];
  cakeShapes?: string[];
  cakeSizes?: string[];
  cakeFlavors?: string[];
  cakeAddons?: string[];
  updatedAt?: string;
}

