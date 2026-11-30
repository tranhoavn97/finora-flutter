// Auto-generated from https://github.com/RinNguyens/vnlogos
// Contains 38 Vietnamese banks, 179 merchant brands, and 36 Vietnamese dishes.

class VnLogoBrand {
  final String id;
  final String vnId;
  final String name;
  final String assetPath;
  final String colorHex;
  final String category;
  final List<String> aliases;

  const VnLogoBrand({
    required this.id,
    required this.vnId,
    required this.name,
    required this.assetPath,
    required this.colorHex,
    required this.category,
    this.aliases = const [],
  });
}

class VnLogoDish {
  final String id;
  final String vnId;
  final String name;
  final String assetPath;
  final String colorHex;
  final String region;
  final String place;

  const VnLogoDish({
    required this.id,
    required this.vnId,
    required this.name,
    required this.assetPath,
    required this.colorHex,
    required this.region,
    required this.place,
  });
}

class VnLogosRegistry {
  static const Map<String, String> bankAssetPaths = {
    'vcb': 'assets/vnlogos/banks/vcb.png',
    'tcb': 'assets/vnlogos/banks/tcb.png',
    'vpb': 'assets/vnlogos/banks/vpb.png',
    'vib': 'assets/vnlogos/banks/vib.png',
    'bidv': 'assets/vnlogos/banks/bidv.png',
    'vtb': 'assets/vnlogos/banks/ctg.png',
    'mbbank': 'assets/vnlogos/banks/mbb.png',
    'acb': 'assets/vnlogos/banks/acb.png',
    'tpb': 'assets/vnlogos/banks/tpb.png',
    'stb': 'assets/vnlogos/banks/stb.png',
    'hsbc': 'assets/vnlogos/banks/hsbc.png',
    'standardchartered': 'assets/vnlogos/banks/sc.png',
    'agri': 'assets/vnlogos/banks/agribank.png',
    'shb': 'assets/vnlogos/banks/shb.png',
    'hdb': 'assets/vnlogos/banks/hdb.png',
    'ocb': 'assets/vnlogos/banks/ocb.png',
    'sea': 'assets/vnlogos/banks/seab.png',
    'msb': 'assets/vnlogos/banks/msb.png',
    'eib': 'assets/vnlogos/banks/eib.png',
    'lpbank': 'assets/vnlogos/banks/lpb.png',
    'namabank': 'assets/vnlogos/banks/nab.png',
    'scb': 'assets/vnlogos/banks/scb.png',
    'shinhan': 'assets/vnlogos/banks/shinhan.png',
    'uob': 'assets/vnlogos/banks/uob.png',
    'woori': 'assets/vnlogos/banks/woori.png',
    'publicbank': 'assets/vnlogos/banks/pbvn.png',
    'cimb': 'assets/vnlogos/banks/cimb.png',
    'ivb': 'assets/vnlogos/banks/ivb.png',
    'kienlongbank': 'assets/vnlogos/banks/klb.png',
    'abbank': 'assets/vnlogos/banks/abb.png',
    'bacabank': 'assets/vnlogos/banks/bab.png',
    'pvcombank': 'assets/vnlogos/banks/pvcb.png',
    'vietbank': 'assets/vnlogos/banks/vbb.png',
    'vietabank': 'assets/vnlogos/banks/vab.png',
    'bvbank': 'assets/vnlogos/banks/bvb.png',
    'baovietbank': 'assets/vnlogos/banks/bvbh.png',
    'vikki': 'assets/vnlogos/banks/vikki.png',
    'cake': 'assets/vnlogos/banks/cake.png',
  };

  static String? wordmarkForBankCode(String code) {
    final iconPath = bankAssetPaths[code.trim().toLowerCase()];
    if (iconPath == null) return null;
    return iconPath.replaceFirst('assets/vnlogos/banks/', 'assets/vnlogos/wordmarks/');
  }

