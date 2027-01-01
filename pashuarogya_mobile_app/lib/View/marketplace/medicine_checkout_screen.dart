import 'package:material_ui/material_ui.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/marketplace/marketplace_models.dart';

/// Flipkart-style multi-step e-commerce medicine checkout and order placement screen.
class MedicineCheckoutScreen extends StatefulWidget {
  const MedicineCheckoutScreen({
    required this.store,
    required this.medicine,
    required this.initialQuantity,
    required this.initialDeliveryMode,
    required this.initialPrescriptionAttached,
    required this.onOrderPlaced,
    super.key,
  });

  final PharmacyStore store;
  final MedicineProduct medicine;
  final int initialQuantity;
  final String initialDeliveryMode; // 'Farm Delivery' or 'Counter Pickup'
  final bool initialPrescriptionAttached;
  final ValueChanged<MedicinePurchaseRecord> onOrderPlaced;

  @override
  State<MedicineCheckoutScreen> createState() => _MedicineCheckoutScreenState();
}

class _MedicineCheckoutScreenState extends State<MedicineCheckoutScreen> {
  late int _quantity;
  late String _deliveryMode;
  late bool _prescriptionAttached;

  // Selected Payment Method: 'UPI', 'COD', 'CARD', 'NETBANKING'
  String _selectedPaymentMethod = 'UPI';
  String _selectedUpiApp = 'Google Pay';

  // Delivery Address Fields
  late String _recipientName;
  late String _recipientPhone;
  String _addressType = 'Home / Farm';
  late String _farmGatNo;
  late String _village;
  late String _district;
  String _pincode = '410501';
  String _landmark = 'Near Primary Milk Dairy';

  bool _orderPlacedSuccess = false;
  MedicinePurchaseRecord? _placedRecord;

  @override
  void initState() {
    super.initState();
    _quantity = widget.initialQuantity < 1 ? 1 : widget.initialQuantity;
    _deliveryMode = widget.initialDeliveryMode;
    _prescriptionAttached = widget.initialPrescriptionAttached;

    final state = AppState.instance;
    _recipientName = (state.displayName != null && state.displayName!.isNotEmpty)
        ? state.displayName!
        : 'Jayesh Patil';
    _recipientPhone = (state.phone != null && state.phone!.isNotEmpty)
        ? state.phone!
        : '+91 98224 55123';
    _village = (state.village != null && state.village!.isNotEmpty)
        ? state.village!
        : 'Khed Village';
    _district = (state.district != null && state.district!.isNotEmpty)
        ? state.district!
        : 'Pune';
    _farmGatNo = 'Gat No. 142';
  }

  int get _unitPrice => widget.store.getPrice(widget.medicine);
  int get _itemsTotal => _unitPrice * _quantity;
  int get _deliveryFee => _deliveryMode == 'Farm Delivery' ? 40 : 0;
  int get _discountSavings => 40 * _quantity;
  int get _totalPayable => _itemsTotal + _deliveryFee;

  String get _fullAddressString =>
      '$_farmGatNo, $_village, $_landmark, $_district, Maharashtra - $_pincode';

