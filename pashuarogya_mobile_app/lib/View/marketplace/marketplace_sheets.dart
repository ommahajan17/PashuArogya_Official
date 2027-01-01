import 'package:material_ui/material_ui.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/marketplace/marketplace_models.dart';
import 'medicine_checkout_screen.dart';

/// Modal displaying separate purchase records of medicines and manure buy/sell records.
void openMyRecordsModal(BuildContext context, {VoidCallback? onUpdate}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Brand.surfaceOf(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (context, setModalState) {
        final service = MarketplaceService.instance;
        return _MyRecordsContent(
          service: service,
          onUpdate: () {
            setModalState(() {});
            onUpdate?.call();
          },
        );
      },
    ),
  );
}

class _MyRecordsContent extends StatefulWidget {
  const _MyRecordsContent({required this.service, this.onUpdate});

  final MarketplaceService service;
  final VoidCallback? onUpdate;

  @override
  State<_MyRecordsContent> createState() => _MyRecordsContentState();
}

class _MyRecordsContentState extends State<_MyRecordsContent> {
  int _recordsTab = 0; // 0 = Medicine Purchases, 1 = Manure Market
  int _manureSubFilter = 0; // 0 = All, 1 = Buy Bookings, 2 = Sell Listings

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final medPurchases = widget.service.medicinePurchases;
    final manurePurchases = widget.service.manurePurchases;
    final manureSales = widget.service.manureSales;

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            // Handle bar
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkBorder : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkPale : Brand.pale,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.receipt_long_rounded,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My Purchases & Sales Records',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                        if (!AppLanguage.isEnglish)
                          Text(
                            'खरेदी आणि विक्री व्यवहारांच्या स्वतंत्र नोंदी',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? Brand.darkMuted : Brand.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      color: isDark ? Brand.darkMuted : Brand.muted,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Main Tabs: Medicine Purchases vs Manure Records
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkCard : Brand.cream,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? Brand.darkBorder : Brand.border,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _recordsTab = 0),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _recordsTab == 0
                                ? Brand.green
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.medication_liquid_rounded,
                                  size: 15,
                                  color: _recordsTab == 0
                                      ? Colors.white
                                      : (isDark ? Brand.darkMuted : Brand.muted),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Medicine Orders (${medPurchases.length})',
                                  style: TextStyle(
                                    color: _recordsTab == 0
                                        ? Colors.white
                                        : (isDark ? Brand.darkMuted : Brand.muted),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _recordsTab = 1),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _recordsTab == 1
                                ? Brand.green
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.eco_rounded,
                                  size: 15,
                                  color: _recordsTab == 1
                                      ? Colors.white
                                      : (isDark ? Brand.darkMuted : Brand.muted),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Manure Records (${manurePurchases.length + manureSales.length})',
                                  style: TextStyle(
                                    color: _recordsTab == 1
                                        ? Colors.white
                                        : (isDark ? Brand.darkMuted : Brand.muted),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Tab Content
            Expanded(
              child: _recordsTab == 0
                  ? _buildMedicinePurchasesList(medPurchases, scrollController)
                  : _buildManureRecordsList(
                      manurePurchases,
                      manureSales,
                      scrollController,
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMedicinePurchasesList(
    List<MedicinePurchaseRecord> purchases,
    ScrollController scrollController,
  ) {
    final isDark = Brand.isDark(context);
    if (purchases.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.inventory_2_outlined, size: 48, color: Brand.muted),
              SizedBox(height: 10),
              Text(
                'No medicine purchases recorded yet',
                style: TextStyle(fontWeight: FontWeight.w800, color: Brand.forest),
              ),
              Text(
                'Order medicines or upload a prescription to view bills here',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Brand.muted),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      itemCount: purchases.length,
      itemBuilder: (context, index) {
        final order = purchases[index];
        final formattedDate =
            '${order.date.day.toString().padLeft(2, '0')}/${order.date.month.toString().padLeft(2, '0')}/${order.date.year} • ${order.date.hour.toString().padLeft(2, '0')}:${order.date.minute.toString().padLeft(2, '0')}';

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? Brand.darkBorder : Brand.border,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.15)
                    : Brand.forest.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order ID & Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkPale : Brand.pale,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      order.id,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: order.status == 'Delivered'
                          ? (isDark ? Brand.darkPale : Brand.green.withValues(alpha: 0.12))
                          : const Color(0xFFF59E0B).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      order.status,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: order.status == 'Delivered'
                            ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                            : (isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Store name and date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      order.storeName,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                  ),
                  Text(
                    formattedDate,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Brand.darkMuted : Brand.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Items breakdown
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkSurface : Brand.cream,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: order.items.map((it) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${it.medicineName} (x${it.quantity})',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isDark ? Brand.darkText : Brand.ink,
                              ),
                            ),
                          ),
                          Text(
                            '₹${it.totalPrice}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 10),

              // Delivery Mode, Total, and Call Store
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              order.deliveryMode == 'Farm Delivery'
                                  ? Icons.electric_moped_rounded
                                  : Icons.store_mall_directory_rounded,
                              size: 13,
                              color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                order.deliveryMode,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Total Bill: ₹${order.totalAmount}',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Dialing ${order.storePhone}...')),
                      );
                    },
                    icon: const Icon(Icons.call, size: 14),
                    label: const Text('Call Store'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? Colors.white : Brand.forest,
                      side: BorderSide(
                        color: isDark ? Brand.darkBorder : Brand.border,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildManureRecordsList(
    List<ManureRecord> purchases,
    List<ManureRecord> sales,
    ScrollController scrollController,
  ) {
    final isDark = Brand.isDark(context);
    List<ManureRecord> displayedList;
    if (_manureSubFilter == 1) {
      displayedList = purchases;
    } else if (_manureSubFilter == 2) {
      displayedList = sales;
    } else {
      displayedList = [...purchases, ...sales]
        ..sort((a, b) => b.date.compareTo(a.date));
    }

    return Column(
      children: [
        // Sub Filter Chips (All, Buy, Sell)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Row(
            children: [
              _filterChip(
                0,
                'All (${purchases.length + sales.length})',
                Icons.grid_view_rounded,
              ),
              const SizedBox(width: 8),
              _filterChip(
                1,
                'Purchases / Buy (${purchases.length})',
                Icons.shopping_bag_outlined,
              ),
              const SizedBox(width: 8),
              _filterChip(
                2,
                'Sales / Listings (${sales.length})',
                Icons.sell_outlined,
              ),
            ],
          ),
        ),

        Expanded(
          child: displayedList.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'No manure market records found in this category',
                      style: TextStyle(color: Brand.muted, fontSize: 13),
                    ),
                  ),
                )
              : ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                  itemCount: displayedList.length,
                  itemBuilder: (context, index) {
                    final item = displayedList[index];
                    final isBuy = item.type == 'buy';
                    final formattedDate =
                        '${item.date.day.toString().padLeft(2, '0')}/${item.date.month.toString().padLeft(2, '0')}/${item.date.year}';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkCard : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDark
                              ? Brand.darkBorder
                              : (isBuy
                                  ? Brand.border
                                  : Brand.green.withValues(alpha: 0.3)),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isDark
                                ? Colors.black.withValues(alpha: 0.15)
                                : Brand.forest.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Badge (Buy vs Sell) & Status
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isBuy
                                        ? (isDark ? Brand.darkPale : Brand.pale)
                                        : (isDark ? const Color(0xFF064E3B) : const Color(0xFFECFDF5)),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isBuy
                                            ? Icons.shopping_cart_rounded
                                            : Icons.storefront_rounded,
                                        size: 12,
                                        color: isBuy
                                            ? Brand.green
                                            : const Color(0xFF047857),
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          isBuy
                                              ? AppLanguage.tr(en: 'BUY RECORD', mr: 'BUY RECORD (खरेदी)')
                                              : AppLanguage.tr(en: 'SALE LISTING', mr: 'SALE LISTING (विक्री)'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w900,
                                            color: isBuy
                                              ? Brand.green
                                              : const Color(0xFF047857),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: item.status == 'Sold'
                                      ? (isDark ? const Color(0xFF4C1D95) : const Color(0xFFEDE9FE))
                                      : item.status == 'Booking Confirmed'
                                          ? (isDark ? Brand.darkPale : Brand.green.withValues(alpha: 0.12))
                                          : (isDark ? const Color(0xFF1E3A8A) : const Color(0xFFEFF6FF)),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  item.status,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: item.status == 'Sold'
                                        ? const Color(0xFFC4B5FD)
                                        : item.status == 'Booking Confirmed'
                                            ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                                            : const Color(0xFF93C5FD),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Title
                          Text(
                            AppLanguage.clean(item.itemTitle),
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13.5,
                              color: isDark ? Colors.white : Brand.forest,
                            ),
                          ),
                          const SizedBox(height: 4),

                          // Details Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  item.counterpartyName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Brand.muted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                formattedDate,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Brand.muted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Quantity, Price & Call Button
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${item.quantity} • ${item.pricePerUnit}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: Brand.muted,
                                      ),
                                    ),
                                    Text(
                                      'Total: ₹${item.totalAmount}',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        color: isDark ? Colors.white : Brand.forest,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton.icon(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Connecting with ${item.counterpartyPhone}...',
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.call, size: 14),
                                label: Text(isBuy ? 'Call Seller' : 'Call Buyer'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: isDark ? Colors.white : Brand.forest,
                                  side: BorderSide(
                                    color: isDark ? Brand.darkBorder : Brand.border,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _filterChip(int index, String label, IconData icon) {
    final active = _manureSubFilter == index;
    return InkWell(
      onTap: () => setState(() => _manureSubFilter = index),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? Brand.green : Brand.cream,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? Brand.green : Brand.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: active ? Colors.white : Brand.muted,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: active ? Colors.white : Brand.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Smart Prescription Matching bottom sheet.
/// Evaluates medical stores having all medicines and shows them first ranked by nearest & lowest price.
void openPrescriptionSmartMatchModal(
  BuildContext context, {
  required ValueChanged<MedicinePurchaseRecord> onOrderPlaced,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Brand.surfaceOf(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (ctx) => _PrescriptionSmartMatchContent(onOrderPlaced: onOrderPlaced),
  );
}

class _PrescriptionSmartMatchContent extends StatefulWidget {
  const _PrescriptionSmartMatchContent({required this.onOrderPlaced});

  final ValueChanged<MedicinePurchaseRecord> onOrderPlaced;

  @override
  State<_PrescriptionSmartMatchContent> createState() =>
      _PrescriptionSmartMatchContentState();
}

class _PrescriptionSmartMatchContentState
    extends State<_PrescriptionSmartMatchContent> {
  // Pre-selected default prescription: Mastitis & Udder care
  List<String> _prescribedMedIds = ['MED-02', 'MED-06', 'MED-04'];
  int _selectedPresetIndex = 0;
  bool _customRxUploaded = false;

  final List<Map<String, dynamic>> _presets = const [
    {
      'title': 'Udder Care & Mastitis Treatment (कासदाह उपचार)',
      'medIds': ['MED-02', 'MED-06', 'MED-04'],
      'desc': 'Mastilep Infusion + Melox-Vet Bolus + Topicure Spray',
    },
    {
      'title': 'Milk Booster & Deworming (दूध वाढ व जंतनिर्मूलन)',
      'medIds': ['MED-01', 'MED-03', 'MED-05'],
      'desc': 'CalUp Gold Calcium + Albendazole Bolus + MinMix Chelated',
    },
    {
      'title': 'Emergency Wound & High Fever (ताप व जखम उपचार)',
      'medIds': ['MED-04', 'MED-06'],
      'desc': 'Topicure Antiseptic Spray + Melox-Vet Pain Bolus',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final matches =
        MarketplaceService.instance.matchPrescription(_prescribedMedIds);

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.96,
      expand: false,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Brand.pale,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.document_scanner_rounded,
                    color: Brand.green,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Smart Prescription Matching',
                        style: TextStyle(
                          fontSize: 17.5,
                          fontWeight: FontWeight.w900,
                          color: Brand.forest,
                        ),
                      ),
                      Text(
                        'Stores having all medicines ranked by distance & lowest price',
                        style: TextStyle(fontSize: 11, color: Brand.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Prescription selector card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Brand.cream,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Brand.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Vet Prescription or Upload Slip:',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: Brand.forest,
                    ),
                  ),
                  const SizedBox(height: 10),

                  ...List.generate(_presets.length, (i) {
                    final p = _presets[i];
                    final isSel = _selectedPresetIndex == i && !_customRxUploaded;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedPresetIndex = i;
                          _customRxUploaded = false;
                          _prescribedMedIds = List<String>.from(p['medIds']);
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isSel ? Brand.pale : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSel ? Brand.green : Brand.border,
                            width: isSel ? 1.5 : 1.0,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSel
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: isSel ? Brand.green : Brand.muted,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppLanguage.isEnglish
                                        ? AppLanguage.clean(p['title'])
                                        : p['title'],
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: isSel ? Brand.green : Brand.forest,
                                    ),
                                  ),
                                  Text(
                                    p['desc'],
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      color: Brand.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  // Upload custom slip button
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _customRxUploaded = true;
                        _selectedPresetIndex = -1;
                        _prescribedMedIds = ['MED-01', 'MED-02', 'MED-04'];
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Prescription "Rx_Veterinary_Slip_2026.jpg" analyzed! Found 3 matching medicines.',
                          ),
                        ),
                      );
                    },
                    icon: Icon(
                      _customRxUploaded
                          ? Icons.check_circle_rounded
                          : Icons.camera_alt_outlined,
                      size: 16,
                      color: _customRxUploaded ? Brand.green : Brand.forest,
                    ),
                    label: Text(
                      _customRxUploaded
                          ? 'Uploaded Rx Analyzed (3 Medicines Found)'
                          : AppLanguage.tr(
                              en: 'Upload Doctor Prescription Slip',
                              mr: 'Upload Doctor Prescription Slip (कॅमेरा / गॅलरी)',
                            ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Brand.forest,
                      side: BorderSide(
                        color: _customRxUploaded ? Brand.green : Brand.border,
                      ),
                      minimumSize: const Size.fromHeight(40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Ranking results title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    AppLanguage.tr(
                      en: 'Matching Medical Stores',
                      mr: 'Matching Medical Stores (दुकान तुलना)',
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Brand.forest,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Brand.green.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Nearest & Lowest First',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: Brand.green,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Stores Ranked
            ...matches.map((m) {
              final isTopBest = m.isFullMatch && m == matches.first;
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isTopBest ? Brand.green : Brand.border,
                    width: isTopBest ? 2.0 : 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isTopBest
                          ? Brand.green.withValues(alpha: 0.1)
                          : Brand.forest.withValues(alpha: 0.04),
                      blurRadius: isTopBest ? 14 : 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isTopBest) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: Brand.green,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.stars_rounded, color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'BEST MATCH • 100% IN STOCK • LOWEST PRICE',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.store.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14.5,
                                  color: Brand.forest,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 13,
                                    color: Brand.muted,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    m.store.distance,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Brand.muted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 13,
                                    color: Color(0xFFF59E0B),
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${m.store.rating}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '₹${m.totalMedicinePrice}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Brand.forest,
                              ),
                            ),
                            Text(
                              isTopBest ? 'Lowest Price!' : 'Total Medicine Bill',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isTopBest ? Brand.green : Brand.muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // In-stock badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: m.isFullMatch
                            ? Brand.pale
                            : const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            m.isFullMatch
                                ? Icons.check_circle_rounded
                                : Icons.warning_amber_rounded,
                            size: 14,
                            color: m.isFullMatch
                                ? Brand.green
                                : const Color(0xFFD97706),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              m.isFullMatch
                                  ? 'All ${m.prescribedCount} Prescribed Medicines Available'
                                  : '${m.availableCount} of ${m.prescribedCount} Medicines Available',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: m.isFullMatch
                                    ? Brand.forest
                                    : const Color(0xFF92400E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Medicines list
                    Column(
                      children: m.matchedMedicines.map((med) {
                        final price = m.store.getPrice(med);
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_rounded,
                                size: 14,
                                color: Brand.green,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  med.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 11.5),
                                ),
                              ),
                              Text(
                                '₹$price',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Brand.forest,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),

                    if (m.missingMedicines.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Column(
                        children: m.missingMedicines.map((med) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.close_rounded,
                                  size: 14,
                                  color: Colors.red,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${med.name} (Out of stock)',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Colors.red,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],

                    const SizedBox(height: 12),

                    // Actions: Call & Order
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Calling ${m.store.phone}...'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.call_rounded, size: 14),
                            label: const Text('Call Store'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Brand.forest,
                              side: const BorderSide(color: Brand.border),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              _confirmPrescriptionOrder(
                                context,
                                m,
                                widget.onOrderPlaced,
                              );
                            },
                            icon: const Icon(
                              Icons.shopping_bag_rounded,
                              size: 15,
                            ),
                            label: const Text('Order All from This Store'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Brand.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
  }

  void _confirmPrescriptionOrder(
    BuildContext context,
    PharmacyPrescriptionMatch match,
    ValueChanged<MedicinePurchaseRecord> onOrderPlaced,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        String deliveryMode = 'Farm Delivery';
        int deliveryFee = 40;

        return StatefulBuilder(
          builder: (context, setCheckoutState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Confirm Multi-Medicine Order',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: Brand.forest,
                    ),
                  ),
                  Text(
                    'Store: ${match.store.name} • ${match.matchedMedicines.length} Items',
                    style: const TextStyle(fontSize: 12, color: Brand.muted),
                  ),
                  const SizedBox(height: 14),

                  // Delivery Mode Options
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Farm Delivery (+₹40)'),
                          selected: deliveryMode == 'Farm Delivery',
                          onSelected: (v) {
                            if (v) {
                              setCheckoutState(() {
                                deliveryMode = 'Farm Delivery';
                                deliveryFee = 40;
                              });
                            }
                          },
                          selectedColor: Brand.pale,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Counter Pickup (Free)'),
                          selected: deliveryMode == 'Counter Pickup',
                          onSelected: (v) {
                            if (v) {
                              setCheckoutState(() {
                                deliveryMode = 'Counter Pickup';
                                deliveryFee = 0;
                              });
                            }
                          },
                          selectedColor: Brand.pale,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Payable:',
                        style: TextStyle(fontSize: 13, color: Brand.muted),
                      ),
                      Text(
                        '₹${match.totalMedicinePrice + deliveryFee}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Brand.forest,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.pop(context); // Close smart match modal

                      final orderId =
                          'MED-ORD-${DateTime.now().millisecondsSinceEpoch % 100000}';
                      final newRecord = MedicinePurchaseRecord(
                        id: orderId,
                        storeId: match.store.id,
                        storeName: match.store.name,
                        storePhone: match.store.phone,
                        items: match.matchedMedicines.map((m) {
                          return MedicineOrderItem(
                            medicineId: m.id,
                            medicineName: m.name,
                            quantity: 1,
                            unitPrice: match.store.getPrice(m),
                          );
                        }).toList(),
                        totalAmount: match.totalMedicinePrice + deliveryFee,
                        deliveryMode: deliveryMode,
                        farmerName: 'Ramesh Patil',
                        farmerPhone: '+91 98901 23456',
                        deliveryAddress: deliveryMode == 'Farm Delivery'
                            ? 'Gat No. 142, Khed Village, Pune'
                            : 'Counter Pickup',
                        date: DateTime.now(),
                        status: 'Preparing Package',
                        prescriptionAttached: true,
                      );

                      MarketplaceService.instance.addMedicinePurchase(newRecord);
                      onOrderPlaced(newRecord);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Order placed with ${match.store.name}! Order ID: $orderId',
                          ),
                          backgroundColor: Brand.forest,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Brand.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Place Multi-Medicine Order',
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// View Profile of Medical Store & Owner.
void openStoreProfileModal(
  BuildContext context,
  PharmacyStore store, {
  required VoidCallback onBrowseStock,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Brand.surfaceOf(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (ctx) {
      final isDark = Brand.isDark(ctx);
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkBorder : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Store Banner
              Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: Brand.pale,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Brand.green.withValues(alpha: 0.25),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.local_pharmacy_rounded,
                      color: Brand.green,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: Brand.forest,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'License: ${store.licenseNumber}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Brand.green,
                          ),
                        ),
                        Text(
                          '${store.distance} • ${store.timings}',
                          style: const TextStyle(fontSize: 11, color: Brand.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Store Owner Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkCard : Brand.cream,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? Brand.darkBorder : Brand.border,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: isDark
                          ? Brand.darkPale
                          : Brand.green.withValues(alpha: 0.15),
                      child: Icon(
                        Icons.person_pin_rounded,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'STORE OWNER & REGISTERED PHARMACIST',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Brand.darkMuted : Brand.muted,
                              letterSpacing: 0.4,
                            ),
                          ),
                          Text(
                            store.ownerName,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : Brand.forest,
                            ),
                          ),
                          Text(
                            store.ownerTitle,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                            ),
                          ),
                          Text(
                            store.ownerExperience,
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? Brand.darkMuted : Brand.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Address & Contact Information
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? Brand.darkBorder : Brand.border,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Store Location & Delivery Details',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: Brand.forest,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: Brand.green,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            store.address,
                            style: const TextStyle(fontSize: 12, height: 1.3),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.electric_moped_rounded,
                          size: 16,
                          color: Brand.green,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          store.deliveryRadius,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Brand.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.phone_outlined, size: 16, color: Brand.green),
                        const SizedBox(width: 6),
                        Text(
                          store.phone,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Specialties Chips
              const Text(
                'Services & Facilities Provided:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Brand.forest,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: store.specialties.map((s) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Brand.pale,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Brand.green.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      '• $s',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Brand.forest,
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Dialing ${store.phone}...')),
                        );
                      },
                      icon: const Icon(Icons.call_rounded, size: 16),
                      label: const Text('Call Store'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Brand.forest,
                        side: const BorderSide(color: Brand.border),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        onBrowseStock();
                      },
                      icon: const Icon(Icons.medication_rounded, size: 17),
                      label: const Text('Browse In-Stock Medicines'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Brand.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Medical Store In-Stock Medicines view.
void openMedicalStoreStockModal(
  BuildContext context,
  PharmacyStore store, {
  required ValueChanged<MedicinePurchaseRecord> onOrderPlaced,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Brand.surfaceOf(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (ctx) => _StoreStockContent(
      store: store,
      onOrderPlaced: onOrderPlaced,
    ),
  );
}

class _StoreStockContent extends StatefulWidget {
  const _StoreStockContent({
    required this.store,
    required this.onOrderPlaced,
  });

  final PharmacyStore store;
  final ValueChanged<MedicinePurchaseRecord> onOrderPlaced;

  @override
  State<_StoreStockContent> createState() => _StoreStockContentState();
}

class _StoreStockContentState extends State<_StoreStockContent> {
  String _categoryFilter = 'All';
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final allMeds = MarketplaceService.instance.medicines;
    final storeMeds = allMeds.where((m) => store.hasMedicine(m.id)).toList();

    final filtered = storeMeds.where((m) {
      if (_categoryFilter != 'All' && m.category != _categoryFilter) {
        return false;
      }
      if (_search.isNotEmpty) {
        final query = _search.toLowerCase();
        final match = m.name.toLowerCase().contains(query) ||
            m.category.toLowerCase().contains(query) ||
            m.indication.toLowerCase().contains(query);
        if (!match) return false;
      }
      return true;
    }).toList();

    final categories = [
      'All',
      ...{for (final m in storeMeds) m.category},
    ];

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.96,
      expand: false,
      builder: (context, scrollController) {
        final isDark = Brand.isDark(context);
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkBorder : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Store Header Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : Brand.cream,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark ? Brand.darkBorder : Brand.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark ? Brand.darkPale : Brand.pale,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.storefront_rounded,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              store.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: isDark ? Colors.white : Brand.forest,
                              ),
                            ),
                            Text(
                              'Owner: ${store.ownerName} • ${store.distance}',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? Brand.darkMuted : Brand.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Calling ${store.phone}...')),
                          );
                        },
                        icon: Icon(
                          Icons.call,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        ),
                        tooltip: 'Call Store',
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Search Bar
            TextField(
              onChanged: (v) => setState(() => _search = v.trim()),
              style: TextStyle(color: isDark ? Brand.darkText : Brand.ink),
              decoration: InputDecoration(
                hintText: 'Search medicines in ${store.name}...',
                hintStyle: TextStyle(
                  fontSize: 12.5,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                  size: 20,
                ),
                filled: true,
                fillColor: isDark ? Brand.darkCard : Brand.cream,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: isDark ? Brand.darkBorder : Brand.border,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: isDark ? Brand.darkBorder : Brand.border,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Categories Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: categories.map((cat) {
                  final active = _categoryFilter == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: active,
                      onSelected: (v) {
                        if (v) setState(() => _categoryFilter = cat);
                      },
                      selectedColor: isDark ? Brand.darkPale : Brand.pale,
                      backgroundColor: isDark ? Brand.darkCard : null,
                      labelStyle: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: active
                            ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                            : (isDark ? Brand.darkMuted : Brand.muted),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 14),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Medicines in Stock (${filtered.length} Items)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : Brand.forest,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Tap item for details & order',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // In-stock Medicines List
            if (filtered.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    'No medicines found in this category',
                    style: TextStyle(
                      color: isDark ? Brand.darkMuted : Brand.muted,
                    ),
                  ),
                ),
              )
            else
              ...filtered.map((med) {
                final storePrice = store.getPrice(med);
                return InkWell(
                  onTap: () {
                    openMedicineDetailAndOrderModal(
                      context,
                      store,
                      med,
                      onOrderPlaced: widget.onOrderPlaced,
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? Brand.darkBorder : Brand.border,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isDark
                              ? Colors.black.withValues(alpha: 0.15)
                              : Brand.forest.withValues(alpha: 0.03),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isDark ? Brand.darkPale : Brand.pale,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            med.icon,
                            color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      med.name,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w900,
                                        color: isDark ? Colors.white : Brand.forest,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '₹$storePrice',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                med.indication,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark ? Brand.darkMuted : Brand.muted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? Brand.darkPale
                                            : Brand.green.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        'In Stock (${med.stockCount} units)',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'View & Order',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                                        ),
                                      ),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: 16,
                                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}

/// Medicine details & Step-by-Step Order Procedure modal.
void openMedicineDetailAndOrderModal(
  BuildContext context,
  PharmacyStore store,
  MedicineProduct medicine, {
  required ValueChanged<MedicinePurchaseRecord> onOrderPlaced,
}) {
  final isDark = Brand.isDark(context);
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: isDark ? Brand.darkBg : Brand.cream,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (ctx) {
      int quantity = 1;
      String deliveryOption = 'pickup'; // 'pickup' or 'delivery'
      final addressController =
          TextEditingController(text: 'Gat No. 142, Khed Village, Pune');
      bool prescriptionAttached = false;
      final unitPrice = store.getPrice(medicine);

      return StatefulBuilder(
        builder: (context, setModalState) {
          final deliveryFee = deliveryOption == 'delivery' ? 40 : 0;
          final totalPrice = (unitPrice * quantity) + deliveryFee;

          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkBorder : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Header with store info
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark ? Brand.darkPale : Brand.pale,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          medicine.icon,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              medicine.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: isDark ? Colors.white : Brand.forest,
                              ),
                            ),
                            Text(
                              'Available at ${store.name} • ${store.distance}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark ? Brand.darkMuted : Brand.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Medicine Specification Card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark ? Brand.darkBorder : Brand.border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _specRow('Active Formula', medicine.activeIngredient, isDark),
                        _specRow('Manufacturer', medicine.manufacturer, isDark),
                        _specRow('Dosage Guideline', medicine.dosage, isDark),
                        _specRow('Indication', medicine.indication, isDark),
                        _specRow('Pack & Expiry', '${medicine.packaging} • ${medicine.expiryDate}', isDark),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Order Medicine Procedure Guide
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkPale : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF166534)
                            : Brand.green.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                AppLanguage.tr(
                                  en: 'Order Procedure:',
                                  mr: 'खरेदी प्रक्रिया:',
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '1. Choose pack quantity\n2. Select Farm Delivery or Counter Pickup\n3. Pharmacist verifies batch & packs verified drug\n4. Pay cash / UPI upon receiving',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? const Color(0xFFCBD5E1) : Brand.forest,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Quantity Selector
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Pack Quantity:',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? Brand.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark ? Brand.darkBorder : Brand.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.remove,
                                size: 18,
                                color: isDark ? Colors.white : null,
                              ),
                              onPressed: quantity > 1
                                  ? () => setModalState(() => quantity--)
                                  : null,
                            ),
                            Text(
                              '$quantity',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: isDark ? Colors.white : null,
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.add,
                                size: 18,
                                color: isDark ? Colors.white : null,
                              ),
                              onPressed: () => setModalState(() => quantity++),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Delivery Option
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Counter Pickup (Free)'),
                          selected: deliveryOption == 'pickup',
                          onSelected: (v) {
                            if (v) setModalState(() => deliveryOption = 'pickup');
                          },
                          selectedColor: isDark ? Brand.darkPale : Brand.pale,
                          backgroundColor: isDark ? Brand.darkCard : Colors.white,
                          labelStyle: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: deliveryOption == 'pickup'
                                ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                                : (isDark ? Brand.darkMuted : Brand.muted),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Farm Delivery (+₹40)'),
                          selected: deliveryOption == 'delivery',
                          onSelected: (v) {
                            if (v) setModalState(() => deliveryOption = 'delivery');
                          },
                          selectedColor: isDark ? Brand.darkPale : Brand.pale,
                          backgroundColor: isDark ? Brand.darkCard : Colors.white,
                          labelStyle: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: deliveryOption == 'delivery'
                                ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                                : (isDark ? Brand.darkMuted : Brand.muted),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Prescription Checkbox
                  CheckboxListTile(
                    value: prescriptionAttached,
                    onChanged: (v) =>
                        setModalState(() => prescriptionAttached = v ?? false),
                    title: Text(
                      'Attach Doctor Prescription (Optional)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                    subtitle: Text(
                      'Required for antibiotics & scheduled injections',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: isDark ? Brand.darkMuted : Brand.muted,
                      ),
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),

                  if (deliveryOption == 'delivery') ...[
                    const SizedBox(height: 6),
                    TextField(
                      controller: addressController,
                      style: TextStyle(
                        color: isDark ? Brand.darkText : Brand.ink,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Farm Address / Village Landmark',
                        labelStyle: TextStyle(
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                        filled: true,
                        fillColor: isDark ? Brand.darkCard : Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: isDark ? Brand.darkBorder : Brand.border,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: isDark ? Brand.darkBorder : Brand.border,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Order Total & Confirm
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Price:',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? Brand.darkMuted : Brand.muted,
                              ),
                            ),
                            Text(
                              '₹$totalPrice',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        key: const Key('place_medicine_order_button'),
                        onPressed: () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MedicineCheckoutScreen(
                                store: store,
                                medicine: medicine,
                                initialQuantity: quantity,
                                initialDeliveryMode: deliveryOption == 'pickup'
                                    ? 'Counter Pickup'
                                    : 'Farm Delivery',
                                initialPrescriptionAttached: prescriptionAttached,
                                onOrderPlaced: onOrderPlaced,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                        label: const Text('Place Medicine Order'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? const Color(0xFF15803D) : Brand.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Widget _specRow(String label, String value, [bool isDark = false]) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2.5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isDark ? Brand.darkMuted : Brand.muted,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
        ),
      ],
    ),
  );
}
