import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../constants/vnlogos_registry.dart';

class CategoryMatchSuggestion {
  final Category category;
  final double confidence;
  final String reason;
  final String? matchedBrandName;

  const CategoryMatchSuggestion({
    required this.category,
    required this.confidence,
    required this.reason,
    this.matchedBrandName,
  });
}

/// 3-Tier Vietnamese Purchase Category Auto-Detector (FINORA 3.1):
/// 1) Personal Merchant/Note History Memory (learns from user's own past transactions)
/// 2) Vietnamese Brand & Merchant Dictionary (Shopee, Grab, Highlands, WinMart, EVN, Long Châu...)
/// 3) Vietnamese Contextual Keywords (cơm, cafe, đổ xăng, tiền điện, hoàn tiền...)
class SmartCategoryClassifier {
  static String _fold(String input) {
    const src =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ'
        'ÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴÈÉẸẺẼÊỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠÙÚỤỦŨƯỪỨỰỬỮỲÝỴỶỸĐ';
    const dst =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd'
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
    final buf = StringBuffer();
    for (int i = 0; i < input.length; i++) {
      final idx = src.indexOf(input[i]);
      buf.write(idx >= 0 ? dst[idx] : input[i]);
    }
    return buf.toString().toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static const Map<String, List<String>> _domainHints = {
    'an uong': [
      'highlands',
      'phuc long',
      'katinat',
      'starbucks',
      'the coffee house',
      'gong cha',
      'koi the',
      'mixue',
      'phe la',
      'grabfood',
      'shopeefood',
      'befood',
      'kfc',
      'lotteria',
      'jollibee',
      'mcdonald',
      'pizza 4p',
      'domino',
      'gogi',
      'kichi',
      'manwah',
      'haidilao',
      'com tam',
      'bun bo',
      'pho ',
      'banh mi',
      'tra sua',
      'ca phe',
      'cafe',
      'an sang',
      'an trua',
      'an toi',
      'nhau',
      'quan an',
      'nha hang',
      'lau ',
      'nuong ',
      'sinh to',
    ],
    'mua sam': [
      'shopee',
      'lazada',
      'tiki',
      'tiktok shop',
      'tiktokshop',
      'sendo',
      'uniqlo',
      'zara',
      'h&m',
      'routine',
      'coolmate',
      'cellphones',
      'the gioi di dong',
      'tgdd',
      'dien may xanh',
      'fpt shop',
      'gearvn',
      'hasaki',
      'guardian',
      'watsons',
      'concung',
      'bibomart',
      'kidsplaza',
      'mua do',
      'dat don',
      'don hang',
      'quan ao',
      'giay dep',
      'my pham',
      'son ',
      'tui xach',
    ],
    'sieu thi': [
      'winmart',
      'vinmart',
      'bach hoa xanh',
      'co.opmart',
      'coopmart',
      'lotte mart',
      'aeon',
      'mega market',
      'emart',
      'circle k',
      'gs25',
      'familymart',
      'ministop',
      '7-eleven',
      'tap hoa',
      'di cho',
      'thit ca',
      'rau cu',
      'sua tuoi',
    ],
    'di chuyen': [
      'grab',
      'xanh sm',
      'gsm',
      'be ',
      'be car',
      'be bike',
      'petrolimex',
      'pvoil',
      'come',
      'do xang',
      'vetc',
      'epass',
      'thu phi',
      'gui xe',
      've xe',
      've may bay',
      'vietnam airlines',
      'vietjet',
      'bamboo',
      'vexere',
      'taxi',
      'sua xe',
      'thay nhot',
      'rua xe',
    ],
    'hoa don': [
      'evn',
      'dien luc',
      'tien dien',
      'tien nuoc',
      'sawaco',
      'cap nuoc',
      'fpt telecom',
      'vnpt',
      'viettel',
      'mobifone',
      'vinaphone',
      'internet',
      'wifi',
      'cuoc di dong',
      'nap dien thoai',
      'tien nha',
      'thue nha',
      'phi quan ly',
      'chung cu',
      'netflix',
      'spotify',
      'youtube',
      'icloud',
      'google one',
      'chatgpt',
    ],
    'suc khoe': [
      'long chau',
      'pharmacity',
      'an khang',
      'nha thuoc',
      'mua thuoc',
      'benh vien',
      'phong kham',
      'medlatec',
      'vinmec',
      'tam anh',
      'nha khoa',
      'kham benh',
      'xet nghiem',
      'tiem chung',
      'vnvc',
      'gym',
      'cali',
      'yoga',
      'the thao',
    ],
    'giai tri': [
      'cgv',
      'lotte cinema',
      'galaxy cinema',
      'bhd',
      'beta cinema',
      'xem phim',
      'karaoke',
      'du lich',
      'khach san',
      'agoda',
      'booking.com',
      'traveloka',
      'airbnb',
      'game',
      'steam',
      'billiards',
    ],
    'giao duc': [
      'hoc phi',
      'fahasa',
      'nha sach',
      'phuong nam',
      'udemy',
      'coursera',
      'ielts',
      'tieng anh',
      'sach vo',
      'truong hoc',
      'lop hoc',
    ],
    'me va be': [
      'con cung',
      'concung',
      'bibomart',
      'kidsplaza',
      'sua bot',
      'ta bim',
      'bim sua',
      'do choi be',
      'tiem phong be',
    ],
    'thu nhap': [
      'luong',
      'thuong',
      'hoa hong',
      'co tuc',
      'lai tiet kiem',
      'ban hang',
      'freelance',
      'chuyen khoan luong',
    ],
  };

  static const Map<String, List<String>> _categoryNameAliases = {
    'an uong': ['an uong', 'thuc an', 'do an', 'cafe', 'ca phe', 'food', 'dining'],
    'mua sam': ['mua sam', 'shopee', 'shopping', 'thoi trang', 'do dung'],
    'sieu thi': ['sieu thi', 'cho', 'tap hoa', 'hang ngay', 'nhu yeu pham', 'an uong'],
    'di chuyen': ['di chuyen', 'xang', 'di lai', 'giao thong', 'xe', 'transport'],
    'hoa don': ['hoa don', 'dien nuoc', 'nha o', 'tien ich', 'internet', 'bills'],
    'suc khoe': ['suc khoe', 'y te', 'thuoc', 'kham', 'health', 'the thao'],
    'giai tri': ['giai tri', 'du lich', 'phim', 'vui choi', 'entertainment'],
    'giao duc': ['giao duc', 'hoc tap', 'sach', 'education'],
    'me va be': ['me va be', 'con cai', 'gia dinh', 'baby'],
    'thu nhap': ['luong', 'thuong', 'thu nhap', 'dau tu', 'lai'],
  };

  /// Suggests the best matching category for [rawText] using 3-tier scoring:
  /// 1) Personal transaction history memory
  /// 2) Vietnamese brand dictionary & VnLogosRegistry
  /// 3) Contextual keyword heuristics
  static CategoryMatchSuggestion? classify({
    required String rawText,
    required List<Category> categories,
    List<TransactionModel> history = const [],
    String txType = 'expense',
  }) {
    final norm = _fold(rawText);
    if (norm.length < 2 || categories.isEmpty) return null;

    final byId = {for (final c in categories) c.id: c};

    // Tier 1: Personal merchant/note memory from user's own past transactions
    final memoryScore = <String, int>{};
    final tokens = norm
        .split(RegExp(r'[^a-z0-9]+'))
        .where((t) => t.length >= 3)
        .toList();

    for (final tx in history.take(400)) {
      final catId = tx.categoryId;
      if (catId == null || !byId.containsKey(catId)) continue;
      final txNote = _fold('${tx.merchantName ?? ''} ${tx.note ?? ''}');
      if (txNote.isEmpty) continue;
      if (txNote == norm) {
        memoryScore[catId] = (memoryScore[catId] ?? 0) + 12;
      } else if (txNote.contains(norm) || norm.contains(txNote)) {
        if (txNote.length >= 4) {
          memoryScore[catId] = (memoryScore[catId] ?? 0) + 6;
        }
      } else if (tokens.isNotEmpty) {
        int hits = 0;
        for (final tok in tokens) {
          if (txNote.contains(tok)) hits++;
        }
        if (hits >= 2 || (tokens.length == 1 && hits == 1 && tokens.first.length >= 4)) {
          memoryScore[catId] = (memoryScore[catId] ?? 0) + hits * 2;
        }
      }
    }

    if (memoryScore.isNotEmpty) {
      final best = memoryScore.entries.reduce((a, b) => a.value >= b.value ? a : b);
      if (best.value >= 6) {
        final cat = byId[best.key];
        if (cat != null) {
          return CategoryMatchSuggestion(
            category: cat,
            confidence: (0.75 + (best.value / 40.0)).clamp(0.75, 0.98),
            reason: 'Tự học từ giao dịch trước của bạn',
          );
        }
      }
    }

    // Tier 2: Check VnLogosRegistry brand/dish match first
    final brandHit = VnLogosRegistry.matchBrandInText(rawText);

    // Tier 2 & 3: Domain keywords -> best user category match
    String? bestDomain;
    String? matchedKeyword;
    int bestDomainScore = 0;
    for (final entry in _domainHints.entries) {
      if (txType == 'income' && entry.key != 'thu nhap') continue;
      if (txType != 'income' && entry.key == 'thu nhap') continue;
      for (final kw in entry.value) {
        if (norm.contains(kw)) {
          final score = kw.length + (brandHit != null ? 4 : 0);
          if (score > bestDomainScore) {
            bestDomainScore = score;
            bestDomain = entry.key;
            matchedKeyword = kw.trim();
          }
        }
      }
    }

    if (bestDomain != null) {
      final aliases = _categoryNameAliases[bestDomain] ?? [bestDomain];
      for (final alias in aliases) {
        for (final c in categories) {
          if (_fold(c.name).contains(alias)) {
            return CategoryMatchSuggestion(
              category: c,
              confidence: brandHit != null ? 0.92 : 0.84,
              reason: brandHit != null
                  ? 'Nhận diện thương hiệu ${brandHit.name}'
                  : 'Khớp từ khoá "$matchedKeyword"',
              matchedBrandName: brandHit?.name,
            );
          }
        }
      }
    }

    // Direct match against user's own category names
    for (final c in categories) {
      final cNorm = _fold(c.name);
      if (cNorm.length >= 2 && (norm.contains(cNorm) || cNorm.contains(norm))) {
        return CategoryMatchSuggestion(
          category: c,
          confidence: 0.80,
          reason: 'Khớp tên danh mục "${c.name}"',
          matchedBrandName: brandHit?.name,
        );
      }
    }

    return null;
  }
}
