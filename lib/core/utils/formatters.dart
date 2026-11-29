import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../constants/vnlogos_registry.dart';

final NumberFormat _vnd = NumberFormat('#,##0', 'vi_VN');

String formatVND(int amount) => '${_vnd.format(amount)} ₫';

/// Tự động viết hoa chữ cái đầu tiên của chuỗi nhập liệu (hỗ trợ bộ gõ tiếng Việt IME).
String capitalizeFirstLetter(String input) {
  if (input.isEmpty) return input;
  final trimmedLeft = input.trimLeft();
  if (trimmedLeft.isEmpty) return input;
  final leadingSpaces = input.length - trimmedLeft.length;
  final firstChar = trimmedLeft[0].toUpperCase();
  if (firstChar == trimmedLeft[0]) return input;
  return '${input.substring(0, leadingSpaces)}$firstChar${trimmedLeft.substring(1)}';
}

/// Formatter chuẩn hóa viết hoa chữ cái đầu tiên khi người dùng nhập liệu trên toàn bộ Finora.
class FinoraCapitalizeFirstFormatter extends TextInputFormatter {
  const FinoraCapitalizeFirstFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;
    final capitalized = capitalizeFirstLetter(newValue.text);
    if (capitalized == newValue.text) return newValue;
    return newValue.copyWith(
      text: capitalized,
      selection: newValue.selection,
      composing: newValue.composing,
    );
  }
}

/// Rút gọn tên ví hiển thị ngắn gọn, súc tích trong danh sách giao dịch.
String formatShortWalletName(String? rawName) {
  if (rawName == null || rawName.trim().isEmpty) return 'Ví chính';
  final clean = rawName.trim();
  final lower = clean.toLowerCase();

  // Nhận diện nhanh các ngân hàng / ví phổ biến để hiển thị mã ngắn gọn kèm hậu tố nếu có
  String? bankShort;
  if (lower.contains('techcombank') || lower.contains('tcb')) {
    bankShort = 'TCB';
  } else if (lower.contains('vietcombank') || lower.contains('vcb')) {
    bankShort = 'VCB';
  } else if (lower.contains('mbbank') ||
      RegExp(r'\bmb\b').hasMatch(lower) ||
      lower.contains('mb bank')) {
    bankShort = 'MB';
  } else if (lower.contains('vietinbank') ||
      lower.contains('vtb') ||
      lower.contains('ctg')) {
    bankShort = 'VTB';
  } else if (lower.contains('bidv')) {
    bankShort = 'BIDV';
  } else if (lower.contains('vpbank') || lower.contains('vpb')) {
    bankShort = 'VPB';
  } else if (lower.contains('tpbank') || lower.contains('tpb')) {
    bankShort = 'TPB';
  } else if (lower.contains('acb')) {
    bankShort = 'ACB';
  } else if (lower.contains('sacombank') || lower.contains('stb')) {
    bankShort = 'STB';
  } else if (lower.contains('agribank') || lower.contains('agri')) {
    bankShort = 'Agri';
  } else if (lower.contains('hdbank') || lower.contains('hdb')) {
    bankShort = 'HDB';
  } else if (lower.contains('vib')) {
    bankShort = 'VIB';
  } else if (lower.contains('shb')) {
    bankShort = 'SHB';
  } else if (lower.contains('msb')) {
    bankShort = 'MSB';
  } else if (lower.contains('ocb')) {
    bankShort = 'OCB';
  } else if (lower.contains('seabank')) {
    bankShort = 'SeABank';
  } else if (lower.contains('momo')) {
    bankShort = 'MoMo';
  } else if (lower.contains('zalopay') || lower.contains('zalo')) {
    bankShort = 'ZaloPay';
  } else if (lower.contains('shopeepay')) {
    bankShort = 'ShopeePay';
  } else if (lower.contains('vnpay')) {
    bankShort = 'VNPay';
  } else if (lower.contains('tiền mặt') || lower.contains('tien mat')) {
    return 'Tiền mặt';
  }

  if (bankShort != null) {
    if (lower.contains('tín dụng') || lower.contains('credit')) {
      return '$bankShort Tín dụng';
    }
    if (lower.contains('tiết kiệm') || lower.contains('tiet kiem')) {
      return '$bankShort TK';
    }
    return bankShort;
  }

  // Rút gọn các cụm từ dài phổ biến
  var shortened = clean
      .replaceAll(RegExp(r'^Ví\s+', caseSensitive: false), '')
      .replaceAll(RegExp(r'^Tài khoản\s+', caseSensitive: false), '')
      .replaceAll(RegExp(r'^Thẻ\s+', caseSensitive: false), '')
      .replaceAll(RegExp(r'\s*\(.*?\)\s*'), ' ')
      .trim();

  if (shortened.length > 12) {
    final parts = shortened.split(RegExp(r'[\s\-·]+'));
    if (parts.length >= 2) {
      final candidate = '${parts.first} ${parts.last}';
      if (candidate.length <= 14) return candidate;
    }
    return '${shortened.substring(0, 11)}…';
  }
  return shortened.isEmpty ? clean : shortened;
}

