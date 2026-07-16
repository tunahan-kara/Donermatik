class CategoryModel {
  final String id;
  final String name;
  final String icon;
  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
  });
}

class DefaultCategories {
  static const categories = <CategoryModel>[
    CategoryModel(id: 'food', name: 'Yemek', icon: '🍽️'),
    CategoryModel(id: 'market', name: 'Market', icon: '🛒'),
    CategoryModel(id: 'transport', name: 'Ulaşım', icon: '🚌'),
    CategoryModel(id: 'entertainment', name: 'Eğlence', icon: '🎮'),
    CategoryModel(id: 'bills', name: 'Faturalar', icon: '💡'),
    CategoryModel(id: 'shopping', name: 'Alışveriş', icon: '🛍️'),
    CategoryModel(id: 'health', name: 'Sağlık', icon: '🩺'),
    CategoryModel(id: 'education', name: 'Eğitim', icon: '📚'),
    CategoryModel(id: 'subscription', name: 'Abonelik', icon: '🔁'),
    CategoryModel(id: 'cafe', name: 'Kafe', icon: '☕'),
    CategoryModel(id: 'rent', name: 'Kira', icon: '🏠'),
    CategoryModel(id: 'other', name: 'Diğer', icon: '📦'),
  ];

  static CategoryModel byId(String id) => categories.firstWhere(
    (item) => item.id == id,
    orElse: () => categories.last,
  );
}
