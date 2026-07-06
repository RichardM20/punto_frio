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
    final horizontalPadding = PlatformLayout.isDesktopLayout ? 140.0 : 16.0;
    final topPadding = 16.0;

    return Scaffold(
      backgroundColor: AppDesignColors.background,
      appBar: AppBar(
        title: Text(title),
        leading:
            leading ??
            IconButton(
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Volver',
              onPressed: () => _handleBack(context),
            ),
        actions: actions,
      ),
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          topPadding,
          horizontalPadding,
          PlatformLayout.isDesktopLayout ? 0 : 16,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return PlatformLayout.isDesktopLayout &&
                    constraints.maxWidth > LayoutService.formColumnMaxWidth
                ? SizedBox(
                    width: double.infinity,
                    height: double.infinity,
                    child: bodyWeb,
                  )
                : ResponsivePageWidth(widePadding: 0, child: bodyMobile);
          },
        ),
      ),
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );
  }

  /// Cierra diálogos GetX abiertos y luego sale de la ruta actual.
  void _handleBack(BuildContext context) {
    while (Get.isDialogOpen == true) {
      Get.back<void>();
    }
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    Get.back<void>();
  }
}
