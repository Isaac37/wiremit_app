import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'dimens.dart';
import 'theme.dart';

/// 6-digit code. One real (invisible) text field drawn as boxes, so paste,
/// SMS autofill and screen readers all work. Label above, error below.
class WmCodeInput extends StatelessWidget {
  const WmCodeInput({
    super.key,
    required this.controller,
    this.label = 'Verification code',
    this.error,
    this.enabled = true,
    this.length = 6,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String label;
  final String? error;
  final bool enabled;
  final int length;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: context.text.caption.copyWith(color: c.textPrimary)),
        const SizedBox(height: WmSpace.xs),
        Stack(
          children: [
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => Row(
                children: [
                  for (var i = 0; i < length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _box(context, i),
                      ),
                    ),
                ],
              ),
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                alwaysIncludeSemantics: true,
                child: Semantics(
                  label: '$label, $length digits',
                  child: TextField(
                    controller: controller,
                    enabled: enabled,
                    autofocus: autofocus,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(length),
                    ],
                    showCursor: false,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      counterText: '',
                      isCollapsed: true,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: WmSpace.xs),
            child: Semantics(
              liveRegion: true,
              child: Text(
                error!,
                style: context.text.caption.copyWith(color: c.error),
              ),
            ),
          ),
      ],
    );
  }

  Widget _box(BuildContext context, int i) {
    final c = context.colors;
    final text = controller.text;
    final active = i == text.length;
    return AnimatedContainer(
      duration: WmMotion.of(context),
      constraints: const BoxConstraints(minHeight: 56),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: enabled ? c.surface : c.surfaceMuted,
        borderRadius: WmRadius.input,
        border: Border.all(
          width: active || error != null ? 2 : 1.5,
          color: error != null
              ? c.error
              : (active
                    ? c.primary
                    : (i < text.length ? c.textPrimary : c.borderStrong)),
        ),
      ),
      child: Text(i < text.length ? text[i] : '', style: context.text.title),
    );
  }
}
