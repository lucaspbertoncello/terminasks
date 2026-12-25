import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/categories/categories_repository.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database_provider.dart';

/// The categories saved in the database of the app.
final Provider<CategoriesRepository> categoriesRepositoryProvider = Provider(
  (ref) => CategoriesRepository(
    ref.watch(appDatabaseProvider),
    now: ref.watch(readNowProvider),
  ),
);
