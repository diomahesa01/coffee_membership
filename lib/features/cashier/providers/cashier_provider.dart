import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/cashier_auth_service.dart';
import '../services/product_service.dart';
import '../services/transaction_service.dart';
import '../services/discount_service.dart';
import '../models/product_model.dart';
import '../models/cart_item.dart';

final cashierAuthProvider = Provider<CashierAuthService>((ref) {
  return CashierAuthService();
});

final cashierProductProvider = Provider<CashierProductService>((ref) {
  return CashierProductService();
});

final cashierTransactionProvider = Provider<CashierTransactionService>((ref) {
  return CashierTransactionService();
});

final cashierDiscountProvider = Provider<CashierDiscountService>((ref) {
  return CashierDiscountService();
});

final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).fold(0, (sum, item) => sum + item.quantity);
});

final cartTotalProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).fold(0, (sum, item) => sum + item.subtotal);
});

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem(CashierProduct product) {
    final index = state.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == index) CartItem(product: product, quantity: state[i].quantity + 1) else state[i],
      ];
    } else {
      state = [...state, CartItem(product: product)];
    }
  }

  void removeItem(String productId) {
    state = state.where((item) => item.product.id != productId).toList();
  }

  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeItem(productId);
      return;
    }
    state = [
      for (final item in state)
        if (item.product.id == productId)
          CartItem(product: item.product, quantity: quantity)
        else
          item,
    ];
  }

  void clear() {
    state = [];
  }
}

final selectedCategoryProvider = StateProvider<String?>((ref) => null);

final cashierSearchProvider = StateProvider<String>((ref) => '');
