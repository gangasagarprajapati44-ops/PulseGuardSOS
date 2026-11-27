import 'dart:async';
import 'package:flutter/material.dart';
import '../services/fake_call_service.dart';

class FakeCallScreen extends StatefulWidget {
  final String callerName;
  final String callerNumber;

  const FakeCallScreen({
    super.key,
    this.callerName = 'DAD',
    this.callerNumber = '+91 98XXX XXXXX',
  });

  @override
  State<FakeCallScreen> createState() => _FakeCallScreenState();
}

class _FakeCallScreenState extends State<FakeCallScreen> {
  bool _isConnected = false;
  bool _isMuted = false;
  bool _isSpeakerOn = false;
  int _secondsElapsed = 0;
  Timer? _callTimer;

  @override
  void initState() {
    super.initState();
    FakeCallService.instance.startRingtone();
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    FakeCallService.instance.stopRingtone();
    super.dispose();
  }

  void _acceptCall() {
    FakeCallService.instance.stopRingtone();
    setState(() {
      _isConnected = true;
      _secondsElapsed = 0;
    });
    _callTimer?.cancel();
    _callTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _secondsElapsed++);
    });
  }

  void _endOrDeclineCall() {
    _callTimer?.cancel();
    FakeCallService.instance.stopRingtone();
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
            width: 64,
            height: 64,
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
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Icon(
              icon,
              size: 28,
              color: active ? const Color(0xFF070B12) : iconColor,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060A11),
      body: SizedBox.expand(
        child: Container(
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
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 28,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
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
                                      ? 'CONNECTED • ${_formattedDuration()}'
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
                              const SizedBox(height: 28),
                              Container(
                                width: 108,
                                height: 108,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF152238),
                                  border: Border.all(
                                    color: _isConnected
                                        ? const Color(0xFF69F0AE)
                                        : const Color(0xFF00F0FF),
                                    width: 2.5,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.person,
                                  size: 58,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                widget.callerName,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget.callerNumber,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white60,
                                  fontSize: 15,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                _isConnected
                                    ? (_isMuted ? 'Microphone Muted' : 'Audio Active')
                                    : 'Classic Ringtone • Tap Accept to Answer',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 36),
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
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    _buildCallActionButton(
                                      icon: _isMuted
                                          ? Icons.mic_off
                                          : Icons.mic,
                                      label: _isMuted ? 'UNMUTE' : 'MUTE',
                                      circleColor: const Color(0xFF1A2639),
                                      active: _isMuted,
                                      onTap: () => setState(
                                        () => _isMuted = !_isMuted,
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
                                const SizedBox(height: 28),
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
