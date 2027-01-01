import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../Model/app/brand.dart';
import '../../Services/backend_ai_repository.dart';
import '../../Services/backend_api_client.dart';
import '../vet/find_vet_screen.dart';

class AiReportScreen extends StatefulWidget {
  const AiReportScreen({this.caseId, this.jobId, super.key});

  final String? caseId;
  final String? jobId;

  @override
  State<AiReportScreen> createState() => _AiReportScreenState();
}

class _AiReportScreenState extends State<AiReportScreen> {
  final _repository = BackendAiRepository();
  bool _isLoading = true;
  String? _error;
  Map<String, Object?>? _report;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }
    try {
      if (widget.caseId == null || widget.caseId!.isEmpty) {
        if (mounted) {
          setState(() {
            _report = null;
            _isLoading = false;
          });
        }
        return;
      }
      if (widget.jobId != null) {
        final job = await _repository.getJob(widget.jobId!);
        if (!mounted) return;
        final status = job['status']?.toString();
        if (status == 'QUEUED' ||
            status == 'PROCESSING' ||
            status == 'RETRY_SCHEDULED') {
          _pollTimer?.cancel();
          _pollTimer = Timer(const Duration(seconds: 3), _load);
          return;
        }
      }
      final reports = await _repository.getReports(widget.caseId!);
      if (!mounted) return;
      setState(() {
        _report = reports.isEmpty ? null : reports.first;
        _isLoading = false;
      });
    } on BackendApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _isLoading = false;
        });
      }
    } on Object {
      if (mounted) {
        setState(() {
          _error = 'The AI report could not be loaded. Please try again later.';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final headingColor = isDark ? Colors.white : Brand.forest;
    final bodyColor = isDark ? Brand.darkText : Brand.ink;

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        title: Text(
          'AI Health Report',
          style: TextStyle(fontWeight: FontWeight.w900, color: headingColor),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        iconTheme: IconThemeData(color: headingColor),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _load,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkCard : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark ? Brand.darkBorder : Brand.border,
                    ),
                  ),
                  child: _report == null
                      ? _unavailable(isDark, headingColor, bodyColor)
                      : _reportView(isDark, headingColor, bodyColor),
                ),
                const SizedBox(height: 22),
                ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FindVetScreen()),
                  ),
                  icon: const Icon(Icons.medical_services_outlined, size: 20),
                  label: const Text('Connect Veterinarian'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    backgroundColor: isDark
                        ? const Color(0xFF15803D)
                        : Brand.green,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _unavailable(bool isDark, Color headingColor, Color bodyColor) {
    return Column(
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 42,
          color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
        ),
        const SizedBox(height: 12),
        Text(
          'AI report unavailable',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: headingColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'The backend has not returned a validated AI report. This app will not infer a diagnosis, risk score or treatment recommendation.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, height: 1.45, color: bodyColor),
        ),
      ],
    );
  }

  Widget _reportView(bool isDark, Color headingColor, Color bodyColor) {
    final report = _report!;
    final observations = report['observations'];
    final concerns = report['possible_concerns'];
    final missing = report['missing_information'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Preliminary AI assessment',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: headingColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Risk: ${report['risk_level'] ?? 'UNKNOWN'}',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: bodyColor,
          ),
        ),
        Text(
          'Model: ${report['model_version'] ?? 'Not provided'}',
          style: TextStyle(fontSize: 12, color: bodyColor),
        ),
        const SizedBox(height: 14),
        _section('Observations', observations, bodyColor),
        _section('Possible concerns', concerns, bodyColor),
        _section('Missing information', missing, bodyColor),
        const SizedBox(height: 12),
        Text(
          report['safety_message']?.toString() ??
              'A qualified veterinarian must review this preliminary result.',
          style: TextStyle(
            fontSize: 12,
            height: 1.4,
            color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
          ),
        ),
      ],
    );
  }

  Widget _section(String title, Object? value, Color bodyColor) {
    final items = value is List
        ? value.map((item) => item.toString()).toList()
        : const <String>[];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: bodyColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            items.isEmpty ? 'Not provided' : items.join('\n'),
            style: TextStyle(fontSize: 12, height: 1.35, color: bodyColor),
          ),
        ],
      ),
    );
  }
}
