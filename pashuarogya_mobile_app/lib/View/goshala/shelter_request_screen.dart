import 'package:material_ui/material_ui.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/goshala/goshala_model.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_goshala_repository.dart';
import 'goshala_widgets.dart';

class ShelterRequestScreen extends StatefulWidget {
  const ShelterRequestScreen({
    required this.goshala,
    this.initialAnimal,
    super.key,
  });

  final Goshala goshala;
  final Animal? initialAnimal;

  @override
  State<ShelterRequestScreen> createState() => _ShelterRequestScreenState();
}

class _ShelterRequestScreenState extends State<ShelterRequestScreen> {
  int _currentStep = 1;

  // Step 1 State
  late Animal _selectedAnimal;
  int _selectedReasonIndex = 0;

  final List<Map<String, dynamic>> _reasons = [
    {
      'title': 'Owner unable to care',
      'subtitle': 'Financial or personal constraints',
      'icon': Icons.cottage_rounded,
      'color': const Color(0xFF16A34A),
    },
    {
      'title': 'Medical recovery',
      'subtitle': 'Under treatment animals',
      'icon': Icons.favorite_rounded,
      'color': const Color(0xFFE11D48),
    },
    {
      'title': 'Rescue / stray animal',
      'subtitle': 'Community abandoned cattle',
      'icon': Icons.pets_rounded,
      'color': const Color(0xFFD97706),
    },
    {
      'title': 'Temporary shelter',
      'subtitle': 'During emergency or travel',
      'icon': Icons.access_time_filled_rounded,
      'color': const Color(0xFF2563EB),
    },
  ];

  // Step 2 State: Animal Health & Care / Requirements
  int _selectedHealthConditionIndex = 0;
  int _selectedDurationIndex = 0;
  int _selectedTransportIndex = 0;
  bool _isVaccinated = true;

  final List<Map<String, dynamic>> _healthConditions = [
    {
      'title': 'Healthy / Normal',
      'marathi': 'निरोगी',
      'subtitle': 'Fit with no critical medical symptoms',
      'icon': Icons.health_and_safety_rounded,
      'color': Brand.green,
    },
    {
      'title': 'Injured / Accident',
      'marathi': 'जखमी / अपघात',
      'subtitle': 'Requires wound care or fracture aid',
      'icon': Icons.healing_rounded,
      'color': const Color(0xFFE11D48),
    },
    {
      'title': 'Sick / Under Treatment',
      'marathi': 'आजारी / औषधोपचार',
      'subtitle': 'Needs veterinary medicine and monitoring',
      'icon': Icons.medication_rounded,
      'color': const Color(0xFFD97706),
    },
    {
      'title': 'Aged / Special Care',
      'marathi': 'वृद्ध / विशेष काळजी',
      'subtitle': 'Elderly non-milking cattle requiring care',
      'icon': Icons.favorite_rounded,
      'color': const Color(0xFF7C3AED),
    },
  ];

  final List<Map<String, String>> _durations = [
    {
      'title': 'Permanent Shelter',
      'subtitle': 'Lifetime sanctuary & daily care',
    },
    {
      'title': 'Temporary Shelter',
      'subtitle': '1 to 3 months (migration/emergency)',
    },
    {
      'title': 'Medical Recovery',
      'subtitle': 'Sheltered until health stabilizes',
    },
  ];

  final List<Map<String, dynamic>> _transportOptions = [
    {
      'title': 'Self Transport',
      'subtitle': 'I will bring animal to Goshala',
      'icon': Icons.directions_car_rounded,
    },
    {
      'title': 'Need Pickup / Ambulance',
      'subtitle': 'Request Goshala vehicle support',
      'icon': Icons.local_shipping_rounded,
    },
  ];

