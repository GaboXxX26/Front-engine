import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:airo_argus/models/empresa.dart';
import 'package:airo_argus/services/empresa_service.dart';

class EmpresasScreen extends StatefulWidget {
  const EmpresasScreen({super.key});

  @override
  State<EmpresasScreen> createState() => _EmpresasScreenState();
}

class _EmpresasScreenState extends State<EmpresasScreen> {
  final EmpresaService _empresaService = EmpresaService();
  List<Empresa> _empresas = [];
  List<Empresa> _filteredEmpresas = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  // Statistics
  int _totalEmpresas = 0;
  int _activeEmpresas = 0;
  int _newEmpresasMonth = 0;

  @override
  void initState() {
    super.initState();
    _loadEmpresas();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadEmpresas() async {
    setState(() => _isLoading = true);
    try {
      _empresas = await _empresaService.getEmpresas();
      _filteredEmpresas = List.from(_empresas);

      // Calculate Statistics
      _totalEmpresas = _empresas.length;
      _activeEmpresas = _empresas
          .where((e) => e.complianceStatus == 'ACTIVO')
          .length;

      final now = DateTime.now();
      _newEmpresasMonth = _empresas.where((e) {
        if (e.createdAt == null) return false;
        try {
          final createdDate = DateTime.parse(e.createdAt!);
          return createdDate.month == now.month && createdDate.year == now.year;
        } catch (_) {
          return false;
        }
      }).length;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _filterEmpresas(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredEmpresas = List.from(_empresas);
      } else {
        _filteredEmpresas = _empresas.where((empresa) {
          final searchLower = query.toLowerCase();
          return empresa.razonSocial.toLowerCase().contains(searchLower) ||
              empresa.ruc.contains(searchLower) ||
              empresa.correo.toLowerCase().contains(searchLower);
        }).toList();
      }
    });
  }