class Formatters {
  static String formatCurrency(num amount) {
    return '${_vnd.format(amount.toInt())} đ';
  }

  static String shortWalletName(String? rawName) =>
      formatShortWalletName(rawName);
}

/// Mirrors CategoryIconHelper.resolveIcon — maps icon names to emoji.
class CategoryIconHelper {
  static const Map<String, String> _iconMap = {
    'wallet': '💳',
    'credit-card': '💳',
    'banknote': '💵',
    'piggy-bank': '🐷',
    'chart-pie': '📊',
    'target': '🎯',
    'briefcase': '💼',
    'landmark': '🏦',
    'trending-up': '📈',
    'trending-down': '📉',
    'receipt': '🧾',
    'shopping-bag': '🛍️',
    'badge-percent': '🏷️',
    'party-popper': '🎉',
    'construction': '🚧',
    'youtube': '▶️',
    'gift': '🎁',
    'shield': '🛡️',
    'repeat': '🔄',
    'more-horizontal': '💸',
    'utensils': '🍜',
    'car': '🚗',
    'home': '🏠',
    'gamepad': '🎮',
    'heart': '❤️',
    'graduation-cap': '🎓',
    'plane': '✈️',
    'coins': '🪙',
    'bitcoin': '🪙',
    'box': '📦',
    'users': '👥',
    'search': '🔍',
    'sparkles': '✨',
    'command': '⌨️',
    'arrowrightleft': '🔄',
    'layoutgrid': '🎛️',
    'piechart': '📊',
    'handcoins': '🫱🪙',
    'activity': '📈',
    'item-award': '🏆',
    'item-key': '🔑',
    'item-play': '▶️',
    'dollar-sign': '💵',
    'euro': '💶',
    'pound-sterling': '💷',
    'shopping-cart': '🛒',
    'store': '🏪',
    'shirt': '👕',
    'gem': '💎',
    'coffee': '☕',
    'cake': '🍰',
    'bus': '🚌',
    'train': '🚆',
    'bike': '🚲',
    'ship': '🚢',
    'fuel': '⛽',
    'building': '🏢',
    'zap': '⚡',
    'droplet': '💧',
    'flame': '🔥',
    'wrench': '🔧',
    'music': '🎵',
    'ticket': '🎫',
    'clapperboard': '🎬',
    'tv': '📺',
    'dumbbell': '🏋️',
    'stethoscope': '🩺',
    'pill': '💊',
    'book': '📖',
    'smartphone': '📱',
    'laptop': '💻',
    'monitor': '🖥️',
    'camera': '📷',
    'watch': '⌚',
    'headset': '🎧',
    'dog': '🐶',
    'cat': '🐱',
    'award': '🏆',
    'key': '🔑',
    'play': '▶️',
    'phone': '📞',
    'wifi': '📶',
    'scissors': '✂️',
    'brush': '🖌️',
    'glass-water': '🥤',
    'baby': '👶',
    'flower': '🌸',
    'leaf': '🍃',
    'heart-pulse': '❤️‍🩹',
    'first-aid': '🩹',
    'shield-alert': '🛡️',
    'alert-triangle': '⚠️',
    'clock': '⏰',
    'calendar': '📅',
    'apple': '🍎',
    'croissant': '🥐',
    'pizza': '🍕',
    'beer': '🍺',
    'wine': '🍷',
    'trophy': '🏆',
    'calculator': '🧮',
    'school': '🏫',
    'umbrella': '☂️',
    'cloud': '☁️',
    'sun': '☀️',
    'moon': '🌙',
    'wind': '💨',
    'snowflake': '❄️',
    'hammer': '🔨',
    'trash': '🗑️',
    'lock': '🔒',
    'unlock': '🔓',
    'eye': '👁️',
    'mail': '✉️',
    'map-pin': '📍',
    'film': '🎬',
    'video': '📹',
    'anchor': '⚓',
    'compass': '🧭',
    'crown': '👑',
    'fish': '🐟',
    'ghost': '👻',
    'glasses': '👓',
    'hard-hat': '⛑️',
    'palette': '🎨',
    'tent': '⛺',
    'smile': '😊',
    'syringe': '💉',
    // Brands matching web constants/brandIcons.ts
    'brand-shopee': '🛍️', 'shopee': '🛍️',
    'brand-tiktok': '📱', 'tiktok': '📱',
    'brand-lazada': '🛍️', 'lazada': '🛍️',
    'brand-winmart': '🏪', 'winmart': '🏪',
    'brand-grab': '🚗', 'grab': '🚗',
    'brand-netflix': '📺', 'netflix': '📺',
    'brand-spotify': '🎵', 'spotify': '🎵',
    'brand-tiki': '📦', 'tiki': '📦',
    // E-Wallets & Banks matching web constants/banks.ts
    'bank-momo': '👛', 'momo': '👛',
    'bank-zalo': '💬', 'zalo': '💬', 'zalopay': '💬',
    'bank-vnpay': '💳', 'vnpay': '💳',
    'bank-shopeepay': '🛍️', 'shopeepay': '🛍️',
    'bank-viettelmoney': '📱', 'viettelmoney': '📱',
    'bank-vnptmoney': '📱', 'vnptmoney': '📱', 'vnpt': '📱',
    'bank-vcb': '🏦', 'vcb': '🏦', 'vietcombank': '🏦',
    'bank-mbbank': '🏦', 'mbbank': '🏦', 'mb': '🏦',
    'bank-tcb': '🏦', 'tcb': '🏦', 'techcombank': '🏦',
    'bank-bidv': '🏦', 'bidv': '🏦',
    'bank-vtb': '🏦', 'vtb': '🏦', 'vietinbank': '🏦', 'ctg': '🏦',
    'bank-acb': '🏦', 'acb': '🏦',
    'bank-vpb': '🏦', 'vpb': '🏦', 'vpbank': '🏦',
    'bank-tpb': '🏦', 'tpb': '🏦', 'tpbank': '🏦',
    'bank-stb': '🏦', 'stb': '🏦', 'sacombank': '🏦',
    'bank-shb': '🏦', 'shb': '🏦',
    'bank-hdb': '🏦', 'hdb': '🏦', 'hdbank': '🏦',
    'bank-vib': '🏦', 'vib': '🏦',
    'bank-msb': '🏦', 'msb': '🏦',
    'bank-ocb': '🏦', 'ocb': '🏦',
    'bank-sea': '🏦', 'sea': '🏦', 'seabank': '🏦',
    'bank-eib': '🏦', 'eib': '🏦', 'eximbank': '🏦',
    'bank-agri': '🏦', 'agri': '🏦', 'agribank': '🏦',
    'bank-cake': '🧁',
    'bank-timo': '🏦', 'timo': '🏦',
    'bank-cash': '💵', 'cash': '💵', 'tienmat': '💵',
    // Aliases
    'wa': '💳', 'cr': '💳', 'ba': '💵', 'pi': '🐷', 'ch': '📊', 'ta': '🎯',
    'br': '💼', 'la': '🏦', 'tr': '📈', 're': '🧾', 'sh': '🛍️', 'gi': '🎁',
    'mo': '💬', 'ut': '🍲', 'ca': '🚗', 'ho': '🏠', 'ga': '🎮', 'he': '❤️',
    'gr': '🎓', 'pl': '✈️', 'co': '🪙', 'bi': '🪙', 'bo': '📦', 'us': '👥',
    'se': '🔍', 'sp': '✨', 'ar': '🔄', 'ha': '🫱🪙', 'ac': '📈', 'it': '🏆',
  };

