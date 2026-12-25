import 'package:flutter/widgets.dart';

import '../../../core/database/database.dart';
import 'opencc_st_chars.dart';

/// Multi-character phrase conversions evaluated before single-character mapping
/// so context-sensitive Simplified characters (e.g. `面`, `发`, `干`, `钟`, `后`)
/// convert accurately without corrupting homographs (`海面`, `对面`, `后面`, `皇后`).
const List<(String, String)> _simpToTradPhrases = [
  ('鹿儿岛', '鹿兒島'),
  ('博物馆', '博物館'),
  ('美术馆', '美術館'),
  ('图书馆', '圖書館'),
  ('水族馆', '水族館'),
  ('体育馆', '體育館'),
  ('乌冬面', '烏龍麵'),
  ('荞麦面', '蕎麥麵'),
  ('中华面', '中華麵'),
  ('轻井泽', '輕井澤'),
  ('拉面', '拉麵'),
  ('炒面', '炒麵'),
  ('汤面', '湯麵'),
  ('干洗', '乾洗'),
  ('新干线', '新幹線'),
  ('干线', '幹線'),
  ('理发', '理髮'),
  ('美发', '美髮'),
  ('头发', '頭髮'),
  ('出发', '出發'),
  ('发现', '發現'),
  ('发电', '發電'),
  ('钟楼', '鐘樓'),
  ('大钟', '大鐘'),
  ('钟表', '鐘錶'),
  ('广场', '廣場'),
  ('车站', '車站'),
  ('电铁', '電鐵'),
  ('铁道', '鐵道'),
  ('电车', '電車'),
  ('镰仓', '鎌倉'),
  ('横滨', '橫濱'),
  ('广岛', '廣島'),
  ('长野', '長野'),
  ('静冈', '靜岡'),
  ('爱知', '愛知'),
  ('兵库', '兵庫'),
  ('滋贺', '滋賀'),
  ('冲绳', '沖繩'),
  ('佐贺', '佐賀'),
  ('鸟取', '鳥取'),
  ('冈山', '岡山'),
  ('德岛', '德島'),
  ('福冈', '福岡'),
  ('长崎', '長崎'),
  ('宫崎', '宮崎'),
  ('群马', '群馬'),
  ('千叶', '千葉'),
  ('福岛', '福島'),
  ('宫城', '宮城'),
  ('飞驒', '飛驒'),
  ('诹访', '諏訪'),
  ('热海', '熱海'),
  ('滨松', '濱松'),
  ('汤涌', '湯涌'),
  ('丰乡', '豐鄉'),
  ('后面', '後面'),
  ('后门', '後門'),
  ('后山', '後山'),
  ('后院', '後院'),
];

/// Japanese Shinjitai and Traditional-to-Simplified folds used exclusively for
/// search matching (never shown in the UI).
const Map<String, String> _extraSearchFolds = {
  '鎌': '镰',
  '桜': '樱',
  '鉄': '铁',
  '広': '广',
  '浜': '滨',
  '沢': '泽',
  '豊': '丰',
  '関': '关',
  '駅': '站',
  '麺': '面',
  '麵': '面',
  '臺': '台',
  '檯': '台',
  '後': '后',
  '裡': '里',
  '裏': '里',
  '鐘': '钟',
  '鍾': '钟',
  '發': '发',
  '髮': '发',
  '乾': '干',
  '係': '系',
  '繫': '系',
  '餘': '余',
  '築': '筑',
  '棲': '栖',
  '莊': '庄',
  '巖': '岩',
  '嶽': '岳',
  '湧': '涌',
  '澱': '淀',
  '鬥': '斗',
  '祕': '秘',
  '靜': '静',
  '嶋': '岛',
  '﨑': '崎',
  '髙': '高',
};

final Map<String, String> _tradToSimpSearchMap = {
  for (final entry in openCcStChars.entries) entry.value: entry.key,
  ..._extraSearchFolds,
};

/// Converts a Simplified Chinese spot name into Traditional Chinese.
///
/// Apply ONLY to [Place.chineseName] — never to [Place.name], so Japanese
/// Kanji/Kana names are preserved untouched.
String simplifiedToTraditional(String input) {
  if (input.isEmpty) return input;
  var text = input;
  for (final (simp, trad) in _simpToTradPhrases) {
    if (text.contains(simp)) {
      text = text.replaceAll(simp, trad);
    }
  }
  final buf = StringBuffer();
  for (final rune in text.runes) {
    final ch = String.fromCharCode(rune);
    buf.write(openCcStChars[ch] ?? ch);
  }
  return buf.toString();
}

/// Normalizes a spot name or library search query across Traditional Chinese,
/// Simplified Chinese, Japanese Kanji/Kana variants, full-width ASCII, and case.
String normalizePlaceSearchText(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) return '';

  final buf = StringBuffer();
  var lastWasSpace = false;

  for (final rune in trimmed.runes) {
    var normalized = rune;
    if (rune >= 0xFF01 && rune <= 0xFF5E) {
      normalized = rune - 0xFEE0;
    } else if (rune == 0x3000) {
      normalized = 0x20;
    }

    var ch = String.fromCharCode(normalized);
    if (normalized <= 0x7F) {
      ch = ch.toLowerCase();
      if (ch == ' ' || ch == '\t' || ch == '\n' || ch == '\r') {
        if (!lastWasSpace && buf.isNotEmpty) {
          buf.write(' ');
          lastWasSpace = true;
        }
        continue;
      }
    } else {
      ch = _tradToSimpSearchMap[ch] ?? ch;
    }

    buf.write(ch);
    lastWasSpace = false;
  }

  return buf.toString().trimRight();
}

bool isChineseLocale(Locale locale) =>
    locale.languageCode.toLowerCase() == 'zh';

bool isTraditionalChineseLocale(Locale locale) {
  if (!isChineseLocale(locale)) return false;
  final script = locale.scriptCode?.toLowerCase();
  if (script == 'hans') return false;
  if (script == 'hant') return true;
  final country = locale.countryCode?.toUpperCase();
  if (country == 'CN' || country == 'SG') return false;
  return true;
}

/// Resolves the primary display name for a spot according to [locale].
///
/// Uses [chineseName] (converted from Simplified to Traditional for
/// Traditional Chinese locales) when [locale] is Chinese and [chineseName] is
/// non-empty; otherwise preserves [name] untouched.
String displayNameForSpot({
  required String name,
  String? chineseName,
  required Locale locale,
}) {
  final cn = chineseName?.trim();
  if (isChineseLocale(locale) && cn != null && cn.isNotEmpty) {
    return isTraditionalChineseLocale(locale) ? simplifiedToTraditional(cn) : cn;
  }
  return name;
}

/// Returns the original spot name as a secondary subtitle when the localized
/// primary name differs from it (for example showing `鎌倉高校前駅` below
/// `鎌倉高校前車站`), or `null` when both match.
String? secondaryNameForSpot({
  required String name,
  String? chineseName,
  required Locale locale,
}) {
  final original = name.trim();
  if (original.isEmpty) return null;
  final primary = displayNameForSpot(
    name: name,
    chineseName: chineseName,
    locale: locale,
  ).trim();
  return primary == original ? null : original;
}

String placeDisplayName(Place place, Locale locale) => displayNameForSpot(
      name: place.name,
      chineseName: place.chineseName,
      locale: locale,
    );

String? placeSecondaryName(Place place, Locale locale) => secondaryNameForSpot(
      name: place.name,
      chineseName: place.chineseName,
      locale: locale,
    );

Locale localeForContext(BuildContext context) =>
    Localizations.maybeLocaleOf(context) ?? const Locale('en');
