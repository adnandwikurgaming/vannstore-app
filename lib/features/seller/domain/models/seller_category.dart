/// Product category option used in Seller product forms and listings.
class SellerCategory {
  const SellerCategory({
    required this.id,
    required this.name,
    required this.slug,
    required this.iconAsset,
  });

  final int id;
  final String name;
  final String slug;
  final String iconAsset;
}

