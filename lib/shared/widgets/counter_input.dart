import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

class CounterInput extends StatefulWidget {
  final double initialValue;
  final ValueChanged<double> onChanged;
  final double? min;
  final double? max;
  final bool enabled;

  /// Optional tint for the field (background + border) to visually
  /// distinguish inputs, e.g. Pricing vs SPK.
  final Color? accent;

  const CounterInput({
    super.key,
    required this.initialValue,
    required this.onChanged,
    this.min,
    this.max,
    this.enabled = true,
    this.accent,
  });

  @override
  State<CounterInput> createState() => _CounterInputState();
}

class _CounterInputState extends State<CounterInput> {
  late double _value;
  late TextEditingController _controller;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
    _controller = TextEditingController(text: _formatValue(_value));
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant CounterInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue &&
        widget.initialValue != _value) {
      _value = widget.initialValue;
      if (!_focusNode.hasFocus) {
        final newText = _formatValue(_value);
        _controller.value = TextEditingValue(
          text: newText,
          selection: TextSelection.collapsed(offset: newText.length),
        );
      }
    }
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) {
      _clampValue();
    }
  }

  void _clampValue() {
    double clamped = _value;
    final minVal = widget.min ?? 0.0;
    if (clamped < minVal) clamped = minVal;
    if (widget.max != null && clamped > widget.max!) clamped = widget.max!;

    if (clamped != _value || _controller.text != _formatValue(clamped)) {
      setState(() {
        _value = clamped;
        final newText = _formatValue(_value);
        _controller.value = TextEditingValue(
          text: newText,
          selection: TextSelection.collapsed(offset: newText.length),
        );
      });
      widget.onChanged(_value);
    }
  }

  String _formatValue(double value) {
    return value == value.toInt() ? value.toInt().toString() : value.toString();
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _updateValue(double newValue) {
    if (widget.min != null) {
      if (newValue < widget.min!) return;
    } else {
      if (newValue < 0) return;
    }

    if (widget.max != null && newValue > widget.max!) return;

    setState(() {
      _value = newValue;
      final newText = _formatValue(_value);
      _controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length),
      );
    });
    widget.onChanged(_value);
  }

  @override
  Widget build(BuildContext context) {
    // Thin left divider separates each column of the pricing table.
    return Container(
      padding: const EdgeInsets.only(left: 8.0),
      decoration: const BoxDecoration(
        border: Border(
          left: BorderSide(color: AppColors.borderStrong, width: 1.5),
        ),
      ),
      child: _buildCounter(),
    );
  }

  Widget _buildCounter() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _CounterButton(
          icon: Icons.remove_rounded,
          color: widget.enabled ? AppColors.err : AppColors.muted,
          onPressed: widget.enabled ? () => _updateValue(_value - 1) : null,
        ),
        Expanded(
          child: Container(
            height: 34.0,
            margin: const EdgeInsets.symmetric(horizontal: 6.0),
            decoration: BoxDecoration(
              color: widget.accent != null
                  ? widget.accent!.withValues(alpha: 0.08)
                  : AppColors.subtle,
              border: Border.all(
                color: widget.accent != null
                    ? widget.accent!.withValues(alpha: 0.5)
                    : AppColors.borderStrong,
                width: 1.5,
              ),
              borderRadius: AppRadius.borderSm,
            ),
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              enabled: widget.enabled,
              textAlign: TextAlign.center,
              textAlignVertical: TextAlignVertical.center,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13.0,
                color: widget.enabled ? AppColors.text : AppColors.muted,
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (val) {
                final parsed = double.tryParse(val) ?? 0;
                _value = parsed;
                widget.onChanged(_value);
              },
              decoration: const InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
        ),
        _CounterButton(
          icon: Icons.add_rounded,
          color: widget.enabled ? AppColors.success : AppColors.muted,
          onPressed: widget.enabled ? () => _updateValue(_value + 1) : null,
        ),
      ],
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  const _CounterButton({
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.15),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Icon(icon, color: color, size: 16.0),
        ),
      ),
    );
  }
}
