import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/store/models/digital_product.dart';
import 'package:kingdommentor_app/features/store/models/product_purchase.dart';
import 'package:kingdommentor_app/features/store/repositories/store_repository.dart';

final storeRepositoryProvider = Provider<StoreRepository>((ref) {
  return StoreRepository(ref.watch(supabaseClientProvider));
});

final digitalStoreProductsProvider = FutureProvider<List<DigitalProduct>>((ref) async {
  return ref.watch(storeRepositoryProvider).fetchDigitalProducts();
});

final userDigitalLibraryProvider = FutureProvider<List<ProductPurchase>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.watch(storeRepositoryProvider).fetchUserLibrary(user.id);
});
