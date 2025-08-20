import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const WarelyPOSApp());
}

class WarelyPOSApp extends StatelessWidget {
  const WarelyPOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(seedColor: Colors.deepPurple);
    return MaterialApp(
      title: 'Warely POS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: scheme,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          foregroundColor: Colors.white,
          backgroundColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          elevation: 6,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          shadowColor: Colors.black.withOpacity(0.08),
          surfaceTintColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 0,
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentTextStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          hintStyle: const TextStyle(color: Colors.black54),
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          bodyMedium: TextStyle(fontSize: 14, color: Colors.black87),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

/// =====================
///  SPLASH SCREEN (Gradient + fade-in)
/// =====================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _opacity = 0;

  @override
  void initState() {
    super.initState();
    // Animate in
    Future.delayed(const Duration(milliseconds: 100), () {
      setState(() => _opacity = 1);
    });
    // Small delay for branding feel
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6A5AE0), Color(0xFF8A64F8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: AnimatedOpacity(
            opacity: _opacity,
            duration: const Duration(milliseconds: 700),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo (optional)
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset(
                    "assets/images/logo.png",
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.storefront_rounded,
                      size: 100,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  "Warely POS",
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 16),
                const SizedBox(
                  width: 220,
                  child: LinearProgressIndicator(
                    minHeight: 5,
                    color: Colors.white,
                    backgroundColor: Colors.white38,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// =====================
///  DATA MODELS
/// =====================
class Product {
  final int id;
  final String name;
  final double price;
  final String imagePath;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.imagePath,
  });
}

class CartItem {
  final int productId;
  int qty;

  CartItem({required this.productId, required this.qty});

  Map<String, dynamic> toJson() => {'id': productId, 'qty': qty};
  factory CartItem.fromJson(Map<String, dynamic> json) =>
      CartItem(productId: json['id'], qty: json['qty']);
}

/// =====================
///  HOME SCREEN
/// =====================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Demo products
  final List<Product> products = const [
    Product(
      id: 1,
      name: "PIZZA",
      price: 200,
      imagePath: "assets/images/pizza.jpg",
    ),
    Product(
      id: 2,
      name: "SALAD",
      price: 100,
      imagePath: "assets/images/salad.jpg",
    ),
    Product(
      id: 3,
      name: "COFFEE",
      price: 100,
      imagePath: "assets/images/coffee.jpg",
    ),
    Product(
      id: 4,
      name: "VEGETABLE MIX",
      price: 200,
      imagePath: "assets/images/food.jpg",
    ),
    Product(
      id: 5,
      name: "BURGER",
      price: 300,
      imagePath: "assets/images/food.jpg",
    ),
  ];

  // productId -> qty
  final Map<int, int> _cart = {};
  String _lastPage = 'home'; // 'home' or 'cart'

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();

    // Load cart
    final cartStr = prefs.getString('cart');
    if (cartStr != null) {
      final list = (jsonDecode(cartStr) as List)
          .map((e) => CartItem.fromJson(e))
          .toList();
      _cart.clear();
      for (final item in list) {
        _cart[item.productId] = item.qty;
      }
    }

    // Load last page
    _lastPage = prefs.getString('lastPage') ?? 'home';

    setState(() {});

    // if last time user was in cart, open that screen
    if (_lastPage == 'cart') {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openCartPage());
    }
  }

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _cart.entries
        .map((e) => CartItem(productId: e.key, qty: e.value).toJson())
        .toList();
    await prefs.setString('cart', jsonEncode(list));
  }

  Future<void> _saveLastPage(String page) async {
    _lastPage = page;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lastPage', page);
  }

  Product _byId(int id) => products.firstWhere((p) => p.id == id);

  int get _totalItems => _cart.values.fold(0, (a, b) => a + b);

  double get _totalPrice {
    double total = 0;
    _cart.forEach((pid, qty) {
      total += _byId(pid).price * qty;
    });
    return total;
  }

