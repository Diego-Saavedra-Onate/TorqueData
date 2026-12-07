import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/vehiculo_model.dart';
import 'ficha_tecnica_screen.dart';

class ModelosMarcaScreen extends StatelessWidget {
  final String marca;
  final List<VehiculoModel> vehiculosMarca;

  const ModelosMarcaScreen({
    super.key,
    required this.marca,
    required this.vehiculosMarca,
  });

  Map<String, List<VehiculoModel>> get _agrupadosPorModelo {
    final Map<String, List<VehiculoModel>> mapa = {};
    for (final v in vehiculosMarca) {
      mapa.putIfAbsent(v.modelo, () => []).add(v);
    }
    final clavesOrdenadas = mapa.keys.toList()..sort();
    return {for (final k in clavesOrdenadas) k: mapa[k]!};
  }

  void _seleccionarModelo(
    BuildContext context,
    String modelo,
    List<VehiculoModel> versiones,
  ) {
    if (versiones.length == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FichaTecnicaScreen(vehiculo: versiones.first),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VersionesModeloScreen(
          marca: marca,
          modelo: modelo,
          versiones: versiones,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final grupos = _agrupadosPorModelo;
    final modelos = grupos.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              marca,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              '${modelos.length} ${modelos.length == 1 ? "modelo" : "modelos"} · ${vehiculosMarca.length} fichas técnicas',
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textoSecundario,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: modelos.length,
        itemBuilder: (context, index) {
          final modelo = modelos[index];
          final versiones = grupos[modelo]!;
          final todosAnios = versiones.expand((v) => v.anios).toSet().toList()
            ..sort();
          final rangoAnios = todosAnios.isNotEmpty
              ? '${todosAnios.first}–${todosAnios.last}'
              : '';

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.bordeSutil,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.directions_car,
                  color: AppTheme.ambarTaller,
                ),
              ),
              title: Text(
                modelo,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Años $rangoAnios · ${versiones.length} ${versiones.length == 1 ? "motorización" : "motorizaciones"}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textoSecundario,
                  ),
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right,
                color: AppTheme.ambarTaller,
              ),
              onTap: () => _seleccionarModelo(context, modelo, versiones),
            ),
          );
        },
      ),
    );
  }
}

class VersionesModeloScreen extends StatelessWidget {
  final String marca;
  final String modelo;
  final List<VehiculoModel> versiones;

  const VersionesModeloScreen({
    super.key,
    required this.marca,
    required this.modelo,
    required this.versiones,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$marca $modelo',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const Text(
              'Selecciona versión o motorización',
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.textoSecundario,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: versiones.length,
        itemBuilder: (context, index) {
          final v = versiones[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FichaTecnicaScreen(vehiculo: v),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            v.version.isNotEmpty
                                ? '${v.version} · ${v.cilindrada} ${v.combustible}'
                                : '${v.cilindrada} ${v.combustible} (${v.codigoMotor})',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: AppTheme.ambarTaller,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Motor ${v.codigoMotor} · ${v.generacion} · ${v.anios.first}–${v.anios.last}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textoSecundario,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _BadgeVersion(
                          texto:
                              'Aceite ${v.viscosidadAceite} (${v.litrosConFiltro}L)',
                        ),
                        _BadgeVersion(
                          texto: '${v.repuestos.length} repuestos OEM',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BadgeVersion extends StatelessWidget {
  final String texto;

  const _BadgeVersion({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.fondoPrincipal,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.bordeSutil),
      ),
      child: Text(
        texto,
        style: const TextStyle(fontSize: 11, color: AppTheme.textoSecundario),
      ),
    );
  }
}
