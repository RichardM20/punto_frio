import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/auth/authorization_service.dart';
import 'package:punto_frio_donde_angel/core/auth/role_capabilities.dart';
import 'package:punto_frio_donde_angel/core/utils/help/help_article_search.dart';
import 'package:punto_frio_donde_angel/modules/help/data/help_article.dart';
import 'package:punto_frio_donde_angel/modules/help/data/help_catalog.dart';

/// Estado de búsqueda y listado filtrado de artículos de ayuda.
class HelpController extends GetxController {
  static HelpController get to => Get.find<HelpController>();

  final TextEditingController searchController = TextEditingController();

  final RxList<HelpArticle> filtered = <HelpArticle>[].obs;
  final RxString searchQuery = ''.obs;
  final RxBool hasSearchQuery = false.obs;
  final Rxn<HelpCategory> selectedCategory = Rxn<HelpCategory>();

  RoleCapabilities get _caps =>
      AuthorizationService.instance.capabilities;

  /// Categorías con al menos un artículo para el rol actual (orden del enum).
  List<HelpCategory> get availableCategories => helpCategoriesWithVisibleArticles(
        articles: kHelpArticles,
        caps: _caps,
      );

  @override
  void onInit() {
    super.onInit();
    _refreshFiltered();
    searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    searchQuery.value = searchController.text;
    hasSearchQuery.value = searchQuery.value.trim().isNotEmpty;
    _refreshFiltered();
  }

  void _refreshFiltered() {
    filtered.assignAll(
      filterHelpArticles(
        query: searchQuery.value,
        articles: kHelpArticles,
        caps: _caps,
        category: selectedCategory.value,
      ),
    );
  }

  /// Filtra por módulo; [category] null = todos.
  void selectCategory(HelpCategory? category) {
    selectedCategory.value = category;
    _refreshFiltered();
  }

  void clearSearch() {
    searchController.clear();
  }

  @override
  void onClose() {
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.onClose();
  }
}
