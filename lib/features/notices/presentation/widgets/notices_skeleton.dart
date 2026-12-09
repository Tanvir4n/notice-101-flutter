import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Pulsing skeleton placeholders shown while notices are loading.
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
          separatorBuilder: (_, __) => SizedBox(height: tokens.spaceMd),
          itemBuilder: (_, index) {
            return Container(
              padding: EdgeInsets.all(tokens.spaceMd + 2),
              decoration: BoxDecoration(
                color: tokens.surfaceCard,
                borderRadius: BorderRadius.circular(tokens.cardRadius),
                border: Border.all(color: tokens.readBorder),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  SizedBox(width: tokens.spaceMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 14,
                          width: index.isEven ? 180 : 140,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ),
                        SizedBox(height: tokens.spaceSm),
                        Container(
                          height: 12,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        SizedBox(height: tokens.spaceXs + 2),
                        Container(
                          height: 11,
                          width: 110,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
