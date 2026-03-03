import 'product_model.dart';

const List<Product> seedProducts = [
  Product(
    id: 1001,
    name: 'Wireless Bluetooth Headphones',
    price: 2999,
    category: 'Electronics',
    imageUrl:
        'https://source.unsplash.com/featured/800x800/?wireless,headphones',
  ),
  Product(
    id: 1002,
    name: 'Gaming Mechanical Keyboard',
    price: 4499,
    category: 'Electronics',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?gaming,keyboard',
  ),
  Product(
    id: 1003,
    name: 'Smart Fitness Watch',
    price: 5799,
    category: 'Electronics',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?smartwatch',
  ),
  Product(
    id: 1004,
    name: 'Cotton Casual T-Shirt',
    price: 899,
    category: 'Fashion',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?tshirt,fashion',
  ),
  Product(
    id: 1005,
    name: 'Denim Blue Jeans',
    price: 1899,
    category: 'Fashion',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?jeans,denim',
  ),
  Product(
    id: 1006,
    name: 'Running Sports Shoes',
    price: 3499,
    category: 'Fashion',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?running,shoes',
  ),
  Product(
    id: 1007,
    name: 'Stainless Steel Water Bottle',
    price: 699,
    category: 'Home',
    imageUrl:
        'https://source.unsplash.com/featured/800x800/?steel,water,bottle',
  ),
  Product(
    id: 1008,
    name: 'Ceramic Coffee Mug Set',
    price: 1199,
    category: 'Home',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?coffee,mug,set',
  ),
  Product(
    id: 1009,
    name: 'Minimal Desk Lamp',
    price: 1599,
    category: 'Home',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?desk,lamp',
  ),
  Product(
    id: 1010,
    name: 'Organic Almonds 1kg',
    price: 999,
    category: 'Grocery',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?almonds,food',
  ),
  Product(
    id: 1011,
    name: 'Premium Basmati Rice 5kg',
    price: 749,
    category: 'Grocery',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?rice,bag',
  ),
  Product(
    id: 1012,
    name: 'Cold Pressed Olive Oil',
    price: 1299,
    category: 'Grocery',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?olive,oil',
  ),
  Product(
    id: 1013,
    name: 'Vitamin C Face Serum',
    price: 1099,
    category: 'Beauty',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?face,serum',
  ),
  Product(
    id: 1014,
    name: 'Aloe Vera Skin Gel',
    price: 499,
    category: 'Beauty',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?aloe,gel,beauty',
  ),
  Product(
    id: 1015,
    name: 'Herbal Shampoo',
    price: 699,
    category: 'Beauty',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?shampoo,bottle',
  ),
  Product(
    id: 1016,
    name: 'Yoga Mat Pro',
    price: 1399,
    category: 'Sports',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?yoga,mat',
  ),
  Product(
    id: 1017,
    name: 'Dumbbell Set 10kg',
    price: 2299,
    category: 'Sports',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?dumbbells,gym',
  ),
  Product(
    id: 1018,
    name: 'Football Training Ball',
    price: 899,
    category: 'Sports',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?football,ball',
  ),
  Product(
    id: 1019,
    name: 'Mystery Thriller Novel',
    price: 499,
    category: 'Books',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?novel,book',
  ),
  Product(
    id: 1020,
    name: 'Productivity Planner 2026',
    price: 599,
    category: 'Books',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?planner,notebook',
  ),
  Product(
    id: 1021,
    name: 'Wireless Mouse',
    price: 1299,
    category: 'Electronics',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?wireless,mouse',
  ),
  Product(
    id: 1022,
    name: 'USB-C Fast Charger',
    price: 799,
    category: 'Electronics',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?usb,charger',
  ),
  Product(
    id: 1023,
    name: 'Premium Backpack',
    price: 2099,
    category: 'Fashion',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?backpack',
  ),
  Product(
    id: 1024,
    name: 'Portable Blender',
    price: 2499,
    category: 'Home',
    imageUrl: 'https://source.unsplash.com/featured/800x800/?portable,blender',
  ),
];

Product enrichProduct(Product product) {
  final image = _resolvedImageFor(product);
  return Product(
    id: product.id,
    name: product.name,
    price: product.price,
    category: product.category ?? _fallbackCategory(product.name),
    imageUrl: image,
  );
}

double defaultRatingFor(Product product) {
  return 4 + ((product.id % 10) / 20);
}

