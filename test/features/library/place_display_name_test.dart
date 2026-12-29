import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/core/database/database.dart';
import 'package:trip_planner/features/library/services/place_display_name.dart';

Place _makePlace({
  required String name,
  String? chineseName,
}) =>
    Place(
      placeKey: 'p_test',
      name: name,
      chineseName: chineseName,
      lat: 35.3067,
      lng: 139.5005,
      visibility: 'saved',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

void main() {
  group('simplifiedToTraditional', () {
    test('converts Simplified Chinese pilgrimage names and phrases accurately', () {
      expect(simplifiedToTraditional('镰仓高校前车站'), '鎌倉高校前車站');
      expect(simplifiedToTraditional('宇治桥广场'), '宇治橋廣場');
      expect(simplifiedToTraditional('京都美术馆'), '京都美術館');
      expect(simplifiedToTraditional('热海拉面店'), '熱海拉麵店');
      expect(simplifiedToTraditional('下北泽车站后面'), '下北澤車站後面');
      expect(simplifiedToTraditional('丰乡小学旧校舍'), '豐鄉小學舊校舍');
    });

    test('preserves context-sensitive homographs and non-Simplified strings', () {
      expect(simplifiedToTraditional('海面'), '海面');
      expect(simplifiedToTraditional('对面'), '對面');
      expect(simplifiedToTraditional('皇后'), '皇后');
      expect(simplifiedToTraditional('Shibuya Scramble'), 'Shibuya Scramble');
    });

    test('converts OpenCC characters, Taiwan variants, and Shinkansen phrases', () {
      expect(simplifiedToTraditional('涩谷车站'), '澀谷車站');
      expect(simplifiedToTraditional('联赛濑户电视舰楼'), '聯賽瀨戶電視艦樓');
      expect(simplifiedToTraditional('龟石楼'), '龜石樓');
      expect(simplifiedToTraditional('新干线'), '新幹線');
      expect(simplifiedToTraditional('山阳干线'), '山陽幹線');
      expect(simplifiedToTraditional('冲绳'), '沖繩');
      expect(simplifiedToTraditional('众伪启为'), '眾偽啟為');
    });

    test('preserves Japanese place names containing excluded kanji', () {
      expect(simplifiedToTraditional('筑波山'), '筑波山');
      expect(simplifiedToTraditional('筑波山车站'), '筑波山車站');
      expect(simplifiedToTraditional('本栖湖'), '本栖湖');
      expect(simplifiedToTraditional('本栖湖展望台'), '本栖湖展望台');
      expect(simplifiedToTraditional('余市'), '余市');
      expect(simplifiedToTraditional('余市蒸溜所'), '余市蒸溜所');
      expect(simplifiedToTraditional('土庄'), '土庄');
      expect(simplifiedToTraditional('土庄港'), '土庄港');
      expect(simplifiedToTraditional('汤涌温泉'), '湯涌溫泉');
      expect(simplifiedToTraditional('岩手县'), '岩手縣');
      expect(simplifiedToTraditional('淀川大桥'), '淀川大橋');
      expect(simplifiedToTraditional('北斗市'), '北斗市');
      expect(simplifiedToTraditional('八岳'), '八岳');
    });
  });

  group('placeDisplayName & placeSecondaryName', () {
    final kamakura = _makePlace(
      name: '鎌倉高校前駅',
      chineseName: '镰仓高校前车站',
    );
    final japaneseOnly = _makePlace(
      name: '桜ヶ丘公園',
      chineseName: null,
    );
    final blankCn = _makePlace(
      name: '大洗磯前神社',
      chineseName: '   ',
    );
    final matchingName = _makePlace(
      name: '宇治橋',
      chineseName: '宇治桥',
    );

    const zhHant = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');
    const zhBare = Locale('zh');
    const zhTw = Locale('zh', 'TW');
    const zhHans = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');
    const zhCn = Locale('zh', 'CN');
    const ja = Locale('ja');
    const en = Locale('en');

    test('shows Traditional Chinese primary name and original secondary name in zh_Hant / zh', () {
      for (final loc in const [zhHant, zhBare, zhTw]) {
        expect(placeDisplayName(kamakura, loc), '鎌倉高校前車站');
        expect(placeSecondaryName(kamakura, loc), '鎌倉高校前駅');
      }
    });

    test('shows Simplified Chinese name in zh_Hans / zh_CN', () {
      for (final loc in const [zhHans, zhCn]) {
        expect(placeDisplayName(kamakura, loc), '镰仓高校前车站');
        expect(placeSecondaryName(kamakura, loc), '鎌倉高校前駅');
      }
    });

    test('keeps original name untouched in Japanese and English locales', () {
      for (final loc in const [ja, en]) {
        expect(placeDisplayName(kamakura, loc), '鎌倉高校前駅');
        expect(placeSecondaryName(kamakura, loc), isNull);
      }
    });

    test('leaves Japanese-only names untouched in all locales when chineseName is absent or blank', () {
      for (final loc in const [zhHant, zhHans, ja, en]) {
        expect(placeDisplayName(japaneseOnly, loc), '桜ヶ丘公園');
        expect(placeSecondaryName(japaneseOnly, loc), isNull);
        expect(placeDisplayName(blankCn, loc), '大洗磯前神社');
        expect(placeSecondaryName(blankCn, loc), isNull);
      }
    });

    test('omits secondaryName when localized name matches original name', () {
      expect(placeDisplayName(matchingName, zhHant), '宇治橋');
      expect(placeSecondaryName(matchingName, zhHant), isNull);
    });
  });

  group('normalizePlaceSearchText', () {
    test('normalizes Traditional, Simplified, Japanese Kanji, full-width ASCII, and whitespace', () {
      expect(
        normalizePlaceSearchText('  鎌倉高校前駅  '),
        normalizePlaceSearchText('镰仓高校前站'),
      );
      expect(
        normalizePlaceSearchText('宇治橋'),
        normalizePlaceSearchText('宇治桥'),
      );
      expect(
        normalizePlaceSearchText('ＢＯＣＣＨＩ　ＳＴＡＲＲＹ'),
        'bocchi starry',
      );
      expect(
        normalizePlaceSearchText('築波山'),
        normalizePlaceSearchText('筑波山'),
      );
      expect(
        normalizePlaceSearchText('本棲湖'),
        normalizePlaceSearchText('本栖湖'),
      );
      expect(
        normalizePlaceSearchText('餘市'),
        normalizePlaceSearchText('余市'),
      );
      expect(
        normalizePlaceSearchText('土莊港'),
        normalizePlaceSearchText('土庄港'),
      );
    });
  });
}
