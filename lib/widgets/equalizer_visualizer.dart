import 'dart:math';
import 'package:flutter/material.dart';

class EqualizerVisualizer extends StatefulWidget {
  final bool isPlaying;
  final int barCount;
  final double height;
  final Color color;

  const EqualizerVisualizer({
    super.key,
    required this.isPlaying,
    this.barCount = 4,
    this.height = 16,
    this.color = const Color(0xFF00A3FF),
  });

  @override
  State<EqualizerVisualizer> createState() => _EqualizerVisualizerState();
}

class _EqualizerVisualizerState extends State<EqualizerVisualizer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final Random _random = Random();
  late List<double> _targetHeights;

  @override
  void initState() {
    super.initState();
    _targetHeights = List.generate(widget.barCount, (_) => _random.nextDouble());
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    )..addListener(() {
        if (mounted) setState(() {});
      });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _targetHeights = List.generate(widget.barCount, (_) => 0.2 + _random.nextDouble() * 0.8);
        _controller.reverse();
      } else if (status == AnimationStatus.dismissed) {
        _targetHeights = List.generate(widget.barCount, (_) => 0.2 + _random.nextDouble() * 0.8);
        if (widget.isPlaying) {
          _controller.forward();
        }
      }
    });

    if (widget.isPlaying) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant EqualizerVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !oldWidget.isPlaying) {
      _controller.forward();
    } else if (!widget.isPlaying && oldWidget.isPlaying) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(widget.barCount, (index) {
          final factor = widget.isPlaying ? (_targetHeights[index] * _controller.value).clamp(0.15, 1.0) : 0.2;
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            width: 3.2,
            height: widget.height * factor,
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(2),
              boxShadow: widget.isPlaying
                  ? [
                      BoxShadow(
                        color: widget.color.withValues(alpha: 0.6),
                        blurRadius: 4,
                        spreadRadius: 0.5,
                      ),
                    ]
                  : null,
            ),
          );
        }),
      ),
    );
  }
}
