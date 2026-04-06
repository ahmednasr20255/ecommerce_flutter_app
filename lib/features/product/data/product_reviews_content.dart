import 'dart:math';

import '../models/user_review_entry.dart';
import '../widgets/t_product_reviews_section.dart';

/// Demo reviews that change per product (seeded by image + title) with
/// Egyptian names in English and copy tailored to the product category.
abstract final class ProductReviewsContent {
  static const _names = [
    'Youssef M.',
    'Nour A.',
    'Karim H.',
    'Mariam S.',
    'Omar F.',
    'Layla K.',
    'Ahmed T.',
    'Salma R.',
    'Mostafa E.',
    'Dina Z.',
    'Yasmin G.',
    'Hossam B.',
    'Farah N.',
    'Tarek W.',
    'Habiba L.',
    'Khaled Y.',
    'Rana P.',
    'Shady Q.',
    'Zeina D.',
    'Amr C.',
  ];

  static const _dateLabels = [
    '2 days ago',
    '1 week ago',
    '2 weeks ago',
    '3 weeks ago',
    '5 days ago',
    '10 days ago',
  ];

  static int _seed(String imagePath, String title) =>
      Object.hash(imagePath, title) & 0x7fffffff;

  static String _category(String imagePath) {
    final p = imagePath.toLowerCase();
    if (p.contains('/clothes/')) return 'clothes';
    if (p.contains('/shoes/')) return 'shoes';
    if (p.contains('/electronics/')) return 'electronics';
    if (p.contains('/beauty/')) return 'beauty';
    if (p.contains('/sports/')) return 'sports';
    return 'general';
  }

  static List<String> _commentVariants(String category, String title, String brand) {
    final t = title;
    final b = brand;
    switch (category) {
      case 'clothes':
        return [
          'The $t from $b looks just like the pictures — fabric feels nice in our weather and the cut is flattering. Washed once, no fading.',
          'Ordered the $t for everyday wear; sizing matched the chart and delivery was quick. Stitching along the collar is neat.',
          'Really happy with this $t. Comfortable all day and the color is accurate on screen. Would grab another from $b.',
          'The $t is lightweight but not flimsy. Good value — my sister already asked where I bought it.',
          'Quality $t for the price. Breathable enough for summer in Cairo; no itchy tags.',
        ];
      case 'shoes':
        return [
          'These $t are comfortable on long walks — cushioning is solid and the sole grips well on tile.',
          'The $t fit true to size. Wore them all day with no blisters; $b packaging was tidy.',
          'Love how the $t look in person. Easy to clean and they still feel supportive after two weeks.',
          'Great $t for daily use. Laces and stitching look durable; worth what I paid.',
          'The $t feel stable and light. Good for errands and light workouts.',
        ];
      case 'electronics':
        return [
          'The $t pairs fast and sound is clear for calls and playlists. Battery easily lasts my workday.',
          'Using this $t daily — mic picks up my voice well on Zoom. $b delivered with all accessories.',
          'Happy with the $t: no noticeable delay, comfortable for hours, and build feels solid.',
          'For the price, this $t exceeded my expectations — range is fine around the apartment.',
          'The $t charges quickly and holds a charge. Controls are simple; no fuss setup.',
        ];
      case 'beauty':
        return [
          'This $t fits my routine — absorbs quickly and my skin feels smoother after consistent use.',
          'The $t arrived sealed and fresh. No irritation on sensitive skin; $b presentation is lovely.',
          'Nice $t — light scent, not greasy. I use it morning and night with good results.',
          'The $t layers well under sunscreen. Bottle is practical and a little goes a long way.',
          'Happy with this $t for the price. Skin looks more even; will repurchase.',
        ];
      case 'sports':
        return [
          'The $t holds up well during training — sweat-wicking works and fit stays put.',
          'Solid $t for the gym: flexible, no restriction on squats or runs. $b sizing was right.',
          'This $t dries fast after workouts and does not smell weird after washing.',
          'Good $t for outdoor sessions — breathable and seams have not frayed.',
          'The $t feels durable. Comfortable for both cardio and light weights.',
        ];
      default:
        return [
          'The $t matches the description and photos. $b shipped quickly and the item was packed well.',
          'Happy with this $t — does what I expected and quality feels fair for the money.',
          'The $t arrived on time. No surprises; would consider buying from $b again.',
          'Nice $t overall. Small details are finished cleanly; recommended.',
          'The $t is as advertised. Support answered my question before I ordered — appreciated.',
        ];
    }
  }

  static List<UserReviewEntry> fullEntriesFor({
    required String title,
    required String brand,
    required String imagePath,
  }) {
    final seed = _seed(imagePath, title);
    final rnd = Random(seed);
    final category = _category(imagePath);
    final variants = _commentVariants(category, title, brand);

    final names = List<String>.from(_names)..shuffle(rnd);

    final usedComments = <int>{};
    int pickComment() {
      var i = rnd.nextInt(variants.length);
      var guard = 0;
      while (usedComments.contains(i) && guard < 32) {
        i = rnd.nextInt(variants.length);
        guard++;
      }
      usedComments.add(i);
      return i;
    }

    String dateFor(int i) => _dateLabels[(seed + i * 17) % _dateLabels.length];

    double ratingForIndex(int i) {
      if (i == 3) return rnd.nextBool() ? 4.0 : 3.0;
      return rnd.nextBool() ? 5.0 : 4.0;
    }

    final entries = <UserReviewEntry>[];
    for (var i = 0; i < 4; i++) {
      final ci = pickComment();
      final comment = variants[ci];
      final r = ratingForIndex(i);
      final userName = names[i % names.length];
      if (i == 0) {
        entries.add(
          UserReviewEntry(
            userName: userName,
            rating: r,
            dateLabel: dateFor(i),
            comment:
                '$comment '
                'I compared a few listings and this one stood out for clarity on materials and care.',
            companyReply:
                'Thank you! We are glad the $title worked for you — reach out anytime for size or usage tips.',
            companyReplyDate: '1 day ago',
          ),
        );
      } else if (i == 1) {
        entries.add(
          UserReviewEntry(
            userName: userName,
            rating: r,
            dateLabel: dateFor(i),
            comment: '$comment Only note: tracking updated a bit late, but the package arrived safely.',
          ),
        );
      } else if (i == 2) {
        entries.add(
          UserReviewEntry(
            userName: userName,
            rating: r,
            dateLabel: dateFor(i),
            comment: comment,
            companyReply: 'We appreciate you taking time to review the $title — enjoy!',
            companyReplyDate: '4 days ago',
          ),
        );
      } else {
        entries.add(
          UserReviewEntry(
            userName: userName,
            rating: r,
            dateLabel: dateFor(i),
            comment:
                '$comment '
                'Overall decent — might not be for everyone, but it suits my needs.',
          ),
        );
      }
    }

    return entries;
  }

  static List<ProductReviewItem> previewItemsFor({
    required String title,
    required String brand,
    required String imagePath,
  }) {
    final full = fullEntriesFor(title: title, brand: brand, imagePath: imagePath);
    return full
        .take(3)
        .map(
          (e) => ProductReviewItem(
            userName: e.userName,
            comment: _previewComment(e.comment),
            rating: e.rating,
            dateLabel: e.dateLabel,
          ),
        )
        .toList();
  }

  static String _previewComment(String s) {
    const max = 200;
    if (s.length <= max) return s;
    var cut = s.substring(0, max);
    final sp = cut.lastIndexOf(' ');
    if (sp > 80) cut = cut.substring(0, sp);
    return '$cut…';
  }
}
