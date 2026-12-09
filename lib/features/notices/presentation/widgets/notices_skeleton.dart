import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Pulsing skeleton placeholders matching the Loading wireframe.
class NoticesSkeletonList extends StatefulWidget {
  const NoticesSkeletonList({super.key});

  @override
  State<NoticesSkeletonList> createState() => _NoticesSkeletonListState();
}

class _NoticesSkeletonListState extends State<NoticesSkeletonList>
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
    final tokens = context.noticeTokens;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final color = Color.lerp(
          tokens.skeletonBase,
          tokens.skeletonHighlight,
          _controller.value,
        )!;

        return ListView.separated(
          padding: EdgeInsets.fromLTRB(
            tokens.spaceLg,
            tokens.spaceSm,
            tokens.spaceLg,
            tokens.spaceXl,
          ),
          itemCount: 5,
          separatorBuilder: (_, __) => SizedBox(height: tokens.spaceLg),
          itemBuilder: (_, __) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                SizedBox(width: tokens.spaceMd + 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 13,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      SizedBox(height: tokens.spaceSm + 2),
                      FractionallySizedBox(
                        widthFactor: 0.62,
                        child: Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
