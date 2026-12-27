import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether the first-run birthday surprise has been shown on this phone.
///
/// It is a one-time page: the whole point is that it arrives once, unasked, and
/// never again. `设置 › 关于` can replay it, so the flag records "seen", not
/// "do not allow" — the page itself is still reachable from settings.
///
/// The video is stricter: it is consumed. Watching it to the end removes it for
/// good, while the letter stays replayable — a thing you can only receive once,
/// inside a thing you can read again.
class BirthdayState {
  const BirthdayState({
    this.loaded = false,
    this.revealed = false,
    this.openedOn,
    this.videoWatched = false,
  });

  /// Preferences have been read; the gate waits for this before deciding, so a
  /// phone that has seen it never flashes the page for a frame.
  final bool loaded;

  /// The letter was shown (or dismissed) once already.
  final bool revealed;

  /// The day the app was first opened after the gift arrived, `yyyy-MM-dd`.
  /// The letter is dated with it, not with the day it is read again.
  final String? openedOn;

  /// The video played through. Its card is gone from then on.
  final bool videoWatched;

  BirthdayState copyWith({bool? loaded, bool? revealed, String? openedOn, bool? videoWatched}) => BirthdayState(
    loaded: loaded ?? this.loaded,
    revealed: revealed ?? this.revealed,
    openedOn: openedOn ?? this.openedOn,
    videoWatched: videoWatched ?? this.videoWatched,
  );
}

class BirthdayController extends Notifier<BirthdayState> {
  /// Versioned: a later gift (a second birthday, a different message) can bump
  /// the suffix and appear again without touching this code.
  static const _seenKey = 'birthday_reveal_seen_v1';

  /// Written once, on the first launch that shows the letter.
  static const _openedKey = 'birthday_opened_on_v1';

  /// Set when the video reaches its end; the card never comes back.
  static const _videoKey = 'birthday_video_watched_v1';

  @override
  BirthdayState build() {
    _load();
    return const BirthdayState();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!ref.mounted) return;
      state = BirthdayState(
        loaded: true,
        revealed: prefs.getBool(_seenKey) ?? false,
        openedOn: prefs.getString(_openedKey),
        videoWatched: prefs.getBool(_videoKey) ?? false,
      );
    } catch (_) {
      // Preferences unavailable: skip the surprise rather than block the app.
      if (ref.mounted) state = const BirthdayState(loaded: true, revealed: true);
    }
  }

  /// The day the app was opened, kept for the date under the signature.
  Future<void> rememberOpenedOn(DateTime now) async {
    if (state.openedOn != null) return;
    final value = _isoDate(now);
    state = state.copyWith(openedOn: value);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_openedKey, value);
    } catch (_) {}
  }

  Future<void> markRevealed() async {
    if (state.revealed) return;
    state = state.copyWith(revealed: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_seenKey, true);
    } catch (_) {}
  }

  /// The video reached its end: remember that, so it is never offered again.
  Future<void> markVideoWatched() async {
    if (state.videoWatched) return;
    state = state.copyWith(videoWatched: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_videoKey, true);
    } catch (_) {}
  }

  /// `设置 › 关于` plays it again, dated as it was the first time. The letter
  /// comes back; a watched video does not.
  Future<void> replay() async {
    state = state.copyWith(revealed: false);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_seenKey);
    } catch (_) {}
  }

  static String _isoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

final birthdayProvider = NotifierProvider<BirthdayController, BirthdayState>(BirthdayController.new);
