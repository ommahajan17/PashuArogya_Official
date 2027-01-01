import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_identity_repository.dart';
import '../../Services/backend_livestock_repository.dart';
import '../../Services/backend_pharmacy_repository.dart';

class PharmacyMarketplaceScreen extends StatefulWidget {
  const PharmacyMarketplaceScreen({
    this.onBack,
    this.initialTabIndex = 0,
    super.key,
  });

  final VoidCallback? onBack;
  final int initialTabIndex; // 0 = Medical Stores & Medicines, 1 = Manure Marketplace

  @override
  State<PharmacyMarketplaceScreen> createState() =>
      _PharmacyMarketplaceScreenState();
}

class _PharmacyMarketplaceScreenState extends State<PharmacyMarketplaceScreen> {
  final _pharmacyRepo = BackendPharmacyRepository();
  final _livestockRepo = BackendLivestockRepository();
  final _identityRepo = BackendIdentityRepository();

  final _pharmacySearchCtrl = TextEditingController();
  final _manureSearchCtrl = TextEditingController();

  late int _tabIndex = widget.initialTabIndex.clamp(0, 1);

  bool _loadingPharmacy = true;
  String? _pharmacyError;
  List<Map<String, Object?>> _pharmacies = const [];
  List<Map<String, Object?>> _medicines = const [];
  double? _lat;
  double? _lng;
  String? _locationNotice;

