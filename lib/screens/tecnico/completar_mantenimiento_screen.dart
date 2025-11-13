import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/data_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/mantenimiento_model.dart';
import '../../services/notification_service.dart';

class CompletarMantenimientoScreen extends StatefulWidget {
  final Mantenimiento mantenimiento;
  
  const CompletarMantenimientoScreen({Key? key, required this.mantenimiento}) : super(key: key);

  @override
  State<CompletarMantenimientoScreen> createState() => _CompletarMantenimientoScreenState();
}

class _CompletarMantenimientoScreenState extends State<CompletarMantenimientoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _duracionController = TextEditingController();
  final _costoController = TextEditingController();
  final _observacionesController = TextEditingController();
  final List<String> _repuestos = [];
  final _repuestoController = TextEditingController();
  
  DateTime? _proximoMantenimiento;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Completar Mantenimiento'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info del equipo
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.build_circle, color: Colors.blue.shade700, size: 28),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.mantenimiento.equipoNombre,
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Programado: ${DateFormat('dd/MM/yyyy HH:mm').format(widget.mantenimiento.fechaProgramada)}',
                                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.mantenimiento.descripcion,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Duración
              TextFormField(
                controller: _duracionController,
                decoration: const InputDecoration(
                  labelText: 'Duración (minutos)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.timer),
                  hintText: 'Ej: 60',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Requerido';
                  if (int.tryParse(value!) == null) return 'Debe ser un número';
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // Costo
              TextFormField(
                controller: _costoController,
                decoration: const InputDecoration(
                  labelText: 'Costo total (\$)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                  hintText: 'Ej: 1500.00',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value?.isEmpty ?? true) return null;
                  if (double.tryParse(value!) == null) return 'Debe ser un número';
                  return null;
                },
              ),
              
              const SizedBox(height: 24),
              
              // Repuestos utilizados
              Row(
                children: [
                  const Text(
                    'Repuestos Utilizados:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _mostrarAgregarRepuesto,
                    icon: const Icon(Icons.add),
                    label: const Text('Agregar'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              
              if (_repuestos.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Text('No se agregaron repuestos'),
                  ),
                )
              else
                ...List.generate(_repuestos.length, (index) {
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.build, color: Colors.blue),
                      title: Text(_repuestos[index]),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            _repuestos.removeAt(index);
                          });
                        },
                      ),
                    ),
                  );
                }),
              
              const SizedBox(height: 24),
              
              // Próximo mantenimiento
              const Text(
                'Próximo Mantenimiento (opcional):',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              
              InkWell(
                onTap: () async {
                  final fecha = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().add(const Duration(days: 90)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  
                  if (fecha != null) {
                    setState(() {
                      _proximoMantenimiento = fecha;
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Colors.blue),
                      const SizedBox(width: 12),
                      Text(
                        _proximoMantenimiento == null
                            ? 'Seleccionar fecha'
                            : DateFormat('dd/MM/yyyy').format(_proximoMantenimiento!),
                        style: TextStyle(
                          fontSize: 16,
                          color: _proximoMantenimiento == null ? Colors.grey : Colors.black,
                        ),
                      ),
                      const Spacer(),
                      if (_proximoMantenimiento != null)
                        IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              _proximoMantenimiento = null;
                            });
                          },
                        )
                      else
                        Icon(Icons.arrow_drop_down, color: Colors.grey.shade600),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Observaciones
              TextFormField(
                controller: _observacionesController,
                decoration: const InputDecoration(
                  labelText: 'Observaciones',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.notes),
                  hintText: 'Detalles adicionales del mantenimiento...',
                ),
                maxLines: 4,
              ),
              
              const SizedBox(height: 24),
              
              // Botón completar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _completarMantenimiento,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.check_circle),
                  label: Text(_isLoading ? 'Completando...' : 'Completar Mantenimiento'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarAgregarRepuesto() {
    _repuestoController.clear();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Agregar Repuesto'),
        content: TextField(
          controller: _repuestoController,
          decoration: const InputDecoration(
            labelText: 'Nombre del repuesto',
            border: OutlineInputBorder(),
            hintText: 'Ej: Filtro de aire',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_repuestoController.text.trim().isNotEmpty) {
                setState(() {
                  _repuestos.add(_repuestoController.text.trim());
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  Future<void> _completarMantenimiento() async {
    if (!_formKey.currentState!.validate()) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar'),
        content: const Text('¿Estás seguro de marcar este mantenimiento como completado?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Completar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    setState(() => _isLoading = true);

    try {
      final dataProvider = Provider.of<DataProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      final Map<String, dynamic> datos = {
        'estado': 'completado',
        'fechaRealizada': Timestamp.fromDate(DateTime.now()),
        'duracion': int.parse(_duracionController.text),
        'repuestos': _repuestos,
        'observaciones': _observacionesController.text.trim().isEmpty 
            ? null 
            : _observacionesController.text.trim(),
      };

      if (_costoController.text.trim().isNotEmpty) {
        datos['costo'] = double.parse(_costoController.text);
      }

      if (_proximoMantenimiento != null) {
        datos['proximoMantenimiento'] = Timestamp.fromDate(_proximoMantenimiento!);
      }

      await dataProvider.actualizarMantenimiento(widget.mantenimiento.id, datos);

      // Actualizar equipo
      final equipoData = <String, dynamic>{
        'ultimoMantenimiento': Timestamp.fromDate(DateTime.now()),
        'estado': 'activo',
      };

      if (_proximoMantenimiento != null) {
        equipoData['proximoMantenimiento'] = Timestamp.fromDate(_proximoMantenimiento!);
      }

      await dataProvider.actualizarEquipo(widget.mantenimiento.equipoId, equipoData);

      // ✅ NOTIFICAR a todos los admins
      final usuarios = await FirebaseFirestore.instance
          .collection('users')
          .where('rol', isEqualTo: 'admin')
          .get();

      for (var doc in usuarios.docs) {
        await NotificationService().notificarMantenimientoCompletado(
          userId: doc.id,
          equipoNombre: widget.mantenimiento.equipoNombre,
          tecnicoNombre: authProvider.usuario?.nombre ?? 'Técnico',
        );
      }

      if (!mounted) return;
      
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mantenimiento completado exitosamente'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al completar mantenimiento: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _duracionController.dispose();
    _costoController.dispose();
    _observacionesController.dispose();
    _repuestoController.dispose();
    super.dispose();
  }
}