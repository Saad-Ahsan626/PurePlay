import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// The frame of a full list: title, search, options and "Scan again".
class MediaListScaffold extends StatelessWidget {
  const MediaListScaffold({
    super.key,
    required this.title,
    required this.search,
    required this.options,
    required this.onScanAgain,
    required this.sliver,
    this.bottom,
  });

  final String title;
  final Widget search;
  final List<Widget> options;
  final Future<void> Function() onScanAgain;
  final Widget sliver;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    const side = EdgeInsets.symmetric(horizontal: AppSpacing.lg);
    return Scaffold(
      bottomNavigationBar: bottom,
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'Scan again',
            onPressed: onScanAgain,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: side, child: search),
          Padding(
            padding: side,
            child: Wrap(spacing: AppSpacing.xl, children: options),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: onScanAgain,
              child: Scrollbar(
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverPadding(padding: side, sliver: sliver),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height:
                            MediaQuery.paddingOf(context).bottom +
                            AppSpacing.xl,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
