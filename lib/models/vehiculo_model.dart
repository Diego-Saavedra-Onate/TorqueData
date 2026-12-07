class EquivalenteItem {
  final String marca;
  final String codigo;

  const EquivalenteItem({required this.marca, required this.codigo});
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
}

class VehiculoModel {
  final String id;
  final String marca;
  final String modelo;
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

  String get etiquetaMotor =>
      '$cilindrada $combustible ($codigoMotor) · ${anios.first}–${anios.last}';
}
