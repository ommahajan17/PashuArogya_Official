import 'package:material_ui/material_ui.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/goshala/goshala_store_model.dart';
import '../../Services/backend_api_client.dart';

/// Shared product image widget with network photo + crisp bundled asset fallback
/// so products always look sharp online, offline, and during Hot Reload.
Widget _buildProductVisual(
  GoshalaSupplyProduct product, {
  required bool isDark,
  double width = 92,
  double height = 92,
  double radius = 14,
}) {
  Widget fallbackBox() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          product.fallbackAsset,
          fit: BoxFit.cover,
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                product.accentColor.withValues(alpha: 0.18),
                product.accentColor.withValues(alpha: 0.52),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(product.icon, size: 16, color: product.accentColor),
            ),
          ),
        ),
      ],
    );
  }

  return ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: Container(
      width: width,
      height: height,
      color: isDark ? Brand.darkSurface : const Color(0xFFF1F5F2),
      child: Image.network(
        product.imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallbackBox(),
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : fallbackBox(),
      ),
    ),
  );
}

// =============================================================================
// 1. GOSHALA EXCLUSIVE FOOD / VETERINARY MEDICINE STORE SCREEN
// =============================================================================

class GoshalaSupplyStoreScreen extends StatefulWidget {
  const GoshalaSupplyStoreScreen({
    required this.mode,
    this.state,
    super.key,
  });

  final GoshalaStoreMode mode;
  final AppState? state;

  @override
  State<GoshalaSupplyStoreScreen> createState() =>
      _GoshalaSupplyStoreScreenState();
}

