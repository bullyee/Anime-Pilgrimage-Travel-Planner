"""Offline administrative region resolver using public prefecture bboxes.

Resolves `(lat, lng)` coordinates (plus optional Anitabi `w[4]` city hint)
into canonical ISO-3166-2 / ISO-3166-1 codes (`JP-01`..`JP-47` for Japan,
plus major overseas regions `TW`, `HK`, `KR`, `US`, `GB`, `FR`, `DE`, `IT`,
`CH`, `ES`, `AU`) with zero runtime network requests.
"""

from __future__ import annotations

from dataclasses import dataclass
import math
from typing import Any


@dataclass(frozen=True)
class RegionDef:
    code: str
    ja: str
    zh_hant: str
    zh_hans: str
    en: str
    area: str
    lat: float
    lng: float
    bbox: tuple[float, float, float, float]  # (min_lat, min_lng, max_lat, max_lng)
    hints: tuple[str, ...] = ()
    anchors: tuple[tuple[float, float], ...] = ()


# All 47 prefectures of Japan + major international pilgrimage hubs.
REGIONS: tuple[RegionDef, ...] = (
    RegionDef("JP-01", "北海道", "北海道", "北海道", "Hokkaido", "Hokkaido", 43.06, 141.35, (41.35, 139.30, 45.56, 145.85), ("北海道", "札幌", "函館", "小樽", "旭川")),
    RegionDef("JP-02", "青森県", "青森縣", "青森县", "Aomori", "Tohoku", 40.82, 140.74, (40.21, 139.49, 41.56, 141.69), ("青森", "弘前", "八戸")),
    RegionDef("JP-03", "岩手県", "岩手縣", "岩手县", "Iwate", "Tohoku", 39.70, 141.15, (38.74, 140.65, 40.45, 142.08), ("岩手", "盛岡")),
    RegionDef("JP-04", "宮城県", "宮城縣", "宫城县", "Miyagi", "Tohoku", 38.27, 140.87, (37.77, 140.27, 39.00, 141.68), ("宮城", "宫城", "仙台", "松島")),
    RegionDef("JP-05", "秋田県", "秋田縣", "秋田县", "Akita", "Tohoku", 39.72, 140.10, (38.87, 139.69, 40.51, 140.99), ("秋田",)),
    RegionDef("JP-06", "山形県", "山形縣", "山形县", "Yamagata", "Tohoku", 38.24, 140.36, (37.73, 139.52, 39.21, 140.65), ("山形", "米沢")),
    RegionDef("JP-07", "福島県", "福島縣", "福岛县", "Fukushima", "Tohoku", 37.75, 140.47, (36.79, 139.16, 37.98, 141.05), ("福島", "福岛", "会津", "郡山")),
    RegionDef("JP-08", "茨城県", "茨城縣", "茨城县", "Ibaraki", "Kanto", 36.34, 140.45, (35.73, 139.68, 36.95, 140.86), ("茨城", "大洗", "水戸", "筑波")),
    RegionDef("JP-09", "栃木県", "栃木縣", "栃木县", "Tochigi", "Kanto", 36.57, 139.88, (36.19, 139.32, 37.16, 140.30), ("栃木", "宇都宮", "日光", "足利")),
    RegionDef("JP-10", "群馬県", "群馬縣", "群马县", "Gunma", "Kanto", 36.39, 139.06, (35.98, 138.39, 37.06, 139.67), ("群馬", "群马", "高崎", "前橋", "渋川")),
    RegionDef("JP-11", "埼玉県", "埼玉縣", "埼玉县", "Saitama", "Kanto", 35.86, 139.65, (35.75, 138.71, 36.29, 139.91), ("埼玉", "川越", "秩父", "飯能", "鷲宮", "久喜", "春日部", "所沢"), ((35.9917, 139.0855), (35.906, 139.624))),
    RegionDef("JP-12", "千葉県", "千葉縣", "千叶县", "Chiba", "Kanto", 35.60, 140.12, (34.89, 139.73, 36.11, 140.89), ("千葉", "千叶", "館山", "鴨川", "成田", "幕張", "船橋", "松戸")),
    RegionDef("JP-13", "東京都", "東京都", "东京都", "Tokyo", "Kanto", 35.68, 139.70, (35.50, 138.94, 35.90, 139.92), ("東京", "东京", "新宿", "渋谷", "秋葉原", "多摩", "立川", "八王子", "調布", "府中", "町田", "練馬", "世田谷", "杉並", "豊島", "港區", "港区", "中央區", "中央区", "中野", "台東", "墨田", "江東", "品川", "大田", "北區", "北区", "文京", "吉祥寺", "三鷹", "三鹰", "東村山", "东村山", "東京府中", "东京府中"), ((35.650, 139.448), (35.698, 139.414))),
    RegionDef("JP-14", "神奈川県", "神奈川縣", "神奈川县", "Kanagawa", "Kanto", 35.45, 139.64, (35.12, 138.91, 35.63, 139.80), ("神奈川", "横浜", "横滨", "鎌倉", "镰仓", "藤沢", "江ノ島", "小田原", "箱根", "横須賀", "川崎", "相模原", "逗子"), ((35.5308, 139.6969), (35.3067, 139.5005), (35.256, 139.155))),
    RegionDef("JP-15", "新潟県", "新潟縣", "新潟县", "Niigata", "Chubu", 37.90, 139.02, (36.73, 137.63, 38.56, 139.91), ("新潟", "長岡", "上越", "佐渡")),
    RegionDef("JP-16", "富山県", "富山縣", "富山县", "Toyama", "Chubu", 36.70, 137.21, (36.27, 136.77, 36.99, 137.77), ("富山", "高岡", "南砺", "城端")),
    RegionDef("JP-17", "石川県", "石川縣", "石川县", "Ishikawa", "Chubu", 36.59, 136.63, (36.06, 136.24, 37.56, 137.37), ("石川", "金沢", "金泽", "湯涌", "七尾")),
    RegionDef("JP-18", "福井県", "福井縣", "福井县", "Fukui", "Chubu", 36.07, 136.22, (35.46, 135.44, 36.30, 136.84), ("福井", "敦賀", "小浜")),
    RegionDef("JP-19", "山梨県", "山梨縣", "山梨县", "Yamanashi", "Chubu", 35.66, 138.57, (35.16, 138.18, 35.98, 139.14), ("山梨", "甲府", "富士吉田", "身延", "本栖湖", "河口湖")),
    RegionDef("JP-20", "長野県", "長野縣", "长野县", "Nagano", "Chubu", 36.65, 138.18, (35.19, 137.32, 37.04, 138.75), ("長野", "长野", "松本", "諏訪", "诹访", "上田", "軽井沢", "木崎湖", "小諸")),
    RegionDef("JP-21", "岐阜県", "岐阜縣", "岐阜县", "Gifu", "Chubu", 35.39, 136.72, (35.13, 136.27, 36.47, 137.66), ("岐阜", "高山", "飛騨", "飞騨", "白川郷", "大垣"), ((36.2367, 137.1865), (36.143, 137.252))),
    RegionDef("JP-22", "静岡県", "靜岡縣", "静冈县", "Shizuoka", "Chubu", 34.98, 138.38, (34.57, 137.47, 35.65, 139.18), ("静岡", "静冈", "沼津", "浜松", "濱松", "熱海", "伊東", "下田", "清水"), ((35.0956, 138.8589), (34.7108, 137.7261))),
    RegionDef("JP-23", "愛知県", "愛知縣", "爱知县", "Aichi", "Chubu", 35.18, 136.91, (34.57, 136.67, 35.43, 137.84), ("愛知", "爱知", "名古屋", "豊橋", "岡崎", "犬山")),
    RegionDef("JP-24", "三重県", "三重縣", "三重县", "Mie", "Kansai", 34.73, 136.51, (33.72, 135.85, 35.26, 136.99), ("三重", "伊勢", "津", "鳥羽", "熊野")),
    RegionDef("JP-25", "滋賀県", "滋賀縣", "滋贺县", "Shiga", "Kansai", 35.15, 136.10, (34.79, 135.84, 35.71, 136.46), ("滋賀", "滋贺", "大津", "彦根", "豊郷", "近江"), ((35.0033, 135.8648), (35.272, 136.257))),
    RegionDef("JP-26", "京都府", "京都府", "京都府", "Kyoto", "Kansai", 35.01, 135.76, (34.70, 134.85, 35.78, 136.06), ("京都", "宇治", "舞鶴", "宮津", "亀岡", "木津川"), ((34.8893, 135.8077), (35.45, 135.33))),
    RegionDef("JP-27", "大阪府", "大阪府", "大阪府", "Osaka", "Kansai", 34.69, 135.50, (34.27, 135.08, 35.04, 135.75), ("大阪", "難波", "梅田", "堺", "吹田", "枚方")),
    RegionDef("JP-28", "兵庫県", "兵庫縣", "兵库县", "Hyogo", "Kansai", 34.69, 135.18, (34.15, 134.25, 35.68, 135.47), ("兵庫", "兵库", "神戸", "神户", "西宮", "芦屋", "姫路", "豊岡", "尼崎", "宝塚"), ((34.7457, 135.3490), (34.83, 134.69))),
    RegionDef("JP-29", "奈良県", "奈良縣", "奈良县", "Nara", "Kansai", 34.69, 135.83, (33.86, 135.54, 34.79, 136.23), ("奈良", "橿原", "吉野", "生駒")),
    RegionDef("JP-30", "和歌山県", "和歌山縣", "和歌山县", "Wakayama", "Kansai", 34.23, 135.17, (33.43, 135.00, 34.39, 136.00), ("和歌山", "白浜", "新宮", "高野山")),
    RegionDef("JP-31", "鳥取県", "鳥取縣", "鸟取县", "Tottori", "Chugoku", 35.50, 134.24, (35.06, 133.13, 35.62, 134.51), ("鳥取", "鸟取", "米子", "境港", "倉吉")),
    RegionDef("JP-32", "島根県", "島根縣", "岛根县", "Shimane", "Chugoku", 35.47, 133.05, (34.30, 131.66, 36.36, 133.40), ("島根", "岛根", "松江", "出雲")),
    RegionDef("JP-33", "岡山県", "岡山縣", "冈山县", "Okayama", "Chugoku", 34.66, 133.93, (34.29, 133.27, 35.35, 134.42), ("岡山", "冈山", "倉敷", "児島")),
    RegionDef("JP-34", "広島県", "廣島縣", "广岛县", "Hiroshima", "Chugoku", 34.40, 132.46, (34.03, 132.03, 35.11, 133.48), ("広島", "廣島", "广岛", "尾道", "呉", "宮島", "福山", "竹原", "三次")),
    RegionDef("JP-35", "山口県", "山口縣", "山口县", "Yamaguchi", "Chugoku", 34.19, 131.47, (33.71, 130.77, 34.80, 132.49), ("山口", "下関", "萩", "岩国", "宇部")),
    RegionDef("JP-36", "徳島県", "德島縣", "德岛县", "Tokushima", "Shikoku", 34.07, 134.56, (33.54, 133.65, 34.25, 134.82), ("徳島", "德島", "德岛", "鳴門")),
    RegionDef("JP-37", "香川県", "香川縣", "香川县", "Kagawa", "Shikoku", 34.34, 134.04, (34.01, 133.44, 34.56, 134.45), ("香川", "高松", "小豆島", "直島", "丸亀")),
    RegionDef("JP-38", "愛媛県", "愛媛縣", "爱媛县", "Ehime", "Shikoku", 33.84, 132.77, (32.89, 132.01, 34.30, 133.70), ("愛媛", "爱媛", "松山", "道後", "今治", "宇和島", "下灘")),
    RegionDef("JP-39", "高知県", "高知縣", "高知县", "Kochi", "Shikoku", 33.56, 133.53, (32.70, 132.48, 33.89, 134.32), ("高知", "四万十")),
    RegionDef("JP-40", "福岡県", "福岡縣", "福冈县", "Fukuoka", "Kyushu", 33.61, 130.42, (33.00, 130.03, 33.99, 131.20), ("福岡", "福冈", "博多", "北九州", "小倉", "太宰府")),
    RegionDef("JP-41", "佐賀県", "佐賀縣", "佐贺县", "Saga", "Kyushu", 33.25, 130.30, (32.95, 129.74, 33.62, 130.55), ("佐賀", "佐贺", "唐津")),
    RegionDef("JP-42", "長崎県", "長崎縣", "长崎县", "Nagasaki", "Kyushu", 32.74, 129.87, (31.98, 128.34, 34.74, 130.40), ("長崎", "长崎", "佐世保", "五島")),
    RegionDef("JP-43", "熊本県", "熊本縣", "熊本县", "Kumamoto", "Kyushu", 32.79, 130.74, (32.08, 129.94, 33.20, 131.34), ("熊本", "阿蘇", "人吉")),
    RegionDef("JP-44", "大分県", "大分縣", "大分县", "Oita", "Kyushu", 33.24, 131.61, (32.71, 130.82, 33.74, 132.09), ("大分", "別府", "湯布院", "由布")),
    RegionDef("JP-45", "宮崎県", "宮崎縣", "宫崎县", "Miyazaki", "Kyushu", 31.91, 131.42, (31.36, 130.70, 32.84, 131.89), ("宮崎", "宫崎", "高千穂")),
    RegionDef("JP-46", "鹿児島県", "鹿兒島縣", "鹿儿岛县", "Kagoshima", "Kyushu", 31.56, 130.56, (27.01, 128.39, 32.31, 131.21), ("鹿児島", "鹿兒島", "鹿儿岛", "桜島", "屋久島", "種子島", "奄美")),
    RegionDef("JP-47", "沖縄県", "沖繩縣", "冲绳县", "Okinawa", "Kyushu", 26.21, 127.68, (24.04, 122.93, 27.89, 131.33), ("沖縄", "沖繩", "冲绳", "那覇", "石垣", "宮古")),
    # Overseas regions / countries
    RegionDef("TW", "台湾", "台灣", "台湾", "Taiwan", "Overseas", 23.70, 120.96, (21.85, 119.30, 25.35, 122.05), ("台湾", "台灣", "台北", "臺北", "新北", "九份", "台中", "高雄", "台南")),
    RegionDef("HK", "香港", "香港", "香港", "Hong Kong", "Overseas", 22.32, 114.17, (22.15, 113.82, 22.57, 114.45), ("香港",)),
    RegionDef("KR", "韓国", "韓國", "韩国", "South Korea", "Overseas", 37.57, 126.98, (33.10, 124.60, 38.65, 131.00), ("韓国", "韓國", "韩国", "首爾", "釜山")),
    RegionDef("GB", "イギリス", "英國", "英国", "United Kingdom", "Overseas", 51.51, -0.13, (49.90, -8.65, 60.90, 1.78), ("イギリス", "英國", "英国", "ロンドン", "倫敦", "London")),
    RegionDef("FR", "フランス", "法國", "法国", "France", "Overseas", 48.86, 2.35, (41.30, -5.20, 51.10, 9.60), ("フランス", "法國", "法国", "パリ", "巴黎", "Paris")),
    RegionDef("DE", "ドイツ", "德國", "德国", "Germany", "Overseas", 52.52, 13.40, (47.27, 5.86, 55.10, 15.05), ("ドイツ", "德國", "德国", "ベルリン", "柏林")),
    RegionDef("IT", "イタリア", "義大利", "意大利", "Italy", "Overseas", 41.90, 12.50, (36.60, 6.60, 47.10, 18.55), ("イタリア", "義大利", "意大利", "ローマ", "ヴェネツィア", "威尼斯")),
    RegionDef("CH", "スイス", "瑞士", "瑞士", "Switzerland", "Overseas", 46.95, 7.45, (45.80, 5.95, 47.82, 10.50), ("スイス", "瑞士")),
    RegionDef("ES", "スペイン", "西班牙", "西班牙", "Spain", "Overseas", 40.42, -3.70, (35.95, -9.35, 43.80, 4.35), ("スペイン", "西班牙", "バルセロナ", "巴塞隆納")),
    RegionDef("US", "アメリカ", "美國", "美国", "United States", "Overseas", 39.83, -98.58, (24.50, -125.00, 49.40, -66.90), ("アメリカ", "美國", "美国", "ニューヨーク", "ロサンゼルス", "ハワイ")),
    RegionDef("AU", "オーストラリア", "澳洲", "澳大利亚", "Australia", "Overseas", -33.87, 151.21, (-43.70, 112.90, -10.60, 153.70), ("オーストラリア", "澳洲", "シドニー")),
)

