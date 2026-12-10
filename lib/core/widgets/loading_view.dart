import 'package:flutter/material.dart';
import '../constants/app_spacing.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message})
      : _skeleton = false,
        _itemCount = 0;

  const LoadingView.skeleton({super.key, int itemCount = 5})
      : _skeleton = true,
        _itemCount = itemCount,
        message = null;

  final bool _skeleton;
  final int _itemCount;
  final String? message;

  @override
  Widget build(BuildContext context) {
    if (_skeleton) {
      return _SkeletonList(itemCount: _itemCount);
    }

    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(strokeWidth: 2.8),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              message!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SkeletonList extends StatefulWidget {
  const _SkeletonList({required this.itemCount});
  final int itemCount;

  @override
  State<_SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<_SkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final tint = Color.lerp(
          scheme.surfaceContainerLow,
          scheme.surfaceContainerHighest,
          _controller.value,
        )!;
        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.itemCount,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm + 4),
          itemBuilder: (_, __) => Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _Box(width: 140, height: 16, color: tint),
                      _Box(
                        width: 72,
                        height: 22,
                        color: tint,
                        radius: AppSpacing.radiusLg,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm + 4),
                  _Box(width: 180, height: 12, color: tint),
                  const SizedBox(height: AppSpacing.sm),
                  _Box(width: 220, height: 12, color: tint),
                  const SizedBox(height: AppSpacing.sm + 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _Box(width: 110, height: 12, color: tint),
                      _Box(width: 80, height: 12, color: tint),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({
    required this.width,
    required this.height,
    required this.color,
    this.radius = AppSpacing.sm,
  });

  final double width;
  final double height;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
