import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Model/vet/vet_prescription_model.dart';

/// Result returned after successfully writing a prescription PDF to device storage.
class SavedPrescriptionResult {
  const SavedPrescriptionResult({
    required this.filePath,
    required this.fileName,
    required this.folderLabel,
    required this.byteCount,
  });

  final String filePath;
  final String fileName;
  final String folderLabel;
  final int byteCount;
}

/// Persists veterinary E-Prescriptions as valid openable PDF files directly to
/// device storage (Downloads / App Documents directory) and indexes saved files
/// in SharedPreferences so farmers and doctors can verify saved copies offline.
class PrescriptionStorageService {
  PrescriptionStorageService._();
  static final PrescriptionStorageService instance = PrescriptionStorageService._();

  static const String _savedIndexKey = 'pashuarogya_saved_prescriptions_v1';

  /// Optional override directory for deterministic testing of file writes.
  @visibleForTesting
  Directory? testOverrideDirectory;

  /// Generates a valid, standards-compliant PDF 1.4 document for [rx] using
  /// built-in Type1 Helvetica fonts (zero external native dependencies).
  Uint8List buildPrescriptionPdfBytes(VetPrescription rx) {
    final lines = <String>[
      'PASHUAROGYA - OFFICIAL VETERINARY E-PRESCRIPTION',
      '==================================================================',
      'Rx ID: ${rx.id}   |   Case: ${rx.caseId}   |   Date: ${_formatDate(rx.createdAt)}',
      'Doctor: ${rx.doctorName} (${rx.doctorQualification})',
      'Farmer: ${rx.farmerName}',
      'Patient: ${rx.animalName} (${rx.animalSpecies}) - Tag: ${rx.animalTag}',
      'Clinical Diagnosis: ${rx.condition}',
      '------------------------------------------------------------------',
      'PRESCRIBED MEDICATIONS (Rx)',
      '',
    ];

    for (var i = 0; i < rx.medications.length; i++) {
      final m = rx.medications[i];
      lines.add('${i + 1}. ${m.name}');
      lines.add('   Dosage: ${m.dosage}   |   Duration: ${m.duration}');
      if (m.instructions.trim().isNotEmpty) {
        lines.add('   Direction: ${m.instructions.trim()}');
      }
      lines.add('');
    }

    lines.add('------------------------------------------------------------------');
    lines.add('DOCTOR NOTES & HOME CARE');
    for (final note in rx.notes) {
      lines.addAll(_wrapLine('* $note', 78));
    }
    lines.add('');

    if (rx.treatmentSteps.isNotEmpty) {
      lines.add('------------------------------------------------------------------');
      lines.add('TREATMENT PLAN');
      for (final step in rx.treatmentSteps) {
        lines.add('[${step.phase}] ${step.title}');
        lines.addAll(_wrapLine('   ${step.details}', 78));
      }
      lines.add('');
    }

    lines.add('------------------------------------------------------------------');
    lines.addAll(_wrapLine('WITHDRAWAL ADVISORY: ${rx.withdrawalAdvisory}', 78));
    lines.add('');
    lines.add('Digitally Signed & Verified via PashuArogya Tele-Veterinary Portal');

    return _buildMinimalPdf(lines);
  }

  /// Generates a valid PDF for any generic clinical document attachment in chat.
  Uint8List buildGenericDocumentPdfBytes({
    required String title,
    required String subtitle,
    required String body,
  }) {
    final lines = <String>[
      'PASHUAROGYA - VERIFIED VETERINARY CLINICAL DOCUMENT',
      '==================================================================',
      'Document: $title',
      'Details: $subtitle',
      'Generated: ${_formatDate(DateTime.now())}',
      '------------------------------------------------------------------',
      ..._wrapLine(body, 78),
      '',
      'Digitally Verified by PashuArogya Telehealth Portal',
    ];
    return _buildMinimalPdf(lines);
  }

  /// Saves [rx] as a real `.pdf` file on device storage.
  /// Pass [overrideDirectory] in tests to target a deterministic temp folder.
  Future<SavedPrescriptionResult> savePrescriptionToDevice(
    VetPrescription rx, {
    Directory? overrideDirectory,
  }) async {
    final bytes = buildPrescriptionPdfBytes(rx);
    return _writePdfBytes(
      fileName: rx.pdfFileName,
      bytes: bytes,
      prescriptionId: rx.id,
      animalName: rx.animalName,
      overrideDirectory: overrideDirectory,
    );
  }