BY_CODE: dict[str, RegionDef] = {r.code: r for r in REGIONS}
JAPAN_REGIONS: tuple[RegionDef, ...] = tuple(r for r in REGIONS if r.code.startswith("JP-"))
OVERSEAS_REGIONS: tuple[RegionDef, ...] = tuple(r for r in REGIONS if not r.code.startswith("JP-"))


def _in_japan_bounds(lat: float, lng: float) -> bool:
    return 20.0 <= lat <= 46.0 and 122.0 <= lng <= 154.0


def _sq_dist(lat1: float, lng1: float, lat2: float, lng2: float) -> float:
    cos_lat = math.cos(math.radians(lat1))
    dlat = lat2 - lat1
    dlng = (lng2 - lng1) * cos_lat
    return dlat * dlat + dlng * dlng


def _min_region_sq_dist(lat: float, lng: float, region: RegionDef) -> float:
    best = _sq_dist(lat, lng, region.lat, region.lng)
    for a_lat, a_lng in region.anchors:
        d = _sq_dist(lat, lng, a_lat, a_lng)
        if d < best:
            best = d
    return best


def resolve_region(
    lat: float,
    lng: float,
    city_hint: str | None = None,
) -> str | None:
    """Resolves a spot coordinate and optional city hint into a canonical region code."""
    if not (math.isfinite(lat) and math.isfinite(lng)):
        return None
    if lat == 0.0 and lng == 0.0:
        return None

    in_japan = _in_japan_bounds(lat, lng)
    hint_clean = city_hint.strip().lower() if isinstance(city_hint, str) else ""

    if in_japan:
        if hint_clean:
            for region in JAPAN_REGIONS:
                if any(token.lower() in hint_clean for token in region.hints):
                    return region.code

        candidates = [
            r for r in JAPAN_REGIONS
            if r.bbox[0] <= lat <= r.bbox[2] and r.bbox[1] <= lng <= r.bbox[3]
        ]
        if candidates:
            best = min(candidates, key=lambda r: _min_region_sq_dist(lat, lng, r))
            return best.code

        # Coastal islands right outside coarse bboxes fall back to closest prefecture
        # within ~1.5 degrees (~165 km).
        nearest = min(JAPAN_REGIONS, key=lambda r: _min_region_sq_dist(lat, lng, r))
        if _min_region_sq_dist(lat, lng, nearest) <= 2.25:
            return nearest.code
        return None

    # Outside Japan: check overseas hubs
    if hint_clean:
        for region in OVERSEAS_REGIONS:
            if any(token.lower() in hint_clean for token in region.hints):
                if region.bbox[0] <= lat <= region.bbox[2] and region.bbox[1] <= lng <= region.bbox[3]:
                    return region.code

    overseas_matches = [
        r for r in OVERSEAS_REGIONS
        if r.bbox[0] <= lat <= r.bbox[2] and r.bbox[1] <= lng <= r.bbox[3]
    ]
    if overseas_matches:
        return min(overseas_matches, key=lambda r: _sq_dist(lat, lng, r.lat, r.lng)).code

    return None


def region_metadata(code: str) -> dict[str, Any]:
    region = BY_CODE[code]
    return {
        "ja": region.ja,
        "zhHant": region.zh_hant,
        "zhHans": region.zh_hans,
        "en": region.en,
        "area": region.area,
    }
