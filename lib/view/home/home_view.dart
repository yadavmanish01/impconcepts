import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:importantproject/data/response/status.dart';
import 'package:importantproject/view/home/widgets/item_card_widget.dart';
import 'package:importantproject/view/home/widgets/search_filter_bar.dart';
import 'package:importantproject/view_model/controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GetX MVVM Catalog'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.refreshData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          const SearchFilterBar(),
          Expanded(
            child: Obx(() {
              final response = controller.rxApiResponse.value;

              switch (response.status) {
                case Status.LOADING:
                  return const Center(child: CircularProgressIndicator());
                case Status.ERROR:
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, size: 48, color: Colors.red),
                          const SizedBox(height: 12),
                          Text(
                            response.message ?? 'An error occurred',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: controller.refreshData,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry Connection'),
                          ),
                        ],
                      ),
                    ),
                  );
                case Status.COMPLETED:
                default:
                  final items = response.data ?? [];
                  if (items.isEmpty) {
                    return const Center(
                      child: Text('No items found matching criteria.'),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: controller.refreshData,
                    child: ListView.builder(
                      controller: controller.scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: items.length + (controller.rxHasNextPage.value ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == items.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        final item = items[index];
                        return ItemCardWidget(
                          key: ValueKey('item_${item.id}'),
                          item: item,
                          onFavoriteToggle: () => controller.toggleFavorite(item.id),
                        );
                      },
                    ),
                  );
              }
            }),
          ),
        ],
      ),
    );
  }
}
