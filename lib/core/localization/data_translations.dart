// Static translations for all data content across the app (not UI labels).
// This complements StardustLocalizations for UI elements.

class DataTranslations {
  static const Map<String, Map<String, dynamic>> translations = {
    'en': {
      // Story Engine
      'story_title_whispering': 'The Whispering Sky of {location}',
      'story_p1':
          'Tonight, the cosmos unfolds a silent narrative above the horizon of {location}. '
          'As the sun sets, light that began its journey millions of years ago reaches your eyes. '
          'Under a {moonPhase}, the sky glow is minimized, carving out a perfect canvas '
          'for celestial observations. Your coordinates—Latitude {latitude}°, '
          'Longitude {longitude}°—place you in a unique celestial window, aligned with the grand orbital dance of our solar system.',
      'story_p2':
          'Looking towards the zodiacal band, {primaryPlanet} dominates the celestial canopy. '
          'This brilliant point of light, reflecting the sun\'s rays across millions of kilometers of cold vacuum, '
          'has crossed the blackness of space in just minutes to meet your gaze. '
          'Through a telescope or binoculars, its features emerge not as static dots, but as active worlds—testaments to the dynamic processes that shaped our cosmic neighborhood.',
      'story_p3':
          'Further out, beyond the planets of our solar system, lies the cold expanse of deep space. '
          'In the direction of the surrounding constellations, countless stars shimmer—not because they are flickering, '
          'but because their ancient light is refracted by the thin blanket of Earth\'s atmosphere. '
          'The photons arriving now have traveled hundreds of light-years, beginning their journeys during the dawn of human astronomy.',
      'story_p4':
          'This nightly spectacle is a reminder of our place in the cosmos. '
          'As Carl Sagan famously observed, we are a way for the universe to know itself. '
          'By looking up tonight from {location}, you are joining a lineage of star-watchers stretching back through millennia. '
          'Clear skies await, offering a direct link to the vast, beautiful machinery of our universe.',

      // Moon phases
      'moon_new': 'New Moon',
      'moon_waxing_crescent': 'Waxing Crescent',
      'moon_first_quarter': 'First Quarter',
      'moon_waxing_gibbous': 'Waxing Gibbous',
      'moon_full': 'Full Moon',
      'moon_waning_gibbous': 'Waning Gibbous',
      'moon_third_quarter': 'Third Quarter',
      'moon_waning_crescent': 'Waning Crescent',

      // Journal entries (mock)
      'journal_title_1': 'Orion Nebula Observation',
      'journal_notes_1':
          'Observed the Orion Nebula (M42) clearly. The cloud shapes were beautiful under low light pollution. Nebulosity was clearly visible in the eyepiece.',
      'journal_title_2': 'Mars and Lunar Alignment',
      'journal_notes_2':
          'Mars appeared as a distinct red orb tonight, sitting just 3 degrees north of the waxing crescent moon. Very bright.',

      // News articles (mock)
      'news_title_1':
          'James Webb Detects Water Vapor in Inner Disk of Nearby Protostar',
      'news_summary_1':
          'Astronomers using NASA\'s James Webb Space Telescope have made a breakthrough observation, detecting abundant water vapor in a rocky-planet-forming zone 370 light-years away.',
      'news_source_1': 'NASA / Space Telescope Science Institute',

      'news_title_2':
          'Artemis II Launch Date Locked: Crew Ready for Lunar Orbit Flight',
      'news_summary_2':
          'NASA and international partners have completed key structural checkouts for the Orion spacecraft. The crew is scheduled to embark on a deep-space looping mission around the moon.',
      'news_source_2': 'ESA / NASA News',

      'news_title_3':
          'Active Volcanoes Discovered on Venus in Historical Radar Data',
      'news_summary_3':
          'Rethinking old archival images from the Magellan spacecraft reveals fresh lava flows, providing direct geological evidence of volcanic activity on Venus for the first time.',
      'news_source_3': 'Astronomy Journal Feed',

      'news_title_4': 'SpaceX Starship Prepares for Fifth Orbit Ascent Flight',
      'news_summary_4':
          'Engineers completed full duration static fires of the Super Heavy booster at Starbase, targeting an experimental catching sequence of the launch vehicle tower arms.',
      'news_source_4': 'SpaceX Mission Updates',
    },
    'tr': {
      // Story Engine
      'story_title_whispering': '{location}\'ün Fısıltıyan Gökyüzü',
      'story_p1':
          'Gece boyunca, kozmik bir sessiz anlatı {location} ufkunda açılıyor. '
          'Güneş battıkça, milyonlarca yıl önce başlayan ışık gözlerinize ulaşıyor. '
          'Bir {moonPhase} altında, gökyüzü parlaklığı minimize ediliyor, bu da evreni gözlemlemek için mükemmel bir tuval oluşturuyor. '
          'Koordinatlarınız—Enlem {latitude}°, Boylam {longitude}°—sizi güneş sisteminin büyük yörünge dansıyla hizalı benzersiz bir evrsel pencereye yerleştiriyor.',
      'story_p2':
          'Zodiyak kuşağına baktığınızda, {primaryPlanet} gökyüzünü domine ediyor. '
          'Bu parlak ışık noktası, güneş ışınlarını milyonlarca kilometre boyunca yansıtıyor ve '
          'boş uzayın karanlığını sadece dakikalar içinde katederek gözlerinize ulaşıyor. '
          'Teleskop veya dürbün aracılığıyla, özellikleri statik noktalar değil, aktif dünyalar—güneş sistemi başında dinamik süreçlerin tanığı olarak ortaya çıkıyor.',
      'story_p3':
          'Daha öte, güneş sisteminin ötesinde, derin uzayın soğuk genişliği yatıyor. '
          'Çevreleyen takımyıldızların yönünde, sayısız yıldız parıltılar—bunlar titremediği için değil, '
          'çünkü antik ışınları Dünya\'nın ince atmosfer tabakası tarafından kırılıyor. '
          'Şimdi ulaşan fotonlar yüzlerce ışık yılı seyahat ettikleri için, insan astronomisinin şafağında başladılar.',
      'story_p4':
          'Bu nightly spektakel kozmostaki yerimizin bir anımsatıcısıdır. '
          'Carl Sagan\'ın ünlü sözleriyle, biz evrenin kendini tanımasının bir yoluyuz. '
          '{location}\'ten gece gökyüzüne baktığınızda, binlerce yıl boyunca uzanan yıldız izlemecilerinin bir soyu devam ettiriyorsunuz. '
          'Açık gökyüzü bekliyor, evrenin geniş, güzel mekanizmasıyla doğrudan bir bağlantı sunuyor.',

      // Moon phases
      'moon_new': 'Yeni Ay',
      'moon_waxing_crescent': 'Büyüyen Hilal',
      'moon_first_quarter': 'İlk Çeyrek',
      'moon_waxing_gibbous': 'Büyüyen Dolunay',
      'moon_full': 'Dolunay',
      'moon_waning_gibbous': 'Azalan Dolunay',
      'moon_third_quarter': 'Son Çeyrek',
      'moon_waning_crescent': 'Azalan Hilal',

      // Journal entries (mock)
      'journal_title_1': 'Orion Nebulasını Gözlemleme',
      'journal_notes_1':
          'Orion Nebulası (M42) açıkça gözlemledim. Bulut şekilleri düşük ışık kirliliği altında güzeldi. Nebülisite göz mercek içinde açıkça görünüyordu.',
      'journal_title_2': 'Mars ve Ay Hizalaması',
      'journal_notes_2':
          'Mars gece boyunca belirgin kırmızı bir top olarak göründü, büyüyen hilal ayının kuzeyinden 3 derece uzakta. Çok parlakıydı.',

      // News articles (mock)
      'news_title_1':
          'James Webb Yakındaki Protostar\'ın İç Diskinde Su Buharı Tespit Etti',
      'news_summary_1':
          'NASA\'nın James Webb Uzay Teleskopu kullanan astronomlar, 370 ışık yılı uzakta kaya gezegen oluşum bölgesinde bol miktarda su buharı tespit ederek çığır açan bir gözlem yaptılar.',
      'news_source_1': 'NASA / Space Telescope Science Institute',

      'news_title_2':
          'Artemis II Fırlatma Tarihi Kilitlendi: Ekip Ay Yörüngesi Uçuşuna Hazır',
      'news_summary_2':
          'NASA ve uluslararası ortaklar Orion uzay aracı için temel yapısal kontrolleri tamamladılar. Ekip, aya çevresinde derin uzay döngüsü misyonuna çıkmak üzere planlanıyor.',
      'news_source_2': 'ESA / NASA Haber',

      'news_title_3':
          'Tarihsel Radar Verilerinde Venüs\'te Aktif Volkanlar Bulundu',
      'news_summary_3':
          'Magellan uzay aracının eski arşiv görüntülerinin yeniden incelenmesi, Venüs\'te volkanik aktivitenin doğrudan jeolojik kanıtını sağlayan taze lav akışlarını ortaya koymaktadır.',
      'news_source_3': 'Astronomi Dergisi Akışı',

      'news_title_4':
          'SpaceX Starship Beşinci Yörünge Çıkışı Uçuşu İçin Hazırlanıyor',
      'news_summary_4':
          'Mühendisler Starbase\'te Super Heavy mühendislerinin tam süreli statik ateşlemelerini tamamladılar ve başlatma aracı kule kollarının deneysel yakalama dizisini hedefliyorlar.',
      'news_source_4': 'SpaceX Misyon Güncellemeleri',
    },
  };

  /// Get translated data by key and language code
  static String translate(
    String key,
    String languageCode, {
    Map<String, String>? placeholders,
  }) {
    final lang = translations[languageCode] ?? translations['en'];
    var result = lang?[key] as String? ?? key;

    // Replace placeholders
    if (placeholders != null) {
      placeholders.forEach((placeholder, value) {
        result = result.replaceAll('{$placeholder}', value);
      });
    }

    return result;
  }

  /// Get all translations for a language
  static Map<String, dynamic> getAllTranslations(String languageCode) {
    return translations[languageCode] ?? translations['en'] ?? {};
  }

  /// Check if a key exists in translations
  static bool hasKey(String key, String languageCode) {
    final lang = translations[languageCode] ?? translations['en'];
    return lang?[key] != null;
  }
}
