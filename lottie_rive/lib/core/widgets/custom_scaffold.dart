import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';

class CustomScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final bool isScrollable;
  final EdgeInsetsGeometry padding;
  final Alignment alignment;

  const CustomScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.isScrollable = false,
    this.alignment = Alignment.topCenter,
    this.padding = const EdgeInsets.all(AppSpacing.screenPadding),
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      body: SafeArea(
        top: appBar == null,
        child: isScrollable
            ? LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Padding(
                        padding: padding,
                        child: Align(alignment: alignment, child: body),
                      ),
                    ),
                  );
                },
              )
            : Padding(padding: padding, child: body),
      ),
    );
  }
}