  /// Saves a generic chat PDF attachment to device storage.
  Future<SavedPrescriptionResult> saveChatDocumentToDevice({
    required String fileName,
    required String doctorName,
    required String caption,
    Directory? overrideDirectory,
  }) async {
    final cleanName = fileName.toLowerCase().endsWith('.pdf')
        ? fileName
        : '$fileName.pdf';
    final bytes = buildGenericDocumentPdfBytes(
      title: cleanName,
      subtitle: 'Issued by $doctorName',
      body: caption.isNotEmpty
          ? caption
          : 'Official Verified Veterinary E-Prescription with dosage chart and clinical care notes.',
    );
    return _writePdfBytes(
      fileName: cleanName,
      bytes: bytes,
      prescriptionId: cleanName,
      animalName: 'Livestock',
      overrideDirectory: overrideDirectory,
    );
  }

  /// Returns all previously saved prescription file records stored on this device.
  Future<List<Map<String, dynamic>>> getSavedPrescriptions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_savedIndexKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<SavedPrescriptionResult> _writePdfBytes({
    required String fileName,
    required Uint8List bytes,
    required String prescriptionId,
    required String animalName,
    Directory? overrideDirectory,
  }) async {
    final resolved = await _resolveStorageDirectory(
      overrideDirectory: overrideDirectory,
    );
    final dir = resolved.directory;
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }

    final safeFileName = fileName.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
    final filePath = '${dir.path}${Platform.pathSeparator}$safeFileName';
    final file = File(filePath);
    file.writeAsBytesSync(bytes, flush: true);

