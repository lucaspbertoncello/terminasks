import 'oracle_categories.dart';
import 'oracle_file.dart';

/// The value written under [name] in `heat_rules.json`.
Object? oracleHeatValue(String name) {
  final rules = readOracleFile('heat_rules.json') as Map<String, Object?>;
  return rules[name];
}

/// The entries of the list [name] of `heat_rules.json`, a list of objects.
List<Map<String, Object?>> oracleHeat(String name) {
  return oracleEntries(oracleHeatValue(name));
}

/// The entries of the list [name] of `heat_rules.json`, a list of lists.
List<List<Object?>> oracleHeatRows(String name) {
  return (oracleHeatValue(name) as List<Object?>).cast<List<Object?>>();
}

/// The ids of the categories that the heatmap cases know.
Set<String> oracleHeatCategoryIds() {
  final categories = oracleCategories(oracleHeatValue('categories'));
  return {for (final category in categories) category.id};
}