  static const List<VnLogoBrand> brands = [
    VnLogoBrand(id: 'brand-lazada', vnId: 'lazada', name: 'Lazada', assetPath: 'assets/vnlogos/brands/lazada.png', colorHex: '#0F146D', category: 'Mua sắm online', aliases: []),
    VnLogoBrand(id: 'brand-shopee', vnId: 'shopee', name: 'Shopee', assetPath: 'assets/vnlogos/brands/shopee.png', colorHex: '#EE4D2D', category: 'Mua sắm online', aliases: ['shopeepay', 'shopeefood']),
    VnLogoBrand(id: 'brand-tiki', vnId: 'tiki', name: 'Tiki', assetPath: 'assets/vnlogos/brands/tiki.png', colorHex: '#1A94FF', category: 'Mua sắm online', aliases: []),
    VnLogoBrand(id: 'brand-tiktok-shop', vnId: 'tiktok-shop', name: 'TikTok Shop', assetPath: 'assets/vnlogos/brands/tiktok-shop.png', colorHex: '#000000', category: 'Mua sắm online', aliases: ['tiktokshop', 'tik tok shop', 'tiktok']),
    VnLogoBrand(id: 'brand-be', vnId: 'be', name: 'Be', assetPath: 'assets/vnlogos/brands/be.png', colorHex: '#FFD400', category: 'Di chuyển', aliases: ['be group', 'becar', 'bebike', 'be car', 'be bike']),
    VnLogoBrand(id: 'brand-grab', vnId: 'grab', name: 'Grab', assetPath: 'assets/vnlogos/brands/grab.png', colorHex: '#00B14F', category: 'Di chuyển', aliases: ['grabfood', 'grabcar', 'grabbike', 'grab food']),
    VnLogoBrand(id: 'brand-xanh-sm', vnId: 'xanh-sm', name: 'Xanh SM', assetPath: 'assets/vnlogos/brands/xanh-sm.png', colorHex: '#00A5B5', category: 'Di chuyển', aliases: ['xanhsm', 'gsm xanh sm']),
    VnLogoBrand(id: 'brand-aeon', vnId: 'aeon', name: 'AEON', assetPath: 'assets/vnlogos/brands/aeon.png', colorHex: '#B5007A', category: 'Siêu thị', aliases: ['aeon mall', 'aeon citimart']),
    VnLogoBrand(id: 'brand-bach-hoa-xanh', vnId: 'bach-hoa-xanh', name: 'Bách Hoá Xanh', assetPath: 'assets/vnlogos/brands/bach-hoa-xanh.png', colorHex: '#009A44', category: 'Siêu thị', aliases: ['bach hoa xanh', 'bhx']),
    VnLogoBrand(id: 'brand-coopmart', vnId: 'coopmart', name: 'Co.opmart', assetPath: 'assets/vnlogos/brands/coopmart.png', colorHex: '#E30613', category: 'Siêu thị', aliases: ['coopmart', 'co op mart', 'co.op food', 'coop food', 'co.opxtra', 'coopxtra']),
    VnLogoBrand(id: 'brand-go', vnId: 'go', name: 'GO!', assetPath: 'assets/vnlogos/brands/go.png', colorHex: '#00813E', category: 'Siêu thị', aliases: ['big c', 'bigc', 'go mall']),
    VnLogoBrand(id: 'brand-lotte-mart', vnId: 'lotte-mart', name: 'Lotte Mart', assetPath: 'assets/vnlogos/brands/lotte-mart.png', colorHex: '#E60012', category: 'Siêu thị', aliases: ['lottemart']),
    VnLogoBrand(id: 'brand-mm-mega-market', vnId: 'mm-mega-market', name: 'MM Mega Market', assetPath: 'assets/vnlogos/brands/mm-mega-market.png', colorHex: '#00428E', category: 'Siêu thị', aliases: ['mega market', 'megamarket', 'mm mega']),
    VnLogoBrand(id: 'brand-winmart', vnId: 'winmart', name: 'WinMart', assetPath: 'assets/vnlogos/brands/winmart.png', colorHex: '#E1251B', category: 'Siêu thị', aliases: ['win mart', 'winmart+', 'vinmart', 'vinmart+']),
    VnLogoBrand(id: 'brand-7-eleven', vnId: '7-eleven', name: '7-Eleven', assetPath: 'assets/vnlogos/brands/7-eleven.png', colorHex: '#008061', category: 'Tiện lợi', aliases: ['7eleven', 'seven eleven', '711', '7 11']),
    VnLogoBrand(id: 'brand-circle-k', vnId: 'circle-k', name: 'Circle K', assetPath: 'assets/vnlogos/brands/circle-k.png', colorHex: '#DA291C', category: 'Tiện lợi', aliases: ['circlek']),
    VnLogoBrand(id: 'brand-familymart', vnId: 'familymart', name: 'FamilyMart', assetPath: 'assets/vnlogos/brands/familymart.png', colorHex: '#0068B7', category: 'Tiện lợi', aliases: ['family mart']),
    VnLogoBrand(id: 'brand-gs25', vnId: 'gs25', name: 'GS25', assetPath: 'assets/vnlogos/brands/gs25.png', colorHex: '#0A8FD1', category: 'Tiện lợi', aliases: ['gs 25']),
    VnLogoBrand(id: 'brand-ministop', vnId: 'ministop', name: 'Ministop', assetPath: 'assets/vnlogos/brands/ministop.png', colorHex: '#1D3C8F', category: 'Tiện lợi', aliases: ['mini stop']),
    VnLogoBrand(id: 'brand-arabica', vnId: 'arabica', name: '%Arabica', assetPath: 'assets/vnlogos/brands/arabica.png', colorHex: '#FFFFFF', category: 'Cà phê & Trà sữa', aliases: ['arabica']),
    VnLogoBrand(id: 'brand-ong-bau', vnId: 'ong-bau', name: 'Cà phê Ông Bầu', assetPath: 'assets/vnlogos/brands/ong-bau.png', colorHex: '#FFCC08', category: 'Cà phê & Trà sữa', aliases: ['ong bau', 'ông bầu']),
    VnLogoBrand(id: 'brand-cong-ca-phe', vnId: 'cong-ca-phe', name: 'Cộng Cà Phê', assetPath: 'assets/vnlogos/brands/cong-ca-phe.png', colorHex: '#FFFFFF', category: 'Cà phê & Trà sữa', aliases: ['cong ca phe', 'cong caphe']),
    VnLogoBrand(id: 'brand-gong-cha', vnId: 'gong-cha', name: 'Gong Cha', assetPath: 'assets/vnlogos/brands/gong-cha.png', colorHex: '#C90020', category: 'Cà phê & Trà sữa', aliases: ['gongcha']),
    VnLogoBrand(id: 'brand-katinat', vnId: 'katinat', name: 'Katinat', assetPath: 'assets/vnlogos/brands/katinat.png', colorHex: '#D5CFEB', category: 'Cà phê & Trà sữa', aliases: ['katinat saigon kafe']),
    VnLogoBrand(id: 'brand-koi-the', vnId: 'koi-the', name: 'Koi Thé', assetPath: 'assets/vnlogos/brands/koi-the.png', colorHex: '#F5D8BA', category: 'Cà phê & Trà sữa', aliases: ['koi the', 'payoo koi']),
    VnLogoBrand(id: 'brand-mixue', vnId: 'mixue', name: 'Mixue', assetPath: 'assets/vnlogos/brands/mixue.png', colorHex: '#FC0001', category: 'Cà phê & Trà sữa', aliases: []),
    VnLogoBrand(id: 'brand-phe-la', vnId: 'phe-la', name: 'Phê La', assetPath: 'assets/vnlogos/brands/phe-la.png', colorHex: '#E96736', category: 'Cà phê & Trà sữa', aliases: ['phe la']),
    VnLogoBrand(id: 'brand-the-coffee-house', vnId: 'the-coffee-house', name: 'The Coffee House', assetPath: 'assets/vnlogos/brands/the-coffee-house.png', colorHex: '#DB622B', category: 'Cà phê & Trà sữa', aliases: []),
    VnLogoBrand(id: 'brand-tocotoco', vnId: 'tocotoco', name: 'Tocotoco', assetPath: 'assets/vnlogos/brands/tocotoco.png', colorHex: '#FFFFFF', category: 'Cà phê & Trà sữa', aliases: ['toco toco']),
    VnLogoBrand(id: 'brand-trung-nguyen-legend', vnId: 'trung-nguyen-legend', name: 'Trung Nguyên Legend', assetPath: 'assets/vnlogos/brands/trung-nguyen-legend.png', colorHex: '#FFFFFF', category: 'Cà phê & Trà sữa', aliases: ['trung nguyen legend', 'trung nguyen', 'e-coffee']),
    VnLogoBrand(id: 'brand-highlands', vnId: 'highlands', name: 'Highlands Coffee', assetPath: 'assets/vnlogos/brands/highlands.png', colorHex: '#A6192E', category: 'Cà phê & Đồ ăn nhanh', aliases: ['highlands', 'highland coffee']),
    VnLogoBrand(id: 'brand-jollibee', vnId: 'jollibee', name: 'Jollibee', assetPath: 'assets/vnlogos/brands/jollibee.png', colorHex: '#E31837', category: 'Cà phê & Đồ ăn nhanh', aliases: []),
    VnLogoBrand(id: 'brand-kfc', vnId: 'kfc', name: 'KFC', assetPath: 'assets/vnlogos/brands/kfc.png', colorHex: '#E4002B', category: 'Cà phê & Đồ ăn nhanh', aliases: []),
    VnLogoBrand(id: 'brand-lotteria', vnId: 'lotteria', name: 'Lotteria', assetPath: 'assets/vnlogos/brands/lotteria.png', colorHex: '#E2001A', category: 'Cà phê & Đồ ăn nhanh', aliases: []),
    VnLogoBrand(id: 'brand-mcdonalds', vnId: 'mcdonalds', name: 'McDonald\'s', assetPath: 'assets/vnlogos/brands/mcdonalds.png', colorHex: '#DA291C', category: 'Cà phê & Đồ ăn nhanh', aliases: ['mcdonald', 'mcdonalds']),
    VnLogoBrand(id: 'brand-phuc-long', vnId: 'phuc-long', name: 'Phúc Long', assetPath: 'assets/vnlogos/brands/phuc-long.png', colorHex: '#0F5132', category: 'Cà phê & Đồ ăn nhanh', aliases: ['phuc long', 'phuclong']),
    VnLogoBrand(id: 'brand-pizza-4ps', vnId: 'pizza-4ps', name: 'Pizza 4P\'s', assetPath: 'assets/vnlogos/brands/pizza-4ps.png', colorHex: '#1C1C1C', category: 'Cà phê & Đồ ăn nhanh', aliases: ['pizza 4ps', '4p\'s', '4ps']),
    VnLogoBrand(id: 'brand-starbucks', vnId: 'starbucks', name: 'Starbucks', assetPath: 'assets/vnlogos/brands/starbucks.png', colorHex: '#00704A', category: 'Cà phê & Đồ ăn nhanh', aliases: []),
    VnLogoBrand(id: 'brand-banh-mi-huynh-hoa', vnId: 'banh-mi-huynh-hoa', name: 'Bánh mì Huỳnh Hoa', assetPath: 'assets/vnlogos/brands/banh-mi-huynh-hoa.png', colorHex: '#FFFFFF', category: 'Đồ ăn nhanh', aliases: ['banh mi huynh hoa', 'huynh hoa']),
    VnLogoBrand(id: 'brand-burger-king', vnId: 'burger-king', name: 'Burger King', assetPath: 'assets/vnlogos/brands/burger-king.png', colorHex: '#FFFFFF', category: 'Đồ ăn nhanh', aliases: ['burgerking']),
    VnLogoBrand(id: 'brand-dominos', vnId: 'dominos', name: 'Domino\'s Pizza', assetPath: 'assets/vnlogos/brands/dominos.png', colorHex: '#10597C', category: 'Đồ ăn nhanh', aliases: ['dominos', 'domino\'s']),
    VnLogoBrand(id: 'brand-pizza-hut', vnId: 'pizza-hut', name: 'Pizza Hut', assetPath: 'assets/vnlogos/brands/pizza-hut.png', colorHex: '#FFFFFF', category: 'Đồ ăn nhanh', aliases: ['pizzahut']),
    VnLogoBrand(id: 'brand-popeyes', vnId: 'popeyes', name: 'Popeyes', assetPath: 'assets/vnlogos/brands/popeyes.png', colorHex: '#FFFFFF', category: 'Đồ ăn nhanh', aliases: []),
    VnLogoBrand(id: 'brand-subway', vnId: 'subway', name: 'Subway', assetPath: 'assets/vnlogos/brands/subway.png', colorHex: '#FFFFFF', category: 'Đồ ăn nhanh', aliases: []),
    VnLogoBrand(id: 'brand-texas-chicken', vnId: 'texas-chicken', name: 'Texas Chicken', assetPath: 'assets/vnlogos/brands/texas-chicken.png', colorHex: '#FFFFFF', category: 'Đồ ăn nhanh', aliases: []),
    VnLogoBrand(id: 'brand-pizza-company', vnId: 'pizza-company', name: 'The Pizza Company', assetPath: 'assets/vnlogos/brands/pizza-company.png', colorHex: '#008556', category: 'Đồ ăn nhanh', aliases: ['pizza company']),
    VnLogoBrand(id: 'brand-ashima', vnId: 'ashima', name: 'Ashima', assetPath: 'assets/vnlogos/brands/ashima.png', colorHex: '#231F20', category: 'Lẩu & Nướng', aliases: []),
    VnLogoBrand(id: 'brand-dookki', vnId: 'dookki', name: 'Dookki', assetPath: 'assets/vnlogos/brands/dookki.png', colorHex: '#FFFFFF', category: 'Lẩu & Nướng', aliases: []),
    VnLogoBrand(id: 'brand-gogi', vnId: 'gogi', name: 'Gogi House', assetPath: 'assets/vnlogos/brands/gogi.png', colorHex: '#FFFFFF', category: 'Lẩu & Nướng', aliases: ['gogi']),
    VnLogoBrand(id: 'brand-haidilao', vnId: 'haidilao', name: 'Haidilao', assetPath: 'assets/vnlogos/brands/haidilao.png', colorHex: '#FF3334', category: 'Lẩu & Nướng', aliases: ['hai di lao']),
    VnLogoBrand(id: 'brand-hutong', vnId: 'hutong', name: 'Hutong', assetPath: 'assets/vnlogos/brands/hutong.png', colorHex: '#FFFFFF', category: 'Lẩu & Nướng', aliases: []),
    VnLogoBrand(id: 'brand-kichi-kichi', vnId: 'kichi-kichi', name: 'Kichi-Kichi', assetPath: 'assets/vnlogos/brands/kichi-kichi.png', colorHex: '#FFFFFF', category: 'Lẩu & Nướng', aliases: ['kichi kichi', 'kichikichi']),
    VnLogoBrand(id: 'brand-king-bbq', vnId: 'king-bbq', name: 'King BBQ', assetPath: 'assets/vnlogos/brands/king-bbq.png', colorHex: '#FFFFFF', category: 'Lẩu & Nướng', aliases: []),
    VnLogoBrand(id: 'brand-lau-phan', vnId: 'lau-phan', name: 'Lẩu Phan', assetPath: 'assets/vnlogos/brands/lau-phan.png', colorHex: '#FFFFFF', category: 'Lẩu & Nướng', aliases: ['lau phan']),
    VnLogoBrand(id: 'brand-manwah', vnId: 'manwah', name: 'Manwah', assetPath: 'assets/vnlogos/brands/manwah.png', colorHex: '#FFFFFF', category: 'Lẩu & Nướng', aliases: []),
    VnLogoBrand(id: 'brand-sumo-bbq', vnId: 'sumo-bbq', name: 'Sumo BBQ', assetPath: 'assets/vnlogos/brands/sumo-bbq.png', colorHex: '#FFFFFF', category: 'Lẩu & Nướng', aliases: ['sumo yakiniku', 'sumogoya']),
    VnLogoBrand(id: 'brand-al-frescos', vnId: 'al-frescos', name: 'Al Fresco\'s', assetPath: 'assets/vnlogos/brands/al-frescos.png', colorHex: '#0E0C0F', category: 'Nhà hàng', aliases: ['al frescos', 'alfresco']),
    VnLogoBrand(id: 'brand-crystal-jade', vnId: 'crystal-jade', name: 'Crystal Jade', assetPath: 'assets/vnlogos/brands/crystal-jade.png', colorHex: '#6C3BB8', category: 'Nhà hàng', aliases: []),
    VnLogoBrand(id: 'brand-isushi', vnId: 'isushi', name: 'iSushi', assetPath: 'assets/vnlogos/brands/isushi.png', colorHex: '#FFFFFF', category: 'Nhà hàng', aliases: []),
    VnLogoBrand(id: 'brand-marukame-udon', vnId: 'marukame-udon', name: 'Marukame Udon', assetPath: 'assets/vnlogos/brands/marukame-udon.png', colorHex: '#C81332', category: 'Nhà hàng', aliases: ['marukame']),
    VnLogoBrand(id: 'brand-nha-hang-ngon', vnId: 'nha-hang-ngon', name: 'Nhà hàng Ngon', assetPath: 'assets/vnlogos/brands/nha-hang-ngon.png', colorHex: '#FFFFFF', category: 'Nhà hàng', aliases: ['quan an ngon', 'nha hang ngon']),
    VnLogoBrand(id: 'brand-pho-thin', vnId: 'pho-thin', name: 'Phở Thìn', assetPath: 'assets/vnlogos/brands/pho-thin.png', colorHex: '#FFFFFF', category: 'Nhà hàng', aliases: ['pho thin']),
    VnLogoBrand(id: 'brand-quan-bui', vnId: 'quan-bui', name: 'Quán Bụi', assetPath: 'assets/vnlogos/brands/quan-bui.png', colorHex: '#FFFFFF', category: 'Nhà hàng', aliases: ['quan bui']),
    VnLogoBrand(id: 'brand-sushi-hokkaido-sachi', vnId: 'sushi-hokkaido-sachi', name: 'Sushi Hokkaido Sachi', assetPath: 'assets/vnlogos/brands/sushi-hokkaido-sachi.png', colorHex: '#DCC64C', category: 'Nhà hàng', aliases: ['hokkaido sachi']),
    VnLogoBrand(id: 'brand-sushi-tei', vnId: 'sushi-tei', name: 'Sushi Tei', assetPath: 'assets/vnlogos/brands/sushi-tei.png', colorHex: '#005D28', category: 'Nhà hàng', aliases: []),
    VnLogoBrand(id: 'brand-tokyo-deli', vnId: 'tokyo-deli', name: 'Tokyo Deli', assetPath: 'assets/vnlogos/brands/tokyo-deli.png', colorHex: '#FFFFFF', category: 'Nhà hàng', aliases: []),
    VnLogoBrand(id: 'brand-wrap-roll', vnId: 'wrap-roll', name: 'Wrap & Roll', assetPath: 'assets/vnlogos/brands/wrap-roll.png', colorHex: '#FFFFFF', category: 'Nhà hàng', aliases: ['wrap and roll', 'wrap roll']),
    VnLogoBrand(id: 'brand-abc-bakery', vnId: 'abc-bakery', name: 'ABC Bakery', assetPath: 'assets/vnlogos/brands/abc-bakery.png', colorHex: '#C62125', category: 'Tiệm bánh', aliases: []),
    VnLogoBrand(id: 'brand-banh-mi-nhu-lan', vnId: 'banh-mi-nhu-lan', name: 'Bánh mì Như Lan', assetPath: 'assets/vnlogos/brands/banh-mi-nhu-lan.png', colorHex: '#FFFFFF', category: 'Tiệm bánh', aliases: ['banh mi nhu lan', 'nhu lan']),
    VnLogoBrand(id: 'brand-breadtalk', vnId: 'breadtalk', name: 'BreadTalk', assetPath: 'assets/vnlogos/brands/breadtalk.png', colorHex: '#FFFFFF', category: 'Tiệm bánh', aliases: ['bread talk']),
    VnLogoBrand(id: 'brand-givral', vnId: 'givral', name: 'Givral', assetPath: 'assets/vnlogos/brands/givral.png', colorHex: '#FFFFFF', category: 'Tiệm bánh', aliases: []),
    VnLogoBrand(id: 'brand-paris-baguette', vnId: 'paris-baguette', name: 'Paris Baguette', assetPath: 'assets/vnlogos/brands/paris-baguette.png', colorHex: '#FFFFFF', category: 'Tiệm bánh', aliases: []),
    VnLogoBrand(id: 'brand-tous-les-jours', vnId: 'tous-les-jours', name: 'Tous les Jours', assetPath: 'assets/vnlogos/brands/tous-les-jours.png', colorHex: '#075837', category: 'Tiệm bánh', aliases: ['tous les jour', 'tlj']),
    VnLogoBrand(id: 'brand-guardian', vnId: 'guardian', name: 'Guardian', assetPath: 'assets/vnlogos/brands/guardian.png', colorHex: '#E8502C', category: 'Nhà thuốc & Làm đẹp', aliases: []),
    VnLogoBrand(id: 'brand-hasaki', vnId: 'hasaki', name: 'Hasaki', assetPath: 'assets/vnlogos/brands/hasaki.png', colorHex: '#2E6B4F', category: 'Nhà thuốc & Làm đẹp', aliases: []),
    VnLogoBrand(id: 'brand-long-chau', vnId: 'long-chau', name: 'Long Châu', assetPath: 'assets/vnlogos/brands/long-chau.png', colorHex: '#1A4FA0', category: 'Nhà thuốc & Làm đẹp', aliases: ['long chau', 'nha thuoc long chau', 'fpt long chau']),
    VnLogoBrand(id: 'brand-pharmacity', vnId: 'pharmacity', name: 'Pharmacity', assetPath: 'assets/vnlogos/brands/pharmacity.png', colorHex: '#00A859', category: 'Nhà thuốc & Làm đẹp', aliases: []),
    VnLogoBrand(id: 'brand-bhd-star', vnId: 'bhd-star', name: 'BHD Star', assetPath: 'assets/vnlogos/brands/bhd-star.png', colorHex: '#5FA72E', category: 'Rạp phim & Giải trí', aliases: ['bhd', 'bhd star cineplex']),
    VnLogoBrand(id: 'brand-cgv', vnId: 'cgv', name: 'CGV', assetPath: 'assets/vnlogos/brands/cgv.png', colorHex: '#E71A0F', category: 'Rạp phim & Giải trí', aliases: ['cgv cinemas']),
    VnLogoBrand(id: 'brand-galaxy-cinema', vnId: 'galaxy-cinema', name: 'Galaxy Cinema', assetPath: 'assets/vnlogos/brands/galaxy-cinema.png', colorHex: '#F26B21', category: 'Rạp phim & Giải trí', aliases: ['galaxy cinemas', 'galaxycine']),
    VnLogoBrand(id: 'brand-lotte-cinema', vnId: 'lotte-cinema', name: 'Lotte Cinema', assetPath: 'assets/vnlogos/brands/lotte-cinema.png', colorHex: '#ED1C24', category: 'Rạp phim & Giải trí', aliases: ['lottecinema']),
    VnLogoBrand(id: 'brand-netflix', vnId: 'netflix', name: 'Netflix', assetPath: 'assets/vnlogos/brands/netflix.png', colorHex: '#000000', category: 'Rạp phim & Giải trí', aliases: ['netflix.com']),
    VnLogoBrand(id: 'brand-spotify', vnId: 'spotify', name: 'Spotify', assetPath: 'assets/vnlogos/brands/spotify.png', colorHex: '#000000', category: 'Rạp phim & Giải trí', aliases: []),
    VnLogoBrand(id: 'brand-bamboo-airways', vnId: 'bamboo-airways', name: 'Bamboo Airways', assetPath: 'assets/vnlogos/brands/bamboo-airways.png', colorHex: '#006D3A', category: 'Xăng dầu & Du lịch', aliases: ['bamboo air']),
    VnLogoBrand(id: 'brand-petrolimex', vnId: 'petrolimex', name: 'Petrolimex', assetPath: 'assets/vnlogos/brands/petrolimex.png', colorHex: '#00519E', category: 'Xăng dầu & Du lịch', aliases: ['plx']),
    VnLogoBrand(id: 'brand-pvoil', vnId: 'pvoil', name: 'PVOIL', assetPath: 'assets/vnlogos/brands/pvoil.png', colorHex: '#E31E24', category: 'Xăng dầu & Du lịch', aliases: ['pv oil']),
    VnLogoBrand(id: 'brand-traveloka', vnId: 'traveloka', name: 'Traveloka', assetPath: 'assets/vnlogos/brands/traveloka.png', colorHex: '#1BA0E2', category: 'Xăng dầu & Du lịch', aliases: []),
    VnLogoBrand(id: 'brand-vietjet', vnId: 'vietjet', name: 'Vietjet Air', assetPath: 'assets/vnlogos/brands/vietjet.png', colorHex: '#E3242B', category: 'Xăng dầu & Du lịch', aliases: ['vietjet', 'vietjetair']),
    VnLogoBrand(id: 'brand-vietnam-airlines', vnId: 'vietnam-airlines', name: 'Vietnam Airlines', assetPath: 'assets/vnlogos/brands/vietnam-airlines.png', colorHex: '#00677F', category: 'Xăng dầu & Du lịch', aliases: ['vietnamairlines']),
    VnLogoBrand(id: 'brand-cellphones', vnId: 'cellphones', name: 'CellphoneS', assetPath: 'assets/vnlogos/brands/cellphones.png', colorHex: '#D70018', category: 'Điện máy & Bán lẻ', aliases: ['cellphone s']),
    VnLogoBrand(id: 'brand-dien-may-xanh', vnId: 'dien-may-xanh', name: 'Điện Máy Xanh', assetPath: 'assets/vnlogos/brands/dien-may-xanh.png', colorHex: '#0B5DAA', category: 'Điện máy & Bán lẻ', aliases: ['dien may xanh', 'dienmayxanh', 'dmx']),
    VnLogoBrand(id: 'brand-fahasa', vnId: 'fahasa', name: 'Fahasa', assetPath: 'assets/vnlogos/brands/fahasa.png', colorHex: '#C92127', category: 'Điện máy & Bán lẻ', aliases: []),
    VnLogoBrand(id: 'brand-fpt-shop', vnId: 'fpt-shop', name: 'FPT Shop', assetPath: 'assets/vnlogos/brands/fpt-shop.png', colorHex: '#CB1C22', category: 'Điện máy & Bán lẻ', aliases: ['fptshop']),
    VnLogoBrand(id: 'brand-the-gioi-di-dong', vnId: 'the-gioi-di-dong', name: 'Thế Giới Di Động', assetPath: 'assets/vnlogos/brands/the-gioi-di-dong.png', colorHex: '#000000', category: 'Điện máy & Bán lẻ', aliases: ['the gioi di dong', 'thegioididong', 'tgdd']),
    VnLogoBrand(id: 'brand-uniqlo', vnId: 'uniqlo', name: 'Uniqlo', assetPath: 'assets/vnlogos/brands/uniqlo.png', colorHex: '#E60012', category: 'Điện máy & Bán lẻ', aliases: []),
    VnLogoBrand(id: 'brand-di-dong-viet', vnId: 'di-dong-viet', name: 'Di Động Việt', assetPath: 'assets/vnlogos/brands/di-dong-viet.png', colorHex: '#FFFFFF', category: 'Chuỗi điện máy', aliases: ['didongviet']),
    VnLogoBrand(id: 'brand-dien-may-hc', vnId: 'dien-may-hc', name: 'Điện Máy HC', assetPath: 'assets/vnlogos/brands/dien-may-hc.png', colorHex: '#0066B3', category: 'Chuỗi điện máy', aliases: ['dienmayhc']),
    VnLogoBrand(id: 'brand-gearvn', vnId: 'gearvn', name: 'GearVN', assetPath: 'assets/vnlogos/brands/gearvn.png', colorHex: '#FFFFFF', category: 'Chuỗi điện máy', aliases: []),
    VnLogoBrand(id: 'brand-hoang-ha-mobile', vnId: 'hoang-ha-mobile', name: 'Hoàng Hà Mobile', assetPath: 'assets/vnlogos/brands/hoang-ha-mobile.png', colorHex: '#FFFFFF', category: 'Chuỗi điện máy', aliases: ['hoanghamobile']),
    VnLogoBrand(id: 'brand-mediamart', vnId: 'mediamart', name: 'MediaMart', assetPath: 'assets/vnlogos/brands/mediamart.png', colorHex: '#E30613', category: 'Chuỗi điện máy', aliases: []),
    VnLogoBrand(id: 'brand-nguyen-kim', vnId: 'nguyen-kim', name: 'Nguyễn Kim', assetPath: 'assets/vnlogos/brands/nguyen-kim.png', colorHex: '#FF383C', category: 'Chuỗi điện máy', aliases: ['nguyenkim']),
    VnLogoBrand(id: 'brand-phong-vu', vnId: 'phong-vu', name: 'Phong Vũ', assetPath: 'assets/vnlogos/brands/phong-vu.png', colorHex: '#1435C3', category: 'Chuỗi điện máy', aliases: ['phongvu']),
    VnLogoBrand(id: 'brand-pico', vnId: 'pico', name: 'Pico', assetPath: 'assets/vnlogos/brands/pico.png', colorHex: '#FFFFFF', category: 'Chuỗi điện máy', aliases: []),
    VnLogoBrand(id: 'brand-fpt-telecom', vnId: 'fpt-telecom', name: 'FPT Telecom', assetPath: 'assets/vnlogos/brands/fpt-telecom.png', colorHex: '#FFFFFF', category: 'Viễn thông', aliases: ['fpttelecom']),
    VnLogoBrand(id: 'brand-mobifone', vnId: 'mobifone', name: 'MobiFone', assetPath: 'assets/vnlogos/brands/mobifone.png', colorHex: '#FFFFFF', category: 'Viễn thông', aliases: []),
    VnLogoBrand(id: 'brand-viettel', vnId: 'viettel', name: 'Viettel', assetPath: 'assets/vnlogos/brands/viettel.png', colorHex: '#EE0033', category: 'Viễn thông', aliases: []),
    VnLogoBrand(id: 'brand-vnpt', vnId: 'vnpt', name: 'VNPT', assetPath: 'assets/vnlogos/brands/vnpt.png', colorHex: '#1265B6', category: 'Viễn thông', aliases: []),
    VnLogoBrand(id: 'brand-chill-sky-bar', vnId: 'chill-sky-bar', name: 'Chill Sky Bar', assetPath: 'assets/vnlogos/brands/chill-sky-bar.png', colorHex: '#111111', category: 'Giải trí & Bar', aliases: ['chill skybar']),
    VnLogoBrand(id: 'brand-icool', vnId: 'icool', name: 'ICOOL Karaoke', assetPath: 'assets/vnlogos/brands/icool.png', colorHex: '#1C1C34', category: 'Giải trí & Bar', aliases: ['icool']),
    VnLogoBrand(id: 'brand-pasteur-street', vnId: 'pasteur-street', name: 'Pasteur Street Brewing', assetPath: 'assets/vnlogos/brands/pasteur-street.png', colorHex: '#FFFFFF', category: 'Giải trí & Bar', aliases: ['pasteur street']),
    VnLogoBrand(id: 'brand-vuvuzela', vnId: 'vuvuzela', name: 'Vuvuzela', assetPath: 'assets/vnlogos/brands/vuvuzela.png', colorHex: '#FFFFFF', category: 'Giải trí & Bar', aliases: []),
    VnLogoBrand(id: 'brand-an-cuong', vnId: 'an-cuong', name: 'An Cường', assetPath: 'assets/vnlogos/brands/an-cuong.png', colorHex: '#5D5D5F', category: 'Nội thất', aliases: ['ancuong']),
    VnLogoBrand(id: 'brand-baya', vnId: 'baya', name: 'BAYA', assetPath: 'assets/vnlogos/brands/baya.png', colorHex: '#E95D2C', category: 'Nội thất', aliases: []),
    VnLogoBrand(id: 'brand-hafele', vnId: 'hafele', name: 'Hafele', assetPath: 'assets/vnlogos/brands/hafele.png', colorHex: '#CC2229', category: 'Nội thất', aliases: []),
    VnLogoBrand(id: 'brand-index-living-mall', vnId: 'index-living-mall', name: 'Index Living Mall', assetPath: 'assets/vnlogos/brands/index-living-mall.png', colorHex: '#FFFFFF', category: 'Nội thất', aliases: ['indexlivingmall']),
    VnLogoBrand(id: 'brand-jysk', vnId: 'jysk', name: 'JYSK', assetPath: 'assets/vnlogos/brands/jysk.png', colorHex: '#143C8A', category: 'Nội thất', aliases: []),
    VnLogoBrand(id: 'brand-kohler', vnId: 'kohler', name: 'Kohler', assetPath: 'assets/vnlogos/brands/kohler.png', colorHex: '#FFFFFF', category: 'Nội thất', aliases: []),
    VnLogoBrand(id: 'brand-malloca', vnId: 'malloca', name: 'Malloca', assetPath: 'assets/vnlogos/brands/malloca.png', colorHex: '#163851', category: 'Nội thất', aliases: []),
    VnLogoBrand(id: 'brand-nha-xinh', vnId: 'nha-xinh', name: 'Nhà Xinh', assetPath: 'assets/vnlogos/brands/nha-xinh.png', colorHex: '#1D1D1B', category: 'Nội thất', aliases: ['nhaxinh']),
    VnLogoBrand(id: 'brand-acer', vnId: 'acer', name: 'Acer', assetPath: 'assets/vnlogos/brands/acer.png', colorHex: '#FFFFFF', category: 'Máy tính & Công nghệ', aliases: []),
    VnLogoBrand(id: 'brand-asus', vnId: 'asus', name: 'ASUS', assetPath: 'assets/vnlogos/brands/asus.png', colorHex: '#FFFFFF', category: 'Máy tính & Công nghệ', aliases: []),
    VnLogoBrand(id: 'brand-bkav', vnId: 'bkav', name: 'BKAV', assetPath: 'assets/vnlogos/brands/bkav.png', colorHex: '#FF6E01', category: 'Máy tính & Công nghệ', aliases: []),
    VnLogoBrand(id: 'brand-canon', vnId: 'canon', name: 'Canon', assetPath: 'assets/vnlogos/brands/canon.png', colorHex: '#FFFFFF', category: 'Máy tính & Công nghệ', aliases: []),
    VnLogoBrand(id: 'brand-dell', vnId: 'dell', name: 'Dell', assetPath: 'assets/vnlogos/brands/dell.png', colorHex: '#007DB8', category: 'Máy tính & Công nghệ', aliases: []),
    VnLogoBrand(id: 'brand-hp', vnId: 'hp', name: 'HP', assetPath: 'assets/vnlogos/brands/hp.png', colorHex: '#FFFFFF', category: 'Máy tính & Công nghệ', aliases: ['hp inc', 'hp store', 'hewlett packard']),
    VnLogoBrand(id: 'brand-lenovo', vnId: 'lenovo', name: 'Lenovo', assetPath: 'assets/vnlogos/brands/lenovo.png', colorHex: '#E60012', category: 'Máy tính & Công nghệ', aliases: []),
    VnLogoBrand(id: 'brand-logitech', vnId: 'logitech', name: 'Logitech', assetPath: 'assets/vnlogos/brands/logitech.png', colorHex: '#FFFFFF', category: 'Máy tính & Công nghệ', aliases: []),
    VnLogoBrand(id: 'brand-apple', vnId: 'apple', name: 'Apple', assetPath: 'assets/vnlogos/brands/apple.png', colorHex: '#FFFFFF', category: 'Điện tử & Gia dụng', aliases: []),
    VnLogoBrand(id: 'brand-daikin', vnId: 'daikin', name: 'Daikin', assetPath: 'assets/vnlogos/brands/daikin.png', colorHex: '#FFFFFF', category: 'Điện tử & Gia dụng', aliases: []),
    VnLogoBrand(id: 'brand-dien-quang', vnId: 'dien-quang', name: 'Điện Quang', assetPath: 'assets/vnlogos/brands/dien-quang.png', colorHex: '#0054A6', category: 'Điện tử & Gia dụng', aliases: ['dienquang']),
    VnLogoBrand(id: 'brand-electrolux', vnId: 'electrolux', name: 'Electrolux', assetPath: 'assets/vnlogos/brands/electrolux.png', colorHex: '#FFFFFF', category: 'Điện tử & Gia dụng', aliases: []),
    VnLogoBrand(id: 'brand-hitachi', vnId: 'hitachi', name: 'Hitachi', assetPath: 'assets/vnlogos/brands/hitachi.png', colorHex: '#FFFFFF', category: 'Điện tử & Gia dụng', aliases: []),
    VnLogoBrand(id: 'brand-kangaroo', vnId: 'kangaroo', name: 'Kangaroo', assetPath: 'assets/vnlogos/brands/kangaroo.png', colorHex: '#0072BC', category: 'Điện tử & Gia dụng', aliases: []),
    VnLogoBrand(id: 'brand-lg', vnId: 'lg', name: 'LG', assetPath: 'assets/vnlogos/brands/lg.png', colorHex: '#A50034', category: 'Điện tử & Gia dụng', aliases: ['lg electronics', 'lge']),
    VnLogoBrand(id: 'brand-panasonic', vnId: 'panasonic', name: 'Panasonic', assetPath: 'assets/vnlogos/brands/panasonic.png', colorHex: '#FFFFFF', category: 'Điện tử & Gia dụng', aliases: []),
    VnLogoBrand(id: 'brand-philips', vnId: 'philips', name: 'Philips', assetPath: 'assets/vnlogos/brands/philips.png', colorHex: '#0B5ED7', category: 'Điện tử & Gia dụng', aliases: []),
    VnLogoBrand(id: 'brand-rang-dong', vnId: 'rang-dong', name: 'Rạng Đông', assetPath: 'assets/vnlogos/brands/rang-dong.png', colorHex: '#E31E24', category: 'Điện tử & Gia dụng', aliases: ['rangdong']),
    VnLogoBrand(id: 'brand-samsung', vnId: 'samsung', name: 'Samsung', assetPath: 'assets/vnlogos/brands/samsung.png', colorHex: '#1428A0', category: 'Điện tử & Gia dụng', aliases: []),
    VnLogoBrand(id: 'brand-sharp', vnId: 'sharp', name: 'Sharp', assetPath: 'assets/vnlogos/brands/sharp.png', colorHex: '#FFFFFF', category: 'Điện tử & Gia dụng', aliases: []),
    VnLogoBrand(id: 'brand-sony', vnId: 'sony', name: 'Sony', assetPath: 'assets/vnlogos/brands/sony.png', colorHex: '#000000', category: 'Điện tử & Gia dụng', aliases: []),
    VnLogoBrand(id: 'brand-sunhouse', vnId: 'sunhouse', name: 'Sunhouse', assetPath: 'assets/vnlogos/brands/sunhouse.png', colorHex: '#F7931E', category: 'Điện tử & Gia dụng', aliases: []),
    VnLogoBrand(id: 'brand-toshiba', vnId: 'toshiba', name: 'Toshiba', assetPath: 'assets/vnlogos/brands/toshiba.png', colorHex: '#FFFFFF', category: 'Điện tử & Gia dụng', aliases: []),
    VnLogoBrand(id: 'brand-xiaomi', vnId: 'xiaomi', name: 'Xiaomi', assetPath: 'assets/vnlogos/brands/xiaomi.png', colorHex: '#FF6900', category: 'Điện tử & Gia dụng', aliases: []),
    VnLogoBrand(id: 'brand-dong-tam', vnId: 'dong-tam', name: 'Đồng Tâm', assetPath: 'assets/vnlogos/brands/dong-tam.png', colorHex: '#C8102E', category: 'Vật liệu xây dựng', aliases: ['dongtam']),
    VnLogoBrand(id: 'brand-hoa-phat', vnId: 'hoa-phat', name: 'Hòa Phát', assetPath: 'assets/vnlogos/brands/hoa-phat.png', colorHex: '#FFFFFF', category: 'Vật liệu xây dựng', aliases: ['hoaphat']),
    VnLogoBrand(id: 'brand-hoa-sen', vnId: 'hoa-sen', name: 'Hoa Sen', assetPath: 'assets/vnlogos/brands/hoa-sen.png', colorHex: '#8C110A', category: 'Vật liệu xây dựng', aliases: ['hoasen']),
    VnLogoBrand(id: 'brand-insee', vnId: 'insee', name: 'INSEE', assetPath: 'assets/vnlogos/brands/insee.png', colorHex: '#FFFFFF', category: 'Vật liệu xây dựng', aliases: []),
    VnLogoBrand(id: 'brand-prime', vnId: 'prime', name: 'Prime', assetPath: 'assets/vnlogos/brands/prime.png', colorHex: '#00539F', category: 'Vật liệu xây dựng', aliases: ['prime group']),
    VnLogoBrand(id: 'brand-toto', vnId: 'toto', name: 'TOTO', assetPath: 'assets/vnlogos/brands/toto.png', colorHex: '#FFFFFF', category: 'Vật liệu xây dựng', aliases: []),
    VnLogoBrand(id: 'brand-vicem', vnId: 'vicem', name: 'Vicem', assetPath: 'assets/vnlogos/brands/vicem.png', colorHex: '#FFFFFF', category: 'Vật liệu xây dựng', aliases: []),
    VnLogoBrand(id: 'brand-viglacera', vnId: 'viglacera', name: 'Viglacera', assetPath: 'assets/vnlogos/brands/viglacera.png', colorHex: '#0E4D92', category: 'Vật liệu xây dựng', aliases: []),
    VnLogoBrand(id: 'brand-an-phong', vnId: 'an-phong', name: 'An Phong', assetPath: 'assets/vnlogos/brands/an-phong.png', colorHex: '#DD121C', category: 'Xây dựng', aliases: ['anphong']),
    VnLogoBrand(id: 'brand-cc1', vnId: 'cc1', name: 'CC1', assetPath: 'assets/vnlogos/brands/cc1.png', colorHex: '#FFFFFF', category: 'Xây dựng', aliases: []),
    VnLogoBrand(id: 'brand-central-cons', vnId: 'central-cons', name: 'Central Cons', assetPath: 'assets/vnlogos/brands/central-cons.png', colorHex: '#FFFFFF', category: 'Xây dựng', aliases: ['centralcons']),
    VnLogoBrand(id: 'brand-coteccons', vnId: 'coteccons', name: 'Coteccons', assetPath: 'assets/vnlogos/brands/coteccons.png', colorHex: '#121F48', category: 'Xây dựng', aliases: []),
    VnLogoBrand(id: 'brand-delta-group', vnId: 'delta-group', name: 'Delta Group', assetPath: 'assets/vnlogos/brands/delta-group.png', colorHex: '#FFFFFF', category: 'Xây dựng', aliases: ['deltagroup']),
    VnLogoBrand(id: 'brand-fecon', vnId: 'fecon', name: 'FECON', assetPath: 'assets/vnlogos/brands/fecon.png', colorHex: '#F0682E', category: 'Xây dựng', aliases: []),
    VnLogoBrand(id: 'brand-hoa-binh', vnId: 'hoa-binh', name: 'Hòa Bình', assetPath: 'assets/vnlogos/brands/hoa-binh.png', colorHex: '#0B4EA2', category: 'Xây dựng', aliases: ['hoabinh']),
    VnLogoBrand(id: 'brand-hung-thinh-incons', vnId: 'hung-thinh-incons', name: 'Hưng Thịnh Incons', assetPath: 'assets/vnlogos/brands/hung-thinh-incons.png', colorHex: '#FFFFFF', category: 'Xây dựng', aliases: ['hungthinhincons']),
    VnLogoBrand(id: 'brand-licogi', vnId: 'licogi', name: 'Licogi', assetPath: 'assets/vnlogos/brands/licogi.png', colorHex: '#D92F2F', category: 'Xây dựng', aliases: []),
    VnLogoBrand(id: 'brand-newtecons', vnId: 'newtecons', name: 'Newtecons', assetPath: 'assets/vnlogos/brands/newtecons.png', colorHex: '#FFFFFF', category: 'Xây dựng', aliases: []),
    VnLogoBrand(id: 'brand-phuc-hung-holdings', vnId: 'phuc-hung-holdings', name: 'Phục Hưng Holdings', assetPath: 'assets/vnlogos/brands/phuc-hung-holdings.png', colorHex: '#FFFFFF', category: 'Xây dựng', aliases: ['phuchungholdings']),
    VnLogoBrand(id: 'brand-ricons', vnId: 'ricons', name: 'Ricons', assetPath: 'assets/vnlogos/brands/ricons.png', colorHex: '#FFFFFF', category: 'Xây dựng', aliases: []),
    VnLogoBrand(id: 'brand-searefico', vnId: 'searefico', name: 'Searefico', assetPath: 'assets/vnlogos/brands/searefico.png', colorHex: '#B12029', category: 'Xây dựng', aliases: []),
    VnLogoBrand(id: 'brand-song-da', vnId: 'song-da', name: 'Sông Đà', assetPath: 'assets/vnlogos/brands/song-da.png', colorHex: '#0072BC', category: 'Xây dựng', aliases: ['songda']),
    VnLogoBrand(id: 'brand-unicons', vnId: 'unicons', name: 'Unicons', assetPath: 'assets/vnlogos/brands/unicons.png', colorHex: '#FFFFFF', category: 'Xây dựng', aliases: []),
    VnLogoBrand(id: 'brand-vinaconex', vnId: 'vinaconex', name: 'Vinaconex', assetPath: 'assets/vnlogos/brands/vinaconex.png', colorHex: '#1B4298', category: 'Xây dựng', aliases: []),
    VnLogoBrand(id: 'brand-1-1-2-architects', vnId: '1-1-2-architects', name: '1+1>2 Architects', assetPath: 'assets/vnlogos/brands/1-1-2-architects.png', colorHex: '#E4002B', category: 'Kiến trúc', aliases: ['112architects']),
    VnLogoBrand(id: 'brand-a21studio', vnId: 'a21studio', name: 'a21studio', assetPath: 'assets/vnlogos/brands/a21studio.png', colorHex: '#9C4A2F', category: 'Kiến trúc', aliases: []),
    VnLogoBrand(id: 'brand-archetype-vietnam', vnId: 'archetype-vietnam', name: 'Archetype Vietnam', assetPath: 'assets/vnlogos/brands/archetype-vietnam.png', colorHex: '#FFFFFF', category: 'Kiến trúc', aliases: ['archetypevietnam']),
    VnLogoBrand(id: 'brand-g8a-architecture', vnId: 'g8a-architecture', name: 'G8A Architecture', assetPath: 'assets/vnlogos/brands/g8a-architecture.png', colorHex: '#FFFFFF', category: 'Kiến trúc', aliases: ['g8aarchitecture']),
    VnLogoBrand(id: 'brand-h-p-architects', vnId: 'h-p-architects', name: 'H&P Architects', assetPath: 'assets/vnlogos/brands/h-p-architects.png', colorHex: '#FFFFFF', category: 'Kiến trúc', aliases: ['hparchitects']),
    VnLogoBrand(id: 'brand-ho-khue-architects', vnId: 'ho-khue-architects', name: 'Ho Khue Architects', assetPath: 'assets/vnlogos/brands/ho-khue-architects.png', colorHex: '#5A6B5D', category: 'Kiến trúc', aliases: ['hokhuearchitects']),
    VnLogoBrand(id: 'brand-kientruc-o', vnId: 'kientruc-o', name: 'Kientruc O', assetPath: 'assets/vnlogos/brands/kientruc-o.png', colorHex: '#ECECEC', category: 'Kiến trúc', aliases: ['kientruco']),
    VnLogoBrand(id: 'brand-mia-design-studio', vnId: 'mia-design-studio', name: 'MIA Design Studio', assetPath: 'assets/vnlogos/brands/mia-design-studio.png', colorHex: '#FFFFFF', category: 'Kiến trúc', aliases: ['miadesignstudio']),
    VnLogoBrand(id: 'brand-sanuki-daisuke', vnId: 'sanuki-daisuke', name: 'Sanuki Daisuke', assetPath: 'assets/vnlogos/brands/sanuki-daisuke.png', colorHex: '#2B2B2B', category: 'Kiến trúc', aliases: ['sanukidaisuke']),
    VnLogoBrand(id: 'brand-t3-architecture', vnId: 't3-architecture', name: 'T3 Architecture', assetPath: 'assets/vnlogos/brands/t3-architecture.png', colorHex: '#1E1E1E', category: 'Kiến trúc', aliases: ['t3architecture']),
    VnLogoBrand(id: 'brand-tropical-space', vnId: 'tropical-space', name: 'Tropical Space', assetPath: 'assets/vnlogos/brands/tropical-space.png', colorHex: '#A0522D', category: 'Kiến trúc', aliases: ['tropicalspace']),
    VnLogoBrand(id: 'brand-vtn-architects', vnId: 'vtn-architects', name: 'VTN Architects', assetPath: 'assets/vnlogos/brands/vtn-architects.png', colorHex: '#FFFFFF', category: 'Kiến trúc', aliases: ['vtnarchitects']),
  ];

