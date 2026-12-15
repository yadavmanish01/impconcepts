import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:importantproject/view_model/controllers/home_controller.dart';

class SearchFilterBar extends GetView<HomeController> {
  const SearchFilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller.searchEditingController,
                  onChanged: controller.onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Search items...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: Obx(
                      () => controller.rxSearchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                controller.searchEditingController.clear();
                                controller.onSearchChanged('');
                              },
                            )
                          : const SizedBox.shrink(),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Obx(
                () => PopupMenuButton<String>(
                  initialValue: controller.rxSortBy.value,
                  onSelected: controller.onSortChanged,
                  icon: const Icon(Icons.sort),
                  tooltip: 'Sort Items',
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'price_asc',
                      child: Text('Price: Low to High'),
                    ),
                    const PopupMenuItem(
                      value: 'price_desc',
                      child: Text('Price: High to Low'),
                    ),
                    const PopupMenuItem(
                      value: 'rating',
                      child: Text('Top Rated'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          /* Category Filter Chips (Commented out):
          const SizedBox(height: 12),
          Obx(
            () => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: controller.rxCategories.map((cat) {
                  final isSelected = controller.rxSelectedCategory.value == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      onSelected: (_) => controller.onCategorySelected(cat),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          */
        ],
      ),
    );
  }
}
