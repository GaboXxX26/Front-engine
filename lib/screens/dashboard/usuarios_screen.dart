import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:airo_argus/models/usuario.dart';
import 'package:airo_argus/services/usuario_service.dart';

class UsuariosScreen extends StatefulWidget {
  const UsuariosScreen({super.key});

  @override
  State<UsuariosScreen> createState() => _UsuariosScreenState();
}

class _UsuariosScreenState extends State<UsuariosScreen> {
  final UsuarioService _usuarioService = UsuarioService();
  List<Usuario> _usuarios = [];
  List<Usuario> _filteredUsuarios = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUsuarios();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsuarios() async {
    setState(() => _isLoading = true);
    try {
      _usuarios = await _usuarioService.getUsuarios();
      _filteredUsuarios = List.from(_usuarios);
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

  void _filterUsuarios(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredUsuarios = List.from(_usuarios);
      } else {
        _filteredUsuarios = _usuarios.where((usuario) {
          final searchLower = query.toLowerCase();
          return usuario.nombre.toLowerCase().contains(searchLower) ||
              usuario.apellido.toLowerCase().contains(searchLower) ||
              usuario.correo.toLowerCase().contains(searchLower);
        }).toList();
      }
    });
  }

  void _showUsuarioDialog({Usuario? usuario}) {
    final formKey = GlobalKey<FormState>();
    String nombre = usuario?.nombre ?? '';
    String apellido = usuario?.apellido ?? '';
    String correo = usuario?.correo ?? '';
    String rol = usuario?.rol ?? 'ROLE_USER';
    bool activo = usuario?.activo ?? true;
    String? empresaId = usuario?.empresaId;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(usuario == null ? 'Nuevo Usuario' : 'Editar Usuario'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: nombre,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Ingrese nombre' : null,
                  onSaved: (v) => nombre = v!,
                ),
                TextFormField(
                  initialValue: apellido,
                  decoration: const InputDecoration(labelText: 'Apellido'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Ingrese apellido' : null,
                  onSaved: (v) => apellido = v!,
                ),
                TextFormField(
                  initialValue: correo,
                  decoration: const InputDecoration(labelText: 'Correo'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Ingrese correo' : null,
                  onSaved: (v) => correo = v!,
                ),
                DropdownButtonFormField<String>(
                  value: rol,
                  decoration: const InputDecoration(labelText: 'Rol'),
                  items:
                      [
                            'ROLE_USER',
                            'ROLE_ADMIN',
                            'ROLE_SUPER_ADMIN',
                            'ROLE_AUDITOR',
                          ]
                          .map(
                            (r) => DropdownMenuItem(value: r, child: Text(r)),
                          )
                          .toList(),
                  onChanged: (v) => rol = v!,
                ),
                SwitchListTile(
                  title: const Text('Activo'),
                  value: activo,
                  onChanged: (v) {
                    // In a real app we'd need setState inside the dialog or use a StatefulWidget for the dialog
                    activo = v;
                  },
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
                final newUsuario = Usuario(
                  id: usuario?.id ?? '',
                  nombre: nombre,
                  apellido: apellido,
                  correo: correo,
                  rol: rol,
                  activo: activo,
                  empresaId: empresaId,
                );

                try {
                  if (usuario == null) {
                    await _usuarioService.createUsuario(newUsuario);
                  } else {
                    await _usuarioService.updateUsuario(newUsuario);
                  }
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  _loadUsuarios();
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
          '¿Está seguro de eliminar este usuario? Esta acción no se puede deshacer.',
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
                await _usuarioService.deleteUsuario(id);
                if (!context.mounted) return;
                Navigator.pop(context);
                _loadUsuarios();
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
      body: Stack(
        children: [
          // Main Content
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Area
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Gestión de Usuarios',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Row(
                          children: [
                            // Search Box
                            Container(
                              width: 300,
                              margin: const EdgeInsets.only(right: 16),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: TextField(
                                controller: _searchController,
                                style: const TextStyle(color: Colors.white),
                                decoration: const InputDecoration(
                                  hintText: 'Buscar usuario...',
                                  hintStyle: TextStyle(color: Colors.white54),
                                  prefixIcon: Icon(
                                    Icons.search,
                                    color: Colors.white54,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                                onChanged: _filterUsuarios,
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: () => _showUsuarioDialog(),
                              icon: const Icon(Icons.add),
                              label: const Text('Nuevo Usuario'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueAccent,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Grid Container
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E2C).withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: _isLoading
                              ? const Center(child: CircularProgressIndicator())
                              : Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: DataTable2(
                                    columnSpacing: 12,
                                    horizontalMargin: 12,
                                    minWidth: 900,
                                    headingRowColor: WidgetStateProperty.all(
                                      Colors.white.withValues(alpha: 0.05),
                                    ),
                                    dataRowColor: WidgetStateProperty.all(
                                      Colors.transparent,
                                    ),
                                    headingTextStyle: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white70,
                                    ),
                                    dataTextStyle: const TextStyle(
                                      color: Colors.white,
                                    ),
                                    columns: const [
                                      DataColumn2(
                                        label: Text('Nombre'),
                                        size: ColumnSize.M,
                                      ),
                                      DataColumn2(
                                        label: Text('Apellido'),
                                        size: ColumnSize.M,
                                      ),
                                      DataColumn2(
                                        label: Text('Correo'),
                                        size: ColumnSize.L,
                                      ),
                                      DataColumn2(
                                        label: Text('Rol'),
                                        size: ColumnSize.M,
                                      ),
                                      DataColumn2(
                                        label: Text('Empresa'),
                                        size: ColumnSize.M,
                                      ),
                                      DataColumn2(
                                        label: Text('Activo'),
                                        size: ColumnSize.S,
                                      ),
                                      DataColumn2(
                                        label: Text('Acciones'),
                                        size: ColumnSize.S,
                                      ),
                                    ],
                                    rows: List<DataRow>.generate(
                                      _filteredUsuarios.length,
                                      (index) => DataRow(
                                        cells: [
                                          DataCell(
                                            Text(
                                              _filteredUsuarios[index].nombre,
                                            ),
                                          ),
                                          DataCell(
                                            Text(
                                              _filteredUsuarios[index].apellido,
                                            ),
                                          ),
                                          DataCell(
                                            Text(
                                              _filteredUsuarios[index].correo,
                                            ),
                                          ),
                                          DataCell(
                                            Text(_filteredUsuarios[index].rol),
                                          ),
                                          DataCell(
                                            Text(
                                              _filteredUsuarios[index]
                                                      .empresaNombre ??
                                                  'N/A',
                                            ),
                                          ),
                                          DataCell(
                                            Text(
                                              _filteredUsuarios[index].activo
                                                  ? 'Sí'
                                                  : 'No',
                                            ),
                                          ),
                                          DataCell(
                                            Row(
                                              children: [
                                                IconButton(
                                                  icon: const Icon(
                                                    Icons.edit,
                                                    color: Colors.blue,
                                                    size: 20,
                                                  ),
                                                  onPressed: () {
                                                    _showUsuarioDialog(
                                                      usuario:
                                                          _filteredUsuarios[index],
                                                    );
                                                  },
                                                ),
                                                IconButton(
                                                  icon: const Icon(
                                                    Icons.delete,
                                                    color: Colors.red,
                                                    size: 20,
                                                  ),
                                                  onPressed: () {
                                                    _confirmDelete(
                                                      _filteredUsuarios[index]
                                                          .id,
                                                    );
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