class _GoshalaSupplyStoreScreenState extends State<GoshalaSupplyStoreScreen> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  final GoshalaStoreRepository _store = GoshalaStoreRepository.instance;
  final TextEditingController _searchCtrl = TextEditingController();

  String _selectedCategory = 'All';

  bool get _isFood => widget.mode == GoshalaStoreMode.food;

  List<String> get _categories => _isFood
      ? const ['All', 'Green Fodder', 'Dry Hay', 'Concentrates', 'Supplements']
      : const [
          'All',
          'Antibiotics',
          'Pain & Fever',
          'Dewormers',
          'Wound Care',
          'Tonics & Vaccines',
        ];

  @override
  void initState() {
    super.initState();
    _store.addListener(_onUpdated);
  }

  @override
  void dispose() {
    _store.removeListener(_onUpdated);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onUpdated() {
    if (mounted) setState(() {});
  }

  void _showCompactSnackBar(String message) {
    _messengerKey.currentState?.hideCurrentSnackBar();
    _messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(
          message,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: Brand.forest,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  List<GoshalaSupplyProduct> get _filteredProducts {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _store.productsFor(widget.mode).where((p) {
      final matchesCat =
          _selectedCategory == 'All' || p.category == _selectedCategory;
      final matchesSearch = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
      return matchesCat && matchesSearch;
    }).toList();
  }

  void _openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GoshalaCartScreen(
          mode: widget.mode,
          state: widget.state,
        ),
      ),
    );
  }

  void _openOrders() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GoshalaOrdersHistoryScreen(mode: widget.mode),
      ),
    );
  }

  void _buyNow(GoshalaSupplyProduct product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GoshalaCheckoutScreen(
          mode: widget.mode,
          state: widget.state,
          items: [GoshalaCartItem(product: product, quantity: 1)],
          clearCartOnOrder: false,
        ),
      ),
    );
  }

  void _openDetails(GoshalaSupplyProduct product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GoshalaProductDetailScreen(
          product: product,
          state: widget.state,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE6ECE7);
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final muted = isDark ? Brand.darkMuted : const Color(0xFF4B5563);

    final products = _filteredProducts;
    final cartItems = _store.cartItemsFor(widget.mode);
    final cartCount = _store.cartCountFor(widget.mode);
    final cartTotal = cartItems.fold<int>(0, (s, i) => s + i.totalPrice);

    return ScaffoldMessenger(
      key: _messengerKey,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleSpacing: 0,
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.maybePop(context),
            icon: Icon(
              Icons.arrow_back_rounded,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isFood ? 'Animal Food Store' : 'Veterinary Medicines',
                style: TextStyle(
                  fontSize: 18.5,
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
              ),
              Text(
                _isFood
                    ? 'Fodder, dry hay & livestock nutrition'
                    : 'Verified animal medicines & first-aid',
                style: TextStyle(fontSize: 11.5, color: muted),
              ),
            ],
          ),
          actions: [
            IconButton(
              key: const Key('store_orders_btn'),
              tooltip: 'My Orders',
              onPressed: _openOrders,
              icon: Icon(
                Icons.receipt_long_outlined,
                color: isDark ? Colors.white : Brand.forest,
              ),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  key: const Key('store_cart_btn'),
                  tooltip: 'Cart',
                  onPressed: _openCart,
                  icon: Icon(
                    Icons.shopping_cart_outlined,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
                if (cartCount > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDC2626),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$cartCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: TextField(
                  key: const Key('store_search_field'),
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: _isFood
                        ? 'Search green fodder, hay, cattle feed...'
                        : 'Search antibiotics, dewormers, wound spray...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: cardBg,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: border),
                    ),
                  ),
                ),
              ),

              // Category Filter Pills
              SizedBox(
                height: 38,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final cat = _categories[i];
                    final selected = _selectedCategory == cat;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategory = cat),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFF0B6B2E)
                              : cardBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? const Color(0xFF0B6B2E)
                                : border,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          cat,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: selected ? Colors.white : titleColor,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),

              // Product Listing
              Expanded(
                child: products.isEmpty
                    ? Center(
                        child: Text(
                          'No matching items found.',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: muted,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                        itemCount: products.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, idx) {
                          final product = products[idx];
                          final qty = _store.quantityOf(product.id);
                          return _buildProductCard(
                            product: product,
                            qtyInCart: qty,
                            isDark: isDark,
                            cardBg: cardBg,
                            border: border,
                            titleColor: titleColor,
                            muted: muted,
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: cartCount > 0
            ? SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  decoration: BoxDecoration(
                    color: cardBg,
                    border: Border(top: BorderSide(color: border)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$cartCount item${cartCount == 1 ? '' : 's'} in cart',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: muted,
                              ),
                            ),
                            Text(
                              '₹$cartTotal',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: titleColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        key: const Key('store_view_cart_bar_btn'),
                        onPressed: _openCart,
                        icon: const Icon(Icons.shopping_cart_checkout_rounded,
                            size: 18),
                        label: const Text(
                          'View Cart',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0B6B2E),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildProductCard({
    required GoshalaSupplyProduct product,
    required int qtyInCart,
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color titleColor,
    required Color muted,
  }) {
    return Material(
      key: Key('store_product_card_${product.id}'),
      color: cardBg,
      elevation: isDark ? 0 : 0.8,
      shadowColor: Colors.black.withValues(alpha: 0.04),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openDetails(product),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      _buildProductVisual(
                        product,
                        isDark: isDark,
                        width: 96,
                        height: 96,
                      ),
                      if (product.discountPercent > 0)
                        Positioned(
                          left: 6,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0B6B2E),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${product.discountPercent}% OFF',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                product.brand,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? const Color(0xFF86EFAC)
                                      : Brand.green,
                                ),
                              ),
                            ),
                            if (product.requiresVetRx)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDC2626)
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Vet Rx',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFDC2626),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                            color: titleColor,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${product.packSize} • ${product.restockUnitLabel} stock',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: muted,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF15803D),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    product.rating.toStringAsFixed(1),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.star_rounded,
                                    color: Colors.white,
                                    size: 11,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '(${product.reviewCount})',
                              style: TextStyle(fontSize: 11.5, color: muted),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '₹${product.price}',
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w900,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '₹${product.mrp}',
                              style: TextStyle(
                                fontSize: 12,
                                decoration: TextDecoration.lineThrough,
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                product.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, height: 1.35, color: muted),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.local_shipping_outlined,
                    size: 14,
                    color: Color(0xFF15803D),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      product.deliveryEta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFF15803D),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Flipkart-Style Add to Cart (or Qty Stepper) + Buy Now Row
              Row(
                children: [
                  Expanded(
                    child: qtyInCart == 0
                        ? OutlinedButton.icon(
                            key: Key('store_add_to_cart_${product.id}'),
                            onPressed: () {
                              _store.addToCart(product);
                              _showCompactSnackBar(
                                '${product.name} added to cart.',
                              );
                            },
                            icon: const Icon(
                              Icons.add_shopping_cart_rounded,
                              size: 16,
                            ),
                            label: const Text(
                              'Add to Cart',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: isDark
                                  ? const Color(0xFF86EFAC)
                                  : const Color(0xFF0B6B2E),
                              side: BorderSide(
                                color: isDark
                                    ? const Color(0xFF166534)
                                    : const Color(0xFF0B6B2E),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                          )
                        : Container(
                            height: 38,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF102A1E)
                                  : const Color(0xFFEAFBF0),
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: const Color(0xFF0B6B2E),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  key: Key('store_dec_${product.id}'),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 36,
                                    minHeight: 36,
                                  ),
                                  onPressed: () =>
                                      _store.decrementQty(product.id),
                                  icon: const Icon(
                                    Icons.remove_rounded,
                                    size: 17,
                                    color: Color(0xFF0B6B2E),
                                  ),
                                ),
                                Text(
                                  '$qtyInCart',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w900,
                                    color: isDark
                                        ? const Color(0xFF4ADE80)
                                        : const Color(0xFF0B6B2E),
                                  ),
                                ),
                                IconButton(
                                  key: Key('store_inc_${product.id}'),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 36,
                                    minHeight: 36,
                                  ),
                                  onPressed: () =>
                                      _store.incrementQty(product.id),
                                  icon: const Icon(
                                    Icons.add_rounded,
                                    size: 17,
                                    color: Color(0xFF0B6B2E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      key: Key('store_buy_now_${product.id}'),
                      onPressed: () => _buyNow(product),
                      icon: const Icon(Icons.flash_on_rounded, size: 16),
                      label: const Text(
                        'Request Supply',
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0B6B2E),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// 2. PRODUCT DETAIL SCREEN (FLIPKART-STYLE PDP)
// =============================================================================

class GoshalaProductDetailScreen extends StatefulWidget {
  const GoshalaProductDetailScreen({
    required this.product,
    this.state,
    super.key,
  });

  final GoshalaSupplyProduct product;
  final AppState? state;

  @override
  State<GoshalaProductDetailScreen> createState() =>
      _GoshalaProductDetailScreenState();
}

class _GoshalaProductDetailScreenState
    extends State<GoshalaProductDetailScreen> {
  final GoshalaStoreRepository _store = GoshalaStoreRepository.instance;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE6ECE7);
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final muted = isDark ? Brand.darkMuted : const Color(0xFF4B5563);

    final p = widget.product;
    final inCart = _store.quantityOf(p.id) > 0;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        title: Text(
          p.category,
          style: TextStyle(
            fontSize: 17.5,
            fontWeight: FontWeight.w900,
            color: titleColor,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _buildProductVisual(
            p,
            isDark: isDark,
            width: double.infinity,
            height: 210,
            radius: 20,
          ),
          const SizedBox(height: 14),
          Text(
            p.brand,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: isDark ? const Color(0xFF86EFAC) : Brand.green,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            p.name,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF15803D),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${p.rating.toStringAsFixed(1)} ★',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${p.reviewCount} verified Goshala reviews',
                style: TextStyle(fontSize: 12.5, color: muted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '₹${p.price}',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '₹${p.mrp}',
                style: TextStyle(
                  fontSize: 14,
                  decoration: TextDecoration.lineThrough,
                  color: muted,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${p.discountPercent}% off',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF15803D),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${p.deliveryEta} • Reference price; submitted as a supplier request',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: isDark ? const Color(0xFF4ADE80) : const Color(0xFF0B6B2E),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Product Description',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  p.description,
                  style: TextStyle(fontSize: 13, height: 1.45, color: muted),
                ),
                const SizedBox(height: 12),
                Text(
                  'Highlights',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 6),
                ...p.highlights.map(
                  (h) => Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: Color(0xFF15803D),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            h,
                            style: TextStyle(fontSize: 12.5, color: titleColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Specifications',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 8),
                ...p.specs.entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 118,
                          child: Text(
                            e.key,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: muted,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            e.value,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: titleColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 118,
                        child: Text(
                          'Seller',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: muted,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          p.sellerName,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: titleColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: cardBg,
            border: Border(top: BorderSide(color: border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('pdp_cart_btn'),
                  onPressed: () {
                    if (inCart) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => GoshalaCartScreen(
                            mode: p.mode,
                            state: widget.state,
                          ),
                        ),
                      );
                    } else {
                      _store.addToCart(p);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                        isDark ? const Color(0xFF86EFAC) : const Color(0xFF0B6B2E),
                    side: const BorderSide(color: Color(0xFF0B6B2E), width: 1.4),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    inCart ? 'Go to Cart' : 'Add to Cart',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  key: const Key('pdp_buy_now_btn'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GoshalaCheckoutScreen(
                          mode: p.mode,
                          state: widget.state,
                          items: [GoshalaCartItem(product: p, quantity: 1)],
                          clearCartOnOrder: false,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0B6B2E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Request Supply',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// 3. FLIPKART-STYLE CART SCREEN
// =============================================================================

class GoshalaCartScreen extends StatefulWidget {
  const GoshalaCartScreen({
    required this.mode,
    this.state,
    super.key,
  });

  final GoshalaStoreMode mode;
  final AppState? state;

  @override
  State<GoshalaCartScreen> createState() => _GoshalaCartScreenState();
}

class _GoshalaCartScreenState extends State<GoshalaCartScreen> {
  final GoshalaStoreRepository _store = GoshalaStoreRepository.instance;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE6ECE7);
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final muted = isDark ? Brand.darkMuted : const Color(0xFF4B5563);

    final items = _store.cartItemsFor(widget.mode);
    final mrpTotal = items.fold<int>(0, (s, i) => s + i.totalMrp);
    final total = items.fold<int>(0, (s, i) => s + i.totalPrice);
    final savings = (mrpTotal - total).clamp(0, mrpTotal);
    final totalQty = items.fold<int>(0, (s, i) => s + i.quantity);

    final activeState = widget.state ?? AppState.instance;
    final shelterName = activeState.resolvedUserName;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        title: Text(
          'My Cart ($totalQty)',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: titleColor,
          ),
        ),
      ),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      size: 46,
                      color: muted,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Your Cart is Empty',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.mode == GoshalaStoreMode.food
                          ? 'Add animal fodder & feed items to restock your Goshala.'
                          : 'Add veterinary medicines to restock your Goshala clinic.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: muted),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              children: [
                // Deliver To Strip
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: Color(0xFF0B6B2E),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Deliver to: $shelterName, ${activeState.district ?? 'Pune'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: titleColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Cart Items
                ...items.map(
                  (item) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border),
                    ),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildProductVisual(
                              item.product,
                              isDark: isDark,
                              width: 70,
                              height: 70,
                              radius: 12,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: titleColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.product.packSize,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: muted,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        '₹${item.totalPrice}',
                                        style: TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w900,
                                          color: titleColor,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '₹${item.totalMrp}',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          decoration:
                                              TextDecoration.lineThrough,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Container(
                              height: 34,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 34,
                                      minHeight: 34,
                                    ),
                                    onPressed: () =>
                                        _store.decrementQty(item.product.id),
                                    icon: const Icon(Icons.remove_rounded,
                                        size: 16),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    child: Text(
                                      '${item.quantity}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        color: titleColor,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 34,
                                      minHeight: 34,
                                    ),
                                    onPressed: () =>
                                        _store.incrementQty(item.product.id),
                                    icon: const Icon(Icons.add_rounded,
                                        size: 16),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: () =>
                                  _store.removeFromCart(item.product.id),
                              icon: const Icon(Icons.delete_outline_rounded,
                                  size: 16),
                              label: const Text(
                                'Remove',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Reference Estimate Card
                _PriceDetailsCard(
                  itemCount: totalQty,
                  mrpTotal: mrpTotal,
                  discount: savings,
                  totalAmount: total,
                  restockBanner:
                      'Request only — no payment is captured in-app. Stock updates only after verified delivery.',
                  isDark: isDark,
                  cardBg: cardBg,
                  border: border,
                  titleColor: titleColor,
                  muted: muted,
                ),
              ],
            ),
      bottomNavigationBar: items.isEmpty
          ? null
          : SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                decoration: BoxDecoration(
                  color: cardBg,
                  border: Border(top: BorderSide(color: border)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '₹$total',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              color: titleColor,
                            ),
                          ),
                          Text(
                            'Saved ₹$savings',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF15803D),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      key: const Key('cart_place_order_btn'),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => GoshalaCheckoutScreen(
                              mode: widget.mode,
                              state: widget.state,
                              items: List<GoshalaCartItem>.from(items),
                              clearCartOnOrder: true,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0B6B2E),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Review Request',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

// =============================================================================
// 4. SERVER-BACKED 2-STEP SUPPLY REQUEST CHECKOUT (ADDRESS -> REVIEW & SUBMIT)
// =============================================================================

class GoshalaCheckoutScreen extends StatefulWidget {
  const GoshalaCheckoutScreen({
    required this.mode,
    required this.items,
    this.state,
    this.clearCartOnOrder = true,
    super.key,
  });

  final GoshalaStoreMode mode;
  final List<GoshalaCartItem> items;
  final AppState? state;
  final bool clearCartOnOrder;

  @override
  State<GoshalaCheckoutScreen> createState() => _GoshalaCheckoutScreenState();
}

class _GoshalaCheckoutScreenState extends State<GoshalaCheckoutScreen> {
  int _step = 0; // 0 = Delivery Address, 1 = Review & Submit Request
  bool _submitting = false;
  String? _error;

  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _pincodeCtrl;
  late final TextEditingController _phoneCtrl;

  @override
  void initState() {
    super.initState();
    final activeState = widget.state ?? AppState.instance;
    _nameCtrl = TextEditingController(text: activeState.resolvedUserName);
    final loc = [
      if (activeState.village?.trim().isNotEmpty == true)
        activeState.village!.trim(),
      if (activeState.district?.trim().isNotEmpty == true)
        activeState.district!.trim(),
      'Maharashtra',
    ].join(', ');
    _addressCtrl = TextEditingController(
      text: loc.isNotEmpty ? loc : '',
    );
    _pincodeCtrl = TextEditingController();
    _phoneCtrl = TextEditingController(
      text: activeState.phone?.trim() ?? '',
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _pincodeCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  int get _mrpTotal => widget.items.fold<int>(0, (s, i) => s + i.totalMrp);
  int get _totalAmount => widget.items.fold<int>(0, (s, i) => s + i.totalPrice);
  int get _discount => (_mrpTotal - _totalAmount).clamp(0, _mrpTotal);
  int get _totalQty => widget.items.fold<int>(0, (s, i) => s + i.quantity);

  Future<void> _submitRequest() async {
    if (_submitting) return;
    final recipient = _nameCtrl.text.trim();
    final address = _addressCtrl.text.trim();
    final pincode = _pincodeCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    if (recipient.isEmpty || address.isEmpty || phone.length < 7) {
      setState(() {
        _step = 0;
        _error = 'Enter recipient name, delivery address, and valid phone number.';
      });
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    final fullAddress = pincode.isNotEmpty ? '$address - $pincode' : address;
    try {
      final request = await GoshalaStoreRepository.instance.submitSupplyRequest(
        mode: widget.mode,
        items: widget.items,
        recipientName: recipient,
        deliveryAddress: fullAddress,
        phone: phone,
        clearModeCart: widget.clearCartOnOrder,
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => GoshalaOrderSuccessScreen(order: request),
        ),
      );
    } on BackendApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } on Object {
      if (!mounted) return;
      setState(() => _error = 'Could not submit the supply request. Please retry.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE6ECE7);
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final muted = isDark ? Brand.darkMuted : const Color(0xFF4B5563);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: _submitting
              ? null
              : () {
                  if (_step > 0) {
                    setState(() => _step--);
                  } else {
                    Navigator.maybePop(context);
                  }
                },
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        title: Text(
          _step == 0 ? 'Delivery Address' : 'Review Supply Request',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: titleColor,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            decoration: BoxDecoration(
              color: cardBg,
              border: Border(bottom: BorderSide(color: border)),
            ),
            child: Row(
              children: [
                _CheckoutStepDot(
                  number: '1',
                  label: 'Address',
                  active: _step == 0,
                  done: _step > 0,
                  isDark: isDark,
                ),
                Expanded(
                  child: Container(
                    height: 2,
                    color: _step > 0 ? const Color(0xFF0B6B2E) : border,
                  ),
                ),
                _CheckoutStepDot(
                  number: '2',
                  label: 'Submit',
                  active: _step == 1,
                  done: false,
                  isDark: isDark,
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              children: [
                if (_step == 0) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Goshala Delivery Details',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Goshala / Receiver Name *',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _addressCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Shelter Gate Address / Village *',
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _pincodeCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Pincode',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _phoneCtrl,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(
                                  labelText: 'Mobile Number *',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Deliver to: ${_nameCtrl.text.trim()}',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w900,
                                  color: titleColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_addressCtrl.text.trim()}${_pincodeCtrl.text.trim().isNotEmpty ? ' - ${_pincodeCtrl.text.trim()}' : ''} • ${_phoneCtrl.text.trim()}',
                                style: TextStyle(fontSize: 12, color: muted),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: _submitting ? null : () => setState(() => _step = 0),
                          child: const Text(
                            'Change',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...widget.items.map(
                    (item) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        children: [
                          _buildProductVisual(
                            item.product,
                            isDark: isDark,
                            width: 58,
                            height: 58,
                            radius: 10,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.product.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: titleColor,
                                  ),
                                ),
                                Text(
                                  'Qty: ${item.quantity} • ${item.product.packSize}',
                                  style: TextStyle(fontSize: 11.5, color: muted),
                                ),
                                Text(
                                  'Ref. ₹${item.totalPrice} • Awaiting supplier confirmation',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? const Color(0xFF4ADE80)
                                        : const Color(0xFF0B6B2E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _PriceDetailsCard(
                    itemCount: _totalQty,
                    mrpTotal: _mrpTotal,
                    discount: _discount,
                    totalAmount: _totalAmount,
                    restockBanner:
                        'No payment is captured here. Submitting saves a server-backed supply request; shelter stock is not modified until delivery is verified.',
                    isDark: isDark,
                    cardBg: cardBg,
                    border: border,
                    titleColor: titleColor,
                    muted: muted,
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.red.shade700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: cardBg,
            border: Border(top: BorderSide(color: border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ref. ₹$_totalAmount',
                      style: TextStyle(
                        fontSize: 18.5,
                        fontWeight: FontWeight.w900,
                        color: titleColor,
                      ),
                    ),
                    Text(
                      'No payment charged',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                key: Key(
                  _step == 0
                      ? 'checkout_step1_continue_btn'
                      : 'checkout_confirm_order_btn',
                ),
                onPressed: _submitting
                    ? null
                    : () {
                        if (_step == 0) {
                          if (_nameCtrl.text.trim().isEmpty ||
                              _addressCtrl.text.trim().isEmpty ||
                              _phoneCtrl.text.trim().length < 7) {
                            setState(
                              () => _error =
                                  'Please enter receiver name, address, and a valid phone number.',
                            );
                            return;
                          }
                          setState(() {
                            _error = null;
                            _step = 1;
                          });
                        } else {
                          _submitRequest();
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0B6B2E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        _step == 0 ? 'Continue' : 'Submit Request',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14.5,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// 5. SUPPLY REQUEST SUBMITTED & STATUS SCREEN
// =============================================================================

class GoshalaOrderSuccessScreen extends StatelessWidget {
  const GoshalaOrderSuccessScreen({required this.order, super.key});
  final GoshalaSupplyOrder order;

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE6ECE7);
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final muted = isDark ? Brand.darkMuted : const Color(0xFF4B5563);

    final steps = [
      ('Request Submitted', '${order.orderDateLabel} • Saved to server'),
      ('Supplier Confirmation', 'Pending confirmation & quote'),
      ('Fulfilled', 'Delivered and verified at shelter'),
    ];

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        title: Text(
          'Request Submitted',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: titleColor,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF102A1E) : const Color(0xFFEAFBF0),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFF0B6B2E).withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 46,
                  color: Color(0xFF15803D),
                ),
                const SizedBox(height: 8),
                Text(
                  'Supply Request Saved',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Request ID: ${order.orderId}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B6B2E),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Status: ${order.status} • No payment processed',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Local shelter stock is not modified until delivery is confirmed.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11.5, color: muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Request Progress',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 12),
                ...List.generate(steps.length, (idx) {
                  final reached = idx <= order.statusStep;
                  final isLast = idx == steps.length - 1;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: reached
                                  ? const Color(0xFF15803D)
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: reached
                                    ? const Color(0xFF15803D)
                                    : border,
                                width: 2,
                              ),
                            ),
                            child: reached
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 13,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          if (!isLast)
                            Container(
                              width: 2,
                              height: 30,
                              color: reached ? const Color(0xFF15803D) : border,
                            ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                steps[idx].$1,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: reached ? titleColor : muted,
                                ),
                              ),
                              Text(
                                steps[idx].$2,
                                style: TextStyle(fontSize: 11.5, color: muted),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            GoshalaOrdersHistoryScreen(mode: order.mode),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                        isDark ? const Color(0xFF86EFAC) : const Color(0xFF0B6B2E),
                    side: const BorderSide(color: Color(0xFF0B6B2E)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'My Requests',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  key: const Key('order_success_done_btn'),
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0B6B2E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// 6. SERVER-BACKED SUPPLY REQUESTS HISTORY SCREEN
// =============================================================================

class GoshalaOrdersHistoryScreen extends StatefulWidget {
  const GoshalaOrdersHistoryScreen({required this.mode, super.key});
  final GoshalaStoreMode mode;

  @override
  State<GoshalaOrdersHistoryScreen> createState() =>
      _GoshalaOrdersHistoryScreenState();
}

class _GoshalaOrdersHistoryScreenState
    extends State<GoshalaOrdersHistoryScreen> {
  final GoshalaStoreRepository _store = GoshalaStoreRepository.instance;
  bool _loading = true;
  String? _error;
  String? _busyId;
  List<GoshalaSupplyOrder> _requests = const [];

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final loaded =
          await _store.loadSupplyRequestsFromBackend(mode: widget.mode);
      if (!mounted) return;
      setState(() => _requests = loaded);
    } on BackendApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } on Object {
      if (!mounted) return;
      setState(() => _error = 'Could not load supply requests from the server.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _cancelRequest(GoshalaSupplyOrder req) async {
    setState(() => _busyId = req.orderId);
    try {
      final updated =
          await _store.cancelSupplyRequest(requestId: req.orderId);
      if (!mounted) return;
      setState(() {
        _requests = _requests
            .map((r) => r.orderId == req.orderId ? updated : r)
            .toList(growable: false);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Supply request cancelled.'),
          backgroundColor: Brand.forest,
        ),
      );
    } on BackendApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message), backgroundColor: Colors.red.shade700),
      );
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE6ECE7);
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final muted = isDark ? Brand.darkMuted : const Color(0xFF4B5563);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        title: Text(
          widget.mode == GoshalaStoreMode.food
              ? 'Food Supply Requests'
              : 'Medicine Supply Requests',
          style: TextStyle(
            fontSize: 18.5,
            fontWeight: FontWeight.w900,
            color: titleColor,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loading ? null : _loadRequests,
            icon: Icon(Icons.refresh_rounded, color: titleColor),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.red.shade700,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _loadRequests,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : _requests.isEmpty
                  ? Center(
                      child: Text(
                        'No supply requests submitted yet.',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: muted,
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadRequests,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                        itemCount: _requests.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, idx) {
                          final o = _requests[idx];
                          final badgeColor = switch (o.status) {
                            'FULFILLED' => const Color(0xFF15803D),
                            'CONFIRMED' => const Color(0xFF0284C7),
                            'CANCELLED' => const Color(0xFFDC2626),
                            _ => const Color(0xFFD97706),
                          };
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        o.orderId,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w900,
                                          color: titleColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: badgeColor.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        o.status,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: badgeColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${o.orderDateLabel} • ${o.totalItemsCount} item${o.totalItemsCount == 1 ? '' : 's'} • ${o.recipientName}',
                                  style: TextStyle(fontSize: 12, color: muted),
                                ),
                                const SizedBox(height: 6),
                                ...o.items.map(
                                  (line) => Text(
                                    '• ${line.name} x${line.quantity} (${line.packSize})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: titleColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Deliver to: ${o.deliveryAddress} • ${o.phone}',
                                  style: TextStyle(fontSize: 11.5, color: muted),
                                ),
                                if (o.status == 'REQUESTED') ...[
                                  const SizedBox(height: 6),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: _busyId == o.orderId
                                          ? null
                                          : () => _cancelRequest(o),
                                      child: Text(
                                        _busyId == o.orderId
                                            ? 'Cancelling...'
                                            : 'Cancel Request',
                                        style: TextStyle(
                                          color: Colors.red.shade700,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}

// =============================================================================
// SHARED UI PIECES
// =============================================================================

class _CheckoutStepDot extends StatelessWidget {
  const _CheckoutStepDot({
    required this.number,
    required this.label,
    required this.active,
    required this.done,
    required this.isDark,
  });

  final String number;
  final String label;
  final bool active;
  final bool done;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final highlighted = active || done;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: highlighted
                ? const Color(0xFF0B6B2E)
                : (isDark ? Brand.darkSurface : const Color(0xFFE5EAE7)),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: done
              ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
              : Text(
                  number,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: highlighted
                        ? Colors.white
                        : (isDark ? Colors.white70 : const Color(0xFF4B5563)),
                  ),
                ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: highlighted ? FontWeight.w800 : FontWeight.w600,
            color: highlighted
                ? (isDark ? const Color(0xFF4ADE80) : const Color(0xFF0B6B2E))
                : (isDark ? Brand.darkMuted : const Color(0xFF6B7280)),
          ),
        ),
      ],
    );
  }
}

class _PriceDetailsCard extends StatelessWidget {
  const _PriceDetailsCard({
    required this.itemCount,
    required this.mrpTotal,
    required this.discount,
    required this.totalAmount,
    required this.restockBanner,
    required this.isDark,
    required this.cardBg,
    required this.border,
    required this.titleColor,
    required this.muted,
  });

  final int itemCount;
  final int mrpTotal;
  final int discount;
  final int totalAmount;
  final String restockBanner;
  final bool isDark;
  final Color cardBg;
  final Color border;
  final Color titleColor;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Price Details',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 10),
          _priceRow('Price ($itemCount item${itemCount == 1 ? '' : 's'})',
              '₹$mrpTotal', titleColor, muted),
          const SizedBox(height: 6),
          _priceRow(
            'Discount',
            '- ₹$discount',
            const Color(0xFF15803D),
            muted,
          ),
          const SizedBox(height: 6),
          _priceRow('Delivery Charges', 'FREE', const Color(0xFF15803D), muted),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: border),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total Amount',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: titleColor,
                  ),
                ),
              ),
              Text(
                '₹$totalAmount',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF102A1E) : const Color(0xFFEAFBF0),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'You save ₹$discount • $restockBanner',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: isDark
                    ? const Color(0xFF4ADE80)
                    : const Color(0xFF0B6B2E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String label, String value, Color valueColor, Color muted) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: TextStyle(fontSize: 13, color: muted)),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
