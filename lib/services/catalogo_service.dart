import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/mock_vehiculos.dart';
import '../models/vehiculo_model.dart';

class CatalogoService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _coleccion = 'vehiculos';

  /// Obtiene todo el catálogo (usa caché offline automáticamente si no hay red)
  Future<List<VehiculoModel>> obtenerVehiculos() async {
    final snapshot = await _db.collection(_coleccion).get();
    if (snapshot.docs.isEmpty) {
      return mockVehiculos;
    }
    return snapshot.docs
        .map((doc) => VehiculoModel.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  /// Buscador inverso por código OEM o alternativo en Firestore
  Future<List<VehiculoModel>> buscarPorCodigo(String codigoInput) async {
    final limpio = codigoInput.trim().toUpperCase().replaceAll(
      RegExp(r'[\s\-]'),
      '',
    );
    if (limpio.isEmpty) return [];

    final snapshot = await _db
        .collection(_coleccion)
        .where('codigos_busqueda', arrayContains: limpio)
        .get();

    return snapshot.docs
        .map((doc) => VehiculoModel.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  /// Sube los vehículos iniciales de prueba a Firestore (solo uso admin)
  Future<void> subirCatalogoInicial() async {
    final batch = _db.batch();
    for (final vehiculo in mockVehiculos) {
      final ref = _db.collection(_coleccion).doc(vehiculo.id);
      batch.set(ref, vehiculo.toFirestore());
    }
    await batch.commit();
  }

  /// Guarda o actualiza un vehículo individual en Firestore
  Future<void> guardarVehiculo(VehiculoModel vehiculo) async {
    await _db
        .collection(_coleccion)
        .doc(vehiculo.id)
        .set(vehiculo.toFirestore());
  }
}