  static const List<VnLogoDish> dishes = [
    VnLogoDish(id: 'dish-pho-bo', vnId: 'pho-bo', name: 'Phở bò', assetPath: 'assets/vnlogos/dishes/pho-bo.png', colorHex: '#1C2541', region: 'Miền Bắc', place: 'Hà Nội'),
    VnLogoDish(id: 'dish-bun-cha', vnId: 'bun-cha', name: 'Bún chả', assetPath: 'assets/vnlogos/dishes/bun-cha.png', colorHex: '#1C2541', region: 'Miền Bắc', place: 'Hà Nội'),
    VnLogoDish(id: 'dish-bun-thang', vnId: 'bun-thang', name: 'Bún thang', assetPath: 'assets/vnlogos/dishes/bun-thang.png', colorHex: '#1C2541', region: 'Miền Bắc', place: 'Hà Nội'),
    VnLogoDish(id: 'dish-cha-ca-la-vong', vnId: 'cha-ca-la-vong', name: 'Chả cá Lã Vọng', assetPath: 'assets/vnlogos/dishes/cha-ca-la-vong.png', colorHex: '#1C2541', region: 'Miền Bắc', place: 'Phố Chả Cá, Hà Nội'),
    VnLogoDish(id: 'dish-banh-cuon', vnId: 'banh-cuon', name: 'Bánh cuốn', assetPath: 'assets/vnlogos/dishes/banh-cuon.png', colorHex: '#1C2541', region: 'Miền Bắc', place: 'Thanh Trì, Hà Nội'),
    VnLogoDish(id: 'dish-bun-dau-mam-tom', vnId: 'bun-dau-mam-tom', name: 'Bún đậu mắm tôm', assetPath: 'assets/vnlogos/dishes/bun-dau-mam-tom.png', colorHex: '#1C2541', region: 'Miền Bắc', place: 'Hà Nội'),
    VnLogoDish(id: 'dish-banh-chung', vnId: 'banh-chung', name: 'Bánh chưng', assetPath: 'assets/vnlogos/dishes/banh-chung.png', colorHex: '#1C2541', region: 'Miền Bắc', place: 'Đồng bằng Bắc Bộ'),
    VnLogoDish(id: 'dish-nem-ran', vnId: 'nem-ran', name: 'Nem rán', assetPath: 'assets/vnlogos/dishes/nem-ran.png', colorHex: '#1C2541', region: 'Miền Bắc', place: 'Hà Nội'),
    VnLogoDish(id: 'dish-xoi-xeo', vnId: 'xoi-xeo', name: 'Xôi xéo', assetPath: 'assets/vnlogos/dishes/xoi-xeo.png', colorHex: '#1C2541', region: 'Miền Bắc', place: 'Hà Nội'),
    VnLogoDish(id: 'dish-ca-phe-trung', vnId: 'ca-phe-trung', name: 'Cà phê trứng', assetPath: 'assets/vnlogos/dishes/ca-phe-trung.png', colorHex: '#1C2541', region: 'Miền Bắc', place: 'Phố cổ Hà Nội'),
    VnLogoDish(id: 'dish-banh-da-cua', vnId: 'banh-da-cua', name: 'Bánh đa cua', assetPath: 'assets/vnlogos/dishes/banh-da-cua.png', colorHex: '#1C2541', region: 'Miền Bắc', place: 'Hải Phòng'),
    VnLogoDish(id: 'dish-cha-muc', vnId: 'cha-muc', name: 'Chả mực', assetPath: 'assets/vnlogos/dishes/cha-muc.png', colorHex: '#1C2541', region: 'Miền Bắc', place: 'Hạ Long, Quảng Ninh'),
    VnLogoDish(id: 'dish-bun-bo-hue', vnId: 'bun-bo-hue', name: 'Bún bò Huế', assetPath: 'assets/vnlogos/dishes/bun-bo-hue.png', colorHex: '#5B2C6F', region: 'Miền Trung', place: 'Huế'),
    VnLogoDish(id: 'dish-mi-quang', vnId: 'mi-quang', name: 'Mì Quảng', assetPath: 'assets/vnlogos/dishes/mi-quang.png', colorHex: '#5B2C6F', region: 'Miền Trung', place: 'Quảng Nam'),
    VnLogoDish(id: 'dish-cao-lau', vnId: 'cao-lau', name: 'Cao lầu', assetPath: 'assets/vnlogos/dishes/cao-lau.png', colorHex: '#5B2C6F', region: 'Miền Trung', place: 'Hội An'),
    VnLogoDish(id: 'dish-banh-beo', vnId: 'banh-beo', name: 'Bánh bèo chén', assetPath: 'assets/vnlogos/dishes/banh-beo.png', colorHex: '#5B2C6F', region: 'Miền Trung', place: 'Huế'),
    VnLogoDish(id: 'dish-banh-bot-loc', vnId: 'banh-bot-loc', name: 'Bánh bột lọc', assetPath: 'assets/vnlogos/dishes/banh-bot-loc.png', colorHex: '#5B2C6F', region: 'Miền Trung', place: 'Huế'),
    VnLogoDish(id: 'dish-com-hen', vnId: 'com-hen', name: 'Cơm hến', assetPath: 'assets/vnlogos/dishes/com-hen.png', colorHex: '#5B2C6F', region: 'Miền Trung', place: 'Cồn Hến, Huế'),
    VnLogoDish(id: 'dish-nem-lui', vnId: 'nem-lui', name: 'Nem lụi', assetPath: 'assets/vnlogos/dishes/nem-lui.png', colorHex: '#5B2C6F', region: 'Miền Trung', place: 'Huế'),
    VnLogoDish(id: 'dish-banh-mi-hoi-an', vnId: 'banh-mi-hoi-an', name: 'Bánh mì Hội An', assetPath: 'assets/vnlogos/dishes/banh-mi-hoi-an.png', colorHex: '#5B2C6F', region: 'Miền Trung', place: 'Hội An'),
    VnLogoDish(id: 'dish-banh-can', vnId: 'banh-can', name: 'Bánh căn', assetPath: 'assets/vnlogos/dishes/banh-can.png', colorHex: '#5B2C6F', region: 'Miền Trung', place: 'Phan Rang, Ninh Thuận'),
    VnLogoDish(id: 'dish-bun-cha-ca', vnId: 'bun-cha-ca', name: 'Bún chả cá', assetPath: 'assets/vnlogos/dishes/bun-cha-ca.png', colorHex: '#5B2C6F', region: 'Miền Trung', place: 'Đà Nẵng'),
    VnLogoDish(id: 'dish-com-ga', vnId: 'com-ga', name: 'Cơm gà', assetPath: 'assets/vnlogos/dishes/com-ga.png', colorHex: '#5B2C6F', region: 'Miền Trung', place: 'Hội An · Tam Kỳ'),
    VnLogoDish(id: 'dish-banh-trang-cuon-thit-heo', vnId: 'banh-trang-cuon-thit-heo', name: 'Bánh tráng cuốn thịt heo', assetPath: 'assets/vnlogos/dishes/banh-trang-cuon-thit-heo.png', colorHex: '#5B2C6F', region: 'Miền Trung', place: 'Đà Nẵng'),
    VnLogoDish(id: 'dish-com-tam', vnId: 'com-tam', name: 'Cơm tấm', assetPath: 'assets/vnlogos/dishes/com-tam.png', colorHex: '#2F5A2A', region: 'Miền Nam', place: 'Sài Gòn'),
    VnLogoDish(id: 'dish-banh-xeo', vnId: 'banh-xeo', name: 'Bánh xèo', assetPath: 'assets/vnlogos/dishes/banh-xeo.png', colorHex: '#2F5A2A', region: 'Miền Nam', place: 'Miền Tây'),
    VnLogoDish(id: 'dish-goi-cuon', vnId: 'goi-cuon', name: 'Gỏi cuốn', assetPath: 'assets/vnlogos/dishes/goi-cuon.png', colorHex: '#2F5A2A', region: 'Miền Nam', place: 'Sài Gòn'),
    VnLogoDish(id: 'dish-hu-tieu-nam-vang', vnId: 'hu-tieu-nam-vang', name: 'Hủ tiếu Nam Vang', assetPath: 'assets/vnlogos/dishes/hu-tieu-nam-vang.png', colorHex: '#2F5A2A', region: 'Miền Nam', place: 'Sài Gòn'),
    VnLogoDish(id: 'dish-banh-khot', vnId: 'banh-khot', name: 'Bánh khọt', assetPath: 'assets/vnlogos/dishes/banh-khot.png', colorHex: '#2F5A2A', region: 'Miền Nam', place: 'Vũng Tàu'),
    VnLogoDish(id: 'dish-lau-mam', vnId: 'lau-mam', name: 'Lẩu mắm', assetPath: 'assets/vnlogos/dishes/lau-mam.png', colorHex: '#2F5A2A', region: 'Miền Nam', place: 'Cần Thơ · miền Tây'),
    VnLogoDish(id: 'dish-ca-loc-nuong-trui', vnId: 'ca-loc-nuong-trui', name: 'Cá lóc nướng trui', assetPath: 'assets/vnlogos/dishes/ca-loc-nuong-trui.png', colorHex: '#2F5A2A', region: 'Miền Nam', place: 'Đồng bằng sông Cửu Long'),
    VnLogoDish(id: 'dish-ca-kho-to', vnId: 'ca-kho-to', name: 'Cá kho tộ', assetPath: 'assets/vnlogos/dishes/ca-kho-to.png', colorHex: '#2F5A2A', region: 'Miền Nam', place: 'Miền Tây'),
    VnLogoDish(id: 'dish-banh-canh-cua', vnId: 'banh-canh-cua', name: 'Bánh canh cua', assetPath: 'assets/vnlogos/dishes/banh-canh-cua.png', colorHex: '#2F5A2A', region: 'Miền Nam', place: 'Sài Gòn'),
    VnLogoDish(id: 'dish-che-ba-mau', vnId: 'che-ba-mau', name: 'Chè ba màu', assetPath: 'assets/vnlogos/dishes/che-ba-mau.png', colorHex: '#2F5A2A', region: 'Miền Nam', place: 'Sài Gòn'),
    VnLogoDish(id: 'dish-banh-tet', vnId: 'banh-tet', name: 'Bánh tét', assetPath: 'assets/vnlogos/dishes/banh-tet.png', colorHex: '#2F5A2A', region: 'Miền Nam', place: 'Nam Bộ'),
    VnLogoDish(id: 'dish-ca-phe-sua-da', vnId: 'ca-phe-sua-da', name: 'Cà phê sữa đá', assetPath: 'assets/vnlogos/dishes/ca-phe-sua-da.png', colorHex: '#2F5A2A', region: 'Miền Nam', place: 'Sài Gòn'),
  ];

