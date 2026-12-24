import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../logic/amount_input.dart';

/// A text field for an amount of money.
///
/// It reads what is typed the way the app's language writes numbers
/// ([amountIn]) and says so under the field when the text is no number, so a
/// form that refuses the value does not leave the user guessing. A number
/// still being typed (`1,234,5` on the way to `1,234,567`) is given time until
/// the user submits it or leaves the field. An empty field is no error; the
/// form decides whether it needs a value.
class AmountField extends StatefulWidget {
  const AmountField({
    super.key,
    required this.controller,
    this.decoration = const InputDecoration(),
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final InputDecoration decoration;
  final FocusNode? focusNode;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// The amount typed into [controller], or null when it is empty or no
  /// number ([refuses] tells the two apart).
  static double? amountIn(
    BuildContext context,
    TextEditingController controller,
  ) => parseAmount(
    controller.text,
    decimalSeparator: context.formats.decimalSeparator,
  );

  /// Whether a form must not save because [controller] holds text that is no
  /// number. The field then loses the focus, so it shows its error even for a
  /// number left half-typed.
  static bool refuses(BuildContext context, TextEditingController controller) {
    if (!_isInvalid(context, controller)) return false;
    FocusManager.instance.primaryFocus?.unfocus();
    return true;
  }

  static bool _isInvalid(
    BuildContext context,
    TextEditingController controller,
  ) =>
      controller.text.trim().isNotEmpty &&
      amountIn(context, controller) == null;

  @override
  State<AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<AmountField> {
  /// The text as last typed, until it is submitted or the field left.
  String? _typing;

  bool _showsError(BuildContext context) {
    if (!AmountField._isInvalid(context, widget.controller)) return false;
    final text = widget.controller.text;
    return text != _typing ||
        !mayBecomeAmount(
          text,
          decimalSeparator: context.formats.decimalSeparator,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) {
        if (!focused) setState(() => _typing = null);
      },
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) => TextField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          decoration: widget.decoration.copyWith(
            errorText: _showsError(context)
                ? context.l10n.commonAmountInvalid(
                    example: context.formats.amount().format(1234.5),
                  )
                : null,
            errorMaxLines: 3,
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: widget.textInputAction,
          onChanged: (text) {
            setState(() => _typing = text);
            widget.onChanged?.call(text);
          },
          onSubmitted: (text) {
            setState(() => _typing = null);
            widget.onSubmitted?.call(text);
          },
        ),
      ),
    );
  }
}
