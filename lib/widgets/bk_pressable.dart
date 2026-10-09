import 'package:flutter/material.dart';

/// Dasar semua tombol: melacak keadaan ditekan tanpa efek riak Material.
class BkPressable extends StatefulWidget {
  const BkPressable({
    super.key,
    required this.builder,
    this.onTap,
    this.semanticLabel,
    this.isButton = true,
  });

  final Widget Function(BuildContext context, bool pressed) builder;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final bool isButton;

  @override
  State<BkPressable> createState() => _BkPressableState();
}

class _BkPressableState extends State<BkPressable> {
  bool _pressed = false;

  void _set(bool v) {
    if (_pressed != v && mounted) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: widget.isButton,
      enabled: enabled,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTapCancel: enabled ? () => _set(false) : null,
        onTap: widget.onTap,
        child: widget.builder(context, _pressed),
      ),
    );
  }
}
