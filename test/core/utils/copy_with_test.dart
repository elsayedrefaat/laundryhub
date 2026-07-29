import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/utils/copy_with.dart';
import 'package:laundry_app/features/create_order/domain/entities/create_order_draft.dart';
import 'package:laundry_app/features/create_order/presentation/cubit/create_order_state.dart';
import 'package:laundry_app/features/orders/domain/entities/order_status.dart';
import 'package:laundry_app/features/orders/domain/entities/tracked_order.dart';

void main() {
  group('resolve() sentinel', () {
    test('keeps the current value when the argument is the keep sentinel', () {
      expect(resolve<String?>(keep, 'current'), 'current');
    });

    test('returns the provided value, including null (to clear)', () {
      expect(resolve<String?>('next', 'current'), 'next');
      expect(resolve<String?>(null, 'current'), isNull);
    });
  });

  group('CreateOrderDraft.copyWith', () {
    test('omitting an argument keeps the current value', () {
      const draft = CreateOrderDraft(promoCode: 'SAVE20', promoDiscount: 20);
      final copy = draft.copyWith(shipping: 30);
      expect(copy.promoCode, 'SAVE20');
      expect(copy.promoDiscount, 20);
      expect(copy.shipping, 30);
    });

    test('passing null CLEARS a previously-set promo code (the fixed bug)', () {
      const draft = CreateOrderDraft(promoCode: 'SAVE20', promoDiscount: 20);
      final cleared = draft.copyWith(promoCode: null, promoDiscount: 0);
      expect(cleared.promoCode, isNull);
      expect(cleared.promoDiscount, 0);
    });
  });

  group('CreateOrderState.copyWith', () {
    test('errorMessage can be cleared with null and kept when omitted', () {
      const state = CreateOrderState(errorMessage: 'boom');
      expect(state.copyWith(errorMessage: null).errorMessage, isNull);
      expect(state.copyWith(promoStatus: PromoStatus.applied).errorMessage, 'boom');
    });
  });

  group('TrackedOrder.copyWith', () {
    const order = TrackedOrder(
      orderNumber: 'CLZ-1',
      title: 'Cleanzy Express',
      statusLabel: 'DELIVERED',
      status: OrderStatus.delivered,
      timeline: [],
      rating: 4,
    );

    test('rating can be cleared with null and kept when omitted', () {
      expect(order.copyWith(rating: null).rating, isNull);
      expect(order.copyWith().rating, 4);
      expect(order.copyWith(rating: 5).rating, 5);
    });
  });
}
