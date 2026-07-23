import 'product_model.dart';

class CartItem {
  final CashierProduct product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  int get subtotal => product.harga * quantity;
}
