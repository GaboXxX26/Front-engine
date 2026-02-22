import 'package:flutter/material.dart';
import 'package:airo_argus/models/plan.dart';
import 'package:airo_argus/services/plan_service.dart';

class PlanesScreen extends StatefulWidget {
  const PlanesScreen({super.key});

  @override
  State<PlanesScreen> createState() => _PlanesScreenState();
}

class _PlanesScreenState extends State<PlanesScreen> {
  final PlanService _planService = PlanService();
  late Future<List<Plan>> _planesFuture;

  @override
  void initState() {
    super.initState();
    _planesFuture = _planService.getPlanes();
  }

  Future<void> _refreshPlanes() async {
    setState(() {
      _planesFuture = _planService.getPlanes();
    });
  }

  void _showPlanDialog({Plan? plan}) {
    final formKey = GlobalKey<FormState>();
    String nombre = plan?.nombre ?? '';
    double precio = plan?.precioMensual ?? 0.0;
    int maxUsuarios = plan?.maxUsuarios ?? 0;
    int maxRat = plan?.maxRat ?? 0;
    // For simplicity, we are handling features as a map editor
    Map<String, dynamic> currentFeatures = plan?.features != null
        ? Map.from(plan!.features)
        : {};

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E2C),
              title: Text(
                plan == null ? 'Crear Nuevo Plan' : 'Editar Plan',
                style: const TextStyle(color: Colors.white),
              ),
              content: SizedBox(
                width: 600,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          initialValue: nombre,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            labelText: 'Nombre del Plan',
                            labelStyle: TextStyle(color: Colors.white70),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.white30),
                            ),
                          ),
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Requerido' : null,
                          onSaved: (v) => nombre = v!,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: precio.toString(),
                          style: const TextStyle(color: Colors.white),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Precio Mensual',
                            labelStyle: TextStyle(color: Colors.white70),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.white30),
                            ),
                          ),
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Requerido' : null,
                          onSaved: (v) => precio = double.tryParse(v!) ?? 0.0,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: maxUsuarios.toString(),
                          style: const TextStyle(color: Colors.white),
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Máximo Usuarios',
                            labelStyle: TextStyle(color: Colors.white70),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.white30),
                            ),
                          ),
                          onSaved: (v) =>
                              maxUsuarios = int.tryParse(v ?? '0') ?? 0,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: maxRat.toString(),
                          style: const TextStyle(color: Colors.white),
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Máximo RAT',
                            labelStyle: TextStyle(color: Colors.white70),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.white30),
                            ),
                          ),
                          onSaved: (v) => maxRat = int.tryParse(v ?? '0') ?? 0,
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Características (Features)',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.add_circle,
                                color: Colors.blueAccent,
                              ),
                              onPressed: () {
                                setStateDialog(() {
                                  currentFeatures['Nueva Característica'] =
                                      'Descripción';
                                });
                              },
                            ),
                          ],
                        ),
                        ...currentFeatures.entries.map((entry) {
                          return Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  initialValue: entry.key,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: const InputDecoration(
                                    labelText: 'Clave',
                                    labelStyle: TextStyle(
                                      color: Colors.white30,
                                      fontSize: 12,
                                    ),
                                  ),
                                  onChanged: (newKey) {
                                    // Complex to handle key change in map directly
                                    // Implementation omitted for brevity in MVP
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  initialValue: entry.value.toString(),
                                  style: const TextStyle(color: Colors.white),
                                  decoration: const InputDecoration(
                                    labelText: 'Valor',
                                    labelStyle: TextStyle(
                                      color: Colors.white30,
                                      fontSize: 12,
                                    ),
                                  ),
                                  onChanged: (newValue) {
                                    currentFeatures[entry.key] = newValue;
                                  },
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.remove_circle,
                                  color: Colors.redAccent,
                                  size: 20,
                                ),
                                onPressed: () {
                                  setStateDialog(() {
                                    currentFeatures.remove(entry.key);
                                  });
                                },
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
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
                      final newPlan = Plan(
                        id: plan?.id ?? '', // Correctly passing ID
                        nombre: nombre,
                        precioMensual: precio,
                        maxUsuarios: maxUsuarios,
                        maxRat: maxRat,
                        features: currentFeatures,
                      );

                      try {
                        if (plan == null) {
                          await _planService.createPlan(newPlan);
                        } else {
                          await _planService.updatePlan(newPlan);
                        }
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        _refreshPlanes();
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
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 800;
          return SingleChildScrollView(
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
                          'Gestión de Planes',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Manage subscription tiers, pricing, and feature access.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showPlanDialog(),
                      icon: const Icon(Icons.add),
                      label: const Text('Crear Nuevo Plan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6), // Blue color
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
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Buscar características o planes...',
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
                              vertical: 12, // Vertically center text
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.filter_list, size: 18),
                      label: const Text('Filtros'),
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
                      icon: const Icon(Icons.history, size: 18),
                      label: const Text('Historial'),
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
                const SizedBox(height: 32),

                // Plan Cards Area
                FutureBuilder<List<Plan>>(
                  future: _planesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Error: ${snapshot.error}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      );
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Text(
                          'No hay planes disponibles',
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    }

                    final planes = snapshot.data!;
                    return Flex(
                      direction: isWide ? Axis.horizontal : Axis.vertical,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: planes.map((plan) {
                        return Expanded(
                          flex: isWide ? 1 : 0,
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: isWide ? 24.0 : 0,
                              bottom: isWide ? 0 : 24.0,
                            ),
                            child: _buildPlanCard(
                              plan: plan,
                              title: plan.nombre,
                              description: 'Plan ${plan.nombre}',
                              price: '\$${plan.precioMensual}',
                              period: '/ mes',
                              icon: Icons.rocket_launch,
                              isPopular:
                                  false, // Could be dynamic if API provides this
                              features: plan.features.entries.map((e) {
                                return '${e.key}: ${e.value}';
                              }).toList(),
                              maxUsuarios: plan.maxUsuarios,
                              maxRat: plan.maxRat,
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 32),

                // Stats Cards
                Flex(
                  direction: isWide ? Axis.horizontal : Axis.vertical,
                  children: [
                    Expanded(
                      flex: isWide ? 1 : 0,
                      child: _buildStatCard(
                        title: 'Total Suscripciones',
                        value: '1,248',
                        change: '+12%',
                        isPositive: true,
                      ),
                    ),
                    SizedBox(width: isWide ? 24 : 0, height: isWide ? 0 : 16),
                    Expanded(
                      flex: isWide ? 1 : 0,
                      child: _buildStatCard(
                        title: 'Ingresos Mensuales (MRR)',
                        value: '\$34.2k',
                        change: '+5.4%',
                        isPositive: true,
                      ),
                    ),
                    SizedBox(width: isWide ? 24 : 0, height: isWide ? 0 : 16),
                    Expanded(
                      flex: isWide ? 1 : 0,
                      child: _buildStatCard(
                        title: 'Conversión a Pago',
                        value: '4.8%',
                        change: 'Avg',
                        isPositive: false, // Neutral/Avg color
                        isNeutral: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlanCard({
    required Plan plan,
    required String title,
    required String description,
    required String price,
    required String period,
    required IconData icon,
    required bool isPopular,
    required List<String> features,
    required int maxUsuarios,
    required int maxRat,
  }) {
    // Add logic to display extra details if needed, for instance maxUsuarios/maxRat
    // For now, we append them to features list to show them
    final allFeatures = [
      ...features,
      'Max Usuarios: $maxUsuarios',
      'Max RAT: $maxRat',
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPopular
              ? const Color(0xFF3B82F6).withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: const Color(0xFF3B82F6), size: 24),
              ),
              if (isPopular)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Most Popular',
                    style: TextStyle(
                      color: Color(0xFF3B82F6),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 24),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: price,
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                TextSpan(
                  text: ' $period',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Divider(color: Colors.white.withValues(alpha: 0.1)),
          const SizedBox(height: 24),
          ...allFeatures.map((text) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: Color(0xFF3B82F6),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    text,
                    style: const TextStyle(fontSize: 14, color: Colors.white),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showPlanDialog(plan: plan),
              icon: const Icon(Icons.edit, size: 18),
              label: const Text('Editar Plan'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                backgroundColor: const Color(0xFF2D2D3F),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String change,
    bool isPositive = true,
    bool isNeutral = false,
  }) {
    Color changeColor;
    if (isNeutral) {
      changeColor = Colors.white.withValues(alpha: 0.6);
    } else {
      changeColor = isPositive ? Colors.greenAccent : Colors.redAccent;
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(bottom: 6.0),
                child: Text(
                  change,
                  style: TextStyle(
                    fontSize: 14,
                    color: changeColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
