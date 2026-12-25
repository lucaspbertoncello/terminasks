import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/categories/categories_repository_provider.dart';
import 'package:terminasks/domain/categories/category.dart';

/// Every category, in the order of the list, now and after each change.
final StreamProvider<List<Category>> categoriesProvider = StreamProvider(
  (ref) => ref.watch(categoriesRepositoryProvider).watchAll(),
);