  /// 24 Popular Vietnamese Finance & Lifestyle Icons Pack (`assets/icons/popular_24/`)
  static const List<({String id, String label, String assetPath})> popular24Icons = [
    (id: '01-vi-tien', label: 'Ví tiền', assetPath: 'assets/icons/popular_24/01-vi-tien.png'),
    (id: '02-heo-dat', label: 'Tiết kiệm', assetPath: 'assets/icons/popular_24/02-heo-dat.png'),
    (id: '03-an-uong', label: 'Ăn uống', assetPath: 'assets/icons/popular_24/03-an-uong.png'),
    (id: '04-ca-phe', label: 'Cà phê', assetPath: 'assets/icons/popular_24/04-ca-phe.png'),
    (id: '05-mua-sam', label: 'Mua sắm', assetPath: 'assets/icons/popular_24/05-mua-sam.png'),
    (id: '06-xe-co', label: 'Xe cộ', assetPath: 'assets/icons/popular_24/06-xe-co.png'),
    (id: '07-do-xang', label: 'Đổ xăng', assetPath: 'assets/icons/popular_24/07-do-xang.png'),
    (id: '08-nha-o', label: 'Nhà ở', assetPath: 'assets/icons/popular_24/08-nha-o.png'),
    (id: '09-hoa-don-dien', label: 'Tiền điện', assetPath: 'assets/icons/popular_24/09-hoa-don-dien.png'),
    (id: '10-hoa-don-nuoc', label: 'Tiền nước', assetPath: 'assets/icons/popular_24/10-hoa-don-nuoc.png'),
    (id: '11-internet', label: 'Internet', assetPath: 'assets/icons/popular_24/11-internet.png'),
    (id: '12-suc-khoe', label: 'Sức khỏe', assetPath: 'assets/icons/popular_24/12-suc-khoe.png'),
    (id: '13-the-thao', label: 'Thể thao', assetPath: 'assets/icons/popular_24/13-the-thao.png'),
    (id: '14-giao-duc', label: 'Giáo dục', assetPath: 'assets/icons/popular_24/14-giao-duc.png'),
    (id: '15-giai-tri', label: 'Giải trí', assetPath: 'assets/icons/popular_24/15-giai-tri.png'),
    (id: '16-du-lich', label: 'Du lịch', assetPath: 'assets/icons/popular_24/16-du-lich.png'),
    (id: '17-qua-tang', label: 'Quà tặng', assetPath: 'assets/icons/popular_24/17-qua-tang.png'),
    (id: '18-thu-cung', label: 'Thú cưng', assetPath: 'assets/icons/popular_24/18-thu-cung.png'),
    (id: '19-em-be', label: 'Con cái', assetPath: 'assets/icons/popular_24/19-em-be.png'),
    (id: '20-luong', label: 'Tiền lương', assetPath: 'assets/icons/popular_24/20-luong.png'),
    (id: '21-dau-tu', label: 'Đầu tư', assetPath: 'assets/icons/popular_24/21-dau-tu.png'),
    (id: '22-the-ngan-hang', label: 'Thẻ NH', assetPath: 'assets/icons/popular_24/22-the-ngan-hang.png'),
    (id: '23-sua-chua', label: 'Sửa chữa', assetPath: 'assets/icons/popular_24/23-sua-chua.png'),
    (id: '24-dien-thoai', label: 'Điện thoại', assetPath: 'assets/icons/popular_24/24-dien-thoai.png'),
  ];

