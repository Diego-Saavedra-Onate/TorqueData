import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:package_info_plus/package_info_plus.dart';

class UpdateInfo {
  final String versionActual;
  final String ultimaVersion;
  final String urlDescarga;
  final String changelog;
  final bool hayActualizacion;

  const UpdateInfo({
    required this.versionActual,
    required this.ultimaVersion,
    required this.urlDescarga,
    required this.changelog,
    required this.hayActualizacion,
  });
}

class UpdateService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<UpdateInfo?> verificarActualizacion() async {
    try {
      final infoLocal = await PackageInfo.fromPlatform();
      final buildLocal = int.tryParse(infoLocal.buildNumber) ?? 1;

      final doc = await _db.collection('config').doc('app_info').get();
      if (!doc.exists || doc.data() == null) return null;

      final data = doc.data()!;
      final buildRemoto = (data['build_number'] ?? 1) as int;
      final ultimaVersion =
          (data['ultima_version_apk'] ?? infoLocal.version) as String;
      final urlDescarga =
          (data['url_descarga_apk'] ??
                  'https://github.com/Diego-Saavedra-Onate/TorqueData/releases/latest')
              as String;
      final changelog =
          (data['changelog'] ?? 'Mejoras en el catálogo técnico.') as String;

      return UpdateInfo(
        versionActual: infoLocal.version,
        ultimaVersion: ultimaVersion,
        urlDescarga: urlDescarga,
        changelog: changelog,
        hayActualizacion: buildRemoto > buildLocal,
      );
    } catch (_) {
      return null;
    }
  }
}
