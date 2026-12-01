import '../../../../core/models/place_model.dart';

class AdminAttributesFormState {
  String type = 'makanan_berat';
  bool kuah = false;
  bool dingin = false;
  bool hangat = false;
  bool berat = false;
  bool ringan = false;
  int pedas = 0;
  int manis = 0;
  int gurih = 0;
  bool sarapan = false;
  bool siang = false;
  bool malam = false;
  bool camilan = false;
  int priceMin = 8000;
  int priceMax = 18000;
  List<String> photos = [];

  void loadFromPlace(PlaceModel p) {
    type = (p.type.isNotEmpty && ['makanan_berat', 'camilan', 'minuman'].contains(p.type)) ? p.type : 'makanan_berat';
    kuah = p.kuah;
    dingin = p.dingin;
    hangat = p.hangat;
    berat = p.berat;
    ringan = p.ringan;
    pedas = p.pedas.clamp(0, 3);
    manis = p.manis.clamp(0, 3);
    gurih = p.gurih.clamp(0, 3);
    sarapan = p.mealSarapan;
    siang = p.mealSiang;
    malam = p.mealMalam;
    camilan = p.mealCamilan;
    priceMin = p.priceMin > 0 ? p.priceMin : 8000;
    priceMax = p.priceMax > 0 ? p.priceMax : 18000;
    photos = List<String>.from(p.photoUrls);
  }

  Map<String, dynamic> toPayload() => {
        'type': type,
        'kuah': kuah,
        'dingin': dingin,
        'hangat': hangat,
        'berat': berat,
        'ringan': ringan,
        'pedas': pedas,
        'manis': manis,
        'gurih': gurih,
        'mealSarapan': sarapan,
        'mealSiang': siang,
        'mealMalam': malam,
        'mealCamilan': camilan,
        'priceMin': priceMin,
        'priceMax': priceMax,
        'photos': photos,
      };
}
