import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/theme.dart';
import '../utils/calculator_engine.dart';

Future<void> showCalculatorSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    // Scroll-controlled so the sheet may take the height its keypad needs;
    // without it the sheet is capped at half the screen and the bottom row of
    // keys is clipped.
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: Pastels.page,
    barrierColor: const Color(0x6B061633),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    builder: (context) => const CalculatorSheet(),
  );
}

class CalculatorSheet extends StatefulWidget {
  const CalculatorSheet({super.key});

  @override
  State<CalculatorSheet> createState() => _CalculatorSheetState();
}

class _CalculatorSheetState extends State<CalculatorSheet> {
  String _expression = '';
  String? _result;
  bool _justEvaluated = false;

  void _tap(String key) {
    HapticFeedback.selectionClick();
    setState(() {
      switch (key) {
        case 'C':
          _expression = '';
          _result = null;
          _justEvaluated = false;
        case '⌫':
          if (_justEvaluated) {
            _expression = '';
            _result = null;
            _justEvaluated = false;
          } else if (_expression.isNotEmpty) {
            _expression = _expression.substring(0, _expression.length - 1);
            _result = null;
          }
        case '=':
          final value = CalculatorEngine.evaluate(_expression);
          _result = value == null ? 'Error' : CalculatorEngine.format(value);
          _justEvaluated = true;
        default:
          if (_justEvaluated) {
            final isOperator = '+-*/%²'.contains(key);
            if (isOperator && _result != null && _result != 'Error') {
              _expression = _result! + key;
            } else {
              _expression = key;
            }
            _result = null;
            _justEvaluated = false;
          } else {
            _expression += key;
          }
      }
    });
  }

  String get _display {
    if (_result != null) return _result!;
    if (_expression.isEmpty) return '0';
    return _expression.replaceAll('*', '×').replaceAll('/', '÷');
  }

  @override
  Widget build(BuildContext context) {
    // Six rows of fixed 52pt keys plus the display came to more than a short
    // phone gives a bottom sheet, and the last row was clipped behind an
    // overflow stripe.
    //
    // Two things fix it together, and both are needed. The keys are sized from
    // the *screen* rather than from the incoming constraints — a bottom sheet
    // is handed loose constraints, so measuring those just returns the whole
    // screen and computes a height that does not fit. And the whole thing sits
    // in a scroll view, because on a 568pt phone even 44pt keys (the minimum
    // tap target, below which shrinking is worse than scrolling) do not fit,
    // and scrolling a keypad is better than losing a row of it.
    final screenHeight = MediaQuery.sizeOf(context).height;
    const chrome = 200.0; // title, display, spacing and padding
    final keyHeight =
        ((screenHeight * 0.72 - chrome) / _rows.length - 6).clamp(44.0, 56.0);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: screenHeight * 0.78),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD5DBE5),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Calculator',
                  textAlign: TextAlign.center,
                  style: AppTypography.brand(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Pastels.ink,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE6E9F0)),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      _display,
                      maxLines: 1,
                      style: AppTypography.brand(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: Pastels.ink,
                      ).copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                for (final row in _rows)
                  Row(
                    children: [
                      for (final key in row)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: _CalcKey(
                              label: key,
                              height: keyHeight,
                              onTap: () => _tap(key),
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static const _rows = [
    ['C', '√', '²', '⌫'],
    ['(', ')', '%', '/'],
    ['7', '8', '9', '*'],
    ['4', '5', '6', '-'],
    ['1', '2', '3', '+'],
    ['00', '0', '.', '='],
  ];
}

class _CalcKey extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  /// Set by the sheet from the room it actually has.
  final double height;

  const _CalcKey({
    required this.label,
    required this.onTap,
    this.height = 52,
  });

  static const _displayOverrides = {'*': '×', '/': '÷', '²': 'x²'};

  @override
  Widget build(BuildContext context) {
    final isEquals = label == '=';
    final isAction = 'C⌫√²%()'.contains(label);
    final isOperator = '+-*/'.contains(label);

    final Color background;
    final Color foreground;
    if (isEquals) {
      background = AppColors.primary;
      foreground = Colors.white;
    } else if (isOperator || isAction) {
      background = Pastels.sky.fill;
      foreground = Pastels.sky.deep;
    } else {
      background = Colors.white;
      foreground = Pastels.ink;
    }

    return Material(
      color: background,
      shape: StadiumBorder(
        side: isEquals || isOperator || isAction
            ? BorderSide.none
            : const BorderSide(color: Color(0xFFE6E9F0)),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: SizedBox(
          height: height,
          child: Center(
            child: Text(
              _displayOverrides[label] ?? label,
              style: AppTypography.brand(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
