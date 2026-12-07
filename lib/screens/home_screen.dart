import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_theme.dart';
import '../models/vehiculo_model.dart';
import '../services/catalogo_service.dart';
import '../services/update_service.dart';
import 'admin_carga_screen.dart';
import 'ficha_tecnica_screen.dart';
import 'modelos_marca_screen.dart';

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
              'Catálogo técnico jerárquico organizado por Marca → Modelo → Motorización.',
              style: TextStyle(color: AppTheme.textoSecundario, fontSize: 14),
            ),
            const SizedBox(height: 16),
            const _ItemGuia(
              icono: Icons.grid_view,
              titulo: '1. Navega por Marca y Modelo',
              detalle:
                  'Toca una marca para ver sus líneas de vehículos y motorizaciones disponibles.',
            ),
            const _ItemGuia(
              icono: Icons.search,
              titulo: '2. Búsqueda directa por código o auto',
              detalle:
                  'Escribe cualquier modelo, código de motor o referencia OEM/alternativa en la barra superior.',
            ),
            const _ItemGuia(
              icono: Icons.filter_alt_outlined,
              titulo: '3. Filtra por pauta de kilometraje',
              detalle:
                  'Filtra los repuestos necesarios para servicios de 10k, 20k o 40k km y cópialos con un toque.',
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

  Map<String, List<VehiculoModel>> get _agrupadosPorMarca {
    final Map<String, List<VehiculoModel>> mapa = {};
    for (final v in _catalogo) {
      mapa.putIfAbsent(v.marca, () => []).add(v);
    }
    final marcasOrdenadas = mapa.keys.toList()..sort();
    return {for (final m in marcasOrdenadas) m: mapa[m]!};
  }

  List<VehiculoModel> get _resultadosBusqueda {
    final query = _textoBusqueda.trim().toLowerCase();
    final queryCodigo = _textoBusqueda.trim().toUpperCase().replaceAll(
      RegExp(r'[\s\-]'),
      '',
    );
    if (query.isEmpty) return [];

    return _catalogo.where((v) {
      final textoVehiculo =
          '${v.marca} ${v.modelo} ${v.version} ${v.codigoMotor} ${v.cilindrada} ${v.combustible} ${v.anios.join(" ")}'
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

  @override
  Widget build(BuildContext context) {
    final gruposMarca = _agrupadosPorMarca;
    final marcas = gruposMarca.keys.toList();
    final resultados = _resultadosBusqueda;
    final enModoBusqueda = _textoBusqueda.trim().isNotEmpty;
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
                // BUSCADOR GLOBAL ÚNICO
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  decoration: const BoxDecoration(
                    color: AppTheme.superficieTarjeta,
                    border: Border(
                      bottom: BorderSide(color: AppTheme.bordeSutil),
                    ),
                  ),
                  child: TextField(
                    controller: _busquedaCtrl,
                    onChanged: (val) => setState(() => _textoBusqueda = val),
                    decoration: InputDecoration(
                      hintText: 'Buscar marca, modelo, motor o código OEM...',
                      hintStyle: const TextStyle(fontSize: 14),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppTheme.ambarTaller,
                      ),
                      suffixIcon: enModoBusqueda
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
                ),

                if (_mostrarGuiaInicial && !enModoBusqueda)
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
                                'Catálogo Técnico Jerárquico',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: AppTheme.ambarTaller,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Elige una marca para explorar sus modelos y motorizaciones, o busca directamente por código OEM arriba.',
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

                // ENCABEZADO DE SECCIÓN
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        enModoBusqueda
                            ? 'Resultados directos (${resultados.length})'
                            : 'Marcas Disponibles (${marcas.length})',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textoSecundario,
                        ),
                      ),
                      Text(
                        '${_catalogo.length} fichas en total',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textoSecundario,
                        ),
                      ),
                    ],
                  ),
                ),

                // CONTENIDO PRINCIPAL: GRILLA DE MARCAS O RESULTADOS DE BÚSQUEDA
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _cargarCatalogo,
                    child: enModoBusqueda
                        ? _buildListaResultados(resultados)
                        : _buildGrillaMarcas(marcas, gruposMarca),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildGrillaMarcas(
    List<String> marcas,
    Map<String, List<VehiculoModel>> gruposMarca,
  ) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.45,
      ),
      itemCount: marcas.length,
      itemBuilder: (context, index) {
        final marca = marcas[index];
        final vehiculos = gruposMarca[marca]!;
        final cantidadModelos = vehiculos.map((v) => v.modelo).toSet().length;

        return Card(
          margin: EdgeInsets.zero,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ModelosMarcaScreen(
                    marca: marca,
                    vehiculosMarca: vehiculos,
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: AppTheme.bordeSutil,
                        child: Text(
                          marca.substring(0, 1).toUpperCase(),
                          style: const TextStyle(
                            color: AppTheme.ambarTaller,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: AppTheme.textoSecundario,
                        size: 20,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        marca,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$cantidadModelos ${cantidadModelos == 1 ? "modelo" : "modelos"} · ${vehiculos.length} ${vehiculos.length == 1 ? "versión" : "versiones"}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textoSecundario,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildListaResultados(List<VehiculoModel> resultados) {
    if (resultados.isEmpty) {
      return ListView(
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
              'No se encontraron coincidencias.',
              style: TextStyle(color: AppTheme.textoSecundario),
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: resultados.length,
      itemBuilder: (context, index) {
        final v = resultados[index];
        final matchCodigo = _obtenerCoincidenciaCodigo(v);

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 6,
            ),
            leading: const CircleAvatar(
              backgroundColor: AppTheme.bordeSutil,
              child: Icon(Icons.directions_car, color: AppTheme.ambarTaller),
            ),
            title: Text(
              v.tituloCompleto,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v.etiquetaMotor,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textoSecundario,
                  ),
                ),
                if (matchCodigo != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    matchCodigo,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.ambarTaller,
                    ),
                  ),
                ],
              ],
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FichaTecnicaScreen(vehiculo: v),
                ),
              );
            },
          ),
        );
      },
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
