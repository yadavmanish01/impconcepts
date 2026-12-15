import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:importantproject/data/response/api_response.dart';
import 'package:importantproject/model/item_model.dart';
import 'package:importantproject/repository/home_repository.dart';

class HomeController extends GetxController {
  final HomeRepository _homeRepo;

  HomeController(this._homeRepo);

  final ScrollController scrollController = ScrollController();
  final TextEditingController searchEditingController = TextEditingController();

  final rxApiResponse = ApiResponse<List<ItemModel>>.loading().obs;

  final rxItems = <ItemModel>[].obs;
  // Category state commented out:
  // final rxCategories = <String>['All'].obs;
  // final rxSelectedCategory = 'All'.obs;

  final rxSearchQuery = ''.obs;
  final rxSortBy = 'price_asc'.obs;

  final rxIsLoadingMore = false.obs;
  final rxHasNextPage = true.obs;

  int _currentPage = 1;
  final int _limit = 10;

  @override
  void onInit() {
    super.onInit();
    _setupScrollListener();
    _setupWorkers();
    // fetchCategories(); // Commented out
    fetchInitialItems();
  }

  void _setupScrollListener() {
    scrollController.addListener(() {
      if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 200) {
        if (!rxIsLoadingMore.value && rxHasNextPage.value) {
          loadNextPage();
        }
      }
    });
  }

  void _setupWorkers() {
    debounce(
      rxSearchQuery,
      (_) => refreshData(),
      time: const Duration(milliseconds: 500),
    );

    // ever(rxSelectedCategory, (_) => refreshData()); // Commented out
    ever(rxSortBy, (_) => refreshData());
  }

  /* Category fetch commented out:
  Future<void> fetchCategories() async {
    try {
      final categories = await _homeRepo.fetchCategoriesApi();
      rxCategories.value = ['All', ...categories];
    } catch (_) {
      rxCategories.value = ['All', 'Electronics', 'Fashion', 'Home', 'Books', 'Sports'];
    }
  }
  */

  Future<void> fetchInitialItems() async {
    try {
      rxApiResponse.value = ApiResponse.loading();
      _currentPage = 1;

      final response = await _homeRepo.fetchItemsApi(
        page: _currentPage,
        limit: _limit,
        searchQuery: rxSearchQuery.value,
        // category: rxSelectedCategory.value, // Commented out
        sortBy: rxSortBy.value,
      );

      rxItems.value = response.items;
      rxHasNextPage.value = response.hasNextPage;
      rxApiResponse.value = ApiResponse.completed(rxItems);
    } catch (e) {
      rxApiResponse.value = ApiResponse.error(e.toString());
    }
  }

  Future<void> loadNextPage() async {
    if (!rxHasNextPage.value || rxIsLoadingMore.value) return;

    try {
      rxIsLoadingMore.value = true;
      final nextPage = _currentPage + 1;

      final response = await _homeRepo.fetchItemsApi(
        page: nextPage,
        limit: _limit,
        searchQuery: rxSearchQuery.value,
        // category: rxSelectedCategory.value, // Commented out
        sortBy: rxSortBy.value,
      );

      _currentPage = nextPage;
      rxItems.addAll(response.items);
      rxHasNextPage.value = response.hasNextPage;
      rxApiResponse.value = ApiResponse.completed(rxItems);
    } catch (e) {
      Get.snackbar(
        'Error Loading More',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
      );
    } finally {
      rxIsLoadingMore.value = false;
    }
  }

  Future<void> refreshData() async {
    await fetchInitialItems();
  }

  void onSearchChanged(String val) {
    rxSearchQuery.value = val;
  }

  /*
  void onCategorySelected(String category) {
    rxSelectedCategory.value = category;
  }
  */

  void onSortChanged(String? sort) {
    if (sort != null) {
      rxSortBy.value = sort;
    }
  }

  void toggleFavorite(String itemId) {
    final index = rxItems.indexWhere((element) => element.id == itemId);
    if (index != -1) {
      final updated = rxItems[index].copyWith(
        isFavorite: !rxItems[index].isFavorite,
      );
      rxItems[index] = updated;
      rxApiResponse.value = ApiResponse.completed(rxItems);
    }
  }

  @override
  void onClose() {
    scrollController.dispose();
    searchEditingController.dispose();
    super.onClose();
  }
}