  static String? getAssetPath(String? iconStr) {
    if (iconStr == null || iconStr.trim().isEmpty) return null;
    var raw = iconStr.trim().toLowerCase();
    if (raw.startsWith('http://') ||
        raw.startsWith('https://') ||
        raw.startsWith('//') ||
        raw.contains('/storage/')) {
      return null;
    }
    if (raw.startsWith('/vnlogos/')) {
      return 'assets${iconStr.trim()}';
    }
    if (raw.startsWith('/icons/popular_24/')) {
      return 'assets${iconStr.trim()}';
    }
    if (raw.startsWith('/banks/')) {
      return 'assets${iconStr.trim()}';
    }
    if (raw.startsWith('assets/')) {
      return iconStr.trim();
    }
    // Resolve vnlogos merchant brands & Vietnamese dishes first (brand-*, dish-*, exact name/alias)
    final vnLogoAsset = VnLogosRegistry.resolveAssetPath(iconStr);
    if (vnLogoAsset != null) {
      return vnLogoAsset;
    }
    for (final p in popular24Icons) {
      if (raw == p.id || raw == '${p.id}.png' || raw == 'pop-${p.id}') {
        return p.assetPath;
      }
    }
    var clean = raw;
    if (clean.startsWith('bank-')) clean = clean.substring(5);
    if (clean.startsWith('brand-')) clean = clean.substring(6);
    if (clean.startsWith('pop-')) clean = clean.substring(4);
    clean = clean.replaceAll(RegExp(r'[^a-z0-9]'), '');

    // Prefer crisp vnlogos bank assets for all 38 Vietnamese banks in vnlogos
    final vnBankPath = VnLogosRegistry.bankAssetPaths[clean];
    if (vnBankPath != null) return vnBankPath;

    const assetMap = {
      // Popular 24 icons
      '01vitien': 'assets/icons/popular_24/01-vi-tien.png',
      '02heodat': 'assets/icons/popular_24/02-heo-dat.png',
      '03anuong': 'assets/icons/popular_24/03-an-uong.png',
      '04caphe': 'assets/icons/popular_24/04-ca-phe.png',
      '05muasam': 'assets/icons/popular_24/05-mua-sam.png',
      '06xeco': 'assets/icons/popular_24/06-xe-co.png',
      '07doxang': 'assets/icons/popular_24/07-do-xang.png',
      '08nhao': 'assets/icons/popular_24/08-nha-o.png',
      '09hoadondien': 'assets/icons/popular_24/09-hoa-don-dien.png',
      '10hoadonnuoc': 'assets/icons/popular_24/10-hoa-don-nuoc.png',
      '11internet': 'assets/icons/popular_24/11-internet.png',
      '12suckhoe': 'assets/icons/popular_24/12-suc-khoe.png',
      '13thethao': 'assets/icons/popular_24/13-the-thao.png',
      '14giaoduc': 'assets/icons/popular_24/14-giao-duc.png',
      '15giaitri': 'assets/icons/popular_24/15-giai-tri.png',
      '16dulich': 'assets/icons/popular_24/16-du-lich.png',
      '17quatang': 'assets/icons/popular_24/17-qua-tang.png',
      '18thucung': 'assets/icons/popular_24/18-thu-cung.png',
      '19embe': 'assets/icons/popular_24/19-em-be.png',
      '20luong': 'assets/icons/popular_24/20-luong.png',
      '21dautu': 'assets/icons/popular_24/21-dau-tu.png',
      '22thenganhang': 'assets/icons/popular_24/22-the-ngan-hang.png',
      '23suachua': 'assets/icons/popular_24/23-sua-chua.png',
      '24dienthoai': 'assets/icons/popular_24/24-dien-thoai.png',
      // Banks (vnlogos) & E-wallets
      'vcb': 'assets/vnlogos/banks/vcb.png',
      'vietcombank': 'assets/vnlogos/banks/vcb.png',
      'tcb': 'assets/vnlogos/banks/tcb.png',
      'techcombank': 'assets/vnlogos/banks/tcb.png',
      'mb': 'assets/vnlogos/banks/mbb.png',
      'mbb': 'assets/vnlogos/banks/mbb.png',
      'mbbank': 'assets/vnlogos/banks/mbb.png',
      'vpb': 'assets/vnlogos/banks/vpb.png',
      'vpbank': 'assets/vnlogos/banks/vpb.png',
      'acb': 'assets/vnlogos/banks/acb.png',
      'tpb': 'assets/vnlogos/banks/tpb.png',
      'tpbank': 'assets/vnlogos/banks/tpb.png',
      'bidv': 'assets/vnlogos/banks/bidv.png',
      'ctg': 'assets/vnlogos/banks/ctg.png',
      'vtb': 'assets/vnlogos/banks/ctg.png',
      'vietinbank': 'assets/vnlogos/banks/ctg.png',
      'vib': 'assets/vnlogos/banks/vib.png',
      'stb': 'assets/vnlogos/banks/stb.png',
      'sacombank': 'assets/vnlogos/banks/stb.png',
      'shb': 'assets/vnlogos/banks/shb.png',
      'hdb': 'assets/vnlogos/banks/hdb.png',
      'hdbank': 'assets/vnlogos/banks/hdb.png',
      'msb': 'assets/vnlogos/banks/msb.png',
      'ocb': 'assets/vnlogos/banks/ocb.png',
      'sea': 'assets/vnlogos/banks/seab.png',
      'seab': 'assets/vnlogos/banks/seab.png',
      'seabank': 'assets/vnlogos/banks/seab.png',
      'eib': 'assets/vnlogos/banks/eib.png',
      'eximbank': 'assets/vnlogos/banks/eib.png',
      'agri': 'assets/vnlogos/banks/agribank.png',
      'agribank': 'assets/vnlogos/banks/agribank.png',
      'lpbank': 'assets/vnlogos/banks/lpb.png',
      'lpb': 'assets/vnlogos/banks/lpb.png',
      'lienvietpostbank': 'assets/vnlogos/banks/lpb.png',
      'namabank': 'assets/vnlogos/banks/nab.png',
      'nab': 'assets/vnlogos/banks/nab.png',
      'abbank': 'assets/vnlogos/banks/abb.png',
      'abb': 'assets/vnlogos/banks/abb.png',
      'pvcombank': 'assets/vnlogos/banks/pvcb.png',
      'pvcb': 'assets/vnlogos/banks/pvcb.png',
      'pvc': 'assets/vnlogos/banks/pvcb.png',
      'bacabank': 'assets/vnlogos/banks/bab.png',
      'bab': 'assets/vnlogos/banks/bab.png',
      'bvbank': 'assets/vnlogos/banks/bvb.png',
      'bvb': 'assets/vnlogos/banks/bvb.png',
      'vietcapitalbank': 'assets/vnlogos/banks/bvb.png',
      'digimi': 'assets/vnlogos/banks/bvb.png',
      'vietabank': 'assets/vnlogos/banks/vab.png',
      'vab': 'assets/vnlogos/banks/vab.png',
      'vietbank': 'assets/vnlogos/banks/vbb.png',
      'vbb': 'assets/vnlogos/banks/vbb.png',
      'ncb': 'assets/banks/ncb.png',
      'izimobile': 'assets/banks/ncb.png',
      'kienlongbank': 'assets/vnlogos/banks/klb.png',
      'klb': 'assets/vnlogos/banks/klb.png',
      'pgbank': 'assets/banks/pgbank.png',
      'pgb': 'assets/banks/pgbank.png',
      'saigonbank': 'assets/banks/saigonbank.png',
      'sgb': 'assets/banks/saigonbank.png',
      'baovietbank': 'assets/vnlogos/banks/bvbh.png',
      'bvbh': 'assets/vnlogos/banks/bvbh.png',
      'baoviet': 'assets/vnlogos/banks/bvbh.png',
      'gpbank': 'assets/banks/gpbank.png',
      'gpb': 'assets/banks/gpbank.png',
      'oceanbank': 'assets/banks/oceanbank.png',
      'mbv': 'assets/banks/oceanbank.png',
      'cbbank': 'assets/banks/cbbank.png',
      'cbb': 'assets/banks/cbbank.png',
      'scb': 'assets/vnlogos/banks/scb.png',
      'coopbank': 'assets/banks/coopbank.png',
      'vbsp': 'assets/banks/vbsp.png',
      'vrb': 'assets/banks/vrb.png',
      'ivb': 'assets/vnlogos/banks/ivb.png',
      'indovinabank': 'assets/vnlogos/banks/ivb.png',
      'cake': 'assets/vnlogos/banks/cake.png',
      'timo': 'assets/banks/timo.jpg',
      'tnex': 'assets/banks/tnex.png',
      'ubank': 'assets/banks/ubank.png',
      'liobank': 'assets/banks/liobank.png',
      'vikki': 'assets/vnlogos/banks/vikki.png',
      'dongabank': 'assets/vnlogos/banks/vikki.png',
      'woori': 'assets/vnlogos/banks/woori.png',
      'wooribank': 'assets/vnlogos/banks/woori.png',
      'shinhan': 'assets/vnlogos/banks/shinhan.png',
      'shinhanbank': 'assets/vnlogos/banks/shinhan.png',
      'hsbc': 'assets/vnlogos/banks/hsbc.png',
      'sc': 'assets/vnlogos/banks/sc.png',
      'standardchartered': 'assets/vnlogos/banks/sc.png',
      'uob': 'assets/vnlogos/banks/uob.png',
      'pbvn': 'assets/vnlogos/banks/pbvn.png',
      'publicbank': 'assets/vnlogos/banks/pbvn.png',
      'hongleong': 'assets/banks/hongleong.png',
      'hongleongbank': 'assets/banks/hongleong.png',
      'cimb': 'assets/vnlogos/banks/cimb.png',
      'kbank': 'assets/banks/kbank.png',
      'momo': 'assets/banks/momo.jpg',
      'zalo': 'assets/banks/zalo.jpg',
      'zalopay': 'assets/banks/zalo.jpg',
      'vnpay': 'assets/banks/vnpay.jpg',
      'shopeepay': 'assets/banks/shopeepay.jpg',
      'viettelmoney': 'assets/banks/viettelmoney.jpg',
      'vnptmoney': 'assets/banks/vnptmoney.jpg',
      'payoo': 'assets/banks/payoo.png',
      'vtcpay': 'assets/banks/vtcpay.png',
      'foxpay': 'assets/banks/foxpay.png',
      'mobifonemoney': 'assets/banks/mobifonemoney.png',
      'smartpay': 'assets/banks/smartpay.png',
      '9pay': 'assets/banks/9pay.png',
      'ninepay': 'assets/banks/9pay.png',
      'appotapay': 'assets/banks/appotapay.png',
      'vinid': 'assets/banks/vinid.png',
      'oneu': 'assets/banks/vinid.png',
      'homecredit': 'assets/banks/homecredit.png',
      'fecredit': 'assets/banks/fecredit.png',
      'hdsaison': 'assets/banks/hdsaison.png',
      'miraeasset': 'assets/banks/miraeasset.png',
      'shopee': 'assets/vnlogos/brands/shopee.png',
      'shopeemall': 'assets/vnlogos/brands/shopee.png',
      'lazada': 'assets/vnlogos/brands/lazada.png',
      'lazadamall': 'assets/vnlogos/brands/lazada.png',
      'tiktok': 'assets/vnlogos/brands/tiktok-shop.png',
      'tiktokshop': 'assets/vnlogos/brands/tiktok-shop.png',
      'winmart': 'assets/vnlogos/brands/winmart.png',
      'winmartplus': 'assets/vnlogos/brands/winmart.png',
      'vinmart': 'assets/vnlogos/brands/winmart.png',
      'vinmartplus': 'assets/vnlogos/brands/winmart.png',
    };

    if (assetMap.containsKey(clean)) return assetMap[clean];
    if (clean.contains('shopee')) return 'assets/vnlogos/brands/shopee.png';
    if (clean.contains('tiktok')) return 'assets/vnlogos/brands/tiktok-shop.png';
    if (clean.contains('lazada')) return 'assets/vnlogos/brands/lazada.png';
    if (clean.contains('winmart') || clean.contains('vinmart')) {
      return 'assets/vnlogos/brands/winmart.png';
    }

    return null;
  }