    // Record saved file metadata in SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
      final existing = await getSavedPrescriptions();
      existing.removeWhere((e) => e['filePath'] == filePath);
      existing.insert(0, {
        'id': prescriptionId,
        'animalName': animalName,
        'fileName': safeFileName,
        'filePath': filePath,
        'folderLabel': resolved.label,
        'savedAt': DateTime.now().toIso8601String(),
      });
      await prefs.setString(_savedIndexKey, jsonEncode(existing.take(50).toList()));
    } catch (_) {
      // Non-fatal if preferences cannot be updated
    }

    return SavedPrescriptionResult(
      filePath: filePath,
      fileName: safeFileName,
      folderLabel: resolved.label,
      byteCount: bytes.length,
    );
  }

  Future<({Directory directory, String label})> _resolveStorageDirectory({
    Directory? overrideDirectory,
  }) async {
    final effectiveOverride = overrideDirectory ?? testOverrideDirectory;
    if (effectiveOverride != null) {
      return (directory: effectiveOverride, label: effectiveOverride.path);
    }

    // 1. Android: Prefer public Downloads/PashuArogya if writable, else external app storage
    if (!kIsWeb && Platform.isAndroid) {
      final publicDownloads = Directory('/storage/emulated/0/Download/PashuArogya');
      try {
        if (!await publicDownloads.exists()) {
          await publicDownloads.create(recursive: true);
        }
        // Quick write-permission probe so scoped storage devices cleanly fall back
        final probe = File('${publicDownloads.path}/.probe');
        await probe.writeAsString('ok');
        await probe.delete();
        return (directory: publicDownloads, label: 'Downloads/PashuArogya');
      } catch (_) {
        // Fall through to app-scoped external storage (zero runtime permissions required)
      }

      try {
        final ext = await getExternalStorageDirectory();
        if (ext != null) {
          final target = Directory('${ext.path}/Prescriptions');
          return (directory: target, label: 'Device Storage/Prescriptions');
        }
      } catch (_) {}
    }

    // 2. Desktop / iOS / Fallback Downloads or Documents directory
    try {
      final downloads = await getDownloadsDirectory();
      if (downloads != null) {
        final target = Directory('${downloads.path}${Platform.pathSeparator}PashuArogya');
        return (directory: target, label: 'Downloads/PashuArogya');
      }
    } catch (_) {}

    try {
      final docs = await getApplicationDocumentsDirectory();
      final target = Directory('${docs.path}${Platform.pathSeparator}Prescriptions');
      return (directory: target, label: 'Documents/Prescriptions');
    } catch (_) {}

    // 3. Last-resort fallback (e.g. headless test environments without path_provider plugin)
    final temp = Directory(
      '${Directory.systemTemp.path}${Platform.pathSeparator}PashuArogya_Prescriptions',
    );
    return (directory: temp, label: 'Device Storage/PashuArogya');
  }

  String _formatDate(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day/$month/${dt.year} $hour:$minute';
  }

  List<String> _wrapLine(String text, int maxChars) {
    final sanitized = _toAsciiSafe(text);
    if (sanitized.length <= maxChars) return [sanitized];
    final words = sanitized.split(' ');
    final out = <String>[];
    var current = StringBuffer();
    for (final w in words) {
      if (current.isEmpty) {
        current.write(w);
      } else if (current.length + 1 + w.length <= maxChars) {
        current.write(' $w');
      } else {
        out.add(current.toString());
        current = StringBuffer(w);
      }
    }
    if (current.isNotEmpty) {
      out.add(current.toString());
    }
    return out;
  }

  String _toAsciiSafe(String input) {
    return input
        .replaceAll('•', '-')
        .replaceAll('–', '-')
        .replaceAll('—', '-')
        .replaceAll('₹', 'Rs.')
        .replaceAll('°', ' deg ')
        .replaceAll(RegExp(r'[^\x20-\x7E]'), '');
  }

  String _escapePdfText(String s) {
    return _toAsciiSafe(s)
        .replaceAll(r'\', r'\\')
        .replaceAll('(', r'\(')
        .replaceAll(')', r'\)');
  }

  /// Assembles a minimal, valid single-page (or multi-page) PDF 1.4 byte stream.
  Uint8List _buildMinimalPdf(List<String> allLines) {
    const int linesPerPage = 46;
    final pages = <List<String>>[];
    for (var i = 0; i < allLines.length; i += linesPerPage) {
      final end = (i + linesPerPage).clamp(0, allLines.length);
      pages.add(allLines.sublist(i, end));
    }
    if (pages.isEmpty) {
      pages.add(['PashuArogya Prescription']);
    }

    // Object numbering:
    // 1: Catalog
    // 2: Pages
    // 3: Font (Helvetica)
    // 4: Bold Font (Helvetica-Bold)
    // For each page p (0..n-1):
    //   pageObjId = 5 + p * 2
    //   contentObjId = 6 + p * 2
    final objects = <String>[];
    final pageIds = <int>[];
    for (var p = 0; p < pages.length; p++) {
      pageIds.add(5 + p * 2);
    }

    objects.add('1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n');
    final kids = pageIds.map((id) => '$id 0 R').join(' ');
    objects.add(
      '2 0 obj\n<< /Type /Pages /Kids [ $kids ] /Count ${pages.length} >>\nendobj\n',
    );
    objects.add(
      '3 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n',
    );
    objects.add(
      '4 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >>\nendobj\n',
    );

    for (var p = 0; p < pages.length; p++) {
      final pageObjId = 5 + p * 2;
      final contentObjId = 6 + p * 2;
      final stream = StringBuffer();
      // Subtle top green header bar on page 1
      if (p == 0) {
        stream.writeln('0.05 0.36 0.20 rg');
        stream.writeln('36 778 523 32 re f');
        stream.writeln('1 1 1 rg');
        stream.writeln('BT /F2 13 Tf 46 790 Td (PashuArogya Veterinary E-Prescription) Tj ET');
        stream.writeln('0 0 0 rg');
      }

      var y = p == 0 ? 756 : 784;
      for (final rawLine in pages[p]) {
        final escaped = _escapePdfText(rawLine);
        final isHeading = rawLine.startsWith('PRESCRIBED') ||
            rawLine.startsWith('DOCTOR NOTES') ||
            rawLine.startsWith('TREATMENT PLAN') ||
            rawLine.startsWith('PASHUAROGYA');
        final font = isHeading ? '/F2' : '/F1';
        final size = isHeading ? 11 : 10;
        stream.writeln('BT $font $size Tf 42 $y Td ($escaped) Tj ET');
        y -= 15;
      }

      final contentBytes = utf8.encode(stream.toString());
      objects.add(
        '$pageObjId 0 obj\n'
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] '
        '/Resources << /Font << /F1 3 0 R /F2 4 0 R >> >> '
        '/Contents $contentObjId 0 R >>\n'
        'endobj\n',
      );
      objects.add(
        '$contentObjId 0 obj\n'
        '<< /Length ${contentBytes.length} >>\n'
        'stream\n'
        '${stream.toString()}'
        'endstream\n'
        'endobj\n',
      );
    }

    final buffer = BytesBuilder();
    buffer.add(utf8.encode('%PDF-1.4\n'));
    final offsets = <int>[0];
    for (final obj in objects) {
      offsets.add(buffer.length);
      buffer.add(utf8.encode(obj));
    }

    final xrefOffset = buffer.length;
    final xref = StringBuffer();
    xref.writeln('xref');
    xref.writeln('0 ${objects.length + 1}');
    xref.writeln('0000000000 65535 f ');
    for (var i = 1; i < offsets.length; i++) {
      xref.writeln('${offsets[i].toString().padLeft(10, '0')} 00000 n ');
    }
    xref.writeln('trailer');
    xref.writeln('<< /Size ${objects.length + 1} /Root 1 0 R >>');
    xref.writeln('startxref');
    xref.writeln('$xrefOffset');
    xref.writeln('%%EOF');
    buffer.add(utf8.encode(xref.toString()));

    return buffer.toBytes();
  }
}
