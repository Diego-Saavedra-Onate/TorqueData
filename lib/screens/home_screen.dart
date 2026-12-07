import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/vehiculo_model.dart';
import '../services/catalogo_service.dart';
import 'admin_carga_screen.dart';
import 'ficha_tecnica_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _catalogoService = CatalogoService();
  final _codigoCtrl = TextEditingController();

  List<VehiculoModel> _catalogo = [];
  List<VehiculoModel> _resultadosCodigo = [];
  bool _cargando = true;
  String _busquedaCodigo = '';

  String? _marcaSeleccionada;
  String? _modeloSeleccionado;
  int? _anioSeleccionado;
  VehiculoModel? _vehiculoSeleccionado;

  @override
  void initState() {
    super.initState();
    _cargarCatalogo();
  }

  Future<void> _cargarCatalogo() async {
    setState(() => _cargando = true);
    try {
      final lista = await _catalogoService.obtenerVehiculos();
      if (!mounted) return;
      setState(() {
        _catalogo = lista;
        _cargando = false;
      });
    } catch (_) {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _filtrarPorCodigo(String texto) {
    final limpio = texto.trim().toUpperCase().replaceAll(RegExp(r'[\s\-]'), '');
    setState(() {
      _busquedaCodigo = limpio;
      if (limpio.length < 3) {
        _resultadosCodigo = [];
        return;
      }
      _resultadosCodigo = _catalogo.where((v) {
        return v.generarCodigosBusqueda().any((c) => c.contains(limpio));
      }).toList();
    });
  }

  Future<void> _abrirDialogoAdmin() async {
    final pinCtrl = TextEditingController();
    final autorizado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Acceso Técnico Admin'),
        content: TextField(
          controller: pinCtrl,
          keyboardType: TextInputType.number,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Ingresa PIN de seguridad',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, pinCtrl.text.trim() == '2026'),
            child: const Text('Entrar'),
          ),
        ],
      ),
    );

    if (autorizado == true && mounted) {
      final recargar = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const AdminCargaScreen()),
      );
      if (recargar == true) _cargarCatalogo();
    }
  }

  List<String> get _marcas =>
      _catalogo.map((v) => v.marca).toSet().toList()..sort();

  List<String> get _modelos {
    if (_marcaSeleccionada == null) return [];
    return _catalogo
        .where((v) => v.marca == _marcaSeleccionada)
        .map((v) => v.modelo)
        .toSet()
        .toList()
      ..sort();
  }

  List<int> get _anios {
    if (_marcaSeleccionada == null || _modeloSeleccionado == null) return [];
    return _catalogo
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
    return _catalogo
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
        title: GestureDetector(
          onLongPress: _abrirDialogoAdmin,
          child: const Row(
            children: [
              Icon(Icons.settings_suggest, color: AppTheme.ambarTaller),
              SizedBox(width: 8),
              Text('TorqueData', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Sincronizar catálogo',
            icon: const Icon(Icons.sync, size: 20),
            onPressed: _cargarCatalogo,
          ),
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.bordeSutil,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'v0.4.0',
              style: TextStyle(
                color: AppTheme.ambarTaller,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _cargarCatalogo,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // BUSCADOR INVERSO POR CÓDIGO
                  TextField(
                    controller: _codigoCtrl,
                    textCapitalization: TextCapitalization.characters,
                    onChanged: _filtrarPorCodigo,
                    decoration: InputDecoration(
                      labelText:
                          'Buscador Inverso por Código OEM o Equivalente',
                      hintText: 'Ej: 90915-YZZD2 o W 712/83',
                      prefixIcon: const Icon(
                        Icons.qr_code_scanner,
                        color: AppTheme.ambarTaller,
                      ),
                      suffixIcon: _busquedaCodigo.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _codigoCtrl.clear();
                                _filtrarPorCodigo('');
                              },
                            )
                          : null,
                    ),
                  ),

                  if (_busquedaCodigo.length >= 3) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Compatibilidades encontradas (${_resultadosCodigo.length}):',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.ambarTaller,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_resultadosCodigo.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(14),
                          child: Text(
                            'No se encontraron vehículos con ese código.',
                          ),
                        ),
                      )
                    else
                      ..._resultadosCodigo.map(
                        (v) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(
                              Icons.check_circle,
                              color: AppTheme.ambarTaller,
                            ),
                            title: Text(
                              '${v.marca} ${v.modelo}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(v.etiquetaMotor),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _abrirFicha(v),
                          ),
                        ),
                      ),
                    const Divider(height: 28),
                  ],

                  const SizedBox(height: 14),
                  const Text(
                    'Búsqueda por Vehículo',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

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
                        .map(
                          (a) => DropdownMenuItem(value: a, child: Text('$a')),
                        )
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
                ],
              ),
            ),
    );
  }
}
