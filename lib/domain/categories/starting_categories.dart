import 'package:terminasks/domain/categories/category_color.dart';

/// The categories that a new board starts with, in the order of the list.
const List<({String name, CategoryColor color})> startingCategories = [
  (name: 'Clientes', color: CategoryColor.blue),
  (name: 'Trabalho', color: CategoryColor.cyan),
  (name: 'Estudo', color: CategoryColor.violet),
  (name: 'Saúde', color: CategoryColor.green),
  (name: 'Pessoal', color: CategoryColor.pink),
];
