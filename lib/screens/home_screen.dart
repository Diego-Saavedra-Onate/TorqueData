import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_theme.dart';
import '../models/vehiculo_model.dart';
import '../services/catalogo_service.dart';
import '../services/update_service.dart';
import 'admin_carga_screen.dart';
import 'ficha_tecnica_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _catalogoService = CatalogoService();
  final _updateService = UpdateService();
  final _busquedaCtrl = TextEditingController();

  List<VehiculoModel> _catalogo = [];
  UpdateInfo? _updateInfo;
  bool _cargando = true;
  bool _mostrarGuiaInicial = true;
  String _textoBusqueda = '';
  String _marcaFiltro = 'Todas';

  @override
  void initState() {
    super.initState();
    _inicializarDatos();
  }

  Future<void> _inicializarDatos() async {
    await Future.wait([
      _cargarCatalogo(),
      _chequearActualizaciones(silencioso: true),
    ]);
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

  Future<void> _chequearActualizaciones({bool silencioso = false}) async {
    final info = await _updateService.verificarActualizacion();
    if (!mounted) return;
    setState(() => _updateInfo = info);

    if (info != null && info.hayActualizacion) {
      _mostrarDialogoActualizacion(info);
    } else if (!silencioso) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'TorqueData v${info?.versionActual ?? "1.0.0"} está actualizado.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _mostrarDialogoActualizacion(UpdateInfo info) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.system_update, color: AppTheme.ambarTaller),
            const SizedBox(width: 8),
            Text('Nueva versión v${info.ultimaVersion}'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Versión instalada: v${info.versionActual}',
              style: const TextStyle(
                color: AppTheme.textoSecundario,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Novedades:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(info.changelog),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Más tarde'),
          ),
          FilledButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              final uri = Uri.parse(info.urlDescarga);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
            icon: const Icon(Icons.download),
            label: const Text('Descargar APK'),
          ),
        ],
      ),
    );
  }

  void _mostrarAyudaRapida() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.superficieTarjeta,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.settings_suggest,
                  color: AppTheme.ambarTaller,
                  size: 26,
                ),
                SizedBox(width: 10),
                Text(
                  'Guía Rápida · TorqueData',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Manual técnico de bolsillo para consulta de especificaciones de fábrica, capacidades de fluidos y códigos de repuestos.',
              style: TextStyle(color: AppTheme.textoSecundario, fontSize: 14),
            ),
            const SizedBox(height: 16),
            const _ItemGuia(
              icono: Icons.search,
              titulo: '1. Busca por vehículo o por código',
              detalle:
                  'Escribe el modelo (ej. "Hilux") o un código de filtro (ej. "90915") para ver compatibilidades.',
            ),
            const _ItemGuia(
              icono: Icons.filter_alt_outlined,
              titulo: '2. Filtra por pauta de servicio',
              detalle:
                  'Dentro de cada ficha puedes filtrar qué repuestos cambiar a los 10k, 20k o 40k km.',
            ),
            const _ItemGuia(
              icono: Icons.copy,
              titulo: '3. Copia códigos con un toque',
              detalle:
                  'Toca cualquier código OEM o alternativo para copiarlo directo al portapapeles.',
            ),
            const _ItemGuia(
              icono: Icons.wifi_off,
              titulo: '4. Funciona sin señal en el taller',
              detalle:
                  'Una vez sincronizado, el catálogo queda guardado localmente en tu teléfono.',
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Entendido'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> get _marcasDisponibles {
    final marcas = _catalogo.map((v) => v.marca).toSet().toList()..sort();
    return ['Todas', ...marcas];
  }

  List<VehiculoModel> get _vehiculosFiltrados {
    final query = _textoBusqueda.trim().toLowerCase();
    final queryCodigo = _textoBusqueda.trim().toUpperCase().replaceAll(
      RegExp(r'[\s\-]'),
      '',
    );

    return _catalogo.where((v) {
      final coincideMarca = _marcaFiltro == 'Todas' || v.marca == _marcaFiltro;
      if (!coincideMarca) return false;

      if (query.isEmpty) return true;

      final textoVehiculo =
          '${v.marca} ${v.modelo} ${v.codigoMotor} ${v.cilindrada} ${v.combustible} ${v.anios.join(" ")}'
              .toLowerCase();

      final coincideTexto = textoVehiculo.contains(query);
      final coincideCodigo =
          queryCodigo.length >= 3 &&
          v.generarCodigosBusqueda().any((c) => c.contains(queryCodigo));

      return coincideTexto || coincideCodigo;
    }).toList();
  }

  String? _obtenerCoincidenciaCodigo(VehiculoModel v) {
    final queryCodigo = _textoBusqueda.trim().toUpperCase().replaceAll(
      RegExp(r'[\s\-]'),
      '',
    );
    if (queryCodigo.length < 3) return null;

    for (final r in v.repuestos) {
      final oemLimpio = r.codigoOem.toUpperCase().replaceAll(
        RegExp(r'[\s\-]'),
        '',
      );
      if (oemLimpio.contains(queryCodigo)) {
        return 'Coincide OEM ${r.categoria}: ${r.codigoOem}';
      }
      for (final eq in r.equivalentes) {
        final eqLimpio = eq.codigo.toUpperCase().replaceAll(
          RegExp(r'[\s\-]'),
          '',
        );
        if (eqLimpio.contains(queryCodigo)) {
          return 'Coincide ${eq.marca} (${r.categoria}): ${eq.codigo}';
        }
      }
    }
    return null;
  }

  Future<void> _abrirCargaTecnica() async {
    final pinCtrl = TextEditingController();
    final autorizado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Gestión de Catálogo'),
        content: TextField(
          controller: pinCtrl,
          keyboardType: TextInputType.number,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'PIN de acceso'),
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

  void _abrirFicha(VehiculoModel vehiculo) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FichaTecnicaScreen(vehiculo: vehiculo)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final listaVisible = _vehiculosFiltrados;
    final hayUpdate = _updateInfo?.hayActualizacion ?? false;

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onLongPress: _abrirCargaTecnica,
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.settings_suggest,
                    color: AppTheme.ambarTaller,
                    size: 22,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'TorqueData',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ],
              ),
              Text(
                'Repuestos OEM · Fluidos · Torques',
                style: TextStyle(
                  fontSize: 11,
                  color: AppTheme.textoSecundario,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Guía rápida',
            icon: const Icon(Icons.help_outline, color: AppTheme.ambarTaller),
            onPressed: _mostrarAyudaRapida,
          ),
          Stack(
            alignment: Alignment.topRight,
            children: [
              IconButton(
                tooltip: 'Buscar actualizaciones',
                icon: Icon(
                  Icons.system_update_outlined,
                  color: hayUpdate ? AppTheme.ambarTaller : Colors.white,
                ),
                onPressed: () => _chequearActualizaciones(silencioso: false),
              ),
              if (hayUpdate)
                Container(
                  margin: const EdgeInsets.only(top: 10, right: 10),
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: AppTheme.ambarTaller,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          IconButton(
            tooltip: 'Sincronizar catálogo',
            icon: const Icon(Icons.sync, size: 20),
            onPressed: _cargarCatalogo,
          ),
          Container(
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.bordeSutil,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'v${_updateInfo?.versionActual ?? "1.0.0"}',
              style: const TextStyle(
                color: AppTheme.ambarTaller,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // ZONA SUPERIOR FIJA: BUSCADOR ÚNICO + FILTRO DE MARCAS
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  decoration: const BoxDecoration(
                    color: AppTheme.superficieTarjeta,
                    border: Border(
                      bottom: BorderSide(color: AppTheme.bordeSutil),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _busquedaCtrl,
                        onChanged: (val) =>
                            setState(() => _textoBusqueda = val),
                        decoration: InputDecoration(
                          hintText: 'Buscar modelo, motor o código OEM...',
                          hintStyle: const TextStyle(fontSize: 14),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: AppTheme.ambarTaller,
                          ),
                          suffixIcon: _textoBusqueda.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _busquedaCtrl.clear();
                                    setState(() => _textoBusqueda = '');
                                  },
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _marcasDisponibles.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final marca = _marcasDisponibles[index];
                            final seleccionada = _marcaFiltro == marca;
                            return ChoiceChip(
                              label: Text(marca),
                              selected: seleccionada,
                              selectedColor: AppTheme.ambarTaller,
                              backgroundColor: AppTheme.fondoPrincipal,
                              labelStyle: TextStyle(
                                color: seleccionada
                                    ? Colors.black
                                    : Colors.white,
                                fontWeight: seleccionada
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                fontSize: 13,
                              ),
                              side: BorderSide(
                                color: seleccionada
                                    ? AppTheme.ambarTaller
                                    : AppTheme.bordeSutil,
                              ),
                              onSelected: (_) {
                                setState(() => _marcaFiltro = marca);
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // GUÍA RÁPIDA DESCARTABLE
                if (_mostrarGuiaInicial)
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 12, 16, 2),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.ambarTaller.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.ambarTaller.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppTheme.ambarTaller,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Guía Rápida de Uso',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: AppTheme.ambarTaller,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Selecciona un vehículo o busca por código de filtro para ver repuestos OEM, equivalentes, litros de aceite y torques. Toca cualquier código para copiarlo.',
                                style: TextStyle(fontSize: 12, height: 1.3),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () =>
                              setState(() => _mostrarGuiaInicial = false),
                          child: const Padding(
                            padding: EdgeInsets.all(2),
                            child: Icon(
                              Icons.close,
                              size: 18,
                              color: AppTheme.textoSecundario,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // ENCABEZADO DE RESULTADOS
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _textoBusqueda.isEmpty && _marcaFiltro == 'Todas'
                            ? 'Vehículos Registrados (${listaVisible.length})'
                            : 'Resultados (${listaVisible.length})',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textoSecundario,
                        ),
                      ),
                      if (_marcaFiltro != 'Todas' || _textoBusqueda.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _busquedaCtrl.clear();
                            setState(() {
                              _textoBusqueda = '';
                              _marcaFiltro = 'Todas';
                            });
                          },
                          child: const Text(
                            'Limpiar filtros',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.ambarTaller,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // LISTA DIRECTA DE VEHÍCULOS
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _cargarCatalogo,
                    child: listaVisible.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 60),
                              Icon(
                                Icons.car_repair_outlined,
                                size: 48,
                                color: AppTheme.textoSecundario,
                              ),
                              SizedBox(height: 12),
                              Center(
                                child: Text(
                                  'No se encontraron vehículos.',
                                  style: TextStyle(
                                    color: AppTheme.textoSecundario,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                            itemCount: listaVisible.length,
                            itemBuilder: (context, index) {
                              final v = listaVisible[index];
                              final matchCodigo = _obtenerCoincidenciaCodigo(v);

                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () => _abrirFicha(v),
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(10),
                                              decoration: BoxDecoration(
                                                color: AppTheme.bordeSutil,
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: const Icon(
                                                Icons.directions_car,
                                                color: AppTheme.ambarTaller,
                                                size: 22,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    '${v.marca} ${v.modelo}',
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    v.etiquetaMotor,
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      color: AppTheme
                                                          .textoSecundario,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const Icon(
                                              Icons.chevron_right,
                                              color: AppTheme.textoSecundario,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          children: [
                                            _MiniBadge(
                                              texto:
                                                  'Aceite ${v.viscosidadAceite} (${v.litrosConFiltro}L)',
                                            ),
                                            _MiniBadge(
                                              texto:
                                                  '${v.repuestos.length} repuestos OEM',
                                            ),
                                          ],
                                        ),
                                        if (matchCodigo != null) ...[
                                          const SizedBox(height: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppTheme.ambarTaller
                                                  .withValues(alpha: 0.15),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              matchCodigo,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: AppTheme.ambarTaller,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ItemGuia extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String detalle;

  const _ItemGuia({
    required this.icono,
    required this.titulo,
    required this.detalle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: AppTheme.ambarTaller, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detalle,
                  style: const TextStyle(
                    color: AppTheme.textoSecundario,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  final String texto;

  const _MiniBadge({required this.texto});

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
