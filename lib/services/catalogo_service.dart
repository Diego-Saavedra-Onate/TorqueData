import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../data/mock_vehiculos.dart';
import '../models/vehiculo_model.dart';

class CatalogoService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _coleccion = 'vehiculos';

  Future<List<VehiculoModel>> obtenerVehiculos() async {
    final snapshot = await _db.collection(_coleccion).get();
    if (snapshot.docs.isEmpty) {
      return mockVehiculos;
    }
    return snapshot.docs
        .map((doc) => VehiculoModel.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  Future<void> subirCatalogoInicial() async {
    final batch = _db.batch();
    for (final vehiculo in mockVehiculos) {
      final ref = _db.collection(_coleccion).doc(vehiculo.id);
      batch.set(ref, vehiculo.toFirestore());
    }
    await batch.commit();
  }

  Future<void> guardarVehiculo(VehiculoModel vehiculo) async {
    await _db
        .collection(_coleccion)
        .doc(vehiculo.id)
        .set(vehiculo.toFirestore());
  }

  /// Lee el archivo assets/catalogo_ampliado.json y lo sube en lote a Firestore
  Future<int> importarDesdeArchivoAsset() async {
    final contenido = await rootBundle.loadString(
      'assets/catalogo_ampliado.json',
    );
    final List<dynamic> listaJson = jsonDecode(contenido);

    final batch = _db.batch();
    int contador = 0;

    for (final item in listaJson) {
      if (item is! Map) continue;
      final map = Map<String, dynamic>.from(item);
      final id = (map['id'] ?? '').toString().trim();
      if (id.isEmpty) continue;

      final vehiculo = VehiculoModel.fromFirestore(id, map);
      final ref = _db.collection(_coleccion).doc(vehiculo.id);
      batch.set(ref, vehiculo.toFirestore());
      contador++;
    }

    await batch.commit();
    return contador;
  }
}
