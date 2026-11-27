import 'package:flutter/foundation.dart';
import 'fake_ai_speech_stub.dart'
    if (dart.library.js_interop) 'fake_ai_speech_web.dart';

class FakeAiVoiceService {
  FakeAiVoiceService._();
  static final FakeAiVoiceService instance = FakeAiVoiceService._();

  static const String openingLine =
      'Hello, kahan hai tu? Ek zaroori kaam aa gaya hai, tujhe abhi thodi der mein yahan aana padega.';

  static const List<String> quickDistractionLines = <String>[
    'Bhai jaldi nikal, main tera wait kar raha hoon.',
    'Kya hua? Sab theek hai na? Bol jaldi.',
    'Theek hai, main yahin hoon, tu bas aaram se nikal aur aaja.',
  ];

  int _turnIndex = 0;

  String generateRahulReply(String userInput) {
    final q = userInput.toLowerCase().trim();

    if (q.isEmpty) {
      final fallback = <String>[
        'Haan bhai, sun raha hoon... bol kya scene hai?',
        'Hello? Awaaz aa rahi hai na? Tu kahan hai abhi?',
        'Jaldi bata yaar, main yahan wait kar raha hoon.',
      ];
      final line = fallback[_turnIndex % fallback.length];
      _turnIndex++;
      return line;
    }

    if (q.contains('kahan') || q.contains('kidhar') || q.contains('location') || q.contains('ghar')) {
      return 'Main abhi aas-paas hi hoon, bas 10-15 minute mein pahunch jaunga. Tu apna bata, tu abhi kahan hai?';
    }

    if (q.contains('kaam') || q.contains('kya hua') || q.contains('kyun') || q.contains('problem') || q.contains('issue')) {
      return 'Yahan ek urgent kaam phas gaya hai, isliye teri zaroorat padegi. Zyada der mat kar, nikal ja.';
    }

    if (q.contains('aa raha') || q.contains('nikal') || q.contains('theek hai') || q.contains('ok') || q.contains('haan')) {
      return 'Sahi hai, jaldi aa ja. Main line par hi hoon, kuch lage toh turant bol.';
    }

    if (q.contains('ruk') || q.contains('wait') || q.contains('time') || q.contains('minute')) {
      return 'Theek hai, main rukta hoon. Bas jaldi pahunchna, der mat karna.';
    }

    final replies = <String>[
      'Hmm, samajh gaya. Tu bas apna dhyan rakh aur jaldi nikal.',
      'Achha aisa hai? Theek hai, main yahin hoon, tu aage bata.',
      'Sahi hai bhai, koi tension nahi. Jaldi milte hain.',
    ];
    final line = replies[_turnIndex % replies.length];
    _turnIndex++;
    return line;
  }

  void speakSentencesWithPause(
    String fullText, {
    bool muted = false,
    void Function(String spokenChunk, bool finishedAll)? onChunkUpdate,
  }) {
    final cleaned = fullText.trim();
    if (cleaned.isEmpty) {
      onChunkUpdate?.call('', true);
      return;
    }

    if (muted || !kIsWeb) {
      onChunkUpdate?.call(cleaned, true);
      return;
    }

    final parts = cleaned
        .split(RegExp(r'(?<=[.?!])\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (parts.isEmpty) {
      onChunkUpdate?.call(cleaned, true);
      return;
    }

    _speakPartAt(parts, 0, onChunkUpdate);
  }

  void _speakPartAt(
    List<String> parts,
    int index,
    void Function(String spokenChunk, bool finishedAll)? onChunkUpdate,
  ) {
    if (index >= parts.length) {
      onChunkUpdate?.call('', true);
      return;
    }

    final currentChunk = parts[index];
    onChunkUpdate?.call(currentChunk, false);
    speakWebLine(currentChunk);

    final delayMs = (currentChunk.length * 65 + 750).clamp(1400, 4200);
    Future<void>.delayed(Duration(milliseconds: delayMs), () {
      _speakPartAt(parts, index + 1, onChunkUpdate);
    });
  }

  void stopSpeaking() {
    if (kIsWeb) {
      stopWebSpeech();
    }
  }

  void resetConversation() {
    _turnIndex = 0;
    stopSpeaking();
  }
}
