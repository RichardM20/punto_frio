import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

class CustomScaffold extends StatelessWidget {
  const CustomScaffold({
    super.key,
    this.title = "Title",
    this.leading,
    this.actions,
    required this.bodyMobile,
    required this.bodyWeb,
    this.bottomNavigationBar,
    this.floatingActionButton,
  });
  final String title;
  final Widget? leading;
  final List<Widget>? actions;
  final Widget bodyMobile;
  final Widget bodyWeb;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: isSkiaWeb
          ? null
          : AppBar(
              title: Text(title),
              leading:
                  leading ??
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: Get.back,
                  ),
              actions: actions,
            ),
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          isSkiaWeb ? 140 : 16,
          isSkiaWeb ? 42 : 16,
          isSkiaWeb ? 140 : 16,
          isSkiaWeb ? 72 : 16,
        ),
        child: isSkiaWeb ? bodyWeb : ResponsivePageWidth(child: bodyMobile),
      ),
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );
  }
}
