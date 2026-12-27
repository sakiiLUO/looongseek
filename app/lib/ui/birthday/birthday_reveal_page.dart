import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../l10n/l10n.dart';
import '../../state/birthday_state.dart';
import '../common/fade_in.dart';
import '../theme/theme.dart';
import 'birthday_letter.dart';
import 'birthday_video.dart';

/// Stands between the shell and the app on the first launch after the gift is
/// installed, and nowhere else.
///
/// [enabled] is false when a caller injected its own [child] (tests, and the
/// remote/web shells that pass a stand-in): the surprise belongs to the real
/// first run only.
class BirthdayRevealGate extends ConsumerWidget {
  const BirthdayRevealGate({super.key, required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!enabled) return child;
    final state = ref.watch(birthdayProvider);
    if (!state.loaded || state.revealed) return child;
    // The letter is dated the day the app was opened; the flag is written on
    // the first frame that shows it, so a replay keeps the original date.
    final openedOn = state.openedOn == null ? DateTime.now() : (DateTime.tryParse(state.openedOn!) ?? DateTime.now());
    if (state.openedOn == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(birthdayProvider.notifier).rememberOpenedOn(openedOn);
      });
    }
    return BirthdayRevealPage(openedOn: openedOn, onDone: ref.read(birthdayProvider.notifier).markRevealed);
  }
}

/// The birthday letter: a full screen that opens by itself on first launch,
/// says one thing, and then hands the phone back.
///
/// It has no navigation of its own: the only two ways out are the two buttons
/// at the bottom, both of which mark it seen.
class BirthdayRevealPage extends ConsumerStatefulWidget {
  const BirthdayRevealPage({super.key, required this.openedOn, required this.onDone});

  /// The day the app was opened — printed under the signature.
  final DateTime openedOn;

  /// Called once, when either button is pressed.
  final Future<void> Function() onDone;

  @override
  ConsumerState<BirthdayRevealPage> createState() => _BirthdayRevealPageState();
}

class _BirthdayRevealPageState extends ConsumerState<BirthdayRevealPage> {
  bool _leaving = false;

  Future<void> _finish() async {
    if (_leaving) return;
    _leaving = true;
    await widget.onDone();
  }

  /// `2026年11月15日` in Chinese, `November 15, 2026` otherwise.
  String _date(BuildContext context) {
    final locale = Localizations.localeOf(context);
    if (locale.languageCode == 'zh') {
      return '${widget.openedOn.year}年${widget.openedOn.month}月${widget.openedOn.day}日';
    }
    return DateFormat.yMMMMd('en_US').format(widget.openedOn);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = DshColors.of(context);
    // The letter follows the system language on its own (birthday_letter.dart):
    // a new translation does not need the rest of the UI to be translated.
    final letter = letterFor(Localizations.localeOf(context));
    final body = theme.textTheme.bodyMedium?.copyWith(height: 1.85, color: theme.colorScheme.onSurface);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dshSystemOverlay(theme.brightness),
      child: AppBackdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 18, 26, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FadeSlideIn(
                            child: Text(
                              letter.to,
                              style: theme.textTheme.titleMedium?.copyWith(color: colors.textTertiary),
                            ),
                          ),
                          const SizedBox(height: 18),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 120),
                            child: Text(letter.body, style: body),
                          ),
                          const SizedBox(height: 22),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 260),
                            child: Text(
                              letter.closing,
                              style: theme.textTheme.titleMedium?.copyWith(
                                height: 1.7,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 380),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    letter.signature,
                                    style: theme.textTheme.titleSmall?.copyWith(height: 1.5),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _date(context),
                                    style: theme.textTheme.bodySmall?.copyWith(color: colors.textTertiary),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          // The video that came with the letter (built on tap).
                          // Once it has played through it is gone for good; the
                          // letter itself stays replayable.
                          if (!ref.watch(birthdayProvider).videoWatched)
                            FadeSlideIn(
                              delay: const Duration(milliseconds: 460),
                              child: BirthdayVideo(
                                asset: 'assets/birthday/wish.mp4',
                                onFinished: ref.read(birthdayProvider.notifier).markVideoWatched,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  FilledButton(onPressed: _finish, child: Text(l10n.birthdayStart)),
                  const SizedBox(height: 8),
                  TextButton(onPressed: _finish, child: Text(l10n.birthdaySkip)),
                  const SizedBox(height: 4),
                  Text(
                    l10n.birthdayHint,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(color: colors.textTertiary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
