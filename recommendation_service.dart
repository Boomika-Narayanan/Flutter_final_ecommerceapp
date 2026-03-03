import '../products/product_model.dart';

class AIRecommendationService {
  List<Product> recommend(List<Product> cart, List<Product> products) {
    if (cart.isEmpty) {
      return [];
    }

    final category = cart.first.category;
    return products.where((p) => p.category == category).take(4).toList();
  }
}

class AIStylistService {
  String generateReply({
    required String query,
    Product? selectedProduct,
  }) {
    final q = query.toLowerCase();
    final item = selectedProduct?.name ?? 'this product';
    final category = (selectedProduct?.category ?? '').toLowerCase();

    final isSkinToneQuestion = q.contains('dusky') ||
        q.contains('dark skin') ||
        q.contains('wheatish') ||
        q.contains('skin tone');

    if (isSkinToneQuestion &&
        (item.toLowerCase().contains('white') ||
            category.contains('fashion') ||
            item.toLowerCase().contains('t-shirt'))) {
      return '''
Yes, $item can suit dusky skin tone very well.
Tips to style it better:
- Prefer warm white/cream shades over very bright neon white.
- Pair with navy, olive, maroon, or charcoal bottoms.
- Add gold, tan, or brown accessories to balance the look.
If you want, I can also suggest 3 color combinations for your next purchase.''';
    }

    if (q.contains('size') || q.contains('fit')) {
      return '''
For $item, check shoulder fit first, then chest/waist comfort.
Rule of thumb:
- Slim/regular fit for a sharper look.
- One size up for relaxed styling.
Compare your best-fitting existing item measurements before buying.''';
    }

    if (q.contains('color') || q.contains('colour') || q.contains('match')) {
      return '''
For $item, these colors usually match safely:
- Neutral: black, white, beige, navy
- Accent: olive, rust, burgundy
Pick one neutral base + one accent to avoid over-styling.''';
    }

    if (q.contains('occasion') || q.contains('party') || q.contains('office')) {
      return '''
You can style $item by occasion:
- Casual: sneakers + denim
- Smart casual: loafers + chinos + watch
- Office-friendly: muted colors and minimal accessories
If you tell me the event type, I can suggest one exact outfit.''';
    }

    if (q.contains('worth') || q.contains('price') || q.contains('buy')) {
      return '''
To decide if $item is worth buying, check:
- Material/quality
- Reusability across outfits or use-cases
- Price compared to similar products
If you'll use it at least 2-3 times per month, it is usually a good buy.''';
    }

    return '''
Good question about $item.
I can help with:
- Skin-tone and color suitability
- Fit and sizing guidance
- Styling combinations
- Whether the item is worth buying
Tell me your preference (tone, occasion, budget, or fit), and I will suggest the best option.''';
  }
}
