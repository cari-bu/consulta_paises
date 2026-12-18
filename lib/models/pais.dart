class Pais {
  final String nombre;
  final String nombreOficial;
  final String banderaUrl;
  final String codigo;
  final String capital;
  final String region;
  final int population;

  Pais({
    required this.nombre,
    required this.nombreOficial,
    required this.banderaUrl,
    required this.codigo,
    required this.capital,
    required this.region,
    required this.population,
  });

  factory Pais.fromJson(Map<String, dynamic> json) {
    // Extraer nombres
    final names = json['names'] as Map<String, dynamic>? ?? {};
    final nombreComun = names['common']?.toString() ?? 'Sin nombre';
    final nombreOf = names['official']?.toString() ?? nombreComun;

    // Extraer bandera (PNG)
    final flag = json['flag'] as Map<String, dynamic>? ?? {};
    final urlBandera = flag['url_png']?.toString() ?? '';

    // Extraer código ISO (alpha_3 o alpha_2)
    final codes = json['codes'] as Map<String, dynamic>? ?? {};
    final cod = (codes['alpha_3'] ?? codes['alpha_2'] ?? 'N/A').toString();

    // Extraer capital (en v5 viene como lista de objetos)
    String cap = 'No registra';
    if (json['capitals'] is List && (json['capitals'] as List).isNotEmpty) {
      final primeraCapital = (json['capitals'] as List).first;
      if (primeraCapital is Map<String, dynamic>) {
        cap = primeraCapital['name']?.toString() ?? 'No registra';
      } else {
        cap = primeraCapital.toString();
      }
    }

    return Pais(
      nombre: nombreComun,
      nombreOficial: nombreOf,
      banderaUrl: urlBandera,
      codigo: cod,
      capital: cap,
      region: json['region']?.toString() ?? 'Desconocida',
      population: (json['population'] is int)
          ? json['population']
          : int.tryParse(json['population']?.toString() ?? '0') ?? 0,
    );
  }
}