  void _openEditAddressSheet() {
    final isDark = Brand.isDark(context);
    final nameCtrl = TextEditingController(text: _recipientName);
    final phoneCtrl = TextEditingController(text: _recipientPhone);
    final gatCtrl = TextEditingController(text: _farmGatNo);
    final villageCtrl = TextEditingController(text: _village);
    final districtCtrl = TextEditingController(text: _district);
    final pinCtrl = TextEditingController(text: _pincode);
    final landmarkCtrl = TextEditingController(text: _landmark);
    String selectedType = _addressType;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isDark ? Brand.darkBorder : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppLanguage.tr(
                        en: 'Add / Edit Delivery Address',
                        mr: 'डिलिव्हरी पत्ता जोडा / संपादित करा',
                      ),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Address Type Pills
                    Row(
                      children: ['Home / Farm', 'Dairy Shed / Barn', 'Work'].map((type) {
                        final isSel = selectedType == type;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(type),
                            selected: isSel,
                            onSelected: (val) {
                              if (val) setSheetState(() => selectedType = type);
                            },
                            selectedColor: isDark ? Brand.darkPale : Brand.pale,
                            backgroundColor: isDark ? Brand.darkCard : Colors.white,
                            labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isSel
                                  ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                                  : (isDark ? Brand.darkMuted : Brand.muted),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    // Recipient Name
                    _buildTextField(
                      controller: nameCtrl,
                      label: 'Full Name *',
                      icon: Icons.person_outline_rounded,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 10),

                    // Phone
                    _buildTextField(
                      controller: phoneCtrl,
                      label: '10-Digit Mobile Number *',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 10),

                    // Pincode & District Row
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: pinCtrl,
                            label: 'Pincode *',
                            icon: Icons.pin_drop_outlined,
                            keyboardType: TextInputType.number,
                            isDark: isDark,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildTextField(
                            controller: districtCtrl,
                            label: 'City / District *',
                            icon: Icons.location_city_rounded,
                            isDark: isDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Gat No / House No
                    _buildTextField(
                      controller: gatCtrl,
                      label: 'Farm Gat No. / House No. / Building *',
                      icon: Icons.home_work_outlined,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 10),

                    // Village / Area
                    _buildTextField(
                      controller: villageCtrl,
                      label: 'Village / Area Name *',
                      icon: Icons.map_outlined,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 10),

                    // Landmark
                    _buildTextField(
                      controller: landmarkCtrl,
                      label: 'Landmark (e.g. Near Milk Dairy / Temple)',
                      icon: Icons.flag_outlined,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 20),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          if (nameCtrl.text.trim().isEmpty ||
                              phoneCtrl.text.trim().isEmpty ||
                              gatCtrl.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please fill all mandatory address fields'),
                                backgroundColor: Brand.danger,
                              ),
                            );
                            return;
                          }
                          setState(() {
                            _recipientName = nameCtrl.text.trim();
                            _recipientPhone = phoneCtrl.text.trim();
                            _farmGatNo = gatCtrl.text.trim();
                            _village = villageCtrl.text.trim();
                            _district = districtCtrl.text.trim();
                            _pincode = pinCtrl.text.trim();
                            _landmark = landmarkCtrl.text.trim();
                            _addressType = selectedType;
                          });
                          Navigator.pop(sheetCtx);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Brand.forest,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Save & Deliver Here',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                      ),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isDark,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: isDark ? Brand.darkText : Brand.ink,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          fontSize: 13,
          color: isDark ? Brand.darkMuted : Brand.muted,
        ),
        prefixIcon: Icon(icon, size: 20, color: isDark ? Brand.darkMuted : Brand.muted),
        filled: true,
        fillColor: isDark ? Brand.darkCard : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Brand.green, width: 1.5),
        ),
      ),
    );
  }

  void _onConfirmOrderPressed() {
    final orderId = 'MED-ORD-${DateTime.now().millisecondsSinceEpoch % 100000}';
    final newRecord = MedicinePurchaseRecord(
      id: orderId,
      storeId: widget.store.id,
      storeName: widget.store.name,
      storePhone: widget.store.phone,
      items: [
        MedicineOrderItem(
          medicineId: widget.medicine.id,
          medicineName: widget.medicine.name,
          quantity: _quantity,
          unitPrice: _unitPrice,
        ),
      ],
      totalAmount: _totalPayable,
      deliveryMode: _deliveryMode,
      farmerName: _recipientName,
      farmerPhone: _recipientPhone,
      deliveryAddress: _deliveryMode == 'Farm Delivery'
          ? _fullAddressString
          : '${widget.store.name} Counter Pickup',
      date: DateTime.now(),
      status: 'Preparing Package',
      prescriptionAttached: _prescriptionAttached,
      paymentMethod: _selectedPaymentMethod == 'UPI'
          ? 'UPI ($_selectedUpiApp)'
          : _selectedPaymentMethod == 'COD'
              ? 'Cash on Delivery (COD)'
              : _selectedPaymentMethod == 'CARD'
                  ? 'Debit / Credit Card'
                  : 'Net Banking',
    );

    MarketplaceService.instance.addMedicinePurchase(newRecord);
    widget.onOrderPlaced(newRecord);

    setState(() {
      _orderPlacedSuccess = true;
      _placedRecord = newRecord;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);

    if (_orderPlacedSuccess && _placedRecord != null) {
      return _buildFlipkartOrderSuccessView(isDark, _placedRecord!);
    }

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? Colors.white : Brand.forest,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLanguage.tr(en: 'Order Checkout', mr: 'ऑर्डर चेकआउट'),
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            // 1. Flipkart-style Stepper Header
            _buildStepperHeader(isDark),
            const SizedBox(height: 16),

            // 2. Delivery Address Card
            _buildAddressCard(isDark),
            const SizedBox(height: 16),

            // 3. Product Details Card
            _buildProductCard(isDark),
            const SizedBox(height: 16),

            // 4. Flipkart-style Price Details Card
            _buildPriceDetailsCard(isDark),
            const SizedBox(height: 16),

            // 5. Payment Options Selection Card
            _buildPaymentOptionsCard(isDark),
            const SizedBox(height: 16),

            // 6. Security & Trust Badge
            _buildTrustBadge(isDark),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomCheckoutBar(isDark),
    );
  }

  /// Flipkart-style Stepper: Address -> Order Summary -> Payment
  Widget _buildStepperHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Row(
        children: [
          _buildStepItem('1', 'Address', true, isDark),
          _buildStepDivider(isDark),
          _buildStepItem('2', 'Summary', true, isDark),
          _buildStepDivider(isDark),
          _buildStepItem('3', 'Payment', true, isDark),
        ],
      ),
    );
  }

  Widget _buildStepItem(String number, String title, bool active, bool isDark) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: active ? Brand.forest : (isDark ? Brand.darkBorder : Colors.grey.shade300),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            fontWeight: active ? FontWeight.w800 : FontWeight.w500,
            color: active
                ? (isDark ? Colors.white : Brand.forest)
                : (isDark ? Brand.darkMuted : Brand.muted),
          ),
        ),
      ],
    );
  }

  Widget _buildStepDivider(bool isDark) {
    return Expanded(
      child: Container(
        height: 1.5,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        color: isDark ? Brand.darkBorder : Brand.border,
      ),
    );
  }

  /// Flipkart-style Delivery Address Card
  Widget _buildAddressCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.location_on_rounded, color: Brand.green, size: 20),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        AppLanguage.tr(en: 'Deliver To:', mr: 'येथे वितरित करा:'),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _openEditAddressSheet,
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: Brand.forest,
                  side: const BorderSide(color: Brand.green, width: 1.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                ),
                child: Text(
                  AppLanguage.tr(en: 'Change Address', mr: 'पत्ता बदला'),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                _recipientName,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : Brand.ink,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkPale : Brand.pale,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  _addressType.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _deliveryMode == 'Farm Delivery'
                ? _fullAddressString
                : '${widget.store.name} Counter Pickup (${widget.store.address})',
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: isDark ? Brand.darkMuted : Brand.ink.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Mobile: $_recipientPhone',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : Brand.ink,
            ),
          ),
        ],
      ),
    );
  }

  /// Flipkart-style Product Details Card
  Widget _buildProductCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Store banner
          Row(
            children: [
              const Icon(Icons.storefront_rounded, color: Brand.green, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Verified Pharmacy: ${widget.store.name}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                  ),
                ),
              ),
              Text(
                widget.store.distance,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
              ),
            ],
          ),
          const Divider(height: 18),

          // Medicine Info Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 60,
                height: 60,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkPale : Brand.pale,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  widget.medicine.icon,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                  size: 32,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.medicine.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : Brand.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.medicine.manufacturer} • ${widget.medicine.packaging}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Brand.darkMuted : Brand.muted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Text(
                          '₹$_unitPrice',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                          ),
                        ),
                        Text(
                          '₹${_unitPrice + 40}',
                          style: TextStyle(
                            fontSize: 12,
                            decoration: TextDecoration.lineThrough,
                            color: isDark ? Brand.darkMuted : Brand.muted,
                          ),
                        ),
                        const Text(
                          'Special Farmer Rate',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Brand.green,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Quantity Stepper & Delivery Mode Toggle using Wrap for responsive flexibility
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Qty: ',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : Brand.ink,
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkBg : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          onTap: _quantity > 1 ? () => setState(() => _quantity--) : null,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            child: Icon(Icons.remove, size: 16),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            '$_quantity',
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                          ),
                        ),
                        InkWell(
                          onTap: () => setState(() => _quantity++),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            child: Icon(Icons.add, size: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              ChoiceChip(
                label: const Text('Pickup (Free)'),
                selected: _deliveryMode == 'Counter Pickup',
                onSelected: (v) {
                  if (v) setState(() => _deliveryMode = 'Counter Pickup');
                },
                selectedColor: isDark ? Brand.darkPale : Brand.pale,
                backgroundColor: isDark ? Brand.darkBg : const Color(0xFFF8FAFC),
                labelStyle: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _deliveryMode == 'Counter Pickup'
                      ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                      : (isDark ? Brand.darkMuted : Brand.muted),
                ),
              ),
              ChoiceChip(
                label: const Text('Delivery (+₹40)'),
                selected: _deliveryMode == 'Farm Delivery',
                onSelected: (v) {
                  if (v) setState(() => _deliveryMode = 'Farm Delivery');
                },
                selectedColor: isDark ? Brand.darkPale : Brand.pale,
                backgroundColor: isDark ? Brand.darkBg : const Color(0xFFF8FAFC),
                labelStyle: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _deliveryMode == 'Farm Delivery'
                      ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                      : (isDark ? Brand.darkMuted : Brand.muted),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),
          // Delivery Speed Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E3A2F) : const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.bolt_rounded, color: Brand.green, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _deliveryMode == 'Farm Delivery'
                        ? 'Guaranteed Delivery: Tomorrow by 2:00 PM'
                        : 'Counter Pickup: Ready in 30 mins at Medical Store',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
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

  /// Flipkart-style Price Details Breakdown
  Widget _buildPriceDetailsCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLanguage.tr(en: 'PRICE DETAILS', mr: 'किंमत तपशील'),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
              color: isDark ? Brand.darkMuted : Brand.muted,
            ),
          ),
          const Divider(height: 20),
          _buildPriceRow('Price ($_quantity item${_quantity > 1 ? 's' : ''})', '₹$_itemsTotal', isDark),
          _buildPriceRow('Discount', '-₹$_discountSavings', isDark, isDiscount: true),
          _buildPriceRow(
            'Delivery Charges',
            _deliveryFee == 0 ? 'FREE' : '₹$_deliveryFee',
            isDark,
            isFree: _deliveryFee == 0,
          ),
          _buildPriceRow('Pharmacy Packaging Fee', 'FREE', isDark, isFree: true),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Total Payable Amount',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : Brand.ink,
                  ),
                ),
              ),
              Text(
                '₹$_totalPayable',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F3924) : const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.savings_outlined, color: Brand.green, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'You will save ₹$_discountSavings on this order',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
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

  Widget _buildPriceRow(String label, String value, bool isDark,
      {bool isDiscount = false, bool isFree = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Brand.darkText : Brand.ink,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: (isDiscount || isFree) ? FontWeight.w800 : FontWeight.w600,
              color: (isDiscount || isFree)
                  ? Brand.green
                  : (isDark ? Colors.white : Brand.ink),
            ),
          ),
        ],
      ),
    );
  }

  /// Flipkart-style Payment Options Card
  Widget _buildPaymentOptionsCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.payment_rounded, color: Brand.green, size: 20),
              const SizedBox(width: 8),
              Text(
                AppLanguage.tr(en: 'Payment Options', mr: 'पेमेंट पर्याय'),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Option 1: UPI
          _buildPaymentTile(
            key: 'payment_upi',
            id: 'UPI',
            title: 'UPI (Google Pay, PhonePe, Paytm, BHIM)',
            subtitle: 'Pay instantly via UPI app or QR code',
            icon: Icons.account_balance_wallet_outlined,
            isDark: isDark,
          ),
          if (_selectedPaymentMethod == 'UPI') ...[
            Padding(
              padding: const EdgeInsets.only(left: 44, top: 6, bottom: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: ['Google Pay', 'PhonePe', 'Paytm'].map((app) {
                  final isSel = _selectedUpiApp == app;
                  return ChoiceChip(
                    label: Text(app),
                    selected: isSel,
                    onSelected: (val) {
                      if (val) setState(() => _selectedUpiApp = app);
                    },
                    selectedColor: isDark ? Brand.darkPale : Brand.pale,
                    backgroundColor: isDark ? Brand.darkBg : const Color(0xFFF1F5F9),
                    labelStyle: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isSel
                          ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                          : (isDark ? Brand.darkMuted : Brand.muted),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
          const Divider(height: 14),

          // Option 2: Cash on Delivery
          _buildPaymentTile(
            key: 'payment_cod',
            id: 'COD',
            title: 'Cash on Delivery (Pay at Farm / Counter)',
            subtitle: 'Pay via cash or UPI QR at time of delivery',
            icon: Icons.local_atm_outlined,
            isDark: isDark,
          ),
          const Divider(height: 14),

          // Option 3: Cards
          _buildPaymentTile(
            key: 'payment_card',
            id: 'CARD',
            title: 'Credit / Debit / ATM Card',
            subtitle: 'Visa, MasterCard, RuPay accepted',
            icon: Icons.credit_card_outlined,
            isDark: isDark,
          ),
          const Divider(height: 14),

          // Option 4: Net Banking
          _buildPaymentTile(
            key: 'payment_netbanking',
            id: 'NETBANKING',
            title: 'Net Banking',
            subtitle: 'SBI, HDFC, ICICI, Bank of Maharashtra & 50+ Banks',
            icon: Icons.account_balance_outlined,
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentTile({
    required String key,
    required String id,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isDark,
  }) {
    final isSelected = _selectedPaymentMethod == id;
    return InkWell(
      key: Key(key),
      onTap: () => setState(() => _selectedPaymentMethod = id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Brand.green : (isDark ? Brand.darkBorder : Colors.grey.shade400),
                  width: isSelected ? 6 : 2,
                ),
              ),
            ),
            Icon(icon, size: 22, color: isSelected ? Brand.green : (isDark ? Brand.darkMuted : Brand.muted)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isDark ? Colors.white : Brand.ink,
                    ),
                  ),
                  Text(
                    subtitle,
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
    );
  }

  /// Security Trust Badge
  Widget _buildTrustBadge(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.verified_user_rounded, color: Brand.green, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              '100% Safe and Secure Payments • PashuArogya Trust',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: isDark ? Brand.darkMuted : Brand.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Persistent Bottom Checkout Bar
  Widget _buildBottomCheckoutBar(bool isDark) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        border: Border(top: BorderSide(color: isDark ? Brand.darkBorder : Brand.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '₹$_totalPayable',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '₹${_totalPayable + _discountSavings}',
                        style: TextStyle(
                          fontSize: 12,
                          decoration: TextDecoration.lineThrough,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                    ),
                  ],
                ),
                const Text(
                  'View Price Details',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Brand.green,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            key: const Key('place_order_confirm_button'),
            onPressed: _onConfirmOrderPressed,
            icon: const Icon(Icons.check_circle_rounded, size: 18),
            label: Text(
              _selectedPaymentMethod == 'COD'
                  ? 'Confirm Order'
                  : 'Pay & Place Order',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? const Color(0xFF15803D) : Brand.forest,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
              textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }

  /// Flipkart-style Order Success Screen
  Widget _buildFlipkartOrderSuccessView(bool isDark, MedicinePurchaseRecord record) {
    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 20),
            // Success animation/icon
            Center(
              child: Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                  color: Brand.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 46,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: Text(
                AppLanguage.tr(en: 'Order Placed Successfully!', mr: 'ऑर्डर यशस्वीरित्या दिली गेली!'),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                'Order ID: ${record.id}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Order Tracking Stepper (Flipkart Style)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.local_shipping_outlined, color: Brand.green, size: 20),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Delivery Tracking Timeline',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  _buildTrackingStep('Order Confirmed', 'Pharmacist has received your order', true, isDark),
                  _buildTrackingStep('Pharmacist Batch Check', 'Checking expiry date and batch code', true, isDark),
                  _buildTrackingStep(
                    _deliveryMode == 'Farm Delivery' ? 'Out for Delivery' : 'Ready for Counter Pickup',
                    _deliveryMode == 'Farm Delivery'
                        ? 'Delivery agent dispatched to your farm'
                        : 'Available at medical store counter',
                    false,
                    isDark,
                  ),
                  _buildTrackingStep('Delivered', 'Expected by Tomorrow 2:00 PM', false, isDark, isLast: true),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Order & Delivery Details Summary Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order Summary',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : Brand.forest,
                    ),
                  ),
                  const Divider(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${widget.medicine.name} (x$_quantity)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : Brand.ink,
                          ),
                        ),
                      ),
                      Text(
                        '₹${record.totalAmount}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Delivery Mode: ${record.deliveryMode}',
                    style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Payment Mode: ${record.paymentMethod}',
                    style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Delivering to: ${record.farmerName} • ${record.farmerPhone}',
                    style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Address: ${record.deliveryAddress}',
                    style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                key: const Key('done_checkout_button'),
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Back to Medical Store'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Brand.forest,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackingStep(String title, String subtitle, bool isCompleted, bool isDark, {bool isLast = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: isCompleted ? Brand.green : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCompleted ? Brand.green : (isDark ? Brand.darkBorder : Colors.grey.shade400),
                  width: 2,
                ),
              ),
              child: isCompleted
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 30,
                color: isCompleted ? Brand.green : (isDark ? Brand.darkBorder : Colors.grey.shade300),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: isCompleted ? (isDark ? Colors.white : Brand.forest) : (isDark ? Brand.darkMuted : Brand.muted),
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }
}