  bool _loadingManure = true;
  String? _manureError;
  List<Map<String, Object?>> _manureListings = const [];
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    _loadPharmacyData();
    _loadManureListings();
  }

  @override
  void dispose() {
    _pharmacySearchCtrl.dispose();
    _manureSearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentUser() async {
    try {
      final me = await _identityRepo.getCurrentUser();
      if (!mounted) return;
      setState(() => _currentUserId = me['id']?.toString());
    } catch (_) {}
  }

  Future<void> _resolveLocation() async {
    if (_lat != null && _lng != null) return;
    try {
      final profile = await _identityRepo.getCurrentProfile();
      final plat = _toDouble(profile?['latitude']);
      final plng = _toDouble(profile?['longitude']);
      if (plat != null && plng != null) {
        _lat = plat;
        _lng = plng;
        _locationNotice = null;
        return;
      }
    } catch (_) {}

    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.whileInUse ||
          perm == LocationPermission.always) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 6),
          ),
        );
        _lat = pos.latitude;
        _lng = pos.longitude;
        _locationNotice = null;
        return;
      }
    } catch (_) {}

    _locationNotice =
        'Enable location or save your farm coordinates to find nearby pharmacies.';
  }

  Future<void> _loadPharmacyData({String? query}) async {
    if (mounted) {
      setState(() {
        _loadingPharmacy = true;
        _pharmacyError = null;
      });
    }
    try {
      final search = query?.trim() ?? _pharmacySearchCtrl.text.trim();
      final medsFuture = _pharmacyRepo.listMedicines(
        search: search.isEmpty ? null : search,
      );
      await _resolveLocation();
      final pharmaciesFuture = (_lat != null && _lng != null)
          ? _pharmacyRepo.findNearbyPharmacies(
              medicine: search.isEmpty ? null : search,
              latitude: _lat!,
              longitude: _lng!,
            )
          : Future.value(const <Map<String, Object?>>[]);
      final results = await Future.wait([medsFuture, pharmaciesFuture]);
      if (!mounted) return;
      setState(() {
        _medicines = results[0];
        _pharmacies = results[1];
        _loadingPharmacy = false;
      });
    } on BackendApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _pharmacyError = error.message;
        _loadingPharmacy = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pharmacyError = 'Could not load pharmacy data. Please retry.';
        _loadingPharmacy = false;
      });
    }
  }

  Future<void> _loadManureListings({String? query}) async {
    if (mounted) {
      setState(() {
        _loadingManure = true;
        _manureError = null;
      });
    }
    try {
      final search = query?.trim() ?? _manureSearchCtrl.text.trim();
      final rows = await _livestockRepo.listManureListings(
        search: search.isEmpty ? null : search,
      );
      if (!mounted) return;
      setState(() {
        _manureListings = rows;
        _loadingManure = false;
      });
    } on BackendApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _manureError = error.message;
        _loadingManure = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _manureError = 'Could not load manure listings. Please retry.';
        _loadingManure = false;
      });
    }
  }

  Future<void> _dialPhone(String phone, String label) async {
    final cleaned = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleaned.length < 7) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No valid phone number available for $label.')),
      );
      return;
    }
    final uri = Uri(scheme: 'tel', path: cleaned);
    try {
      await launchUrl(uri);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open dialer. Dial $phone directly.')),
      );
    }
  }

  Future<void> _openCreateManureSheet() async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    String unit = 'TROLLEY';
    bool saving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) {
          final isDark = Brand.isDark(modalCtx);
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              18,
              20,
              MediaQuery.of(modalCtx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'List Manure for Sale',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : Brand.forest,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Title *',
                      hintText: 'e.g. Aged Gir Cow Farmyard Manure',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'Moisture level, age, pickup notes',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: qtyCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Quantity *',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: unit,
                          decoration: const InputDecoration(labelText: 'Unit'),
                          items: const [
                            DropdownMenuItem(value: 'TROLLEY', child: Text('Trolley')),
                            DropdownMenuItem(value: 'TON', child: Text('Ton')),
                            DropdownMenuItem(value: 'KG', child: Text('Kg')),
                            DropdownMenuItem(value: 'BAG_50KG', child: Text('50 kg Bag')),
                            DropdownMenuItem(value: 'LITRE', child: Text('Litre')),
                          ],
                          onChanged: (v) {
                            if (v != null) setModalState(() => unit = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Price per unit (INR)',
                      hintText: 'Optional',
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: saving
                        ? null
                        : () async {
                            final title = titleCtrl.text.trim();
                            final qty = double.tryParse(qtyCtrl.text.trim());
                            final priceText = priceCtrl.text.trim();
                            final price = priceText.isEmpty
                                ? null
                                : double.tryParse(priceText);
                            if (title.isEmpty || qty == null || qty <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Enter a title and a valid positive quantity.',
                                  ),
                                ),
                              );
                              return;
                            }
                            if (priceText.isNotEmpty &&
                                (price == null || price < 0)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Enter a valid price.'),
                                ),
                              );
                              return;
                            }
                            setModalState(() => saving = true);
                            try {
                              await _resolveLocation();
                              await _livestockRepo.createManureListing(
                                title: title,
                                description: descCtrl.text.trim().isEmpty
                                    ? null
                                    : descCtrl.text.trim(),
                                quantity: qty,
                                unit: unit,
                                price: price,
                                latitude: _lat,
                                longitude: _lng,
                              );
                              if (!modalCtx.mounted) return;
                              Navigator.pop(modalCtx);
                              await _loadManureListings();
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Manure listing published.'),
                                  backgroundColor: Brand.forest,
                                ),
                              );
                            } on BackendApiException catch (error) {
                              setModalState(() => saving = false);
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(error.message)),
                              );
                            } catch (_) {
                              setModalState(() => saving = false);
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Could not publish listing.'),
                                ),
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Brand.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: saving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Publish Listing',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    titleCtrl.dispose();
    descCtrl.dispose();
    qtyCtrl.dispose();
    priceCtrl.dispose();
  }

  Future<void> _updateListingStatus(String listingId, String status) async {
    try {
      await _livestockRepo.updateManureListingStatus(
        listingId: listingId,
        status: status,
      );
      await _loadManureListings();
    } on BackendApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final titleColor = isDark ? Colors.white : Brand.forest;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        titleSpacing: widget.onBack != null || Navigator.canPop(context) ? 0 : 16,
        leading: widget.onBack != null || Navigator.canPop(context)
            ? IconButton(
                icon: Icon(Icons.arrow_back_rounded, color: titleColor),
                onPressed: () {
                  if (widget.onBack != null) {
                    widget.onBack!();
                  } else {
                    Navigator.maybePop(context);
                  }
                },
              )
            : null,
        title: Text(
          _tabIndex == 0 ? 'Pharmacy & Medicines' : 'Manure Marketplace',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 19,
            color: titleColor,
          ),
        ),
      ),
      floatingActionButton: _tabIndex == 1
          ? FloatingActionButton.extended(
              onPressed: _openCreateManureSheet,
              backgroundColor: Brand.green,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Sell Manure'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkSurface : const Color(0xFFF1F5F2),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? Brand.darkBorder : Brand.border,
                ),
              ),
              child: Row(
                children: [
                  _tabChip(0, 'Pharmacies', Icons.local_pharmacy_rounded, isDark),
                  _tabChip(1, 'Manure Market', Icons.eco_rounded, isDark),
                ],
              ),
            ),
          ),
          Expanded(
            child: _tabIndex == 0
                ? _buildPharmacyTab(isDark)
                : _buildManureTab(isDark),
          ),
        ],
      ),
    );
  }

  Widget _tabChip(int idx, String label, IconData icon, bool isDark) {
    final selected = _tabIndex == idx;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tabIndex = idx),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? Brand.green : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected
                    ? Colors.white
                    : (isDark ? Brand.darkMuted : Brand.muted),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: selected
                      ? Colors.white
                      : (isDark ? Brand.darkMuted : Brand.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPharmacyTab(bool isDark) {
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;

    return RefreshIndicator(
      onRefresh: () => _loadPharmacyData(),
      color: Brand.green,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          TextField(
            controller: _pharmacySearchCtrl,
            textInputAction: TextInputAction.search,
            onSubmitted: (q) => _loadPharmacyData(query: q),
            decoration: InputDecoration(
              hintText: 'Search medicine name...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: IconButton(
                icon: const Icon(Icons.arrow_forward_rounded),
                onPressed: () => _loadPharmacyData(),
              ),
              filled: true,
              fillColor: isDark ? Brand.darkCard : Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: isDark ? Brand.darkBorder : Brand.border,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_locationNotice != null)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFD97706).withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                _locationNotice!,
                style: TextStyle(fontSize: 12, color: titleColor),
              ),
            ),
          if (_loadingPharmacy)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: CircularProgressIndicator(color: Brand.green)),
            )
          else if (_pharmacyError != null)
            _errorCard(_pharmacyError!, () => _loadPharmacyData(), isDark)
          else ...[
            Text(
              'Nearby Verified Pharmacies (${_pharmacies.length})',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w900,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 8),
            if (_pharmacies.isEmpty)
              _emptyCard(
                'No nearby verified pharmacies found',
                'Pharmacies appear once verified by an administrator within 25 km.',
                isDark,
              )
            else
              ..._pharmacies.map((p) => _pharmacyCard(p, isDark, titleColor, muted)),
            const SizedBox(height: 18),
            Text(
              'Medicine Catalog (${_medicines.length})',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w900,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 8),
            if (_medicines.isEmpty)
              _emptyCard(
                'No medicines listed',
                'Medicine entries appear here once synced to the server catalog.',
                isDark,
              )
            else
              ..._medicines.map((m) => _medicineCard(m, isDark, titleColor, muted)),
            const SizedBox(height: 12),
            Text(
              'Call a verified pharmacy directly to confirm stock and pickup. Online payments are not yet enabled.',
              style: TextStyle(fontSize: 11.5, color: muted, fontStyle: FontStyle.italic),
            ),
          ],
        ],
      ),
    );
  }

  Widget _pharmacyCard(
    Map<String, Object?> p,
    bool isDark,
    Color titleColor,
    Color muted,
  ) {
    final name = p['name']?.toString() ?? 'Pharmacy';
    final address = p['address']?.toString() ?? '';
    final phone = p['phone']?.toString() ?? '';
    final distM = _toDouble(p['distance_meters']);
    final distLabel = distM == null
        ? null
        : '${(distM / 1000).toStringAsFixed(1)} km away';
    final emergency = p['emergency_available'] == true;
    final stock = p['quantity'];
    final unitPrice = p['unit_price'];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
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
              Expanded(
                child: Text(
                  name,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                    color: titleColor,
                  ),
                ),
              ),
              if (emergency)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: Brand.danger.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    '24x7',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: Brand.danger,
                    ),
                  ),
                ),
            ],
          ),
          if (address.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(address, style: TextStyle(fontSize: 12, color: muted)),
          ],
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            children: [
              if (distLabel != null)
                Text(
                  distLabel,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: Brand.green,
                  ),
                ),
              if (stock != null)
                Text('Stock: $stock', style: TextStyle(fontSize: 11.5, color: muted)),
              if (unitPrice != null)
                Text('₹$unitPrice', style: TextStyle(fontSize: 11.5, color: muted)),
            ],
          ),
          if (phone.isNotEmpty) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _dialPhone(phone, name),
              icon: const Icon(Icons.call_rounded, size: 16),
              label: Text('Call $phone'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Brand.green,
                side: const BorderSide(color: Brand.green),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _medicineCard(
    Map<String, Object?> m,
    bool isDark,
    Color titleColor,
    Color muted,
  ) {
    final name = m['name']?.toString() ?? 'Medicine';
    final category = m['category']?.toString() ?? '';
    final generic = m['generic_name']?.toString() ?? '';
    final rxRequired = m['prescription_required'] == true;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkPale : Brand.pale,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.medication_rounded,
              color: isDark ? const Color(0xFF86EFAC) : Brand.green,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: titleColor,
                  ),
                ),
                if (generic.isNotEmpty || category.isNotEmpty)
                  Text(
                    [generic, category].where((s) => s.isNotEmpty).join(' • '),
                    style: TextStyle(fontSize: 11.5, color: muted),
                  ),
              ],
            ),
          ),
          if (rxRequired)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFD97706).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'Rx',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFD97706),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildManureTab(bool isDark) {
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;

    return RefreshIndicator(
      onRefresh: () => _loadManureListings(),
      color: Brand.green,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
        children: [
          TextField(
            controller: _manureSearchCtrl,
            textInputAction: TextInputAction.search,
            onSubmitted: (q) => _loadManureListings(query: q),
            decoration: InputDecoration(
              hintText: 'Search compost, cow dung, slurry...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: IconButton(
                icon: const Icon(Icons.arrow_forward_rounded),
                onPressed: () => _loadManureListings(),
              ),
              filled: true,
              fillColor: isDark ? Brand.darkCard : Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: isDark ? Brand.darkBorder : Brand.border,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_loadingManure)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: CircularProgressIndicator(color: Brand.green)),
            )
          else if (_manureError != null)
            _errorCard(_manureError!, () => _loadManureListings(), isDark)
          else if (_manureListings.isEmpty)
            _emptyCard(
              'No manure listings available',
              'Tap "Sell Manure" to publish your first listing.',
              isDark,
            )
          else
            ..._manureListings.map(
              (item) => _manureCard(item, isDark, titleColor, muted),
            ),
        ],
      ),
    );
  }

  Widget _manureCard(
    Map<String, Object?> item,
    bool isDark,
    Color titleColor,
    Color muted,
  ) {
    final id = item['id']?.toString() ?? '';
    final title = item['title']?.toString() ?? 'Manure Listing';
    final description = item['description']?.toString() ?? '';
    final qty = item['quantity']?.toString() ?? '';
    final unit = item['unit']?.toString() ?? '';
    final price = item['price'];
    final status = (item['status']?.toString() ?? 'ACTIVE').toUpperCase();
    final sellerId = item['seller_user_id']?.toString();
    final sellerName = item['seller_name']?.toString() ?? 'Verified Seller';
    final sellerPhone = item['seller_mobile']?.toString() ?? '';
    final sellerVillage = item['seller_village']?.toString() ?? '';
    final sellerDistrict = item['seller_district']?.toString() ?? '';
    final loc = [sellerVillage, sellerDistrict].where((s) => s.isNotEmpty).join(', ');
    final isMine = _currentUserId != null && sellerId == _currentUserId;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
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
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                    color: titleColor,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: Brand.green.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: Brand.green,
                  ),
                ),
              ),
            ],
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(description, style: TextStyle(fontSize: 12.5, color: muted)),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                'Qty: $qty $unit',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              if (price != null)
                Text(
                  '₹$price / $unit',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: Brand.green,
                  ),
                ),
              Text(
                loc.isEmpty ? sellerName : '$sellerName • $loc',
                style: TextStyle(fontSize: 11.5, color: muted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (!isMine && sellerPhone.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () => _dialPhone(sellerPhone, sellerName),
                  icon: const Icon(Icons.call_rounded, size: 16),
                  label: const Text('Call Seller'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Brand.green,
                    side: const BorderSide(color: Brand.green),
                  ),
                ),
              if (isMine && status == 'ACTIVE') ...[
                OutlinedButton(
                  onPressed: () => _updateListingStatus(id, 'SOLD'),
                  child: const Text('Mark Sold'),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => _updateListingStatus(id, 'CANCELLED'),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Brand.danger),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _emptyCard(String title, String subtitle, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.storefront_outlined,
            size: 38,
            color: isDark ? Brand.darkMuted : Brand.muted,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Brand.darkMuted : Brand.muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorCard(String message, VoidCallback onRetry, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded, color: Brand.danger, size: 32),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Brand.green,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  static double? _toDouble(Object? value) {
    if (value is num) return value.toDouble();
    return value == null ? null : double.tryParse(value.toString());
  }
}