  // Step 3 State: Request Details (Location, Notes, Photos, Confirmation)
  String _currentLocation = 'Pune, Maharashtra';
  final TextEditingController _notesController = TextEditingController();
  final List<String> _attachedPhotos = [
    'https://images.unsplash.com/photo-1546445317-29f4545e9d53?auto=format&fit=crop&w=300&q=80',
    'https://images.unsplash.com/photo-1570042225831-d98fa7577f1e?auto=format&fit=crop&w=300&q=80',
  ];
  bool _confirmed = false;

  @override
  void initState() {
    super.initState();
    final registered = AnimalsController().animals;
    if (widget.initialAnimal != null) {
      _selectedAnimal = widget.initialAnimal!;
    } else if (registered.isNotEmpty) {
      _selectedAnimal = registered.first;
    } else {
      _selectedAnimal = Animal(
        id: 'PA-001',
        name: 'Gauri',
        species: 'Cow',
        breed: 'Gir Cow',
        age: '3 years',
        tagNumber: 'MH-12-84920',
        status: 'Healthy',
        dailyMilk: 10.0,
        lactationStage: 'Milking',
      );
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _openAnimalSelectionSheet() {
    final isDark = Brand.isDark(context);
    final animals = AnimalsController().animals.isNotEmpty
        ? AnimalsController().animals
        : [
            _selectedAnimal,
            Animal(
              id: 'PA-002',
              name: 'Lakshmi',
              species: 'Cow',
              breed: 'Sahiwal',
              age: '4 years',
              tagNumber: 'MH-12-84921',
              status: 'Under Treatment',
              dailyMilk: 8.0,
              lactationStage: 'Milking',
            ),
            Animal(
              id: 'PA-003',
              name: 'Shyam',
              species: 'Buffalo',
              breed: 'Murrah',
              age: '5 years',
              tagNumber: 'MH-12-11029',
              status: 'Healthy',
              dailyMilk: 0.0,
              lactationStage: 'Dry',
            ),
          ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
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
              'Select Animal for Shelter',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : Brand.forest,
              ),
            ),
            const SizedBox(height: 14),
            ...animals.map((an) {
              final isSelected = an.id == _selectedAnimal.id;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (isDark ? Brand.darkPale : Brand.pale)
                      : (isDark ? Brand.darkCard : Colors.white),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? (isDark ? const Color(0xFF4ADE80) : Brand.green)
                        : (isDark ? Brand.darkBorder : Brand.border),
                  ),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Brand.green.withValues(alpha: 0.15),
                    child: const Icon(Icons.pets_rounded, color: Brand.green),
                  ),
                  title: Text(
                    an.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : Brand.ink,
                    ),
                  ),
                  subtitle: Text(
                    '${an.species} • ${an.breed} • Tag: ${an.tagNumber}',
                    style: TextStyle(
                      color: isDark ? Brand.darkMuted : Brand.muted,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle_rounded, color: Brand.green)
                      : null,
                  onTap: () {
                    setState(() => _selectedAnimal = an);
                    Navigator.pop(ctx);
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _useCurrentLocation() {
    setState(() {
      _currentLocation = 'Shivaji Nagar, Pune, Maharashtra';
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('GPS Location updated: Shivaji Nagar, Pune'),
        backgroundColor: Brand.forest,
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _addPhoto() {
    setState(() {
      _attachedPhotos.add(
        'https://images.unsplash.com/photo-1500595046743-cd271d694d30?auto=format&fit=crop&w=300&q=80',
      );
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Animal photo added successfully!'),
        backgroundColor: Brand.forest,
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _removePhoto(int index) {
    setState(() {
      _attachedPhotos.removeAt(index);
    });
  }

  Future<void> _submitRequest() async {
    final isDark = Brand.isDark(context);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (!_confirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please confirm the information statement before submitting.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final backendAnimalId = _selectedAnimal.backendId;
    if (backendAnimalId == null || backendAnimalId.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a server-synced animal before submitting a shelter request.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final reasonTitle = _reasons[_selectedReasonIndex]['title'] as String;
    final notesText = _notesController.text.trim();
    final reasonPayload = [
      reasonTitle,
      if (_currentLocation.trim().isNotEmpty) 'Location: $_currentLocation',
      if (notesText.isNotEmpty) notesText,
    ].join(' | ');

    String requestId;
    try {
      final created = await BackendGoshalaRepository().requestIntake(
        animalId: backendAnimalId,
        goshalaProfileId: widget.goshala.id,
        reason: reasonPayload,
      );
      requestId = created['id']?.toString() ?? 'Submitted';
    } on BackendApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message), backgroundColor: Colors.redAccent),
      );
      return;
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not submit shelter request. Please try again.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? Brand.darkSurface : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Column(
          children: [
            const CircleAvatar(
              radius: 30,
              backgroundColor: Color(0xFFDCFCE7),
              child: Icon(Icons.check_circle_rounded, color: Brand.green, size: 40),
            ),
            const SizedBox(height: 12),
            Text(
              'Shelter Request Submitted!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : Brand.forest,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : Brand.cream,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Request ID:', style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted)),
                      Text(requestId, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: isDark ? Colors.white : Brand.forest)),
                    ],
                  ),
                  Divider(height: 14, color: isDark ? Brand.darkBorder : Brand.border),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Goshala:', style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted)),
                      Flexible(
                        child: Text(
                          widget.goshala.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Animal:', style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted)),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '${_selectedAnimal.name} (${_selectedAnimal.breed})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('RFID Ear Tag:', style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted)),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          _selectedAnimal.tagNumber ?? 'Not Assigned',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: isDark ? const Color(0xFF86EFAC) : Brand.green),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Health Condition:', style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted)),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          _healthConditions[_selectedHealthConditionIndex]['title'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              '• Digital Health Passport & RFID tag will be automatically shared with the shelter.',
              style: TextStyle(fontSize: 11.5, color: isDark ? Brand.darkMuted : Brand.muted, height: 1.4),
            ),
            const SizedBox(height: 4),
            Text(
              '• The goshala manager will review and contact you on your registered phone number.',
              style: TextStyle(fontSize: 11.5, color: isDark ? Brand.darkMuted : Brand.muted, height: 1.4),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx); // Close dialog
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop(); // Return to Goshala Details/Discovery
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Brand.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Done', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }

  String get _appBarTitle {
    switch (_currentStep) {
      case 1:
        return 'Shelter Request';
      case 2:
        return 'Animal Health & Care';
      case 3:
      default:
        return 'Request Details';
    }
  }

  Widget _buildBody(bool isDark) {
    switch (_currentStep) {
      case 1:
        return _buildStepOne(isDark);
      case 2:
        return _buildStepTwo(isDark);
      case 3:
      default:
        return _buildStepThree(isDark);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    return PopScope(
      canPop: _currentStep == 1,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _currentStep > 1) {
          setState(() => _currentStep--);
        }
      },
      child: Scaffold(
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: isDark ? Colors.white : Brand.forest),
            onPressed: () {
              if (_currentStep > 1) {
                setState(() => _currentStep--);
              } else {
                Navigator.pop(context);
              }
            },
          ),
          title: Text(
            _appBarTitle,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          backgroundColor: isDark ? Brand.darkBg : Brand.cream,
          elevation: 0,
        ),
        body: _buildBody(isDark),
      ),
    );
  }

  // SCREEN 3: Shelter Request (Step 1)
  Widget _buildStepOne(bool isDark) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      children: [
        // Stepper
        const StepperIndicator(currentStep: 1, totalSteps: 3),
        const SizedBox(height: 22),

        // Title & Description
        Text(
          'Request shelter for your animal',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Find a safe and caring shelter for temporary or long-term support.',
          style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
        ),
        const SizedBox(height: 20),

        // Select Animal Section
        Text(
          'Select Animal',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
        ),
        const SizedBox(height: 8),

        // Animal Card
        InkWell(
          onTap: _openAnimalSelectionSheet,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                const GoshalaThumbnail(
                  imageUrl: 'https://images.unsplash.com/photo-1546445317-29f4545e9d53?auto=format&fit=crop&w=200&q=80',
                  width: 54,
                  height: 54,
                  borderRadius: 12,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedAnimal.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_selectedAnimal.species} • ${_selectedAnimal.age} • Female',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.swap_horiz_rounded, color: isDark ? const Color(0xFF86EFAC) : Brand.green),
              ],
            ),
          ),
        ),

        const SizedBox(height: 22),

        // Reason for Request Section
        Text(
          'Reason for Request',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
        ),
        const SizedBox(height: 10),

        // 4 Reason Cards
        ...List.generate(_reasons.length, (index) {
          final item = _reasons[index];
          final isSelected = _selectedReasonIndex == index;
          final color = item['color'] as Color;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? (isDark ? Brand.darkPale : const Color(0xFFE8F5E9))
                  : (isDark ? Brand.darkCard : Colors.white),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? (isDark ? const Color(0xFF4ADE80) : Brand.green)
                    : (isDark ? Brand.darkBorder : Brand.border),
                width: isSelected ? 1.5 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                setState(() => _selectedReasonIndex = index);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Brand.green
                            : color.withValues(alpha: isDark ? 0.22 : 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        item['icon'] as IconData,
                        color: isSelected ? Colors.white : (isDark ? const Color(0xFF86EFAC) : color),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['title'] as String,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: isSelected
                                  ? (isDark ? const Color(0xFF86EFAC) : Brand.forest)
                                  : (isDark ? Colors.white : Brand.ink),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item['subtitle'] as String,
                            style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Container(
                        width: 22,
                        height: 22,
                        decoration: const BoxDecoration(
                          color: Brand.green,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check, color: Colors.white, size: 14),
                      ),
                  ],
                ),
              ),
            ),
          );
        }),

        const SizedBox(height: 24),

        // Next Button
        ElevatedButton(
          onPressed: () {
            setState(() => _currentStep = 2);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Brand.green,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            padding: const EdgeInsets.symmetric(vertical: 16),
            elevation: 0,
          ),
          child: const Text(
            'Next',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  // Step 2: Animal Health & Requirements
  Widget _buildStepTwo(bool isDark) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      children: [
        // Stepper
        const StepperIndicator(currentStep: 2, totalSteps: 3),
        const SizedBox(height: 22),

        Text(
          'Animal Health & Requirements',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Provide health condition and shelter needs so the Goshala team can prepare accommodation.',
          style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
        ),
        const SizedBox(height: 20),

        // Section 1: Current Physical Condition
        Text(
          'Current Physical Condition',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
        ),
        const SizedBox(height: 10),

        ...List.generate(_healthConditions.length, (index) {
          final item = _healthConditions[index];
          final isSelected = _selectedHealthConditionIndex == index;
          final color = item['color'] as Color;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? (isDark ? Brand.darkPale : const Color(0xFFE8F5E9))
                  : (isDark ? Brand.darkCard : Colors.white),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? (isDark ? const Color(0xFF4ADE80) : Brand.green)
                    : (isDark ? Brand.darkBorder : Brand.border),
                width: isSelected ? 1.5 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                setState(() => _selectedHealthConditionIndex = index);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Brand.green
                            : (isDark ? color.withValues(alpha: 0.2) : color.withValues(alpha: 0.12)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        item['icon'] as IconData,
                        color: isSelected ? Colors.white : (isDark ? const Color(0xFF86EFAC) : color),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLanguage.isEnglish
                                ? (item['title'] as String)
                                : (AppLanguage.isMarathi
                                    ? (item['marathi'] as String)
                                    : '${item['title']} (${item['marathi']})'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: isSelected
                                  ? (isDark ? const Color(0xFF86EFAC) : Brand.forest)
                                  : (isDark ? Colors.white : Brand.ink),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item['subtitle'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Brand.green,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check, color: Colors.white, size: 13),
                      ),
                  ],
                ),
              ),
            ),
          );
        }),

        const SizedBox(height: 14),

        // Section 2: Shelter Duration
        Text(
          'Shelter Duration',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
        ),
        const SizedBox(height: 10),

        Row(
          children: List.generate(_durations.length, (index) {
            final isSelected = _selectedDurationIndex == index;
            final item = _durations[index];

            return Expanded(
              child: Container(
                margin: EdgeInsets.only(
                  right: index < _durations.length - 1 ? 8 : 0,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (isDark ? Brand.darkPale : const Color(0xFFE8F5E9))
                      : (isDark ? Brand.darkCard : Colors.white),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? (isDark ? const Color(0xFF4ADE80) : Brand.green)
                        : (isDark ? Brand.darkBorder : Brand.border),
                    width: isSelected ? 1.5 : 1.0,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    setState(() => _selectedDurationIndex = index);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          item['title']!,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: isSelected
                                ? (isDark ? const Color(0xFF86EFAC) : Brand.forest)
                                : (isDark ? Colors.white : Brand.ink),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item['subtitle']!,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 9.5, color: isDark ? Brand.darkMuted : Brand.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),

        const SizedBox(height: 20),

        // Section 3: Transport Assistance
        Text(
          'Transport Assistance',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
        ),
        const SizedBox(height: 10),

        ...List.generate(_transportOptions.length, (index) {
          final isSelected = _selectedTransportIndex == index;
          final item = _transportOptions[index];

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? (isDark ? Brand.darkPale : const Color(0xFFE8F5E9))
                  : (isDark ? Brand.darkCard : Colors.white),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? (isDark ? const Color(0xFF4ADE80) : Brand.green)
                    : (isDark ? Brand.darkBorder : Brand.border),
                width: isSelected ? 1.5 : 1.0,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                setState(() => _selectedTransportIndex = index);
              },
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(
                      item['icon'] as IconData,
                      color: isSelected
                          ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                          : (isDark ? Brand.darkMuted : Brand.muted),
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['title'] as String,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: isSelected
                                  ? (isDark ? const Color(0xFF86EFAC) : Brand.forest)
                                  : (isDark ? Colors.white : Brand.ink),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item['subtitle'] as String,
                            style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Icon(Icons.check_circle_rounded,
                          color: isDark ? const Color(0xFF4ADE80) : Brand.green, size: 20),
                  ],
                ),
              ),
            ),
          );
        }),

        const SizedBox(height: 14),

        // Section 4: Vaccination Status
        Text(
          'Vaccination Status',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
        ),
        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _isVaccinated = true),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  decoration: BoxDecoration(
                    color: _isVaccinated
                        ? (isDark ? Brand.darkPale : const Color(0xFFE8F5E9))
                        : (isDark ? Brand.darkCard : Colors.white),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _isVaccinated
                          ? (isDark ? const Color(0xFF4ADE80) : Brand.green)
                          : (isDark ? Brand.darkBorder : Brand.border),
                      width: _isVaccinated ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.vaccines_rounded,
                        size: 18,
                        color: _isVaccinated
                            ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                            : (isDark ? Brand.darkMuted : Brand.muted),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Vaccinated (FMD/HS/BQ)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: _isVaccinated
                                ? (isDark ? const Color(0xFF86EFAC) : Brand.forest)
                                : (isDark ? Brand.darkMuted : Brand.muted),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _isVaccinated = false),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  decoration: BoxDecoration(
                    color: !_isVaccinated
                        ? (isDark ? Brand.darkPale : const Color(0xFFE8F5E9))
                        : (isDark ? Brand.darkCard : Colors.white),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: !_isVaccinated
                          ? (isDark ? const Color(0xFF4ADE80) : Brand.green)
                          : (isDark ? Brand.darkBorder : Brand.border),
                      width: !_isVaccinated ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.help_outline_rounded,
                        size: 18,
                        color: !_isVaccinated
                            ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                            : (isDark ? Brand.darkMuted : Brand.muted),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Pending / Unsure',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: !_isVaccinated
                                ? (isDark ? const Color(0xFF86EFAC) : Brand.forest)
                                : (isDark ? Brand.darkMuted : Brand.muted),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        // Next Button
        ElevatedButton(
          onPressed: () {
            setState(() => _currentStep = 3);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Brand.green,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            padding: const EdgeInsets.symmetric(vertical: 16),
            elevation: 0,
          ),
          child: const Text(
            'Next: Request Details',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  // SCREEN 4: Request Details (Step 3 - Moved to 3rd position)
  Widget _buildStepThree(bool isDark) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      children: [
        // Stepper
        const StepperIndicator(currentStep: 3, totalSteps: 3),
        const SizedBox(height: 22),

        // Current Location Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkPale : Brand.pale,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.location_on_rounded, color: isDark ? const Color(0xFF86EFAC) : Brand.forest, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Location',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _currentLocation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              OutlinedButton.icon(
                onPressed: _useCurrentLocation,
                icon: Icon(Icons.my_location_rounded, size: 14, color: isDark ? const Color(0xFF86EFAC) : Brand.green),
                label: Text(
                  'Use Current',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: isDark ? const Color(0xFF86EFAC) : Brand.green),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: isDark ? const Color(0xFF4ADE80) : Brand.green),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Additional Information Header
        Row(
          children: [
            Icon(Icons.edit_note_rounded, color: isDark ? const Color(0xFF86EFAC) : Brand.forest, size: 22),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Additional Information',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Additional Information Textarea
        Container(
          decoration: BoxDecoration(
            color: isDark ? Brand.darkCard : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
          ),
          child: Column(
            children: [
              TextField(
                controller: _notesController,
                maxLines: 4,
                maxLength: 500,
                onChanged: (_) => setState(() {}),
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.white : Brand.ink,
                ),
                decoration: InputDecoration(
                  hintText: 'Add any specific details about the situation...',
                  hintStyle: TextStyle(fontSize: 13, color: isDark ? Brand.darkMuted : Brand.muted),
                  contentPadding: const EdgeInsets.all(14),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  fillColor: Colors.transparent,
                  counterText: '', // Custom counter below
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    '${_notesController.text.length}/500',
                    style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Add Photos (Optional) Header
        Text(
          'Add Photos (Optional)',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
        ),
        const SizedBox(height: 10),

        // Horizontal Photos Scroll
        SizedBox(
          height: 90,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              // Add photo button
              InkWell(
                onTap: _addPhoto,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkCard : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF4ADE80).withValues(alpha: 0.6)
                          : Brand.green.withValues(alpha: 0.5),
                      style: BorderStyle.solid,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.camera_alt_rounded,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.green, size: 26),
                      const SizedBox(height: 4),
                      Text(
                        'Add Photo',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Attached Photo Previews
              ...List.generate(_attachedPhotos.length, (idx) {
                return Stack(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(right: 12),
                      child: GoshalaThumbnail(
                        imageUrl: _attachedPhotos[idx],
                        width: 80,
                        height: 80,
                        borderRadius: 14,
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 16,
                      child: InkWell(
                        onTap: () => _removePhoto(idx),
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close_rounded, color: Colors.white, size: 14),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Checkbox confirmation
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: _confirmed,
                activeColor: Brand.green,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                onChanged: (val) {
                  setState(() => _confirmed = val ?? false);
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'I confirm that the information provided is correct. I understand that the Goshala will review my request and contact me.',
                style: TextStyle(fontSize: 11.5, color: isDark ? const Color(0xFFCBD5E1) : Brand.ink, height: 1.4),
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        // Submit Request Button
        ElevatedButton(
          onPressed: _submitRequest,
          style: ElevatedButton.styleFrom(
            backgroundColor: Brand.green,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            padding: const EdgeInsets.symmetric(vertical: 16),
            elevation: 0,
          ),
          child: const Text(
            'Submit Request',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