  void _showEmpresaDialog({Empresa? empresa}) {
    final formKey = GlobalKey<FormState>();
    String razonSocial = empresa?.razonSocial ?? '';
    String ruc = empresa?.ruc ?? '';
    String direccion = empresa?.direccion ?? '';
    String telefono = empresa?.telefono ?? '';
    String correo = empresa?.correo ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(empresa == null ? 'Nueva Empresa' : 'Editar Empresa'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: razonSocial,
                  decoration: const InputDecoration(labelText: 'Razón Social'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Ingrese razón social' : null,
                  onSaved: (v) => razonSocial = v!,
                ),
                TextFormField(
                  initialValue: ruc,
                  decoration: const InputDecoration(labelText: 'RUC'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Ingrese RUC' : null,
                  onSaved: (v) => ruc = v!,
                ),
                TextFormField(
                  initialValue: direccion,
                  decoration: const InputDecoration(labelText: 'Dirección'),
                  onSaved: (v) => direccion = v ?? '',
                ),
                TextFormField(
                  initialValue: telefono,
                  decoration: const InputDecoration(labelText: 'Teléfono'),
                  onSaved: (v) => telefono = v ?? '',
                ),
                TextFormField(
                  initialValue: correo,
                  decoration: const InputDecoration(labelText: 'Correo'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Ingrese correo' : null,
                  onSaved: (v) => correo = v!,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                formKey.currentState!.save();
                final newEmpresa = Empresa(
                  id: empresa?.id ?? '', // ID handled by backend if empty
                  razonSocial: razonSocial,
                  ruc: ruc,
                  direccion: direccion,
                  telefono: telefono,
                  correo: correo,
                );

                try {
                  if (empresa == null) {
                    await _empresaService.createEmpresa(newEmpresa);
                  } else {
                    await _empresaService.updateEmpresa(newEmpresa);
                  }
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  _loadEmpresas();
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: const Text(
          '¿Está seguro de eliminar esta empresa? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              try {
                await _empresaService.deleteEmpresa(id);
                if (!context.mounted) return;
                Navigator.pop(context);
                _loadEmpresas();
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Gestión de Empresas',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Overview of registered organizations and compliance status.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _showEmpresaDialog(),
                  icon: const Icon(Icons.add_business),
                  label: const Text('Registrar Empresa'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Stats Cards
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'Total Empresas',
                    value: '$_totalEmpresas',
                    change:
                        '+3', // You might want to calculate this too or leave as mock
                    icon: Icons.business,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    title: 'Empresas Activas',
                    value: '$_activeEmpresas',
                    subtext:
                        '${_totalEmpresas > 0 ? ((_activeEmpresas / _totalEmpresas) * 100).toStringAsFixed(1) : 0}% del total',
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    title: 'Nuevas este mes',
                    value: '$_newEmpresasMonth',
                    change:
                        '+150%', // Logic for this would need previous month data
                    icon: Icons.verified,
                    color: Colors.indigoAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Search and Filters
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E2C),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Buscar por nombre, RUC o email...',
                        hintStyle: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: Colors.white.withValues(alpha: 0.4),
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      onChanged: _filterEmpresas,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.filter_list, size: 18),
                  label: const Text('Estado'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white.withValues(alpha: 0.7),
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.sort, size: 18),
                  label: const Text('Ordenar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white.withValues(alpha: 0.7),
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Table
            Container(
              height: 600,
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2C),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 300,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : Theme(
                      data: Theme.of(context).copyWith(
                        dividerColor: Colors.white.withValues(alpha: 0.1),
                        iconTheme: const IconThemeData(color: Colors.white),
                        textTheme: const TextTheme(
                          bodySmall: TextStyle(color: Colors.white),
                        ),
                      ),
                      child: DataTable2(
                        columnSpacing: 12,
                        horizontalMargin: 24,
                        minWidth: 1000,
                        headingRowHeight: 48,
                        dataRowHeight: 72,
                        headingRowColor: WidgetStateProperty.all(
                          Colors.transparent,
                        ),
                        headingTextStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white.withValues(alpha: 0.5),
                          letterSpacing: 0.5,
                        ),
                        columns: const [
                          DataColumn2(
                            label: Text('LOGO & NOMBRE'),
                            size: ColumnSize.L,
                          ),
                          DataColumn2(label: Text('PLAN'), size: ColumnSize.S),
                          DataColumn2(
                            label: Text('ESTADO'),
                            size: ColumnSize.L,
                          ),
                          DataColumn2(
                            label: Text('ACCIONES'),
                            size: ColumnSize.S,
                            numeric: true,
                          ),
                        ],
                        rows: List<DataRow>.generate(_filteredEmpresas.length, (
                          index,
                        ) {
                          final empresa = _filteredEmpresas[index];
                          return DataRow(
                            cells: [
                              DataCell(
                                Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(
                                          alpha: 0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        empresa.razonSocial
                                            .substring(0, 2)
                                            .toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          empresa.razonSocial,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          'RUC: ${empresa.ruc}',
                                          style: TextStyle(
                                            color: Colors.white.withValues(
                                              alpha: 0.5,
                                            ),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2D2D3F),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.1,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    empresa.plan,
                                    style: TextStyle(
                                      color: Colors.blue[300],
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),

                              DataCell(
                                Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(
                                          empresa.complianceStatus,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      empresa.complianceStatus,
                                      style: TextStyle(
                                        color: _getStatusColor(
                                          empresa.complianceStatus,
                                        ),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              DataCell(
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: PopupMenuButton<String>(
                                    icon: Icon(
                                      Icons.more_horiz,
                                      color: Colors.white.withValues(
                                        alpha: 0.5,
                                      ),
                                    ),
                                    color: const Color(0xFF2D2D3F),
                                    onSelected: (value) {
                                      if (value == 'edit') {
                                        _showEmpresaDialog(empresa: empresa);
                                      } else if (value == 'delete') {
                                        _confirmDelete(empresa.id);
                                      }
                                    },
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(
                                        value: 'edit',
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.edit,
                                              color: Colors.blueAccent,
                                              size: 18,
                                            ),
                                            SizedBox(width: 8),
                                            Text(
                                              'Editar',
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.delete,
                                              color: Colors.redAccent,
                                              size: 18,
                                            ),
                                            SizedBox(width: 8),
                                            Text(
                                              'Eliminar',
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
            ),
            // Pagination Footer (Mock)
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Mostrando 1 a 5 de 42 resultados',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 13,
                  ),
                ),
                Row(
                  children: [
                    _buildPageButton('<'),
                    _buildPageButton('1', isActive: true),
                    _buildPageButton('2'),
                    _buildPageButton('3'),
                    _buildPageButton('...'),
                    _buildPageButton('8'),
                    _buildPageButton('>'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    String? change,
    String? subtext,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2C),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (change != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      margin: const EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        change,
                        style: const TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  if (subtext != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Text(
                        subtext,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPageButton(String text, {bool isActive = false}) {
    return Container(
      width: 32,
      height: 32,
      margin: const EdgeInsets.only(left: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF3B82F6) : const Color(0xFF1E1E2C),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isActive
              ? const Color(0xFF3B82F6)
              : Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.7),
          fontSize: 13,
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'TRIAL':
        return Colors.cyanAccent;
      case 'ACTIVO':
        return Colors.greenAccent;
      case 'VENCIDO':
        return Colors.orangeAccent;
      case 'SUSPENDIDO':
        return Colors.amber;
      case 'CANCELADO':
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }
}
