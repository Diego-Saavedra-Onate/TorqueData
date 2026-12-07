import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_theme.dart';
import '../models/vehiculo_model.dart';

class FichaTecnicaScreen extends StatefulWidget {
  final VehiculoModel vehiculo;

  const FichaTecnicaScreen({super.key, required this.vehiculo});

  @override
  State<FichaTecnicaScreen> createState() => _FichaTecnicaScreenState();
}

class _FichaTecnicaScreenState extends State<FichaTecnicaScreen> {
  // null = Todas las pautas | 10000, 20000, 40000 = Pauta acumulada de servicio
  int? _pautaSeleccionada;

  List<RepuestoItem> get _repuestosFiltrados {
    final lista = widget.vehiculo.repuestos;
    if (_pautaSeleccionada == null) return lista;
    return lista
        .where((item) => _pautaSeleccionada! % item.pautaKm == 0)
        .toList();
  }

  void _copiarCodigo(BuildContext context, String etiqueta, String codigo) {
    Clipboard.setData(ClipboardData(text: codigo));
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$etiqueta ($codigo) copiado al portapapeles'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehiculo = widget.vehiculo;
    final repuestosVisibles = _repuestosFiltrados;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            '${vehiculo.marca} ${vehiculo.modelo}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            indicatorColor: AppTheme.ambarTaller,
            labelColor: AppTheme.ambarTaller,
            unselectedLabelColor: AppTheme.textoSecundario,
            tabs: [
              Tab(icon: Icon(Icons.build_circle_outlined), text: 'Repuestos'),
              Tab(icon: Icon(Icons.water_drop_outlined), text: 'Fluidos'),
              Tab(icon: Icon(Icons.engineering_outlined), text: 'Torques'),
            ],
          ),
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: AppTheme.superficieTarjeta,
                border: Border(bottom: BorderSide(color: AppTheme.bordeSutil)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehiculo.etiquetaMotor,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Generación: ${vehiculo.generacion}',
                    style: const TextStyle(
                      color: AppTheme.textoSecundario,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // PESTAÑA 1: REPUESTOS OEM + FILTRO DE PAUTA POR KM
                  Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: const BoxDecoration(
                          color: AppTheme.fondoPrincipal,
                          border: Border(
                            bottom: BorderSide(color: AppTheme.bordeSutil),
                          ),
                        ),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              const Icon(
                                Icons.filter_list,
                                size: 18,
                                color: AppTheme.ambarTaller,
                              ),
                              const SizedBox(width: 8),
                              _buildPautaChip('Todas', null),
                              const SizedBox(width: 6),
                              _buildPautaChip('Pauta 10k km', 10000),
                              const SizedBox(width: 6),
                              _buildPautaChip('Pauta 20k km', 20000),
                              const SizedBox(width: 6),
                              _buildPautaChip('Pauta 40k km', 40000),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: repuestosVisibles.isEmpty
                            ? const Center(
                                child: Text(
                                  'No hay repuestos registrados para esta pauta.',
                                  style: TextStyle(
                                    color: AppTheme.textoSecundario,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(14),
                                itemCount: repuestosVisibles.length,
                                itemBuilder: (context, index) {
                                  final item = repuestosVisibles[index];
                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    child: Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item.categoria,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: AppTheme.bordeSutil,
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  'Cada ${item.pautaKm ~/ 1000}k km',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          InkWell(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            onTap: () => _copiarCodigo(
                                              context,
                                              'OEM ${item.categoria}',
                                              item.codigoOem,
                                            ),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppTheme.ambarTaller
                                                    .withValues(alpha: 0.14),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: AppTheme.ambarTaller,
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Text(
                                                    'OEM: ',
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color:
                                                          AppTheme.ambarTaller,
                                                    ),
                                                  ),
                                                  Text(
                                                    item.codigoOem,
                                                    style: const TextStyle(
                                                      fontFamily: 'monospace',
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 15,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  const Icon(
                                                    Icons.copy,
                                                    size: 16,
                                                    color: AppTheme.ambarTaller,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            item.especificacion,
                                            style: const TextStyle(
                                              color: AppTheme.textoSecundario,
                                              fontSize: 13,
                                            ),
                                          ),
                                          if (item.equivalentes.isNotEmpty) ...[
                                            const Divider(height: 20),
                                            const Text(
                                              'Equivalentes (toca para copiar):',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12,
                                                color: AppTheme.textoSecundario,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Wrap(
                                              spacing: 8,
                                              runSpacing: 6,
                                              children: item.equivalentes.map((
                                                eq,
                                              ) {
                                                return ActionChip(
                                                  backgroundColor:
                                                      AppTheme.fondoPrincipal,
                                                  side: const BorderSide(
                                                    color: AppTheme.bordeSutil,
                                                  ),
                                                  label: Text(
                                                    '${eq.marca}: ${eq.codigo}',
                                                  ),
                                                  onPressed: () =>
                                                      _copiarCodigo(
                                                        context,
                                                        eq.marca,
                                                        eq.codigo,
                                                      ),
                                                );
                                              }).toList(),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),

                  // PESTAÑA 2: FLUIDOS Y CAPACIDADES
                  ListView(
                    padding: const EdgeInsets.all(14),
                    children: [
                      _DatoCard(
                        icono: Icons.oil_barrel_outlined,
                        titulo: 'Aceite de Motor',
                        valor:
                            '${vehiculo.viscosidadAceite} · ${vehiculo.normaAceite}',
                        detalle:
                            'Con filtro: ${vehiculo.litrosConFiltro} L  |  Sin filtro: ${vehiculo.litrosSinFiltro} L',
                      ),
                      _DatoCard(
                        icono: Icons.thermostat_outlined,
                        titulo: 'Refrigerante',
                        valor: vehiculo.refrigerante,
                      ),
                      _DatoCard(
                        icono: Icons.settings_outlined,
                        titulo: 'Aceite de Caja / Transmisión',
                        valor: vehiculo.aceiteCaja,
                      ),
                      _DatoCard(
                        icono: Icons.tire_repair_outlined,
                        titulo: 'Aceite de Diferencial',
                        valor: vehiculo.aceiteDiferencial,
                      ),
                      _DatoCard(
                        icono: Icons.disc_full_outlined,
                        titulo: 'Líquido de Frenos',
                        valor: vehiculo.liquidoFrenos,
                      ),
                    ],
                  ),

                  // PESTAÑA 3: TORQUES Y NOTAS TÉCNICAS
                  ListView(
                    padding: const EdgeInsets.all(14),
                    children: [
                      _DatoCard(
                        icono: Icons.build_outlined,
                        titulo: 'Torque Tapón de Cárter',
                        valor: '${vehiculo.torqueCarterNm} Nm',
                      ),
                      _DatoCard(
                        icono: Icons.album_outlined,
                        titulo: 'Torque Tuercas / Pernos de Rueda',
                        valor: '${vehiculo.torqueRuedaNm} Nm',
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Notas Técnicas de Taller',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...vehiculo.notasTecnicas.map(
                        (nota) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(
                              Icons.warning_amber_rounded,
                              color: AppTheme.ambarTaller,
                            ),
                            title: Text(
                              nota,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPautaChip(String etiqueta, int? valorPauta) {
    final seleccionado = _pautaSeleccionada == valorPauta;
    return ChoiceChip(
      label: Text(etiqueta),
      selected: seleccionado,
      selectedColor: AppTheme.ambarTaller,
      backgroundColor: AppTheme.superficieTarjeta,
      labelStyle: TextStyle(
        color: seleccionado ? Colors.black : Colors.white,
        fontWeight: seleccionado ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      side: BorderSide(
        color: seleccionado ? AppTheme.ambarTaller : AppTheme.bordeSutil,
      ),
      onSelected: (_) {
        setState(() => _pautaSeleccionada = valorPauta);
      },
    );
  }
}

class _DatoCard extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String valor;
  final String? detalle;

  const _DatoCard({
    required this.icono,
    required this.titulo,
    required this.valor,
    this.detalle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icono, color: AppTheme.ambarTaller),
        title: Text(
          titulo,
          style: const TextStyle(color: AppTheme.textoSecundario, fontSize: 13),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              valor,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.white,
              ),
            ),
            if (detalle != null) ...[
              const SizedBox(height: 4),
              Text(
                detalle!,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textoSecundario,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
