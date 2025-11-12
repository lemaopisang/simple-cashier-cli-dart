import 'dart:io';

/// Represents a product available in the store.
class Product {
	Product({required this.id, required this.name, required this.price});

	final int id;
	final String name;
	final int price;
}

/// Cart item storing the product and quantity purchased.
class CartItem {
	CartItem(this.product, this.quantity);

	final Product product;
	int quantity;

	int get totalPrice => product.price * quantity;
}

/// Shopping cart utilities for adding items and calculating totals.
class Cart {
	final Map<int, CartItem> _items = {};

	void add(Product product, int quantity) {
		if (quantity <= 0) return;

		final existing = _items[product.id];
		if (existing != null) {
			existing.quantity += quantity;
		} else {
			_items[product.id] = CartItem(product, quantity);
		}
	}

	List<CartItem> get items => _items.values.toList();

	bool get isEmpty => _items.isEmpty;

	int get total => _items.values.fold(0, (sum, item) => sum + item.totalPrice);

	void clear() => _items.clear();
}

void main() {
	final products = <Product>[
		Product(id: 1, name: 'Bottled Water', price: 5000),
		Product(id: 2, name: 'Instant Noodles', price: 3500),
		Product(id: 3, name: 'Coffee Sachet', price: 4000),
		Product(id: 4, name: 'White Bread', price: 12000),
		Product(id: 5, name: 'Milk Carton', price: 9000),
	];

	final cart = Cart();
	var running = true;

	print('=======================================');
	print('       Simple Cashier CLI App');
	print('=======================================');

	while (running) {
		_showMainMenu();
		final choice = _readLine('Choose an option (1-5): ');

		switch (choice) {
			case '1':
				_displayProducts(products);
				break;
			case '2':
				_handleAddToCart(products, cart);
				break;
			case '3':
				_displayCart(cart);
				break;
			case '4':
				_handleCheckout(cart);
				break;
			case '5':
				running = false;
				break;
			default:
				print('Invalid choice. Please try again.');
		}
	}

	print('Thanks for using the cashier app. See you next time!');
}

void _showMainMenu() {
	print('\nMain Menu:');
	print('1. View Product List');
	print('2. Add Item to Cart');
	print('3. View Cart');
	print('4. Checkout');
	print('5. Exit');
}

void _displayProducts(List<Product> products) {
	print('\nAvailable Products:');
	print('---------------------------------------');
	for (final product in products) {
		final price = _formatCurrency(product.price);
		print('${product.id}. ${product.name.padRight(20)} $price');
	}
	print('---------------------------------------');
}

void _handleAddToCart(List<Product> products, Cart cart) {
	_displayProducts(products);
	final productId = _readInt('Enter the product number to purchase: ');

	if (productId == null) {
		print('Product number cannot be empty.');
		return;
	}

	final product = products.firstWhere(
			(item) => item.id == productId,
		orElse: () => Product(id: -1, name: '', price: 0),
		);

	if (product.id == -1) {
		print('Product number not found.');
		return;
	}

	final quantity = _readInt('Enter the quantity to purchase: ', min: 1);
	if (quantity == null) {
		print('Quantity cannot be empty.');
		return;
	}

	cart.add(product, quantity);
	print('$quantity x ${product.name} added to the cart.');
}

void _displayCart(Cart cart) {
	print('\nShopping Cart:');
	if (cart.isEmpty) {
		print('Your cart is currently empty.');
		return;
	}

	print('---------------------------------------');
	var index = 1;
	for (final item in cart.items) {
		final subtotal = _formatCurrency(item.totalPrice);
		print('${index++}. ${item.product.name} x${item.quantity} = $subtotal');
	}

	print('---------------------------------------');
	print('Current total: ${_formatCurrency(cart.total)}');
}

void _handleCheckout(Cart cart) {
	if (cart.isEmpty) {
		print('\nYour cart is empty. Please add items first.');
		return;
	}

	_displayCart(cart);
	final total = cart.total;

	while (true) {
		final payment = _readInt('Enter payment amount: ', min: 0);
		if (payment == null) {
			print('Payment cannot be empty.');
			continue;
		}

		if (payment < total) {
			final short = _formatCurrency(total - payment);
			print('Payment is short by $short. Please provide enough money.');
			continue;
		}

		final change = payment - total;
		print('=======================================');
		print('Purchase total : ${_formatCurrency(total)}');
		print('Cash received  : ${_formatCurrency(payment)}');
		print('Change         : ${_formatCurrency(change)}');
		print('=======================================');
		print('Transaction complete. Thank you!');
		cart.clear();
		break;
	}
}

String _readLine(String prompt) {
	stdout.write(prompt);
	return stdin.readLineSync()?.trim() ?? '';
}

int? _readInt(String prompt, {int? min}) {
	final input = _readLine(prompt);
	if (input.isEmpty) {
		return null;
	}

	final value = int.tryParse(input);
	if (value == null) {
		print('Input must be a number.');
		return null;
	}

	if (min != null && value < min) {
		print('Minimum value is $min.');
		return null;
	}

	return value;
}

String _formatCurrency(int amount) {
	final digits = amount.abs().toString();
	final buffer = StringBuffer();
	for (var i = 0; i < digits.length; i++) {
		final indexFromEnd = digits.length - i;
		buffer.write(digits[i]);
		if (indexFromEnd > 1 && indexFromEnd % 3 == 1) {
			buffer.write('.');
		}
	}
	final formatted = buffer.toString();
	return amount < 0 ? 'Rp -$formatted' : 'Rp $formatted';
}


