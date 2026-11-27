import 'dart:async';
import 'package:flutter/material.dart';
import '../services/fake_ai_voice_service.dart';
import '../services/fake_call_service.dart';

class FakeCallScreen extends StatefulWidget {
  final String callerName;
  final String callerNumber;

  const FakeCallScreen({
    super.key,
    this.callerName = 'RAHUL',
    this.callerNumber = '+91 98XXX XXXXX',
  });

  @override
  State<FakeCallScreen> createState() => _FakeCallScreenState();
}

class _FakeCallScreenState extends State<FakeCallScreen> {
  bool _isConnected = false;
  bool _isMuted = false;
  bool _isSpeakerOn = true;
  bool _aiSpeaking = false;
  int _secondsElapsed = 0;
  String _lastAiCaption = 'Incoming call from Rahul...';

  final TextEditingController _userReplyController = TextEditingController();

  Timer? _callTimer;
  Timer? _autoStartTimer;

  @override
  void initState() {
    super.initState();
    FakeAiVoiceService.instance.resetConversation();
    FakeCallService.instance.startRingtone();
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    _autoStartTimer?.cancel();
    _userReplyController.dispose();
    FakeCallService.instance.stopRingtone();
    FakeAiVoiceService.instance.stopSpeaking();
    super.dispose();
  }

  void _playRahulText(String text) {
    final clean = text.trim();
    if (!_isConnected || clean.isEmpty) return;

    setState(() {
      _aiSpeaking = !_isMuted;
      _lastAiCaption = 'Rahul: "$clean"';
    });

    FakeAiVoiceService.instance.speakSentencesWithPause(
      clean,
      muted: _isMuted,
      onChunkUpdate: (chunk, finishedAll) {
        if (!mounted) return;
        setState(() {
          if (chunk.isNotEmpty) {
            _lastAiCaption = 'Rahul: "$chunk"';
          }
          if (finishedAll) {
            _aiSpeaking = false;
          }
        });
      },
    );
  }

  void _sendUserReplyAndGetRahulResponse(String userText) {
    final trimmed = userText.trim();
    if (!_isConnected) return;
    final rahulReply = FakeAiVoiceService.instance.generateRahulReply(trimmed);
    _userReplyController.clear();
    _playRahulText(rahulReply);
  }

