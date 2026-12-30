import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import {
  getDeliveryFee,
  getOrderTotal,
  getRemainingBalance,
  parseInstagramInput,
  filterTransactionsByType,
  matchesRequirementExpense,
} from '../calculations.ts';

describe('Order balance & delivery fee calculations', () => {
  it('returns delivery fee only for Delivery orders', () => {
    assert.equal(getDeliveryFee({ fulfillmentType: 'Delivery', deliveryCost: 50 }), 50);
    assert.equal(getDeliveryFee({ fulfillmentType: 'Pickup', deliveryCost: 50 }), 0);
    assert.equal(getDeliveryFee({ fulfillmentType: 'Delivery' }), 0);
    assert.equal(getDeliveryFee({ fulfillmentType: 'Delivery', deliveryCost: -10 }), 0);
  });

  it('calculates total as quotedPrice + deliveryFee', () => {
    assert.equal(
      getOrderTotal({ quotedPrice: 500, fulfillmentType: 'Delivery', deliveryCost: 60 }),
      560
    );
    assert.equal(
      getOrderTotal({ quotedPrice: 500, fulfillmentType: 'Pickup', deliveryCost: 60 }),
      500
    );
  });

  it('calculates remaining balance including delivery fee and clamps at 0', () => {
    assert.equal(
      getRemainingBalance({
        quotedPrice: 500,
        downPayment: 200,
        fulfillmentType: 'Delivery',
        deliveryCost: 60,
      }),
      360
    );
    assert.equal(
      getRemainingBalance({
        quotedPrice: 500,
        downPayment: 600,
        fulfillmentType: 'Delivery',
        deliveryCost: 60,
      }),
      0
    );
    assert.equal(
      getRemainingBalance({
        quotedPrice: 500,
        downPayment: 200,
        remainingPayment: 250,
        fulfillmentType: 'Delivery',
        deliveryCost: 60,
      }),
      250
    );
  });
});

describe('Instagram URL / handle parser', () => {
  it('extracts handle and profile URL from all valid formats', () => {
    assert.deepEqual(parseInstagramInput('https://www.instagram.com/sweetbake_eg/?igsh=abc123'), {
      handle: 'sweetbake_eg',
      url: 'https://www.instagram.com/sweetbake_eg/',
    });
    assert.deepEqual(parseInstagramInput('https://instagram.com/dana.cakes/'), {
      handle: 'dana.cakes',
      url: 'https://www.instagram.com/dana.cakes/',
    });
    assert.deepEqual(parseInstagramInput('@sophia.m'), {
      handle: 'sophia.m',
      url: 'https://www.instagram.com/sophia.m/',
    });
    assert.deepEqual(parseInstagramInput('plainuser'), {
      handle: 'plainuser',
      url: 'https://www.instagram.com/plainuser/',
    });
    assert.deepEqual(parseInstagramInput('   '), {
      handle: '',
      url: '',
    });
  });
});

describe('Financial transaction filter & checklist expense matching', () => {
  it('filters Expenses plural to Expense singular records', () => {
    const sample = [
      { id: '1', type: 'Income' as const },
      { id: '2', type: 'Expense' as const },
      { id: '3', type: 'Expense' as const },
    ];
    assert.equal(filterTransactionsByType(sample, 'All').length, 3);
    assert.equal(filterTransactionsByType(sample, 'Income').length, 1);
    assert.equal(filterTransactionsByType(sample, 'Expenses').length, 2);
  });

  it('matches checklist expense deterministically by requirementId when present', () => {
    const req = { id: 'req-123', title: 'Strawberry jam', orderId: 'ord-1' };
    assert.equal(
      matchesRequirementExpense(
        { id: 'exp-1', requirementId: 'req-123', notes: 'Strawberry jam', orderId: 'ord-1' },
        req
      ),
      true
    );
    assert.equal(
      matchesRequirementExpense(
        { id: 'exp-2', requirementId: 'req-999', notes: 'Strawberry jam', orderId: 'ord-1' },
        req
      ),
      false
    );
    // Legacy expense without requirementId falls back to notes + orderId
    assert.equal(
      matchesRequirementExpense(
        { id: 'exp-3', notes: 'Strawberry jam', orderId: 'ord-1' },
        req
      ),
      true
    );
  });
});