  static String normalizeSearch(String input) {
    const diacritics =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ'
        'ÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴÈÉẸẺẼÊỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠÙÚỤỦŨƯỪỨỰỬỮỲÝỴỶỸĐ';
    const replacements =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd'
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
    final buf = StringBuffer();
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      final idx = diacritics.indexOf(ch);
      buf.write(idx >= 0 ? replacements[idx] : ch.toLowerCase());
    }
    return buf
        .toString()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .trim();
  }

  static final Map<String, VnLogoBrand> _brandByKey = _buildBrandLookup();
  static final Map<String, VnLogoDish> _dishByKey = _buildDishLookup();

  static Map<String, VnLogoBrand> _buildBrandLookup() {
    final map = <String, VnLogoBrand>{};
    for (final b in brands) {
      map[b.id.toLowerCase()] = b;
      map[b.vnId.toLowerCase()] = b;
      map[b.vnId.replaceAll('-', '').toLowerCase()] = b;
      map[normalizeSearch(b.name)] = b;
      for (final a in b.aliases) {
        final norm = normalizeSearch(a);
        if (norm.isNotEmpty) {
          map[norm] = b;
          map[norm.replaceAll(' ', '')] = b;
        }
      }
    }
    final tiktok = map['tiktok-shop'];
    if (tiktok != null) {
      map['brand-tiktok'] = tiktok;
      map['tiktok'] = tiktok;
      map['tiktok_shop'] = tiktok;
      map['tiktokshop'] = tiktok;
    }
    final xanhSm = map['xanh-sm'];
    if (xanhSm != null) {
      map['green-sm'] = xanhSm;
      map['green_sm'] = xanhSm;
      map['greensm'] = xanhSm;
      map['green sm'] = xanhSm;
    }
    return map;
  }

  static Map<String, VnLogoDish> _buildDishLookup() {
    final map = <String, VnLogoDish>{};
    for (final d in dishes) {
      map[d.id.toLowerCase()] = d;
      map[d.vnId.toLowerCase()] = d;
      map[d.vnId.replaceAll('-', '').toLowerCase()] = d;
      map[normalizeSearch(d.name)] = d;
    }
    return map;
  }

  static VnLogoBrand? resolveBrand(String? input) {
    if (input == null || input.trim().isEmpty) return null;
    final raw = input.trim().toLowerCase();
    if (_brandByKey.containsKey(raw)) return _brandByKey[raw];
    var stripped = raw;
    if (stripped.startsWith('brand-')) stripped = stripped.substring(6);
    if (stripped.startsWith('/vnlogos/brands/')) {
      stripped = stripped.substring('/vnlogos/brands/'.length).replaceAll('.png', '');
    } else if (stripped.startsWith('assets/vnlogos/brands/')) {
      stripped = stripped.substring('assets/vnlogos/brands/'.length).replaceAll('.png', '');
    }
    if (_brandByKey.containsKey(stripped)) return _brandByKey[stripped];
    final compact = stripped.replaceAll(RegExp(r'[^a-z0-9]'), '');
    if (_brandByKey.containsKey(compact)) return _brandByKey[compact];
    final norm = normalizeSearch(input);
    if (_brandByKey.containsKey(norm)) return _brandByKey[norm];
    return null;
  }

  static VnLogoDish? resolveDish(String? input) {
    if (input == null || input.trim().isEmpty) return null;
    final raw = input.trim().toLowerCase();
    if (_dishByKey.containsKey(raw)) return _dishByKey[raw];
    var stripped = raw;
    if (stripped.startsWith('dish-')) stripped = stripped.substring(5);
    if (stripped.startsWith('/vnlogos/dishes/')) {
      stripped = stripped.substring('/vnlogos/dishes/'.length).replaceAll('.png', '');
    } else if (stripped.startsWith('assets/vnlogos/dishes/')) {
      stripped = stripped.substring('assets/vnlogos/dishes/'.length).replaceAll('.png', '');
    }
    if (_dishByKey.containsKey(stripped)) return _dishByKey[stripped];
    final compact = stripped.replaceAll(RegExp(r'[^a-z0-9]'), '');
    if (_dishByKey.containsKey(compact)) return _dishByKey[compact];
    final norm = normalizeSearch(input);
    if (_dishByKey.containsKey(norm)) return _dishByKey[norm];
    return null;
  }

  /// Resolves any brand or dish icon string (or statement merchant name) to a Flutter asset path.
  static String? resolveAssetPath(String? input) {
    if (input == null || input.trim().isEmpty) return null;
    final raw = input.trim();
    final lower = raw.toLowerCase();
    if (lower.startsWith('/vnlogos/')) {
      return 'assets$raw';
    }
    if (lower.startsWith('assets/vnlogos/')) {
      return raw;
    }
    final brand = resolveBrand(raw);
    if (brand != null) return brand.assetPath;
    final dish = resolveDish(raw);
    if (dish != null) return dish.assetPath;
    return null;
  }

  /// Matches a merchant brand inside a Vietnamese bank statement / merchant note.
  static VnLogoBrand? matchBrandInText(String? text) {
    if (text == null || text.trim().isEmpty) return null;
    final direct = resolveBrand(text);
    if (direct != null) return direct;
    final normText = normalizeSearch(text);
    if (normText.length < 2) return null;
    final padded = ' $normText ';
    VnLogoBrand? best;
    int bestPos = 1 << 30;
    int bestLen = 0;
    for (final b in brands) {
      final terms = <String>[b.name, ...b.aliases];
      for (final term in terms) {
        final norm = normalizeSearch(term);
        if (norm.length < 2) continue;
        final pos = padded.indexOf(' $norm ');
        if (pos != -1) {
          if (pos < bestPos || (pos == bestPos && norm.length > bestLen)) {
            best = b;
            bestPos = pos;
            bestLen = norm.length;
          }
        }
      }
    }
    return best;
  }

  static const Map<String, List<String>> _dishAliases = {
    'pho-bo': ['pho bo', 'pho tai', 'pho chin', 'pho ga', 'pho cuon', 'pho tron', 'pho'],
    'banh-mi-hoi-an': ['banh mi', 'banh my', 'banhmi', 'o banh mi'],
    'ca-phe-sua-da': ['ca phe sua', 'ca phe da', 'ca phe', 'caphe', 'cafe', 'bac xiu', 'espresso', 'americano', 'latte', 'cappuccino'],
    'ca-phe-trung': ['ca phe trung', 'cafe trung', 'caphe trung'],
    'bun-bo-hue': ['bun bo hue', 'bun bo'],
    'bun-cha': ['bun cha ha noi', 'bun cha'],
    'bun-cha-ca': ['bun cha ca', 'bun ca'],
    'bun-dau-mam-tom': ['bun dau mam tom', 'bun dau'],
    'bun-thang': ['bun thang', 'bun rieu', 'bun moc', 'bun thit nuong', 'bun'],
    'com-tam': ['com tam', 'com suon', 'com binh dan', 'com van phong', 'com trua', 'com toi', 'com hop', 'com'],
    'com-ga': ['com ga', 'com ga xoi mo', 'ga ran', 'ga nuong'],
    'com-hen': ['com hen', 'bun hen'],
    'hu-tieu-nam-vang': ['hu tieu', 'hu tiu', 'mi van than', 'mi xao'],
    'mi-quang': ['mi quang', 'my quang'],
    'cao-lau': ['cao lau'],
    'banh-cuon': ['banh cuon', 'banh uot'],
    'banh-xeo': ['banh xeo'],
    'banh-khot': ['banh khot'],
    'banh-beo': ['banh beo', 'banh nam'],
    'banh-bot-loc': ['banh bot loc', 'banh loc'],
    'banh-can': ['banh can'],
    'banh-canh-cua': ['banh canh cua', 'banh canh'],
    'banh-da-cua': ['banh da cua', 'banh da'],
    'banh-chung': ['banh chung'],
    'banh-tet': ['banh tet'],
    'banh-trang-cuon-thit-heo': ['banh trang cuon', 'banh trang tron', 'banh trang'],
    'goi-cuon': ['goi cuon', 'bo bia'],
    'nem-lui': ['nem lui', 'nem nuong'],
    'nem-ran': ['nem ran', 'cha gio', 'nem chua ran'],
    'cha-ca-la-vong': ['cha ca'],
    'cha-muc': ['cha muc', 'hai san', 'muc nuong'],
    'ca-kho-to': ['ca kho'],
    'ca-loc-nuong-trui': ['ca loc', 'ca nuong', 'thit nuong', 'bbq', 'nuong'],
    'lau-mam': ['lau mam', 'lau thai', 'lau bo', 'lau ga', 'lau hai san', 'lau'],
    'xoi-xeo': ['xoi xeo', 'xoi ga', 'xoi man', 'xoi ngo', 'xoi'],
    'che-ba-mau': ['che ba mau', 'che thai', 'che buoi', 'che khuc bach', 'che', 'tra sua', 'sinh to', 'nuoc ep', 'kem'],
  };

  /// Matches any of the 36 Vietnamese dish icons directly from a transaction note!
  /// Longer specific phrases (e.g. "ca phe trung", "bun bo hue") win over shorter generic ones ("ca phe", "bun").
  static VnLogoDish? matchDishInText(String? text) {
    if (text == null || text.trim().isEmpty) return null;
    final direct = resolveDish(text);
    if (direct != null) return direct;
    final normText = normalizeSearch(text);
    if (normText.length < 2) return null;
    final padded = ' $normText ';

    String? bestDishId;
    int bestLen = 0;
    int bestPos = 1 << 30;

    for (final entry in _dishAliases.entries) {
      for (final term in entry.value) {
        final pos = padded.indexOf(' $term ');
        if (pos != -1) {
          if (term.length > bestLen || (term.length == bestLen && pos < bestPos)) {
            bestDishId = entry.key;
            bestLen = term.length;
            bestPos = pos;
          }
        }
      }
    }

    if (bestDishId != null) {
      return resolveDish(bestDishId);
    }

    // Fallback: check canonical dish names directly
    for (final d in dishes) {
      final dn = normalizeSearch(d.name);
      if (dn.length >= 3 && padded.contains(' $dn ')) {
        return d;
      }
    }
    return null;
  }
}
