import 'package:get/get.dart';
import 'package:randev_core/randev_core.dart';
import 'package:randev_models/randev_models.dart';

/// Controller for store discovery, search, categories, and nearby
class DiscoveryController extends GetxController {
  final RandevApiClient _apiClient = Get.find<RandevApiClient>();

  // Categories
  final RxList<ServiceCategory> categories = <ServiceCategory>[].obs;

  // Stores
  final RxList<Store> nearbyStores = <Store>[].obs;
  final RxList<Store> popularStores = <Store>[].obs;
  final RxList<Store> searchResults = <Store>[].obs;

  // Search
  final RxString searchQuery = ''.obs;
  final RxString selectedCategory = ''.obs;
  final RxString selectedSort = 'rating'.obs;
  final RxDouble maxDistance = 10.0.obs;
  final RxDouble minRating = 0.0.obs;

  // Loading
  final RxBool isLoading = false.obs;
  final RxBool isSearching = false.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadDiscoveryData();
  }

  Future<void> loadDiscoveryData() async {
    isLoading.value = true;
    error.value = '';

    await Future.wait([
      _loadCategories(),
      _loadNearbyStores(),
      _loadPopularStores(),
    ]);

    isLoading.value = false;
  }

  Future<void> _loadCategories() async {
    final result = await _apiClient.query(
      document: r'''
        query GetCategories {
          categories {
            id name icon color
          }
        }
      ''',
      parser: (data) {
        final cats = data['categories'] as List<dynamic>;
        return cats.map((c) => ServiceCategory.fromJson(c)).toList();
      },
    );

    result.when(
      success: (cats) => categories.value = cats as List<ServiceCategory>,
      failure: (_) {},
    );
  }

  Future<void> _loadNearbyStores() async {
    final result = await _apiClient.query(
      document: r'''
        query GetNearbyStores($lat: Float!, $lng: Float!, $radius: Float!) {
          nearbyStores(lat: $lat, lng: $lng, radius: $radius) {
            id name address city coverImage profileImage rating reviewCount
            isOpen status
          }
        }
      ''',
      variables: {
        'lat': 40.7128,
        'lng': -74.0060,
        'radius': 10.0,
      },
      parser: (data) {
        final stores = data['nearbyStores'] as List<dynamic>;
        return stores.map((s) => Store.fromJson(s)).toList();
      },
    );

    result.when(
      success: (stores) => nearbyStores.value = stores as List<Store>,
      failure: (_) {},
    );
  }

  Future<void> _loadPopularStores() async {
    final result = await _apiClient.query(
      document: r'''
        query GetPopularStores {
          popularStores {
            id name address city coverImage profileImage rating reviewCount
            isOpen status
          }
        }
      ''',
      parser: (data) {
        final stores = data['popularStores'] as List<dynamic>;
        return stores.map((s) => Store.fromJson(s)).toList();
      },
    );

    result.when(
      success: (stores) => popularStores.value = stores as List<Store>,
      failure: (_) {},
    );
  }

  Future<void> search() async {
    if (searchQuery.value.isEmpty && selectedCategory.value.isEmpty) return;

    isSearching.value = true;
    error.value = '';

    final result = await _apiClient.query(
      document: r'''
        query SearchStores($query: String, $category: String, $minRating: Float, $maxDistance: Float) {
          searchStores(query: $query, category: $category, minRating: $minRating, maxDistance: $maxDistance) {
            id name address city coverImage profileImage rating reviewCount
            isOpen status
          }
        }
      ''',
      variables: {
        'query': searchQuery.value.isEmpty ? null : searchQuery.value,
        'category': selectedCategory.value.isEmpty ? null : selectedCategory.value,
        'minRating': minRating.value > 0 ? minRating.value : null,
        'maxDistance': maxDistance.value,
      },
      parser: (data) {
        final stores = data['searchStores'] as List<dynamic>;
        return stores.map((s) => Store.fromJson(s)).toList();
      },
    );

    result.when(
      success: (stores) {
        searchResults.value = stores as List<Store>;
        isSearching.value = false;
      },
      failure: (err) {
        error.value = err.message;
        isSearching.value = false;
      },
    );
  }

  void selectCategory(String id) {
    if (selectedCategory.value == id) {
      selectedCategory.value = '';
    } else {
      selectedCategory.value = id;
    }
  }

  void clearFilters() {
    selectedCategory.value = '';
    minRating.value = 0.0;
    maxDistance.value = 10.0;
    searchQuery.value = '';
    searchResults.clear();
  }

  Future<void> refresh() async => loadDiscoveryData();
}

/// Favorites controller
class FavoritesController extends GetxController {
  final RxList<Store> favorites = <Store>[].obs;
  final StorageService _storage = Get.find<StorageService>();

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
  }

  void loadFavorites() {
    final cached = _storage.getCached<List<Store>>('favorites');
    if (cached != null) favorites.value = cached;
  }

  bool isFavorite(String storeId) {
    return favorites.any((s) => s.id == storeId);
  }

  void toggleFavorite(Store store) {
    if (isFavorite(store.id)) {
      favorites.removeWhere((s) => s.id == store.id);
    } else {
      favorites.add(store);
    }
    _storage.setCached('favorites', favorites.toList());
  }
}
