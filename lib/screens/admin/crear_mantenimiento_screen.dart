import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/data_provider.dart';
import '../../models/equipo_model.dart';
import '../../models/usuario_model.dart';
import '../../models/mantenimiento_model.dart';
import '../../services/notification_service.dart';

class CrearMantenimientoScreen extends StatefulWidget {
  const CrearMantenimientoScreen({Key? key}) : super(key: key);

  @override
  State<CrearMantenimientoScreen> createState() => _CrearMantenimientoScreenState();
}

class _CrearMantenimientoScreenState extends State<CrearMantenimientoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descripcionController = TextEditingController();
  
  String _tipoSeleccionado = 'preventivo';
  String? _equipoSeleccionadoId;
  String? _tecnicoSeleccionadoId;
  DateTime _fechaProgramada = DateTime.now().add(const Duration(days: 7));
  bool _isLoading = false;
  
  List<Equipo> _equipos = [];
  List<Usuario> _tecnicos = [];

  @override
  Widget build(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Programar Mantenimiento'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tipo de mantenimiento
              const Text(
                'Tipo de Mantenimiento:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(
                    child: _buildTipoCard(
                      titulo: 'Preventivo',
                      descripcion: 'Mantenimiento programado',
                      color: Colors.blue,
                      valor: 'preventivo',
                      icono: Icons.calendar_today,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTipoCard(
                      titulo: 'Correctivo',
                      descripcion: 'Reparación de falla',
                      color: Colors.orange,
                      valor: 'correctivo',
                      icono: Icons.build,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Seleccionar equipo
              const Text(
                'Seleccionar Equipo:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              
              StreamBuilder<List<Equipo>>(
                stream: dataProvider.obtenerEquipos(),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    _equipos = snapshot.data!;
                  }
                  
                  final equipos = _equipos;
                  
                  if (equipos.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Text('No hay equipos disponibles'),
                    );
                  }
                  
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        hint: const Text('Selecciona un equipo'),
                        value: _equipoSeleccionadoId,
                        items: equipos.map((equipo) {
                          return DropdownMenuItem<String>(
                            value: equipo.id,
                            child: Text('${equipo.nombre} - ${equipo.ubicacion}'),
                          );
                        }).toList(),
                        onChanged: (String? value) {
                          setState(() {
                            _equipoSeleccionadoId = value;
                          });
                        },
                      ),
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 24),
              
              // Seleccionar técnico
              const Text(
                'Asignar a Técnico:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              
              StreamBuilder<List<Usuario>>(
                stream: dataProvider.obtenerUsuarios(),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    _tecnicos = snapshot.data!.where((u) => u.rol == 'tecnico' || u.rol == 'admin').toList();
                  }
                  
                  final tecnicos = _tecnicos;
                  
                  if (tecnicos.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Text('No hay técnicos disponibles'),
                    );
                  }
                  
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        hint: const Text('Selecciona un técnico'),
                        value: _tecnicoSeleccionadoId,
                        items: tecnicos.map((tecnico) {
                          return DropdownMenuItem<String>(
                            value: tecnico.uid,
                            child: Row(
                              children: [
                                Icon(
                                  tecnico.rol == 'admin' ? Icons.admin_panel_settings : Icons.engineering,
                                  size: 20,
                                  color: tecnico.rol == 'admin' ? Colors.red : Colors.blue,
                                ),
                                const SizedBox(width: 8),
                                Text('${tecnico.nombre} (${tecnico.rol})'),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (String? value) {
                          setState(() {
                            _tecnicoSeleccionadoId = value;
                          });
                        },
                      ),
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 24),
              
              // Fecha programada
              const Text(
                'Fecha Programada:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              
              InkWell(
                onTap: () async {
                  final fecha = await showDatePicker(
                    context: context,
                    initialDate: _fechaProgramada,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  
                  if (fecha != null) {
                    final hora = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(_fechaProgramada),
                    );
                    
                    if (hora != null) {
                      setState(() {
                        _fechaProgramada = DateTime(
                          fecha.year,
                          fecha.month,
                          fecha.day,
                          hora.hour,
                          hora.minute,
                        );
                      });
                    }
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
                        DateFormat('dd/MM/yyyy HH:mm').format(_fechaProgramada),
                        style: const TextStyle(fontSize: 16),
                      ),
                      const Spacer(),
                      Icon(Icons.arrow_drop_down, color: Colors.grey.shade600),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Descripción
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción del mantenimiento',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                  hintText: 'Ej: Revisión general del equipo...',
                ),
                maxLines: 4,
                validator: (value) => value?.isEmpty ?? true ? 'Requerido' : null,
              ),
              
              const SizedBox(height: 24),
              
              // Botón crear
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _crearMantenimiento,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: Text(_isLoading ? 'Programando...' : 'Programar Mantenimiento'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTipoCard({
    required String titulo,
    required String descripcion,
    required Color color,
    required String valor,
    required IconData icono,
  }) {
    final isSelected = _tipoSeleccionado == valor;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _tipoSeleccionado = valor;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icono, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              titulo,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isSelected ? color : Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              descripcion,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _crearMantenimiento() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_equipoSeleccionadoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un equipo'), backgroundColor: Colors.orange),
      );
      return;
    }
    
    if (_tecnicoSeleccionadoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un técnico'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final dataProvider = Provider.of<DataProvider>(context, listen: false);

      final equipoSeleccionado = _equipos.firstWhere((e) => e.id == _equipoSeleccionadoId);
      final tecnicoSeleccionado = _tecnicos.firstWhere((t) => t.uid == _tecnicoSeleccionadoId);

      final nuevoMantenimiento = Mantenimiento(
        id: '',
        equipoId: equipoSeleccionado.id,
        equipoNombre: equipoSeleccionado.nombre,
        tipo: _tipoSeleccionado,
        descripcion: _descripcionController.text.trim(),
        tecnicoId: tecnicoSeleccionado.uid,
        tecnicoNombre: tecnicoSeleccionado.nombre,
        fechaProgramada: _fechaProgramada,
        repuestos: [],
        fotosUrls: [],
        estado: 'programado',
      );

      await dataProvider.crearMantenimiento(nuevoMantenimiento);

      // ✅ NOTIFICAR al técnico asignado
      await NotificationService().notificarMantenimientoProgramado(
        tecnicoId: tecnicoSeleccionado.uid,
        equipoNombre: equipoSeleccionado.nombre,
        fechaProgramada: _fechaProgramada,
      );

      if (!mounted) return;
      
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mantenimiento programado exitosamente'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al programar mantenimiento: $e'),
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
    _descripcionController.dispose();
    super.dispose();
  }
}