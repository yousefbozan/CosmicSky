/// Radar grafiğinde kullanılan sabit eksenler (kitap.category ile eşleşir).
const List<ProfileRadarAxis> profileRadarAxes = [
  ProfileRadarAxis(id: 'roman', label: 'Roman / Klasik'),
  ProfileRadarAxis(id: 'bilim_kurgu', label: 'Bilim Kurgu'),
  ProfileRadarAxis(id: 'tarih', label: 'Tarih'),
  ProfileRadarAxis(id: 'yazilim', label: 'Yazılım'),
  ProfileRadarAxis(id: 'siir', label: 'Şiir'),
  ProfileRadarAxis(id: 'diger', label: 'Diğer'),
];

class ProfileRadarAxis {
  const ProfileRadarAxis({required this.id, required this.label});
  final String id;
  final String label;
}