  void _add(Product p) {
    setState(() {
      _cart[p.id] = (_cart[p.id] ?? 0) + 1;
    });
    _saveCart();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${p.name} added to cart"),
        duration: const Duration(milliseconds: 700),
      ),
    );
  }

  void _decrement(Product p) {
    final cur = _cart[p.id] ?? 0;
    if (cur <= 0) return;
    setState(() {
      if (cur == 1) {
        _cart.remove(p.id);
      } else {
        _cart[p.id] = cur - 1;
      }
    });
    _saveCart();
  }

  void _remove(Product p) {
    setState(() => _cart.remove(p.id));
    _saveCart();
  }

  void _clearCart() {
    setState(() => _cart.clear());
    _saveCart();
  }

  void _openCartPage() async {
    await _saveLastPage('cart');
    // Open page
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MyCartPage(
          products: products,
          cart: _cart,
          onIncrement: (p) => _add(p),
          onDecrement: (p) => _decrement(p),
          onRemove: (p) => _remove(p),
          onPurchase: () {
            _clearCart();
          },
          totalPrice: _totalPrice,
        ),
      ),
    );
    // When back:
    _saveLastPage('home');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final wide = constraints.maxWidth >= 780; // Tablet/Desktop → split view
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: const Text(
              'Warely POS',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
            actions: [
              // Cart icon with badge
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: IconButton(
                  onPressed: _openCartPage,
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(
                        Icons.shopping_cart_outlined,
                        size: 26,
                        color: Colors.white,
                      ),
                      if (_totalItems > 0)
                        Positioned(
                          right: -6,
                          top: -6,
                          child: CircleAvatar(
                            radius: 10,
                            backgroundColor: Colors.red,
                            child: Text(
                              _totalItems.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF6A5AE0), Color(0xFF8A64F8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          body: Stack(
            children: [
              // Soft gradient background top area
              Container(
                height: 220,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF6A5AE0), Color(0xFF8A64F8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.only(top: kToolbarHeight + 24),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // LEFT: CART PANEL
                          Expanded(
                            flex: 1,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(12, 0, 8, 12),
                              child: _CartPanel(
                                products: products,
                                cart: _cart,
                                totalPrice: _totalPrice,
                                onIncrement: _add,
                                onDecrement: _decrement,
                                onRemove: _remove,
                                onCheckout: _openCartPage,
                              ),
                            ),
                          ),

                          // RIGHT: PRODUCT LIST
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(8, 0, 12, 12),
                              child: _ProductList(
                                products: products,
                                cart: _cart,
                                onAdd: _add,
                                onDecrement: _decrement,
                              ),
                            ),
                          ),
                        ],
                      )
                    : // Mobile: show just products; cart via AppBar button
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: _ProductList(
                          products: products,
                          cart: _cart,
                          onAdd: _add,
                          onDecrement: _decrement,
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// =====================
///  WIDGET: PRODUCT LIST (Stylish cards + price badge + animated qty)
/// =====================
class _ProductList extends StatelessWidget {
  final List<Product> products;
  final Map<int, int> cart;
  final void Function(Product) onAdd;
  final void Function(Product) onDecrement;

  const _ProductList({
    required this.products,
    required this.cart,
    required this.onAdd,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 90, top: 8),
      itemCount: products.length,
      itemBuilder: (_, i) {
        final p = products[i];
        final qty = cart[p.id] ?? 0;

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 10),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Row(
              children: [
                // Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Hero(
                    tag: "prod_${p.id}",
                    child: Image.asset(
                      p.imagePath,
                      width: 84,
                      height: 84,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 84,
                        height: 84,
                        color: Colors.deepPurple.shade50,
                        child: const Icon(Icons.image_not_supported),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.green.shade200),
                            ),
                            child: Text(
                              "₹ ${p.price.toStringAsFixed(2)}",
                              style: TextStyle(
                                color: Colors.green.shade800,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Icon(
                            Icons.timer_outlined,
                            size: 16,
                            color: Colors.black45,
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            "Ready in 10 min",
                            style: TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Actions
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: qty == 0
                      ? ElevatedButton.icon(
                          key: ValueKey("add_${p.id}_0"),
                          onPressed: () => onAdd(p),
                          icon: const Icon(Icons.add),
                          label: const Text("Add"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6A5AE0),
                            foregroundColor: Colors.white,
                          ),
                        )
                      : _QtyStepper(
                          key: ValueKey("step_${p.id}_$qty"),
                          qty: qty,
                          onMinus: () => onDecrement(p),
                          onPlus: () => onAdd(p),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// =====================
///  WIDGET: CART PANEL (LEFT) – polished
/// =====================
class _CartPanel extends StatelessWidget {
  final List<Product> products;
  final Map<int, int> cart;
  final double totalPrice;
  final void Function(Product) onIncrement;
  final void Function(Product) onDecrement;
  final void Function(Product) onRemove;
  final VoidCallback onCheckout;

  const _CartPanel({
    required this.products,
    required this.cart,
    required this.totalPrice,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    required this.onCheckout,
  });

  Product _byId(int id) => products.firstWhere((p) => p.id == id);

  @override
  Widget build(BuildContext context) {
    final entries = cart.entries.toList();
    return Column(
      children: [
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [Color(0xFF6A5AE0), Color(0xFF8A64F8)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: const Text(
              "🛍 My Cart",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
        ),
        Expanded(
          child: entries.isEmpty
              ? const Center(
                  child: Text(
                    "Cart is empty",
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: entries.length,
                  itemBuilder: (_, i) {
                    final pid = entries[i].key;
                    final qty = entries[i].value;
                    final p = _byId(pid);
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Hero(
                            tag: "prod_${p.id}",
                            child: Image.asset(
                              p.imagePath,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 50,
                                height: 50,
                                color: Colors.deepPurple.shade50,
                                child: const Icon(Icons.image),
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          p.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          "₹ ${p.price.toStringAsFixed(2)}",
                          style: TextStyle(
                            color: Colors.green.shade800,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        trailing: SizedBox(
                          width: 170,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                onPressed: () => onDecrement(p),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text(
                                qty.toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              IconButton(
                                onPressed: () => onIncrement(p),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                              IconButton(
                                onPressed: () => onRemove(p),
                                icon: const Icon(
                                  Icons.delete_forever,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
        // Total bar
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text(
                      "Subtotal",
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    Text(
                      "₹ ${totalPrice.toStringAsFixed(2)}",
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onCheckout,
                    icon: const Icon(Icons.payment),
                    label: const Text("Checkout"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6A5AE0),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// =====================
///  PAGE: MY CART (FULL) – refined
/// =====================
class MyCartPage extends StatelessWidget {
  final List<Product> products;
  final Map<int, int> cart;
  final double totalPrice;
  final void Function(Product) onIncrement;
  final void Function(Product) onDecrement;
  final void Function(Product) onRemove;
  final VoidCallback onPurchase;

  const MyCartPage({
    super.key,
    required this.products,
    required this.cart,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    required this.onPurchase,
    required this.totalPrice,
  });

  Product _byId(int id) => products.firstWhere((p) => p.id == id);

  @override
  Widget build(BuildContext context) {
    final entries = cart.entries.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "My Cart",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6A5AE0), Color(0xFF8A64F8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: entries.isEmpty
                ? const Center(child: Text("Your cart is empty"))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: entries.length,
                    itemBuilder: (_, i) {
                      final pid = entries[i].key;
                      final qty = entries[i].value;
                      final p = _byId(pid);

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Hero(
                              tag: "prod_${p.id}",
                              child: Image.asset(
                                p.imagePath,
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 56,
                                  height: 56,
                                  color: Colors.deepPurple.shade50,
                                  child: const Icon(Icons.image),
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            p.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            "₹ ${p.price.toStringAsFixed(2)}",
                            style: TextStyle(
                              color: Colors.green.shade800,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          trailing: SizedBox(
                            width: 170,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  onPressed: () => onDecrement(p),
                                  icon: const Icon(Icons.remove_circle_outline),
                                ),
                                Text(
                                  qty.toString(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => onIncrement(p),
                                  icon: const Icon(Icons.add_circle_outline),
                                ),
                                IconButton(
                                  onPressed: () => onRemove(p),
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          // Sticky bottom total + purchase
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.06),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text(
                      "Total",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      "₹ ${totalPrice.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (entries.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Cart is empty. Add items first."),
                          ),
                        );
                        return;
                      }
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text("Confirm Purchase"),
                          content: Text(
                            "Proceed to purchase for ₹ ${totalPrice.toStringAsFixed(2)} ?",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Cancel"),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                onPurchase();
                                showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: const Text("Purchase Successful 🎉"),
                                    content: const Text(
                                      "Your order has been placed successfully!",
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text("OK"),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              child: const Text("Purchase"),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.payment),
                    label: const Text("Purchase"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6A5AE0),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// =====================
///  WIDGET: QTY STEPPER (polished)
/// =====================
class _QtyStepper extends StatelessWidget {
  final int qty;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _QtyStepper({
    super.key,
    required this.qty,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.deepPurple.shade100),
        borderRadius: BorderRadius.circular(12),
        color: Colors.deepPurple.shade50,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _IconBtn(icon: Icons.remove, onTap: onMinus),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              qty.toString(),
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
          ),
          _IconBtn(icon: Icons.add, onTap: onPlus),
        ],
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Ink(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Icon(icon, size: 20),
        ),
      ),
    );
  }
}
