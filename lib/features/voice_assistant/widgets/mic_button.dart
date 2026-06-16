import 'package:flutter/material.dart';

class MicButton extends StatefulWidget {
  const MicButton({
    super.key,
    required this.listening,
    required this.onPressed,
    this.enabled = true,
  });

  final bool listening;
  final VoidCallback onPressed;
  final bool enabled;

  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didUpdateWidget(covariant MicButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.listening && !_pulse.isAnimating) {
      _pulse.repeat();
    } else if (!widget.listening && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.reset();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    if (widget.listening) {
      _pulse.repeat();
    }
    return SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.listening)
            AnimatedBuilder(
              animation: _pulse,
              builder: (context, child) {
                final scale = 1 + _pulse.value * 0.35;
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primary.withValues(alpha: 0.2),
                    ),
                  ),
                );
              },
            ),
          Material(
            color: widget.enabled ? primary : Colors.grey,
            shape: const CircleBorder(),
            elevation: 4,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: widget.enabled ? widget.onPressed : null,
              child: const SizedBox(
                width: 88,
                height: 88,
                child: Icon(Icons.mic, color: Colors.white, size: 40),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
