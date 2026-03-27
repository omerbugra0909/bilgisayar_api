class Bilgisayar {
  const Bilgisayar({
    required this.id,
    required this.ad,
    required this.ram,
    required this.cpu,
    required this.gpu,
    required this.disk,
    required this.anakart,
    required this.gucKaynagi,
    required this.kasa,
  });

  final int id;
  final String ad;
  final String ram;
  final String cpu;
  final String gpu;
  final String disk;
  final String anakart;
  final String gucKaynagi;
  final String kasa;

  factory Bilgisayar.fromJson(Map<String, dynamic> json) {
    return Bilgisayar(
      id: json['id'] as int? ?? 0,
      ad: json['ad']?.toString() ?? '',
      ram: json['ram']?.toString() ?? '',
      cpu: json['cpu']?.toString() ?? '',
      gpu: json['gpu']?.toString() ?? '',
      disk: json['disk']?.toString() ?? '',
      anakart: json['anakart']?.toString() ?? '',
      gucKaynagi: json['gucKaynagi']?.toString() ?? '',
      kasa: json['kasa']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ad': ad,
      'ram': ram,
      'cpu': cpu,
      'gpu': gpu,
      'disk': disk,
      'anakart': anakart,
      'gucKaynagi': gucKaynagi,
      'kasa': kasa,
    };
  }

  Bilgisayar copyWith({
    int? id,
    String? ad,
    String? ram,
    String? cpu,
    String? gpu,
    String? disk,
    String? anakart,
    String? gucKaynagi,
    String? kasa,
  }) {
    return Bilgisayar(
      id: id ?? this.id,
      ad: ad ?? this.ad,
      ram: ram ?? this.ram,
      cpu: cpu ?? this.cpu,
      gpu: gpu ?? this.gpu,
      disk: disk ?? this.disk,
      anakart: anakart ?? this.anakart,
      gucKaynagi: gucKaynagi ?? this.gucKaynagi,
      kasa: kasa ?? this.kasa,
    );
  }
}
