import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../data/mock_vehiculos.dart';
import '../models/vehiculo_model.dart';
import 'ficha_tecnica_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _marcaSeleccionada;
  String? _modeloSeleccionado;
  int? _anioSeleccionado;
  VehiculoModel? _vehiculoSeleccionado;

  List<String> get _marcas =>
      mockVehiculos.map((v) => v.marca).toSet().toList()..sort();

  List<String> get _modelos {
    if (_marcaSeleccionada == null) return [];
    return mockVehiculos
        .where((v) => v.marca == _marcaSeleccionada)
        .map((v) => v.modelo)
        .toSet()
        .toList()
      ..sort();
  }

  List<int> get _anios {
    if (_marcaSeleccionada == null || _modeloSeleccionado == null) return [];
    return mockVehiculos
        .where(
          (v) =>
              v.marca == _marcaSeleccionada && v.modelo == _modeloSeleccionado,
        )
        .expand((v) => v.anios)
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));
  }

  List<VehiculoModel> get _versiones {
    if (_marcaSeleccionada == null ||
        _modeloSeleccionado == null ||
        _anioSeleccionado == null) {
      return [];
    }
    return mockVehiculos
        .where(
          (v) =>
              v.marca == _marcaSeleccionada &&
              v.modelo == _modeloSeleccionado &&
              v.anios.contains(_anioSeleccionado),
        )
        .toList();
  }

  void _abrirFicha(VehiculoModel vehiculo) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FichaTecnicaScreen(vehiculo: vehiculo)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.settings_suggest, color: AppTheme.ambarTaller),
            SizedBox(width: 8),
            Text('TorqueData', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.bordeSutil,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'v0.1.0',
              style: TextStyle(
                color: AppTheme.ambarTaller,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Buscador Técnico OEM',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Selecciona el vehículo para ver códigos de repuestos, capacidades de fluidos y torques.',
            style: TextStyle(color: AppTheme.textoSecundario, fontSize: 13),
          ),
          const SizedBox(height: 18),

          // 1. MARCA
          DropdownButtonFormField<String>(
            initialValue: _marcaSeleccionada,
            decoration: const InputDecoration(
              labelText: '1. Marca',
              prefixIcon: Icon(Icons.directions_car_outlined),
            ),
            items: _marcas
                .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                .toList(),
            onChanged: (val) {
              setState(() {
                _marcaSeleccionada = val;
                _modeloSeleccionado = null;
                _anioSeleccionado = null;
                _vehiculoSeleccionado = null;
              });
            },
          ),
          const SizedBox(height: 12),

          // 2. MODELO
          DropdownButtonFormField<String>(
            initialValue: _modeloSeleccionado,
            decoration: const InputDecoration(
              labelText: '2. Modelo',
              prefixIcon: Icon(Icons.commute_outlined),
            ),
            items: _modelos
                .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                .toList(),
            onChanged: _marcaSeleccionada == null
                ? null
                : (val) {
                    setState(() {
                      _modeloSeleccionado = val;
                      _anioSeleccionado = null;
                      _vehiculoSeleccionado = null;
                    });
                  },
          ),
          const SizedBox(height: 12),

          // 3. AÑO
          DropdownButtonFormField<int>(
            initialValue: _anioSeleccionado,
            decoration: const InputDecoration(
              labelText: '3. Año',
              prefixIcon: Icon(Icons.calendar_today_outlined),
            ),
            items: _anios
                .map((a) => DropdownMenuItem(value: a, child: Text('$a')))
                .toList(),
            onChanged: _modeloSeleccionado == null
                ? null
                : (val) {
                    setState(() {
                      _anioSeleccionado = val;
                      final coinciden = _versiones;
                      _vehiculoSeleccionado = coinciden.length == 1
                          ? coinciden.first
                          : null;
                    });
                  },
          ),
          const SizedBox(height: 12),

          // 4. MOTORIZACIÓN
          DropdownButtonFormField<VehiculoModel>(
            initialValue: _vehiculoSeleccionado,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: '4. Motorización',
              prefixIcon: Icon(Icons.precision_manufacturing_outlined),
            ),
            items: _versiones
                .map(
                  (v) => DropdownMenuItem(
                    value: v,
                    child: Text(
                      v.etiquetaMotor,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: _anioSeleccionado == null
                ? null
                : (val) => setState(() => _vehiculoSeleccionado = val),
          ),
          const SizedBox(height: 20),

          FilledButton.icon(
            onPressed: _vehiculoSeleccionado == null
                ? null
                : () => _abrirFicha(_vehiculoSeleccionado!),
            icon: const Icon(Icons.search),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text('Consultar Ficha Técnica'),
            ),
          ),

          const SizedBox(height: 28),
          const Text(
            'Catálogo de Prueba Disponible',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...mockVehiculos.map(
            (v) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppTheme.bordeSutil,
                  child: Icon(
                    Icons.build,
                    color: AppTheme.ambarTaller,
                    size: 20,
                  ),
                ),
                title: Text(
                  '${v.marca} ${v.modelo}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  v.etiquetaMotor,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textoSecundario,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _abrirFicha(v),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
