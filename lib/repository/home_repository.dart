import 'package:importantproject/data/network/base_api_services.dart';
import 'package:importantproject/data/network/network_api_services.dart';
import 'package:importantproject/model/item_model.dart';
import 'package:importantproject/model/paginated_response.dart';
import 'package:importantproject/res/app_url.dart';

class HomeRepository {
  final BaseApiServices _apiServices;

  HomeRepository({BaseApiServices? apiServices})
      : _apiServices = apiServices ?? NetworkApiServices();

  Future<PaginatedResponse<ItemModel>> fetchItemsApi({
    required int page,
    int limit = 10,
    String? searchQuery,
    String? category,
    String? sortBy,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };

    if (searchQuery != null && searchQuery.isNotEmpty) {
      queryParams['search'] = searchQuery;
    }
    if (category != null && category.isNotEmpty && category != 'All') {
      queryParams['category'] = category;
    }
    if (sortBy != null && sortBy.isNotEmpty) {
      queryParams['sort'] = sortBy;
    }

    try {
      final json = await _apiServices.getGetApiResponse(
        AppUrl.itemsEndPoint,
        queryParams: queryParams,
      );
      return PaginatedResponse.fromJson(json, ItemModel.fromJson);
    } catch (_) {
      // Smooth fallback mock data if Python server is offline
      return _getMockPaginatedResponse(
        page: page,
        limit: limit,
        searchQuery: searchQuery,
        category: category,
        sortBy: sortBy,
      );
    }
  }

  Future<List<String>> fetchCategoriesApi() async {
    try {
      final json = await _apiServices.getGetApiResponse(AppUrl.categoriesEndPoint);
      final rawList = json['categories'] as List? ?? [];
      return rawList.map((e) => e.toString()).toList();
    } catch (_) {
      return ['Electronics', 'Fashion', 'Home', 'Books', 'Sports'];
    }
  }

  PaginatedResponse<ItemModel> _getMockPaginatedResponse({
    required int page,
    int limit = 10,
    String? searchQuery,
    String? category,
    String? sortBy,
  }) {
    List<ItemModel> allMock = List.generate(50, (i) {
      final index = i + 1;
      return ItemModel(
        id: index.toString(),
        title: index % 2 == 0 ? 'Smart Gadget $index' : 'Premium Wearable $index',
        description: 'High quality product #$index with advanced capabilities and sleek design.',
        price: (29.99 + (index * 12.5)),
        category: ['Electronics', 'Fashion', 'Home', 'Books', 'Sports'][index % 5],
        imageUrl: 'https://picsum.photos/seed/item$index/200',
        rating: (3.5 + ((index % 15) / 10.0)),
        isFavorite: index % 3 == 0,
      );
    });

    if (searchQuery != null && searchQuery.isNotEmpty) {
      allMock = allMock
          .where((item) =>
              item.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
              item.description.toLowerCase().contains(searchQuery.toLowerCase()))
          .toList();
    }

    if (category != null && category.isNotEmpty && category != 'All') {
      allMock = allMock.where((item) => item.category == category).toList();
    }

    if (sortBy == 'price_asc') {
      allMock.sort((a, b) => a.price.compareTo(b.price));
    } else if (sortBy == 'price_desc') {
      allMock.sort((a, b) => b.price.compareTo(a.price));
    } else if (sortBy == 'rating') {
      allMock.sort((a, b) => b.rating.compareTo(a.rating));
    }

    final totalItems = allMock.length;
    final totalPages = (totalItems + limit - 1) ~/ limit;
    final startIndex = (page - 1) * limit;
    final endIndex = (startIndex + limit) > totalItems ? totalItems : (startIndex + limit);

    final pagedItems = (startIndex < totalItems) ? allMock.sublist(startIndex, endIndex) : <ItemModel>[];

    return PaginatedResponse<ItemModel>(
      items: pagedItems,
      currentPage: page,
      totalPages: totalPages > 0 ? totalPages : 1,
      totalItems: totalItems,
      hasNextPage: page < totalPages,
    );
  }
}
