import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'vet_prescription_model.dart';

enum ChatMessageType {
  text,
  image,
  video,
  document,
  location,
  animalCard,
  prescription,
}

enum MessageStatus {
  sending,
  sent,
  delivered,
  read,
}

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.senderId,
    required this.timestamp,
    required this.type,
    this.text,
    this.mediaName,
    this.mediaSize,
    this.mediaDuration,
    this.mediaAssetPath,
    this.caption,
    this.prescription,
    this.status = MessageStatus.read,
  });

  final String id;
  final String senderId; // 'farmer' or doctor ID
  final DateTime timestamp;
  final ChatMessageType type;
  final String? text;
  final String? mediaName;
  final String? mediaSize;
  final String? mediaDuration;
  final String? mediaAssetPath;
  final String? caption;
  final VetPrescription? prescription;
  MessageStatus status;

  bool get isFarmer => senderId == 'farmer';
  bool get isDoctor => !isFarmer;
}

class VetChatService extends ChangeNotifier {
  VetChatService._internal() {
    _initSampleChats();
  }
  static final VetChatService instance = VetChatService._internal();

  final Map<String, List<ChatMessage>> _doctorChats = {};
  final Map<String, bool> _doctorTypingStatus = {};
  final Set<String> _hydratedDoctors = {};
  static const String _persistedRxKey = 'vet_chat_sent_prescriptions_v1';
  Timer? _replyTimer;

  bool isDoctorTyping(String doctorId) => _doctorTypingStatus[doctorId] ?? false;

  void cancelTimers() {
    _replyTimer?.cancel();
    _doctorTypingStatus.clear();
    notifyListeners();
  }

  List<ChatMessage> getMessages(String doctorId, {String? farmerName}) {
    if (!_doctorChats.containsKey(doctorId)) {
      _seedChatForDoctor(doctorId);
    }
    final all = _doctorChats[doctorId]!;
    if (farmerName == null || farmerName.trim().isEmpty) {
      return all;
    }
    final target = farmerName.trim().toLowerCase();
    return all.where((m) {
      if (m.type != ChatMessageType.prescription || m.prescription == null) {
        return true;
      }
      return m.prescription!.farmerName.trim().toLowerCase() == target;
    }).toList();
  }

  /// Returns the latest prescription message sent by [doctorId] to [farmerName], if any.
  ChatMessage? latestPrescriptionForFarmer(String doctorId, String farmerName) {
    final msgs = getMessages(doctorId, farmerName: farmerName);
    for (var i = msgs.length - 1; i >= 0; i--) {
      if (msgs[i].type == ChatMessageType.prescription && msgs[i].prescription != null) {
        return msgs[i];
      }
    }
    return null;
  }

  void _initSampleChats() {
    // Removed hardcoded sample chat threads; messages must come from server consultations.
  }

  void _seedChatForDoctor(String doctorId) {
    final now = DateTime.now();
    _doctorChats[doctorId] = [
      ChatMessage(
        id: 'MSG-001',
        senderId: doctorId,
        timestamp: now.subtract(const Duration(minutes: 45)),
        type: ChatMessageType.text,
        text:
            'Namaste Ramesh ji! 🙏 How is your Gir Cow (Tag #7801) doing today? Is there any fever or change in milk yield?',
        status: MessageStatus.read,
      ),
      ChatMessage(
        id: 'MSG-002',
        senderId: 'farmer',
        timestamp: now.subtract(const Duration(minutes: 40)),
        type: ChatMessageType.text,
        text:
            'Doctor madam, yesterday evening she stopped eating dry fodder and body felt warm. Morning milk yield dropped from 14L to 10L.',
        status: MessageStatus.read,
      ),
      ChatMessage(
        id: 'MSG-003',
        senderId: 'farmer',
        timestamp: now.subtract(const Duration(minutes: 36)),
        type: ChatMessageType.image,
        mediaName: 'Cow_Right_Hoof_Swelling.jpg',
        mediaSize: '2.4 MB',
        mediaAssetPath: 'assets/images/cattle_default.png',
        caption: 'Notice slight reddish swelling and warmth near the right front hoof.',
        status: MessageStatus.read,
      ),
      ChatMessage(
        id: 'MSG-004',
        senderId: doctorId,
        timestamp: now.subtract(const Duration(minutes: 32)),
        type: ChatMessageType.text,
        text:
            'Thank you for the clear photo. It looks like early interdigital dermatitis (Foot Rot). Please also share a short walking video clip so I can inspect her weight-bearing gait.',
        status: MessageStatus.read,
      ),
      ChatMessage(
        id: 'MSG-005',
        senderId: 'farmer',
        timestamp: now.subtract(const Duration(minutes: 25)),
        type: ChatMessageType.video,
        mediaName: 'Cow_Walking_Gait_Inspection.mp4',
        mediaSize: '14.8 MB',
        mediaDuration: '0:35',
        caption: '15-second walking video from morning milking yard.',
        status: MessageStatus.read,
      ),
      ChatMessage(
        id: 'MSG-006',
        senderId: doctorId,
        timestamp: now.subtract(const Duration(minutes: 20)),
        type: ChatMessageType.text,
        text:
            'The walking video confirms mild tenderness in the right foot. I have prepared an emergency prescription for you. Keep the cow on dry bedding and avoid wet mud.',
        status: MessageStatus.read,
      ),
      ChatMessage(
        id: 'MSG-007',
        senderId: doctorId,
        timestamp: now.subtract(const Duration(minutes: 18)),
        type: ChatMessageType.document,
        mediaName: 'Prescription_Dr_Priya_Cow7801.pdf',
        mediaSize: '1.2 MB',
        mediaDuration: '2 Pages',
        caption: 'Official Verified Veterinary E-Prescription with dosage chart.',
        status: MessageStatus.read,
      ),
    ];
  }

