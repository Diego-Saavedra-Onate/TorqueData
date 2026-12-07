import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/vehiculo_model.dart';
import '../services/catalogo_service.dart';

class AdminCargaScreen extends StatefulWidget {
  const AdminCargaScreen({super.key});

  @override
  State<AdminCargaScreen> createState() => _AdminCargaScreenState();
}

class _AdminCargaScreenState extends State<AdminCargaScreen> {
  final _catalogoService = CatalogoService();
  final _formKey = GlobalKey<FormState>();
  bool _guardando = false;

  final _marcaCtrl = TextEditingController();
  final _modeloCtrl = TextEditingController();
  final _generacionCtrl = TextEditingController();
  final _anioInicioCtrl = TextEditingController(text: '2018');
  final _anioFinCtrl = TextEditingController(text: '2024');
  final _motorCodigoCtrl = TextEditingController();
  final _cilindradaCtrl = TextEditingController();
  String _combustible = 'Diésel';

  final _viscosidadCtrl = TextEditingController(text: '5W-30');
  final _normaCtrl = TextEditingController(text: 'ACEA C3');
  final _litrosConCtrl = TextEditingController(text: '6.5');
  final _litrosSinCtrl = TextEditingController(text: '6.0');
  final _refrigeranteCtrl = TextEditingController(text: 'OAT Long Life');
  final _cajaCtrl = TextEditingController(text: '75W-90 GL-4');
  final _diferencialCtrl = TextEditingController(text: '75W-85 GL-5');
  final _frenosCtrl = TextEditingController(text: 'DOT 4');
  final _torqueCarterCtrl = TextEditingController(text: '35');
  final _torqueRuedaCtrl = TextEditingController(text: '110');

  final _filtroAceiteOemCtrl = TextEditingController();
  final _filtroAceiteEqCtrl = TextEditingController();
  final _filtroAireOemCtrl = TextEditingController();
  final _filtroCombustibleOemCtrl = TextEditingController();
  final _notaTecnicaCtrl = TextEditingController();

