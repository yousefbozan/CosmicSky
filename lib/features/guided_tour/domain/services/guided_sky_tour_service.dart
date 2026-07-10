import 'package:stardust/features/guided_tour/domain/entities/sky_tour.dart';

abstract class GuidedSkyTourService {
  SkyTour tonightTour({required bool beginnerMode});
}

class MockGuidedSkyTourService implements GuidedSkyTourService {
  const MockGuidedSkyTourService();

  @override
  SkyTour tonightTour({required bool beginnerMode}) {
    return const SkyTour(
      id: 'five_minute_tonight',
      title: '5 Dakikalık Gökyüzü Turu',
      subtitle: 'Bu gecenin en kolay hedefleri arasında sakin bir rota.',
      steps: [
        SkyTourStep(
          title: 'Ay ile başlayın',
          targetName: 'Ay',
          direction: 'En parlak ışığa dönün ve gözlerinizi alıştırın.',
          estimatedTime: '1 dk',
          beginnerExplanation:
              'Ay en kolay başlangıç noktasıdır. Kraterlerin en belirgin göründüğü gölge çizgisine dikkat edin.',
          actionLabel: 'AR Görünümünü Aç',
          actionRoute: '/ar-observation',
        ),
        SkyTourStep(
          title: 'Batıda Venüs’ü arayın',
          targetName: 'Venüs',
          direction:
              'Alacakaranlıktan sonra batı gökyüzünün alçak kısmını tarayın.',
          estimatedTime: '1 dk',
          beginnerExplanation:
              'Venüs genellikle sabit beyaz bir fener gibi görünür ve bir yıldız gibi titreşmez.',
          actionLabel: 'Gökyüzü Haritasında Göster',
          actionRoute: '/sky-map',
        ),
        SkyTourStep(
          title: 'Daha sonra Jüpiter’i bulun',
          targetName: 'Jüpiter',
          direction:
              'Gecenin ilerleyen saatlerinde gökyüzünün daha yüksek kısmını kontrol edin.',
          estimatedTime: '1 dk',
          beginnerExplanation:
              'Jüpiter parlak ve krem beyazıdır. Dürbün, uyduları olan küçük noktaları gösterebilir.',
          actionLabel: 'AR Görünümünü Aç',
          actionRoute: '/ar-observation',
        ),
        SkyTourStep(
          title: 'Parlak bir yıldızı belirleyin',
          targetName: 'Sirius',
          direction: 'Güney gökyüzünde parlak ve ışıldayan bir nokta arayın.',
          estimatedTime: '1 dk',
          beginnerExplanation:
              'Sirius gece gökyüzünün en parlak yıldızıdır ve ufka yakınken genellikle güçlü biçimde titreşir.',
          actionLabel: 'Gökyüzü Haritasında Göster',
          actionRoute: '/sky-map',
        ),
        SkyTourStep(
          title: 'Bugünün özel olayını kontrol edin',
          targetName: 'Kozmik Akış',
          direction:
              'Meteor yağmurları, ISS geçişleri veya Ay olayları uyarılarını kontrol ederek bitirin.',
          estimatedTime: '1 dk',
          beginnerExplanation:
              'Kısa bir akış kontrolü, aksi hâlde kaçırabileceğiniz zamana duyarlı olayları fark etmenize yardımcı olur.',
          actionLabel: 'Kozmik Akışı Aç',
          actionRoute: '/news',
        ),
      ],
    );
  }
}