  void _acceptCall() {
    FakeCallService.instance.stopRingtone();
    setState(() {
      _isConnected = true;
      _secondsElapsed = 0;
      _lastAiCaption = 'Rahul connecting...';
    });

    _callTimer?.cancel();
    _callTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _secondsElapsed++);
    });

    _autoStartTimer?.cancel();
    _autoStartTimer = Timer(const Duration(milliseconds: 650), () {
      if (!mounted || !_isConnected) return;
      _playRahulText(FakeAiVoiceService.openingLine);
    });
  }

  void _endOrDeclineCall() {
    _callTimer?.cancel();
    _autoStartTimer?.cancel();
    FakeCallService.instance.stopRingtone();
    FakeAiVoiceService.instance.stopSpeaking();
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  String _formattedDuration() {
    final mins = (_secondsElapsed ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsElapsed % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  Widget _buildCallActionButton({
    required IconData icon,
    required String label,
    required Color circleColor,
    required VoidCallback onTap,
    Color iconColor = Colors.white,
    bool active = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(36),
          onTap: onTap,
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? Colors.white : circleColor,
              border: Border.all(
                color: active ? const Color(0xFF00F0FF) : Colors.white24,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: circleColor.withValues(alpha: 0.35),
                  blurRadius: 14,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Icon(
              icon,
              size: 25,
              color: active ? const Color(0xFF070B12) : iconColor,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor: const Color(0xFF060A11),
      body: SizedBox(
        width: screenSize.width,
        height: screenSize.height,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF0E1829),
                Color(0xFF060A11),
                Color(0xFF04070C),
              ],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                      minWidth: constraints.maxWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 22,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: _isConnected
                                        ? const Color(0xFF00E676)
                                        : const Color(0xFF00F0FF),
                                  ),
                                ),
                                child: Text(
                                  _isConnected
                                      ? (_aiSpeaking
                                          ? 'RAHUL SPEAKING • ${_formattedDuration()}'
                                          : 'CONNECTED • ${_formattedDuration()}')
                                      : 'INCOMING VOICE CALL',
                                  style: TextStyle(
                                    color: _isConnected
                                        ? const Color(0xFF69F0AE)
                                        : const Color(0xFF00F0FF),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                              Container(
                                width: 96,
                                height: 96,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF152238),
                                  border: Border.all(
                                    color: _aiSpeaking
                                        ? const Color(0xFF00F0FF)
                                        : (_isConnected
                                            ? const Color(0xFF69F0AE)
                                            : const Color(0xFF00F0FF)),
                                    width: _aiSpeaking ? 3.5 : 2.5,
                                  ),
                                ),
                                child: Icon(
                                  _aiSpeaking
                                      ? Icons.record_voice_over
                                      : Icons.person,
                                  size: 52,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                widget.callerName,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.callerNumber,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white60,
                                  fontSize: 14,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 14),
                              if (_isConnected) ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.05),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: Colors.white12),
                                  ),
                                  child: Text(
                                    _lastAiCaption,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _userReplyController,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                        ),
                                        onSubmitted: (val) =>
                                            _sendUserReplyAndGetRahulResponse(
                                          val,
                                        ),
                                        decoration: InputDecoration(
                                          hintText:
                                              'Aap kya bole? (jaise: Main nikal raha hoon)',
                                          hintStyle: const TextStyle(
                                            color: Colors.white38,
                                            fontSize: 12,
                                          ),
                                          filled: true,
                                          fillColor: Colors.white
                                              .withValues(alpha: 0.06),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: const BorderSide(
                                              color: Colors.white24,
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: const BorderSide(
                                              color: Colors.white24,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF00F0FF),
                                        foregroundColor: const Color(0xFF060A11),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      onPressed: () =>
                                          _sendUserReplyAndGetRahulResponse(
                                        _userReplyController.text,
                                      ),
                                      child: const Text(
                                        'REPLY',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  alignment: WrapAlignment.center,
                                  children: FakeAiVoiceService
                                      .quickDistractionLines
                                      .map(
                                    (preset) => ActionChip(
                                      backgroundColor:
                                          const Color(0xFF122338),
                                      side: const BorderSide(
                                        color: Colors.white24,
                                      ),
                                      label: Text(
                                        preset,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 11,
                                        ),
                                      ),
                                      onPressed: () => _playRahulText(preset),
                                    ),
                                  )
                                      .toList(),
                                ),
                              ] else
                                const Text(
                                  'Classic Ringtone • Tap Accept to Answer',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white54,
                                    fontSize: 13,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          if (!_isConnected)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildCallActionButton(
                                  icon: Icons.call_end,
                                  label: 'DECLINE',
                                  circleColor: const Color(0xFFE53935),
                                  onTap: _endOrDeclineCall,
                                ),
                                _buildCallActionButton(
                                  icon: Icons.call,
                                  label: 'ACCEPT',
                                  circleColor: const Color(0xFF00C853),
                                  onTap: _acceptCall,
                                ),
                              ],
                            )
                          else
                            Column(
                              children: [
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 22,
                                  runSpacing: 14,
                                  children: [
                                    _buildCallActionButton(
                                      icon: _isMuted
                                          ? Icons.mic_off
                                          : Icons.mic,
                                      label: _isMuted ? 'UNMUTE' : 'MUTE',
                                      circleColor: const Color(0xFF1A2639),
                                      active: _isMuted,
                                      onTap: () {
                                        final nextMute = !_isMuted;
                                        if (nextMute) {
                                          FakeAiVoiceService.instance
                                              .stopSpeaking();
                                        }
                                        setState(() {
                                          _isMuted = nextMute;
                                          if (nextMute) _aiSpeaking = false;
                                        });
                                      },
                                    ),
                                    _buildCallActionButton(
                                      icon: Icons.replay,
                                      label: 'REPEAT',
                                      circleColor: const Color(0xFF123347),
                                      onTap: () => _playRahulText(
                                        FakeAiVoiceService.openingLine,
                                      ),
                                    ),
                                    _buildCallActionButton(
                                      icon: _isSpeakerOn
                                          ? Icons.volume_up
                                          : Icons.hearing,
                                      label: 'SPEAKER',
                                      circleColor: const Color(0xFF1A2639),
                                      active: _isSpeakerOn,
                                      onTap: () => setState(
                                        () => _isSpeakerOn = !_isSpeakerOn,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                _buildCallActionButton(
                                  icon: Icons.call_end,
                                  label: 'END CALL',
                                  circleColor: const Color(0xFFE53935),
                                  onTap: _endOrDeclineCall,
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