  Future<void> _sincronizarBaseInicial() async {
    setState(() => _guardando = true);
    try {
      await _catalogoService.subirCatalogoInicial();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Catálogo base subido a Firestore')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al subir: $e')));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _importarLoteJson() async {
    setState(() => _guardando = true);
    try {
      final total = await _catalogoService.importarDesdeArchivoAsset();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$total vehículos importados a Firestore')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al importar JSON: $e')));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _guardarNuevoVehiculo() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);

    try {
      final inicio = int.tryParse(_anioInicioCtrl.text.trim()) ?? 2020;
      final fin = int.tryParse(_anioFinCtrl.text.trim()) ?? inicio;
      final anios = [for (int a = inicio; a <= fin; a++) a];

      final idLimpio =
          '${_marcaCtrl.text}_${_modeloCtrl.text}_${inicio}_${fin}_${_motorCodigoCtrl.text}'
              .toLowerCase()
              .replaceAll(RegExp(r'[^a-z0-9]+'), '_');

      final List<RepuestoItem> repuestos = [];
      if (_filtroAceiteOemCtrl.text.trim().isNotEmpty) {
        final eqs = _filtroAceiteEqCtrl.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .map((e) => EquivalenteItem(marca: 'Alternativo', codigo: e))
            .toList();
        repuestos.add(
          RepuestoItem(
            categoria: 'Filtro de Aceite',
            codigoOem: _filtroAceiteOemCtrl.text.trim().toUpperCase(),
            pautaKm: 10000,
            especificacion: 'Según pauta de fabricante',
            equivalentes: eqs,
          ),
        );
      }
      if (_filtroAireOemCtrl.text.trim().isNotEmpty) {
        repuestos.add(
          RepuestoItem(
            categoria: 'Filtro de Aire',
            codigoOem: _filtroAireOemCtrl.text.trim().toUpperCase(),
            pautaKm: 20000,
            especificacion: 'Admisión de motor',
            equivalentes: const [],
          ),
        );
      }
      if (_filtroCombustibleOemCtrl.text.trim().isNotEmpty) {
        repuestos.add(
          RepuestoItem(
            categoria: 'Filtro de Combustible',
            codigoOem: _filtroCombustibleOemCtrl.text.trim().toUpperCase(),
            pautaKm: 20000,
            especificacion: 'Sistema de inyección',
            equivalentes: const [],
          ),
        );
      }

      final vehiculo = VehiculoModel(
        id: idLimpio,
        marca: _marcaCtrl.text.trim(),
        modelo: _modeloCtrl.text.trim(),
        generacion: _generacionCtrl.text.trim(),
        anios: anios,
        codigoMotor: _motorCodigoCtrl.text.trim().toUpperCase(),
        cilindrada: _cilindradaCtrl.text.trim(),
        combustible: _combustible,
        viscosidadAceite: _viscosidadCtrl.text.trim(),
        normaAceite: _normaCtrl.text.trim(),
        litrosConFiltro: double.tryParse(_litrosConCtrl.text.trim()) ?? 0,
        litrosSinFiltro: double.tryParse(_litrosSinCtrl.text.trim()) ?? 0,
        refrigerante: _refrigeranteCtrl.text.trim(),
        aceiteCaja: _cajaCtrl.text.trim(),
        aceiteDiferencial: _diferencialCtrl.text.trim(),
        liquidoFrenos: _frenosCtrl.text.trim(),
        torqueCarterNm: int.tryParse(_torqueCarterCtrl.text.trim()) ?? 35,
        torqueRuedaNm: int.tryParse(_torqueRuedaCtrl.text.trim()) ?? 110,
        repuestos: repuestos,
        notasTecnicas: _notaTecnicaCtrl.text.trim().isEmpty
            ? []
            : [_notaTecnicaCtrl.text.trim()],
      );

      await _catalogoService.guardarVehiculo(vehiculo);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${vehiculo.marca} ${vehiculo.modelo} guardado en la nube',
          ),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Modo Admin · Carga Rápida')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.cloud_upload,
                  color: AppTheme.ambarTaller,
                ),
                title: const Text('Sincronizar Catálogo Base'),
                subtitle: const Text('Sube Hilux, Yaris y L200 a Firestore'),
                trailing: FilledButton(
                  onPressed: _guardando ? null : _sincronizarBaseInicial,
                  child: const Text('Subir'),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.data_object,
                  color: AppTheme.ambarTaller,
                ),
                title: const Text('Importar Catálogo Ampliado (JSON)'),
                subtitle: const Text(
                  'Sube las fichas de assets/catalogo_ampliado.json',
                ),
                trailing: FilledButton(
                  onPressed: _guardando ? null : _importarLoteJson,
                  child: const Text('Importar'),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Agregar Nueva Ficha Técnica',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _marcaCtrl,
                    decoration: const InputDecoration(labelText: 'Marca *'),
                    validator: (v) => v!.isEmpty ? 'Requerido' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _modeloCtrl,
                    decoration: const InputDecoration(labelText: 'Modelo *'),
                    validator: (v) => v!.isEmpty ? 'Requerido' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _generacionCtrl,
              decoration: const InputDecoration(
                labelText: 'Generación / Carrocería',
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _anioInicioCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Año Desde'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _anioFinCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Año Hasta'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _cilindradaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Cilindrada (ej. 2.0L) *',
                    ),
                    validator: (v) => v!.isEmpty ? 'Requerido' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _motorCodigoCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Cód. Motor *',
                    ),
                    validator: (v) => v!.isEmpty ? 'Requerido' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _combustible,
              decoration: const InputDecoration(labelText: 'Combustible'),
              items: [
                'Diésel',
                'Bencina',
                'Híbrido',
              ].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _combustible = v!),
            ),
            const SizedBox(height: 16),
            const Text(
              'Fluidos y Torques',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _viscosidadCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Viscosidad Aceite',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _normaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Norma API/ACEA',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _litrosConCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Litros c/ filtro',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _litrosSinCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Litros s/ filtro',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _torqueCarterCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Torque Cárter (Nm)',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _torqueRuedaCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Torque Rueda (Nm)',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Códigos OEM Principales',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _filtroAceiteOemCtrl,
              decoration: const InputDecoration(labelText: 'OEM Filtro Aceite'),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _filtroAceiteEqCtrl,
              decoration: const InputDecoration(
                labelText: 'Equivalentes Aceite (separados por coma)',
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _filtroAireOemCtrl,
              decoration: const InputDecoration(labelText: 'OEM Filtro Aire'),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _filtroCombustibleOemCtrl,
              decoration: const InputDecoration(
                labelText: 'OEM Filtro Combustible',
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _notaTecnicaCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Nota técnica de taller',
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _guardando ? null : _guardarNuevoVehiculo,
              icon: const Icon(Icons.save),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Guardar Ficha en Cloud Firestore'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
