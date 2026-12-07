class EquivalenteItem {
  final String marca;
  final String codigo;

  const EquivalenteItem({required this.marca, required this.codigo});

  factory EquivalenteItem.fromMap(Map<String, dynamic> map) {
    return EquivalenteItem(
      marca: map['marca'] ?? '',
      codigo: map['codigo'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {'marca': marca, 'codigo': codigo};
}

class RepuestoItem {
  final String categoria;
  final String codigoOem;
  final int pautaKm;
  final String especificacion;
  final List<EquivalenteItem> equivalentes;

  const RepuestoItem({
    required this.categoria,
    required this.codigoOem,
    required this.pautaKm,
    required this.especificacion,
    required this.equivalentes,
  });

  factory RepuestoItem.fromMap(Map<String, dynamic> map) {
    return RepuestoItem(
      categoria: map['categoria'] ?? '',
      codigoOem: map['codigo_oem'] ?? '',
      pautaKm: (map['pauta_km'] ?? 10000) as int,
      especificacion: map['especificacion'] ?? '',
      equivalentes: (map['equivalentes'] as List<dynamic>? ?? [])
          .map((e) => EquivalenteItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() => {
    'categoria': categoria,
    'codigo_oem': codigoOem,
    'pauta_km': pautaKm,
    'especificacion': especificacion,
    'equivalentes': equivalentes.map((e) => e.toMap()).toList(),
  };
}

class VehiculoModel {
  final String id;
  final String marca;
  final String modelo;
  final String version;
  final String generacion;
  final List<int> anios;
  final String codigoMotor;
  final String cilindrada;
  final String combustible;
  final String viscosidadAceite;
  final String normaAceite;
  final double litrosConFiltro;
  final double litrosSinFiltro;
  final String refrigerante;
  final String aceiteCaja;
  final String aceiteDiferencial;
  final String liquidoFrenos;
  final int torqueCarterNm;
  final int torqueRuedaNm;
  final List<RepuestoItem> repuestos;
  final List<String> notasTecnicas;

  const VehiculoModel({
    required this.id,
    required this.marca,
    required this.modelo,
    this.version = '',
    required this.generacion,
    required this.anios,
    required this.codigoMotor,
    required this.cilindrada,
    required this.combustible,
    required this.viscosidadAceite,
    required this.normaAceite,
    required this.litrosConFiltro,
    required this.litrosSinFiltro,
    required this.refrigerante,
    required this.aceiteCaja,
    required this.aceiteDiferencial,
    required this.liquidoFrenos,
    required this.torqueCarterNm,
    required this.torqueRuedaNm,
    required this.repuestos,
    required this.notasTecnicas,
  });

  String get tituloCompleto =>
      version.isNotEmpty ? '$marca $modelo $version' : '$marca $modelo';

  String get etiquetaMotor =>
      '$cilindrada $combustible ($codigoMotor) · ${anios.first}–${anios.last}';

  List<String> generarCodigosBusqueda() {
    final Set<String> codigos = {};
    void agregarVariantes(String raw) {
      final limpio = raw.trim().toUpperCase();
      if (limpio.isEmpty) return;
      codigos.add(limpio);
      codigos.add(limpio.replaceAll(RegExp(r'[\s\-]'), ''));
    }

    for (final r in repuestos) {
      agregarVariantes(r.codigoOem);
      for (final eq in r.equivalentes) {
        agregarVariantes(eq.codigo);
      }
    }
    return codigos.toList();
  }

  factory VehiculoModel.fromFirestore(String docId, Map<String, dynamic> data) {
    return VehiculoModel(
      id: docId,
      marca: data['marca'] ?? '',
      modelo: data['modelo'] ?? '',
      version: data['version'] ?? '',
      generacion: data['generacion'] ?? '',
      anios: List<int>.from(data['anios'] ?? []),
      codigoMotor: data['codigo_motor'] ?? '',
      cilindrada: data['cilindrada'] ?? '',
      combustible: data['combustible'] ?? '',
      viscosidadAceite: data['viscosidad_aceite'] ?? '',
      normaAceite: data['norma_aceite'] ?? '',
      litrosConFiltro: (data['litros_con_filtro'] ?? 0).toDouble(),
      litrosSinFiltro: (data['litros_sin_filtro'] ?? 0).toDouble(),
      refrigerante: data['refrigerante'] ?? '',
      aceiteCaja: data['aceite_caja'] ?? '',
      aceiteDiferencial: data['aceite_diferencial'] ?? '',
      liquidoFrenos: data['liquido_frenos'] ?? '',
      torqueCarterNm: (data['torque_carter_nm'] ?? 0) as int,
      torqueRuedaNm: (data['torque_rueda_nm'] ?? 0) as int,
      repuestos: (data['repuestos'] as List<dynamic>? ?? [])
          .map((e) => RepuestoItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      notasTecnicas: List<String>.from(data['notas_tecnicas'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'admin_key': 'TD-ADMIN-2026',
    'marca': marca,
    'modelo': modelo,
    'version': version,
    'generacion': generacion,
    'anios': anios,
    'codigo_motor': codigoMotor,
    'cilindrada': cilindrada,
    'combustible': combustible,
    'viscosidad_aceite': viscosidadAceite,
    'norma_aceite': normaAceite,
    'litros_con_filtro': litrosConFiltro,
    'litros_sin_filtro': litrosSinFiltro,
    'refrigerante': refrigerante,
    'aceite_caja': aceiteCaja,
    'aceite_diferencial': aceiteDiferencial,
    'liquidoFrenos': liquidoFrenos,
    'torque_carter_nm': torqueCarterNm,
    'torque_rueda_nm': torqueRuedaNm,
    'repuestos': repuestos.map((e) => e.toMap()).toList(),
    'notas_tecnicas': notasTecnicas,
    'codigos_busqueda': generarCodigosBusqueda(),
  };
}