  static bool isPhoto(String? iconStr, [String? categoryName, String? merchantName]) {
    if (iconStr == null || iconStr.trim().isEmpty) {
      if (categoryName != null && isPhoto(categoryName)) return true;
      if (merchantName != null && isPhoto(merchantName)) return true;
      return false;
    }
    final raw = iconStr.trim().toLowerCase();
    if (raw.startsWith('http://') ||
        raw.startsWith('https://') ||
        raw.startsWith('//') ||
        raw.startsWith('data:image') ||
        raw.startsWith('blob:') ||
        raw.contains('/storage/')) {
      return true;
    }
    if (raw.contains('.png') ||
        raw.contains('.jpg') ||
        raw.contains('.jpeg') ||
        raw.contains('.webp') ||
        raw.contains('.svg') ||
        raw.contains('.gif') ||
        raw.contains('.bmp')) {
      return true;
    }
    if (raw.contains('assets/')) {
      return true;
    }
    if (getAssetPath(iconStr) != null) return true;
    if (categoryName != null && getAssetPath(categoryName) != null) return true;
    if (merchantName != null && getAssetPath(merchantName) != null) return true;
    return false;
  }

  static String resolveIcon(String? iconStr, [String? categoryName]) {
    if (iconStr != null && iconStr.trim().isNotEmpty) {
      final clean = iconStr.trim();
      final lower = clean.toLowerCase();

      // If iconStr is an image URL, asset path, or storage path, NEVER return the path string as an emoji!
      if (lower.startsWith('http://') ||
          lower.startsWith('https://') ||
          lower.startsWith('//') ||
          lower.startsWith('assets/') ||
          lower.contains('/storage/') ||
          lower.startsWith('data:image') ||
          lower.endsWith('.png') ||
          lower.endsWith('.jpg') ||
          lower.endsWith('.jpeg') ||
          lower.endsWith('.webp') ||
          lower.endsWith('.svg')) {
        // Fall through to keyword fallback below
      } else {
        var mapped = _iconMap[lower];
        if (mapped != null) return mapped;

        if (lower.startsWith('bank-')) {
          mapped = _iconMap[lower.substring(5)];
          if (mapped != null) return mapped;
        }
        if (lower.startsWith('brand-')) {
          mapped = _iconMap[lower.substring(6)];
          if (mapped != null) return mapped;
        }

        final lucideIdRegex = RegExp(r'^[a-z0-9_-]+$');
        if (!lucideIdRegex.hasMatch(lower)) {
          return clean;
        }
      }
    }

    // Fallback resolving by category or note name keywords
    if (categoryName != null && categoryName.trim().isNotEmpty) {
      final lowerName = categoryName.trim().toLowerCase();
      if (lowerName.contains('shopee')) return '🛍️';
      if (lowerName.contains('momo')) return '👛';
      if (lowerName.contains('zalo')) return '💬';
      if (lowerName.contains('cà phê') ||
          lowerName.contains('cafe') ||
          lowerName.contains('trà')) return '☕';
      if (lowerName.contains('ăn') ||
          lowerName.contains('cơm') ||
          lowerName.contains('phở') ||
          lowerName.contains('bún')) return '🍜';
      if (lowerName.contains('chợ') ||
          lowerName.contains('rau') ||
          lowerName.contains('siêu thị')) return '🥦';
      if (lowerName.contains('mua sắm') ||
          lowerName.contains('shopping') ||
          lowerName.contains('lazada') ||
          lowerName.contains('tiki')) return '🛍️';
      if (lowerName.contains('nhà ở') ||
          lowerName.contains('tiền nhà') ||
          lowerName.contains('phòng')) return '🏠';
      if (lowerName.contains('xăng') || lowerName.contains('đổ xăng'))
        return '⛽';
      if (lowerName.contains('đi lại') ||
          lowerName.contains('di chuyển') ||
          lowerName.contains('xe') ||
          lowerName.contains('grab')) return '🛵';
      if (lowerName.contains('điện') ||
          lowerName.contains('nước') ||
          lowerName.contains('hóa đơn')) return '⚡';
      if (lowerName.contains('thuốc') ||
          lowerName.contains('sức khỏe') ||
          lowerName.contains('khám')) return '💊';
      if (lowerName.contains('học') ||
          lowerName.contains('giáo dục') ||
          lowerName.contains('sách')) return '🎓';
      if (lowerName.contains('game') ||
          lowerName.contains('chơi') ||
          lowerName.contains('giải trí')) return '🎮';
      if (lowerName.contains('lương') ||
          lowerName.contains('thưởng') ||
          lowerName.contains('thu nhập')) return '💰';
      if (lowerName.contains('cho vay') || lowerName.contains('vay'))
        return '🪙';
      if (lowerName.contains('trả nợ') || lowerName.contains('nợ')) return '🧾';
      if (lowerName.contains('khác')) return '💳';
    }

    return '💸';
  }

  static String resolveTransactionIcon({
    required String transactionType,
    String? categoryIcon,
    String? categoryName,
    String? note,
  }) {
    switch (transactionType) {
      case 'transfer':
        return '⇄';
      case 'credit_card_payment':
        return '💳';
      case 'loan_repayment_received':
        return '🪙';
      case 'debt_repayment_paid':
        return '🧾';
      default:
        return resolveIcon(categoryIcon, categoryName ?? note);
    }
  }
}