String _resolvedImageFor(Product product) {
  final name = product.name.toLowerCase();

  if (name.contains('airpod') || name.contains('airpods')) {
    return 'https://images.unsplash.com/photo-1606220945770-b5b6c2c55bf1?auto=format&fit=crop&w=900&q=80';
  }
  if (name.contains('ceramic coffee mug') || name.contains('coffee mug')) {
    return 'https://images.unsplash.com/photo-1511920170033-f8396924c348?auto=format&fit=crop&w=900&q=80';
  }
  if (name.contains('organic almonds') || name.contains('almonds')) {
    return 'https://images.unsplash.com/photo-1508747703725-719777637510?auto=format&fit=crop&w=900&q=80';
  }
  if (name.contains('basmati rice') || name.contains('rice')) {
    return 'https://images.unsplash.com/photo-1586201375761-83865001e31c?auto=format&fit=crop&w=900&q=80';
  }
  if (name.contains('vitamin c serum') ||
      name.contains('citamin c serum') ||
      name.contains('face serum')) {
    return 'https://images.unsplash.com/photo-1571781926291-c477ebfd024b?auto=format&fit=crop&w=900&q=80';
  }
  if (name.contains('aloe vera skin gel') ||
      name.contains('alovera skin get') ||
      name.contains('aloe vera')) {
    return 'https://images.unsplash.com/photo-1556228720-195a672e8a03?auto=format&fit=crop&w=900&q=80';
  }
  if (name.contains('yoga mat pro') || name.contains('yoga mat')) {
    return 'https://images.unsplash.com/photo-1599447292410-2473f90f1f53?auto=format&fit=crop&w=900&q=80';
  }
  if (name.contains('football training ball') || name.contains('football')) {
    return 'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?auto=format&fit=crop&w=900&q=80';
  }
  if (name.contains('wireless mouse') || name.contains('mouse')) {
    return 'https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?auto=format&fit=crop&w=900&q=80';
  }
  if (name.contains('premium backpack') || name.contains('backpack')) {
    return 'https://images.unsplash.com/photo-1622560480605-d83c853bc5c3?auto=format&fit=crop&w=900&q=80';
  }
  if (name.contains('portable blender') ||
      name.contains('protable blender') ||
      name.contains('blender')) {
    return 'https://images.unsplash.com/photo-1570222094114-d054a817e56b?auto=format&fit=crop&w=900&q=80';
  }

  if (name.contains('headphone')) {
    return _seededImage(product.id, 'headphones');
  }
  if (name.contains('watch')) {
    return _seededImage(product.id, 'smartwatch');
  }
  if (name.contains('shoe')) {
    return _seededImage(product.id, 'sports-shoes');
  }
  if (name.contains('shirt')) {
    return _seededImage(product.id, 'tshirt');
  }
  if (name.contains('jean')) {
    return _seededImage(product.id, 'jeans');
  }
  if (name.contains('laptop')) {
    return _seededImage(product.id, 'laptop');
  }
  if (name.contains('phone')) {
    return _seededImage(product.id, 'smartphone');
  }
  if (name.contains('book') || name.contains('novel')) {
    return _seededImage(product.id, 'book');
  }
  if (name.contains('oil')) {
    return _seededImage(product.id, 'olive-oil');
  }
  if (name.contains('bottle')) {
    return _seededImage(product.id, 'water-bottle');
  }

  final category = (product.category ?? '').toLowerCase();
  if (category.contains('electronics')) {
    return _seededImage(product.id, 'electronics-gadget');
  }
  if (category.contains('fashion')) {
    return _seededImage(product.id, 'fashion-clothing');
  }
  if (category.contains('grocery')) {
    return _seededImage(product.id, 'grocery-food');
  }
  if (category.contains('beauty')) {
    return _seededImage(product.id, 'beauty-product');
  }
  if (category.contains('sports')) {
    return _seededImage(product.id, 'sports-equipment');
  }

  final existing = product.imageUrl?.trim() ?? '';
  if (existing.isNotEmpty &&
      !existing.contains('photo-1472851294608-062f824d29cc') &&
      !existing.contains('source.unsplash.com') &&
      !existing.contains('picsum.photos')) {
    return existing;
  }

  return _seededImage(product.id, 'shopping-product');
}

String _seededImage(int _, String keyword) {
  const imageByKeyword = <String, String>{
    'headphones':
        'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=900&q=80',
    'smartwatch':
        'https://images.unsplash.com/photo-1546868871-7041f2a55e12?auto=format&fit=crop&w=900&q=80',
    'sports-shoes':
        'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=900&q=80',
    'tshirt':
        'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=900&q=80',
    'jeans':
        'https://images.unsplash.com/photo-1542272604-787c3835535d?auto=format&fit=crop&w=900&q=80',
    'laptop':
        'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?auto=format&fit=crop&w=900&q=80',
    'smartphone':
        'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?auto=format&fit=crop&w=900&q=80',
    'book':
        'https://images.unsplash.com/photo-1512820790803-83ca734da794?auto=format&fit=crop&w=900&q=80',
    'olive-oil':
        'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?auto=format&fit=crop&w=900&q=80',
    'water-bottle':
        'https://images.unsplash.com/photo-1602143407151-7111542de6e8?auto=format&fit=crop&w=900&q=80',
    'electronics-gadget':
        'https://images.unsplash.com/photo-1519389950473-47ba0277781c?auto=format&fit=crop&w=900&q=80',
    'fashion-clothing':
        'https://images.unsplash.com/photo-1445205170230-053b83016050?auto=format&fit=crop&w=900&q=80',
    'grocery-food':
        'https://images.unsplash.com/photo-1542838132-92c53300491e?auto=format&fit=crop&w=900&q=80',
    'beauty-product':
        'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?auto=format&fit=crop&w=900&q=80',
    'sports-equipment':
        'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?auto=format&fit=crop&w=900&q=80',
    'shopping-product':
        'https://images.unsplash.com/photo-1472851294608-062f824d29cc?auto=format&fit=crop&w=900&q=80',
  };

  return imageByKeyword[keyword] ?? imageByKeyword['shopping-product']!;
}

String _fallbackCategory(String name) {
  final lower = name.toLowerCase();
  if (lower.contains('shirt') ||
      lower.contains('jean') ||
      lower.contains('shoe')) {
    return 'Fashion';
  }
  if (lower.contains('book') || lower.contains('novel')) {
    return 'Books';
  }
  if (lower.contains('oil') ||
      lower.contains('rice') ||
      lower.contains('food')) {
    return 'Grocery';
  }
  if (lower.contains('serum') || lower.contains('shampoo')) {
    return 'Beauty';
  }
  if (lower.contains('yoga') || lower.contains('football')) {
    return 'Sports';
  }
  if (lower.contains('lamp') || lower.contains('mug')) {
    return 'Home';
  }
  return 'Electronics';
}