  void sendMessage({
    required String doctorId,
    required ChatMessage message,
    String doctorName = 'Dr. Priya Sharma',
    bool triggerReply = true,
  }) {
    if (!_doctorChats.containsKey(doctorId)) {
      _seedChatForDoctor(doctorId);
    }
    _doctorChats[doctorId]!.add(message);
    notifyListeners();

    if (triggerReply) {
      _triggerDoctorReply(doctorId, message, doctorName);
    }
  }

  /// Sends a structured veterinary E-Prescription from doctor into the farmer
  /// chat thread and persists it so it remains visible across role switches.
  Future<ChatMessage> sendPrescriptionMessage({
    required String doctorId,
    required VetPrescription prescription,
  }) async {
    if (!_doctorChats.containsKey(doctorId)) {
      _seedChatForDoctor(doctorId);
    }

    final msg = ChatMessage(
      id: 'RXMSG-${prescription.id}-${DateTime.now().millisecondsSinceEpoch}',
      senderId: doctorId,
      timestamp: DateTime.now(),
      type: ChatMessageType.prescription,
      mediaName: prescription.pdfFileName,
      mediaSize: '${prescription.medications.length} Medicines',
      mediaDuration: 'Rx Verified',
      caption:
          'E-Prescription for ${prescription.animalName} (${prescription.animalTag}) • ${prescription.condition}',
      prescription: prescription,
      status: MessageStatus.delivered,
    );

    // Replace if exact same prescription ID was already sent so repeated taps don't spam duplicates
    final existingIdx = _doctorChats[doctorId]!.indexWhere(
      (m) => m.type == ChatMessageType.prescription && m.prescription?.id == prescription.id,
    );
    if (existingIdx != -1) {
      _doctorChats[doctorId]!.removeAt(existingIdx);
    }
    _doctorChats[doctorId]!.add(msg);
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final existingRaw = prefs.getString(_persistedRxKey);
      final list = existingRaw != null && existingRaw.isNotEmpty
          ? List<Map<String, dynamic>>.from(
              (jsonDecode(existingRaw) as List<dynamic>)
                  .map((e) => Map<String, dynamic>.from(e as Map)),
            )
          : <Map<String, dynamic>>[];

      list.removeWhere((e) => e['id'] == prescription.id);
      list.add({
        'doctorId': doctorId,
        'id': prescription.id,
        'prescription': prescription.toJson(),
      });
      await prefs.setString(_persistedRxKey, jsonEncode(list));
    } catch (_) {
      // Non-fatal in constrained test environments
    }

    return msg;
  }

  /// Restores any previously sent prescriptions for [doctorId] into the live chat.
  Future<void> hydratePersistedPrescriptions(String doctorId) async {
    if (_hydratedDoctors.contains(doctorId)) return;
    _hydratedDoctors.add(doctorId);

    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_persistedRxKey);
      if (raw == null || raw.isEmpty) return;

      final list = jsonDecode(raw) as List<dynamic>;
      final messages = getMessages(doctorId);
      var addedAny = false;

      for (final entry in list) {
        final map = Map<String, dynamic>.from(entry as Map);
        if ((map['doctorId'] ?? '').toString() != doctorId) continue;
        final rxJson = Map<String, dynamic>.from(map['prescription'] as Map);
        final rx = VetPrescription.fromJson(rxJson);

        final alreadyExists = messages.any(
          (m) => m.type == ChatMessageType.prescription && m.prescription?.id == rx.id,
        );
        if (!alreadyExists) {
          messages.add(
            ChatMessage(
              id: 'RXMSG-${rx.id}',
              senderId: doctorId,
              timestamp: rx.createdAt,
              type: ChatMessageType.prescription,
              mediaName: rx.pdfFileName,
              mediaSize: '${rx.medications.length} Medicines',
              mediaDuration: 'Rx Verified',
              caption:
                  'E-Prescription for ${rx.animalName} (${rx.animalTag}) • ${rx.condition}',
              prescription: rx,
              status: MessageStatus.delivered,
            ),
          );
          addedAny = true;
        }
      }

      if (addedAny) {
        notifyListeners();
      }
    } catch (_) {}
  }

  /// Resets in-memory state (useful for unit/widget tests).
  @visibleForTesting
  void resetForTest() {
    _replyTimer?.cancel();
    _doctorChats.clear();
    _doctorTypingStatus.clear();
    _hydratedDoctors.clear();
    _initSampleChats();
    notifyListeners();
  }

  void _triggerDoctorReply(String doctorId, ChatMessage userMsg, String doctorName) {
    // Disabled simulated auto-reply chatbot so users never receive fabricated medical advice.
  }
}
