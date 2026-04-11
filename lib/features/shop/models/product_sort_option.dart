/// Sort modes for catalog grids (e.g. [AllProductsScreen]).
enum ProductSortOption {
  name,
  higherPrice,
  lowerPrice,
  sale,
  newest,
  popularity,
}

extension ProductSortOptionLabels on ProductSortOption {
  String get menuLabel => switch (this) {
        ProductSortOption.name => 'Name',
        ProductSortOption.higherPrice => 'Higher Price',
        ProductSortOption.lowerPrice => 'Lower Price',
        ProductSortOption.sale => 'Sale',
        ProductSortOption.newest => 'Newest',
        ProductSortOption.popularity => 'Popularity',
      };
}
