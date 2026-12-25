import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/categories/category_actions.dart';

/// What the person may do to the categories.
final Provider<CategoryActions> categoryActionsProvider = Provider(
  CategoryActions.new,
);
