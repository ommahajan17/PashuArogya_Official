import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/vet/farmer_location_model.dart';
import '../../Model/vet/vet_chat_models.dart';
import '../../Model/vet/vet_doctor_model.dart';
import '../../Model/vet/vet_prescription_model.dart';
import '../../Services/prescription_storage_service.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_identity_repository.dart';
import '../../Services/backend_veterinary_repository.dart';
import 'consultation_screen.dart';
import 'farmer_location_map_screen.dart';
import 'vet_prescription_screen.dart';
import 'vet_profile_screen.dart';

class VetChatScreen extends StatefulWidget {
  const VetChatScreen({
    required this.doctor,
    this.farmerLocation,
    this.isDoctorView,
    this.overrideStorageDirectory,
    this.consultationId,
    super.key,
  });

  final VetDoctor doctor;
  final FarmerLocation? farmerLocation;
  final bool? isDoctorView;
  final Directory? overrideStorageDirectory;
  final String? consultationId;

  @override
  State<VetChatScreen> createState() => _VetChatScreenState();
}

class _VetChatScreenState extends State<VetChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Set<String> _savedPrescriptionIds = {};
  final Set<String> _savingPrescriptionIds = {};
  bool _hasText = false;
  final _repository = BackendVeterinaryRepository();
  List<ChatMessage>? _serverMessages;
  String? _currentUserId;

  bool get _isDoctorView =>
      widget.isDoctorView ??
      (widget.farmerLocation != null || AppState.isVeterinarian);

  String? get _activeFarmerName =>
      _isDoctorView ? widget.farmerLocation?.farmerName : null;

  @override
  void initState() {
    super.initState();
    _textController.addListener(_onTextChanged);
    VetChatService.instance.addListener(_onChatUpdated);
    VetChatService.instance.getMessages(
      widget.doctor.id,
      farmerName: _activeFarmerName,
    );
    VetChatService.instance.hydratePersistedPrescriptions(widget.doctor.id);
    _loadServerMessages();
    _scrollToBottom();
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    _scrollController.dispose();
    VetChatService.instance.removeListener(_onChatUpdated);
    super.dispose();
  }

  void _onTextChanged() {
    final hasContent = _textController.text.trim().isNotEmpty;
    if (hasContent != _hasText) {
      setState(() => _hasText = hasContent);
    }
  }

  void _onChatUpdated() {
    if (mounted) {
      setState(() {});
      _scrollToBottom();
    }
  }

  Future<void> _loadServerMessages() async {
    final consultationId = widget.consultationId;
    if (consultationId == null || consultationId.isEmpty) return;
    try {
      if (_currentUserId == null) {
        final me = await BackendIdentityRepository().getCurrentUser();
        _currentUserId = me['id']?.toString();
      }
      final rows = await _repository.getMessages(consultationId);
      final messages = rows.map((row) {
        final senderId = row['sender_id']?.toString() ?? '';
        final isMine =
            _currentUserId != null && senderId == _currentUserId;
        final mappedSender = _isDoctorView
            ? (isMine ? widget.doctor.id : 'farmer')
            : (isMine ? 'farmer' : widget.doctor.id);
        return ChatMessage(
          id: row['id']?.toString() ?? '',
          senderId: mappedSender,
          timestamp:
              DateTime.tryParse(row['created_at']?.toString() ?? '') ??
              DateTime.now(),
          type: ChatMessageType.text,
          text: row['content']?.toString() ?? '',
          status: MessageStatus.read,
        );
      }).toList();
      if (mounted) {
        setState(() => _serverMessages = messages);
        _scrollToBottom();
      }
    } on BackendApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      // Second pass handles tall lazy-laid-out bubbles (e.g. E-Prescription cards)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      });
    });
  }

  Future<void> _sendTextMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    final msg = ChatMessage(
      id: 'MSG-${DateTime.now().millisecondsSinceEpoch}',
      senderId: _isDoctorView ? widget.doctor.id : 'farmer',
      timestamp: DateTime.now(),
      type: ChatMessageType.text,
      text: text,
      status: MessageStatus.sent,
    );

    _textController.clear();
    final consultationId = widget.consultationId;
    if (consultationId != null && consultationId.isNotEmpty) {
      try {
        await _repository.sendMessage(
          consultationId: consultationId,
          content: text,
        );
        await _loadServerMessages();
      } on BackendApiException catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.message)));
        }
      }
      return;
    }

    VetChatService.instance.sendMessage(
      doctorId: widget.doctor.id,
      message: msg,
      doctorName: widget.doctor.name,
      triggerReply: !_isDoctorView,
    );
  }

  void _sendMediaMessage({
    required ChatMessageType type,
    required String mediaName,
    required String mediaSize,
    String? mediaDuration,
    String? caption,
  }) {
    final msg = ChatMessage(
      id: 'MSG-${DateTime.now().millisecondsSinceEpoch}',
      senderId: _isDoctorView ? widget.doctor.id : 'farmer',
      timestamp: DateTime.now(),
      type: type,
      mediaName: mediaName,
      mediaSize: mediaSize,
      mediaDuration: mediaDuration,
      caption: caption,
      status: MessageStatus.sent,
    );

    VetChatService.instance.sendMessage(
      doctorId: widget.doctor.id,
      message: msg,
      doctorName: widget.doctor.name,
      triggerReply: !_isDoctorView,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final messages =
        _serverMessages ??
        VetChatService.instance.getMessages(
          widget.doctor.id,
          farmerName: _activeFarmerName,
        );
    final isTyping =
        !_isDoctorView &&
        VetChatService.instance.isDoctorTyping(widget.doctor.id);

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : const Color(0xFFEFEAE2),
      appBar: _buildWhatsAppAppBar(isTyping, isDark),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                itemCount: messages.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _buildDateHeader(isDark);
                  }
                  final msg = messages[index - 1];
                  return _buildMessageBubble(msg, isDark);
                },
              ),
            ),
            if (isTyping) _buildTypingIndicator(isDark),
            _buildWhatsAppInputBar(isDark),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildWhatsAppAppBar(bool isTyping, bool isDark) {
    final showFarmerHeader = _isDoctorView && widget.farmerLocation != null;
    final headerTitle = showFarmerHeader
        ? widget.farmerLocation!.farmerName
        : widget.doctor.name;
    final headerSubtitle = showFarmerHeader
        ? 'Farmer • ${widget.farmerLocation!.village}'
        : (isTyping ? 'typing...' : 'Online • ${widget.doctor.qualification}');
    final avatarInitial = showFarmerHeader
        ? widget.farmerLocation!.farmerName.trim().substring(0, 1).toUpperCase()
        : (widget.doctor.name.split(' ').length > 1
              ? widget.doctor.name.split(' ')[1].substring(0, 1)
              : widget.doctor.name.substring(0, 1));

    return AppBar(
      backgroundColor: isDark ? Brand.darkSurface : Brand.forest,
      foregroundColor: Colors.white,
      elevation: 1.5,
      leadingWidth: 36,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      titleSpacing: 0,
      title: InkWell(
        onTap: () {
          if (showFarmerHeader) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    FarmerLocationMapScreen(location: widget.farmerLocation!),
              ),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => VetProfileScreen(vet: widget.doctor),
              ),
            );
          }
        },
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 19,
                  backgroundColor: isDark ? Brand.darkPale : Brand.pale,
                  child: Text(
                    avatarInitial,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: const Color(0xFF22C55E),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    headerTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    headerSubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isTyping
                          ? const Color(0xFF86EFAC)
                          : Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (widget.farmerLocation != null)
          IconButton(
            icon: const Icon(
              Icons.directions_rounded,
              color: Colors.white,
              size: 21,
            ),
            tooltip: 'Farmer Location & Directions',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    FarmerLocationMapScreen(location: widget.farmerLocation!),
              ),
            ),
          ),
        IconButton(
          icon: const Icon(Icons.phone_rounded, color: Colors.white, size: 20),
          tooltip: 'Call Doctor',
          onPressed: _showCallDoctorDialog,
        ),
        IconButton(
          icon: const Icon(
            Icons.videocam_rounded,
            color: Colors.white,
            size: 22,
          ),
          tooltip: 'Start Live Video',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ConsultationScreen(
                doctorName: widget.doctor.name,
                farmerLocation: widget.farmerLocation,
              ),
            ),
          ),
        ),
        IconButton(
          icon: const Icon(
            Icons.more_vert_rounded,
            color: Colors.white,
            size: 20,
          ),
          tooltip: 'More options',
          onPressed: _showChatOptionsMenu,
        ),
      ],
    );
  }

  Widget _buildDateHeader(bool isDark) {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(bottom: 12, top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: isDark
              ? Brand.darkSurface
              : Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(10),
          border: isDark ? Border.all(color: Brand.darkBorder) : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          'TODAY',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: isDark ? Brand.darkMuted : const Color(0xFF64748B),
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      color: Colors.transparent,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: isDark ? Border.all(color: Brand.darkBorder) : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                    blurRadius: 3,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Brand.green,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Brand.green,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Brand.green,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '${widget.doctor.name} is typing...',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg, bool isDark) {
    final isOutgoing = _isDoctorView ? msg.isDoctor : msg.isFarmer;
    final bubbleColor = isOutgoing
        ? (isDark ? const Color(0xFF144D37) : const Color(0xFFE7FFDB))
        : (isDark ? Brand.darkCard : Colors.white);

    return Align(
      alignment: isOutgoing ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.86,
        ),
        decoration: BoxDecoration(
          color: bubbleColor,
          border: isDark
              ? Border.all(
                  color: isOutgoing
                      ? const Color(0xFF166534)
                      : Brand.darkBorder,
                  width: 0.8,
                )
              : null,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: isOutgoing
                ? const Radius.circular(14)
                : const Radius.circular(3),
            bottomRight: isOutgoing
                ? const Radius.circular(3)
                : const Radius.circular(14),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.05),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (msg.type == ChatMessageType.image)
                _buildImageContent(msg, isDark),
              if (msg.type == ChatMessageType.video) _buildVideoContent(msg),
              if (msg.type == ChatMessageType.document)
                _buildDocumentContent(msg, isDark),
              if (msg.type == ChatMessageType.location)
                _buildLocationContent(msg, isDark),
              if (msg.type == ChatMessageType.animalCard)
                _buildAnimalCardContent(msg, isDark),
              if (msg.type == ChatMessageType.prescription)
                _buildPrescriptionContent(msg, isDark),
              if (msg.type == ChatMessageType.text)
                _buildTextContent(msg, isDark),

              if (msg.caption != null &&
                  msg.caption!.isNotEmpty &&
                  msg.type != ChatMessageType.text &&
                  msg.type != ChatMessageType.prescription) ...[
                const SizedBox(height: 5),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    msg.caption!,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      color: isDark ? Brand.darkText : const Color(0xFF1E293B),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 4),

              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (msg.type == ChatMessageType.prescription && isOutgoing)
                    Flexible(
                      child: Text(
                        AppLanguage.t('Sent to Farmer'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? const Color(0xFF86EFAC)
                              : Brand.forest,
                        ),
                      ),
                    ),
                  const Spacer(),
                  Text(
                    _formatTime(msg.timestamp),
                    style: TextStyle(
                      fontSize: 10,
                      color: isDark
                          ? (isOutgoing ? Colors.white70 : Brand.darkMuted)
                          : const Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (isOutgoing) ...[
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.done_all_rounded,
                      size: 14,
                      color: Color(0xFF34B7F1),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextContent(ChatMessage msg, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Text(
        msg.text ?? '',
        style: TextStyle(
          fontSize: 13.5,
          height: 1.4,
          color: isDark ? Brand.darkText : const Color(0xFF0F172A),
        ),
      ),
    );
  }

  Widget _buildImageContent(ChatMessage msg, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => _openImagePreview(msg),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 160,
              width: double.infinity,
              color: isDark ? Brand.darkBg : const Color(0xFFE2E8F0),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF0D7A46)
                              .withValues(alpha: isDark ? 0.25 : 0.15),
                          const Color(0xFF0D7A46)
                              .withValues(alpha: isDark ? 0.08 : 0.05),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isDark ? Brand.darkSurface : Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.photo_camera_back_rounded,
                              color: isDark
                                  ? const Color(0xFF86EFAC)
                                  : Brand.green,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            msg.mediaName ?? 'Veterinary Photo',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : Brand.forest,
                            ),
                          ),
                          Text(
                            msg.mediaSize ?? 'High-Res Image',
                            style: TextStyle(
                              fontSize: 10,
                              color: isDark ? Brand.darkMuted : Brand.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.zoom_in_rounded,
                            size: 12,
                            color: Colors.white,
                          ),
                          SizedBox(width: 3),
                          Text(
                            'Tap to view',
                            style: TextStyle(
                              fontSize: 9.5,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoContent(ChatMessage msg) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => _openVideoPreview(msg),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 155,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Center(
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Brand.forest,
                        size: 32,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    right: 8,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            msg.mediaName ?? 'Veterinary Video Clip',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            msg.mediaDuration ?? '0:30',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _savePrescriptionFromChat(VetPrescription rx) async {
    if (_savingPrescriptionIds.contains(rx.id)) return;
    setState(() => _savingPrescriptionIds.add(rx.id));
    try {
      final result = await PrescriptionStorageService.instance
          .savePrescriptionToDevice(
            rx,
            overrideDirectory: widget.overrideStorageDirectory,
          );
      if (!mounted) return;
      setState(() {
        _savingPrescriptionIds.remove(rx.id);
        _savedPrescriptionIds.add(rx.id);
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Prescription saved to device storage (${result.folderLabel}/${result.fileName})',
            ),
            backgroundColor: Brand.forest,
            duration: const Duration(seconds: 5),
          ),
        );
    } catch (e) {
      if (!mounted) return;
      setState(() => _savingPrescriptionIds.remove(rx.id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save prescription: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Widget _buildPrescriptionContent(ChatMessage msg, bool isDark) {
    final rx = msg.prescription;
    if (rx == null) {
      return _buildDocumentContent(msg, isDark);
    }
    final isSaved = _savedPrescriptionIds.contains(rx.id);
    final isSaving = _savingPrescriptionIds.contains(rx.id);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? Brand.darkBg : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? const Color(0xFF166534)
              : Brand.green.withValues(alpha: 0.35),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Official Veterinary Rx Header Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkPale : Brand.forest,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    color: Colors.white,
                    size: 17,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Verified E-Prescription (${rx.id})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '${rx.doctorName} • ${rx.doctorQualification}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 2. Patient & Diagnosis Summary Strip
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkCard : const Color(0xFFF4F8F5),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark
                          ? Brand.darkBorder
                          : const Color(0xFFE2ECE5),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Patient: ${rx.animalName} (${rx.animalSpecies} • ${rx.animalTag})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Farmer: ${rx.farmerName} • Diagnosis: ${rx.condition}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? Brand.darkMuted
                              : const Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 9),

                // 3. Structured Numbered Medications Section
                Text(
                  'Rx Medications (${rx.medications.length})',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.2,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                  ),
                ),
                const SizedBox(height: 6),
                ...rx.medications.asMap().entries.map((entry) {
                  final idx = entry.key + 1;
                  final m = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 19,
                          height: 19,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isDark
                                ? Brand.darkPale
                                : Brand.green.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$idx',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: isDark
                                  ? const Color(0xFF86EFAC)
                                  : Brand.forest,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? Colors.white : Brand.ink,
                                ),
                              ),
                              Text(
                                '${m.dosage}  •  ${m.duration}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? Brand.darkMuted
                                      : const Color(0xFF475569),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                // 4. Doctor Clinical Notes Callout
                if (rx.notes.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF451A03).withValues(alpha: 0.35)
                          : const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: Brand.amber.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      'Notes: ${rx.notes.join(' ')}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? Brand.darkText
                            : const Color(0xFF78350F),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 8),

                // 5. PDF Attachment Metadata Strip
                Row(
                  children: [
                    Icon(
                      Icons.picture_as_pdf_rounded,
                      size: 14,
                      color: isDark
                          ? const Color(0xFFFCA5A5)
                          : const Color(0xFFDC2626),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        rx.pdfFileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // 6. Action Buttons: View Rx & Save Prescription (PDF to Device Storage)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: Key('chat_view_prescription_${rx.id}'),
                        onPressed: () {
                          ScaffoldMessenger.of(context).clearSnackBars();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => VetPrescriptionScreen(
                                prescription: rx,
                                doctor: widget.doctor,
                                farmerLocation: widget.farmerLocation,
                                isReadOnly: true,
                                overrideStorageDirectory:
                                    widget.overrideStorageDirectory,
                              ),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isDark ? Colors.white : Brand.forest,
                          side: BorderSide(
                            color: isDark ? Brand.darkBorder : Brand.green,
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          AppLanguage.t('View Rx'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        key: Key('chat_save_prescription_${rx.id}'),
                        onPressed: isSaving
                            ? null
                            : () => _savePrescriptionFromChat(rx),
                        icon: isSaving
                            ? const SizedBox(
                                width: 13,
                                height: 13,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Icon(
                                isSaved
                                    ? Icons.check_circle_rounded
                                    : Icons.download_rounded,
                                size: 15,
                              ),
                        label: Text(
                          isSaved
                              ? AppLanguage.t('Saved to Device')
                              : AppLanguage.t('Save Prescription'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark
                              ? const Color(0xFF15803D)
                              : Brand.green,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentContent(ChatMessage msg, bool isDark) {
    return GestureDetector(
      onTap: () => _openDocumentPreview(msg),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDark ? Brand.darkBg : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF450A0A)
                    : const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.picture_as_pdf_rounded,
                color: isDark
                    ? const Color(0xFFFCA5A5)
                    : const Color(0xFFDC2626),
                size: 24,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    msg.mediaName ?? 'Veterinary_Document.pdf',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${msg.mediaSize ?? '1.2 MB'} • ${msg.mediaDuration ?? 'PDF'}',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isDark ? Brand.darkMuted : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.download_for_offline_rounded,
              color: isDark ? const Color(0xFF86EFAC) : Brand.green,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationContent(ChatMessage msg, bool isDark) {
    final targetLocation =
        widget.farmerLocation ??
        FarmerLocationDirectory.resolve(
          farmerName: msg.mediaName ?? 'Farmer Farm',
          village: msg.caption,
        );

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FarmerLocationMapScreen(location: targetLocation),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDark ? Brand.darkPale : const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isDark ? const Color(0xFF166534) : const Color(0xFFBBF7D0),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Brand.green.withValues(alpha: isDark ? 0.25 : 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.location_on_rounded,
                color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                size: 22,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    msg.mediaName ?? 'Farm GPS Location',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : Brand.forest,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    msg.caption ?? 'Pinned for doctor emergency barn visit',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isDark ? Brand.darkMuted : const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Tap to open map & directions →',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.directions_rounded,
              color: isDark ? const Color(0xFF86EFAC) : Brand.green,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimalCardContent(ChatMessage msg, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkBg : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: isDark ? Brand.darkPale : Brand.pale,
            child: Icon(
              Icons.pets_rounded,
              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
              size: 18,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  msg.mediaName ?? 'Cow Tag #7801 - Gir Cross',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Verified Animal Health Passport Attached',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: isDark ? Brand.darkMuted : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhatsAppInputBar(bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 6),
      color: isDark ? Brand.darkBg : Colors.transparent,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? Brand.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: isDark ? Border.all(color: Brand.darkBorder) : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.sentiment_satisfied_alt_rounded,
                      color: isDark ? Brand.darkMuted : const Color(0xFF64748B),
                      size: 21,
                    ),
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(),
                    onPressed: () {},
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 2,
                        horizontal: 4,
                      ),
                      child: TextField(
                        controller: _textController,
                        maxLines: 4,
                        minLines: 1,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF0F172A),
                        ),
                        cursorColor: isDark
                            ? const Color(0xFF86EFAC)
                            : Brand.green,
                        decoration: InputDecoration(
                          hintText: 'Type a message...',
                          hintStyle: TextStyle(
                            color: isDark
                                ? Brand.darkMuted
                                : const Color(0xFF94A3B8),
                            fontSize: 13.5,
                          ),
                          filled: false,
                          fillColor: Colors.transparent,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 8,
                          ),
                        ),
                        onSubmitted: (_) => _sendTextMessage(),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.attach_file_rounded,
                      color: isDark ? Brand.darkMuted : const Color(0xFF64748B),
                      size: 21,
                    ),
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(),
                    tooltip: 'Attach Document, Video, or Photo',
                    onPressed: _openWhatsAppAttachmentSheet,
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.camera_alt_rounded,
                      color: isDark ? Brand.darkMuted : const Color(0xFF64748B),
                      size: 21,
                    ),
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(),
                    tooltip: 'Take Photo',
                    onPressed: _openCameraCapture,
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            ),
          ),
          const SizedBox(width: 5),

          GestureDetector(
            onTap: _hasText ? _sendTextMessage : _simulateVoiceNoteOrQuickSend,
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Brand.green,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x330D7A46),
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                _hasText ? Icons.send_rounded : Icons.mic_rounded,
                color: Colors.white,
                size: 21,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _simulateVoiceNoteOrQuickSend() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.mic_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('Hold to record voice note or type text to send.'),
          ],
        ),
        backgroundColor: Brand.forest,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _openWhatsAppAttachmentSheet() {
    final isDark = Brand.isDark(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkBorder : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Row(
                children: [
                  Icon(
                    Icons.attachment_rounded,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppLanguage.tr(
                      en: 'Share with Doctor',
                      mr: 'डॉक्टरांना पाठवा',
                    ),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : Brand.forest,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _attachmentButton(
                    icon: Icons.description_rounded,
                    color: const Color(0xFF7C3AED),
                    label: 'Document',
                    marathi: 'कागदपत्र / PDF',
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(ctx);
                      _selectDocumentModal();
                    },
                  ),
                  _attachmentButton(
                    icon: Icons.videocam_rounded,
                    color: const Color(0xFFD946EF),
                    label: 'Video',
                    marathi: 'व्हिडिओ क्लिप',
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(ctx);
                      _selectVideoModal();
                    },
                  ),
                  _attachmentButton(
                    icon: Icons.image_rounded,
                    color: const Color(0xFF6366F1),
                    label: 'Gallery',
                    marathi: 'फोटो गॅलरी',
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(ctx);
                      _selectImageModal();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _attachmentButton(
                    icon: Icons.camera_alt_rounded,
                    color: const Color(0xFFF43F5E),
                    label: 'Camera',
                    marathi: 'कॅमेरा फोटो',
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(ctx);
                      _openCameraCapture();
                    },
                  ),
                  _attachmentButton(
                    icon: Icons.location_on_rounded,
                    color: const Color(0xFF10B981),
                    label: 'Location',
                    marathi: 'गोठ्याचे स्थान',
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(ctx);
                      _sendLocationModal();
                    },
                  ),
                  _attachmentButton(
                    icon: Icons.pets_rounded,
                    color: const Color(0xFF0D9488),
                    label: 'Animal Card',
                    marathi: 'पशु आरोग्य कार्ड',
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(ctx);
                      _sendAnimalCardModal();
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _attachmentButton({
    required IconData icon,
    required Color color,
    required String label,
    required String marathi,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
          ),
          if (!AppLanguage.isEnglish)
            Text(
              marathi,
              style: TextStyle(
                fontSize: 9.5,
                color: isDark ? Brand.darkMuted : const Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
  }

  void _selectDocumentModal() {
    final isDark = Brand.isDark(context);
    final docs = [
      {
        'name': 'Blood_Serum_Biochemistry_Report_7801.pdf',
        'size': '1.8 MB',
        'desc': 'Complete Blood Count & Liver Enzymes',
      },
      {
        'name': 'Prescription_Emergency_Mastitis_VET1029.pdf',
        'size': '940 KB',
        'desc': 'Verified Dr. Priya Sharma Prescription',
      },
      {
        'name': 'Livestock_Vaccination_Certificate_2026.pdf',
        'size': '1.2 MB',
        'desc': 'FMD & Brucellosis Vaccination Proof',
      },
      {
        'name': 'Animal_Passport_Milk_Production_Record.pdf',
        'size': '2.1 MB',
        'desc': '90-Day Lactation & Breeding Dossier',
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkBorder : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                AppLanguage.tr(
                  en: 'Select Document to Send',
                  mr: 'कागदपत्र निवडा',
                ),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Send veterinary medical reports, prescriptions, or laboratory tests directly in chat.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
              ),
              const SizedBox(height: 12),
              ...docs.map((d) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? Brand.darkBorder : Brand.border,
                    ),
                  ),
                  child: Material(
                    color: isDark ? Brand.darkCard : Brand.cream,
                    borderRadius: BorderRadius.circular(12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                      leading: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF450A0A)
                              : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.picture_as_pdf_rounded,
                          color: isDark
                              ? const Color(0xFFFCA5A5)
                              : const Color(0xFFDC2626),
                          size: 22,
                        ),
                      ),
                      title: Text(
                        d['name']!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                      subtitle: Text(
                        '${d['size']} • ${d['desc']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                      trailing: Icon(
                        Icons.send_rounded,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        size: 18,
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        _confirmAndSendAttachment(
                          type: ChatMessageType.document,
                          mediaName: d['name']!,
                          mediaSize: d['size']!,
                          mediaDuration: '2 Pages',
                          previewIcon: Icons.picture_as_pdf_rounded,
                          accentColor: const Color(0xFFDC2626),
                        );
                      },
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _selectVideoModal() {
    final isDark = Brand.isDark(context);
    final videos = [
      {
        'name': 'Cow_Lameness_Right_Limb_Gait.mp4',
        'size': '16.4 MB',
        'duration': '0:42',
        'desc': 'Walking gait in farm yard',
      },
      {
        'name': 'Udder_Swelling_Inspection_Clip.mp4',
        'size': '11.8 MB',
        'duration': '0:28',
        'desc': 'Close-up quarter palpation',
      },
      {
        'name': 'Rumen_Contraction_Movement.mp4',
        'size': '9.5 MB',
        'duration': '0:22',
        'desc': 'Left paralumbar fossa movements',
      },
      {
        'name': 'Calf_Breathing_Respiration_Check.mp4',
        'size': '13.2 MB',
        'duration': '0:35',
        'desc': 'Rapid shallow breathing review',
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkBorder : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                AppLanguage.tr(
                  en: 'Select Video Clip to Send',
                  mr: 'व्हिडिओ क्लिप निवडा',
                ),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Send livestock movement, milking, or symptom video clips to the veterinarian.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
              ),
              const SizedBox(height: 12),
              ...videos.map((v) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? Brand.darkBorder : Brand.border,
                    ),
                  ),
                  child: Material(
                    color: isDark ? Brand.darkCard : Brand.cream,
                    borderRadius: BorderRadius.circular(12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                      leading: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF500724)
                              : const Color(0xFFFCE7F3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.video_file_rounded,
                          color: isDark
                              ? const Color(0xFFF9A8D4)
                              : const Color(0xFFDB2777),
                          size: 22,
                        ),
                      ),
                      title: Text(
                        v['name']!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                      subtitle: Text(
                        '${v['duration']} • ${v['size']} • ${v['desc']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                      trailing: Icon(
                        Icons.send_rounded,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        size: 18,
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        _confirmAndSendAttachment(
                          type: ChatMessageType.video,
                          mediaName: v['name']!,
                          mediaSize: v['size']!,
                          mediaDuration: v['duration']!,
                          previewIcon: Icons.videocam_rounded,
                          accentColor: const Color(0xFFDB2777),
                        );
                      },
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _selectImageModal() {
    final isDark = Brand.isDark(context);
    final images = [
      {
        'name': 'Hoof_Interdigital_Lesion_CloseUp.jpg',
        'size': '2.6 MB',
        'desc': 'High-resolution photo of foot sole',
      },
      {
        'name': 'Eye_Discharge_Corneal_Opacity.jpg',
        'size': '1.9 MB',
        'desc': 'Conjunctival photo for pinkeye assessment',
      },
      {
        'name': 'Skin_Lumpy_Nodule_Cluster.jpg',
        'size': '3.1 MB',
        'desc': 'Neck and shoulder skin lesion check',
      },
      {
        'name': 'Silage_Fodder_Quality_Sample.jpg',
        'size': '2.2 MB',
        'desc': 'Feed fermentation and moisture photo',
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkBorder : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                AppLanguage.tr(
                  en: 'Select Image from Gallery',
                  mr: 'गॅलरीमधून फोटो निवडा',
                ),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Send clear symptom photos to help doctor diagnose wounds, skin, or eye infections.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
              ),
              const SizedBox(height: 12),
              ...images.map((img) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? Brand.darkBorder : Brand.border,
                    ),
                  ),
                  child: Material(
                    color: isDark ? Brand.darkCard : Brand.cream,
                    borderRadius: BorderRadius.circular(12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                      leading: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E1B4B)
                              : const Color(0xFFE0E7FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.photo_library_rounded,
                          color: isDark
                              ? const Color(0xFFA5B4FC)
                              : const Color(0xFF4F46E5),
                          size: 22,
                        ),
                      ),
                      title: Text(
                        img['name']!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                      subtitle: Text(
                        '${img['size']} • ${img['desc']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                      trailing: Icon(
                        Icons.send_rounded,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        size: 18,
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        _confirmAndSendAttachment(
                          type: ChatMessageType.image,
                          mediaName: img['name']!,
                          mediaSize: img['size']!,
                          previewIcon: Icons.photo_camera_back_rounded,
                          accentColor: const Color(0xFF4F46E5),
                        );
                      },
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _openCameraCapture() {
    _confirmAndSendAttachment(
      type: ChatMessageType.image,
      mediaName:
          'Camera_Live_Capture_${DateTime.now().millisecondsSinceEpoch}.jpg',
      mediaSize: '3.4 MB',
      previewIcon: Icons.camera_alt_rounded,
      accentColor: const Color(0xFFF43F5E),
    );
  }

  void _sendLocationModal() {
    _sendMediaMessage(
      type: ChatMessageType.location,
      mediaName: AppLanguage.tr(
        en: 'Wafgaon Dairy Farm, Khed',
        mr: 'Wafgaon Dairy Farm (कदम गोठा, खेड)',
      ),
      mediaSize: 'GPS Pin: 18.8540° N, 73.9160° E',
      caption: 'Farmer farm location for emergency veterinary home visit.',
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Farm GPS Location shared with doctor!'),
        backgroundColor: Brand.forest,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _sendAnimalCardModal() {
    _sendMediaMessage(
      type: ChatMessageType.animalCard,
      mediaName: 'Cow Tag #7801 (Gir Crossbred - 3 Yrs)',
      mediaSize: 'Daily Yield: 14L • Lactation #2 • Vaccinated',
      caption: 'Digital Animal Health Passport shared from PashuArogya.',
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Animal Health Card shared with doctor!'),
        backgroundColor: Brand.forest,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _confirmAndSendAttachment({
    required ChatMessageType type,
    required String mediaName,
    required String mediaSize,
    String? mediaDuration,
    required IconData previewIcon,
    required Color accentColor,
  }) {
    final isDark = Brand.isDark(context);
    final captionController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            14,
            16,
            MediaQuery.of(ctx).viewInsets.bottom + 18,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkBorder : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(previewIcon, color: accentColor, size: 24),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mediaName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                        Text(
                          '$mediaSize ${mediaDuration != null ? '• $mediaDuration' : ''}',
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
              const SizedBox(height: 14),
              TextField(
                controller: captionController,
                style: TextStyle(color: isDark ? Colors.white : Brand.ink),
                decoration: InputDecoration(
                  hintText: AppLanguage.tr(
                    en: 'Add a caption (e.g. medicine or symptoms)...',
                    mr: 'Add a caption (उदा. औषध किंवा लक्षणांची माहिती)...',
                  ),
                  hintStyle: TextStyle(
                    fontSize: 12.5,
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
                  filled: true,
                  fillColor: isDark ? Brand.darkCard : Brand.cream,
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
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(
                          color: isDark ? Brand.darkBorder : Brand.border,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: isDark ? Colors.white : Brand.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _sendMediaMessage(
                          type: type,
                          mediaName: mediaName,
                          mediaSize: mediaSize,
                          mediaDuration: mediaDuration,
                          caption: captionController.text.trim().isNotEmpty
                              ? captionController.text.trim()
                              : null,
                        );
                      },
                      icon: const Icon(Icons.send_rounded, size: 17),
                      label: Text(AppLanguage.tr(en: 'Send', mr: 'पाठवा')),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Brand.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: const TextStyle(fontWeight: FontWeight.w800),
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

  void _openImagePreview(ChatMessage msg) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              foregroundColor: Colors.white,
              title: Text(
                msg.mediaName ?? 'Photo Preview',
                style: const TextStyle(fontSize: 13.5),
              ),
              actions: [
                IconButton(
                  icon: const Icon(
                    Icons.file_download_outlined,
                    color: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            Container(
              height: 240,
              width: double.infinity,
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.photo_size_select_actual_rounded,
                      color: Brand.green,
                      size: 56,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      msg.mediaName ?? 'Veterinary Photo Inspection',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      msg.caption ?? 'High resolution diagnostic photograph',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Text(
                'Sent at ${_formatTime(msg.timestamp)} • PashuArogya Telehealth Storage',
                style: const TextStyle(color: Colors.white54, fontSize: 10.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openVideoPreview(ChatMessage msg) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: const Color(0xFF0F172A),
        insetPadding: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      msg.mediaName ?? 'Video Inspection',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                height: 190,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(
                      Icons.play_circle_fill_rounded,
                      color: Brand.green,
                      size: 56,
                    ),
                    Positioned(
                      bottom: 8,
                      left: 10,
                      right: 10,
                      child: Row(
                        children: [
                          const Text(
                            '0:14',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: 0.45,
                                backgroundColor: Colors.white24,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Brand.green,
                                ),
                                minHeight: 4,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            msg.mediaDuration ?? '0:35',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                msg.caption ??
                    'Veterinary video playback preview for motion diagnosis.',
                style: const TextStyle(color: Colors.white70, fontSize: 11.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openDocumentPreview(ChatMessage msg) {
    final isDark = Brand.isDark(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkBorder : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF450A0A)
                          : const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.picture_as_pdf_rounded,
                      color: isDark
                          ? const Color(0xFFFCA5A5)
                          : const Color(0xFFDC2626),
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg.mediaName ?? 'Document.pdf',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                        Text(
                          '${msg.mediaSize ?? '1.2 MB'} • ${msg.mediaDuration ?? '2 Pages'} • Verified PDF',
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
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkCard : Brand.cream,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? Brand.darkBorder : Brand.border,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                          size: 15,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'Doctor Digital Signature & Stamp Verified',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFF86EFAC)
                                  : Brand.green,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Contains prescribed livestock medicines, dosages, withdrawal periods, and follow-up clinical instructions.',
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.35,
                        color: isDark ? Brand.darkText : Brand.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () async {
                  Navigator.pop(ctx);
                  try {
                    final saved = await PrescriptionStorageService.instance
                        .saveChatDocumentToDevice(
                          fileName: msg.mediaName ?? 'Prescription.pdf',
                          doctorName: widget.doctor.name,
                          caption: msg.caption ?? '',
                          overrideDirectory: widget.overrideStorageDirectory,
                        );
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Saved ${saved.fileName} to ${saved.folderLabel}',
                        ),
                        backgroundColor: Brand.forest,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Could not save document: $e'),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.download_rounded, size: 17),
                label: const Text('Save Prescription to Device'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  backgroundColor: Brand.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCallDoctorDialog() {
    final isDark = Brand.isDark(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: isDark ? Brand.darkSurface : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(
              Icons.phone_in_talk_rounded,
              color: isDark ? const Color(0xFF86EFAC) : Brand.green,
              size: 22,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Call Veterinarian',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Doctor: ${widget.doctor.name}',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: isDark ? Colors.white : Brand.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Direct Phone: ${widget.doctor.phone}',
              style: TextStyle(
                fontSize: 12.5,
                color: isDark ? Brand.darkMuted : Brand.muted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Hospital: ${widget.doctor.clinic.name}',
              style: TextStyle(
                fontSize: 11.5,
                color: isDark ? Brand.darkMuted : Brand.muted,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : Brand.cream,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark ? Brand.darkBorder : Brand.border,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.access_time_rounded,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                    size: 15,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'Emergency Calls: 24x7 Available for Critical Cases',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: isDark ? Colors.white : Brand.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Starting call to ${widget.doctor.name} (${widget.doctor.phone})...',
                  ),
                  backgroundColor: Brand.forest,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.call_rounded, size: 16),
            label: const Text('Start Call Now'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Brand.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  void _showChatOptionsMenu() {
    final isDark = Brand.isDark(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  Icons.person_outline_rounded,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                ),
                title: Text(
                  'View Doctor Profile & Reviews',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : Brand.ink,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => VetProfileScreen(vet: widget.doctor),
                    ),
                  );
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.map_outlined,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                ),
                title: Text(
                  'View Clinic & Hospital Address on Map',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : Brand.ink,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => VetProfileScreen(vet: widget.doctor),
                    ),
                  );
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.receipt_long_rounded,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                ),
                title: Text(
                  AppLanguage.tr(
                    en: 'View Prescriptions',
                    mr: 'डॉक्टर प्रिस्क्रिप्शन',
                  ),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : Brand.ink,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ConsultationScreen(
                        doctorName: widget.doctor.name,
                        initialTab: 1,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    final min = dt.minute.toString().padLeft(2, '0');
    return '$hour:$min $period';
  }
}
