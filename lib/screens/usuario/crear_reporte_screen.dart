import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../providers/data_provider.dart';
import '../../models/equipo_model.dart';
import '../../models/reporte_model.dart';
import '../../services/notification_service.dart';

class CrearReporteScreen extends StatefulWidget {
  final Equipo equipo;
  
  const CrearReporteScreen({Key? key, required this.equipo}) : super(key: key);

  @override
  State<CrearReporteScreen> createState() => _CrearReporteScreenState();
}

class _CrearReporteScreenState extends State<CrearReporteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _descripcionController = TextEditingController();
  
  String _prioridadSeleccionada = 'media';
  bool _isLoading = false;
  final List<String> _fotosUrls = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportar Falla'),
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
                      const Text(
                        'Equipo:',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.equipo.nombre,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.equipo.marca} - ${widget.equipo.modelo}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Ubicación: ${widget.equipo.ubicacion}',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Título
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título del reporte',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                  hintText: 'Ej: Equipo no enciende',
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Requerido' : null,
              ),
              
              const SizedBox(height: 16),
              
              // Descripción
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción del problema',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                  hintText: 'Describe detalladamente el problema...',
                ),
                maxLines: 5,
                validator: (value) => value?.isEmpty ?? true ? 'Requerido' : null,
              ),
              
              const SizedBox(height: 24),
              
              // Prioridad
              const Text(
                'Prioridad:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              
              _buildPrioridadCard(
                titulo: 'Baja',
                descripcion: 'El equipo funciona, problema menor',
                color: Colors.green,
                valor: 'baja',
                icono: Icons.info_outline,
              ),
              const SizedBox(height: 8),
              
              _buildPrioridadCard(
                titulo: 'Media',
                descripcion: 'El equipo tiene problemas pero funciona',
                color: Colors.orange,
                valor: 'media',
                icono: Icons.warning_amber_outlined,
              ),
              const SizedBox(height: 8),
              
              _buildPrioridadCard(
                titulo: 'Alta',
                descripcion: 'El equipo no funciona correctamente',
                color: Colors.red,
                valor: 'alta',
                icono: Icons.error_outline,
              ),
              const SizedBox(height: 8),
              
              _buildPrioridadCard(
                titulo: 'Crítica',
                descripcion: 'El equipo está completamente fuera de servicio',
                color: Colors.purple,
                valor: 'critica',
                icono: Icons.report_problem_outlined,
              ),
              
              const SizedBox(height: 24),
              
              // Botón enviar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _enviarReporte,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  label: Text(_isLoading ? 'Enviando...' : 'Enviar Reporte'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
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

  Widget _buildPrioridadCard({
    required String titulo,
    required String descripcion,
    required Color color,
    required String valor,
    required IconData icono,
  }) {
    final isSelected = _prioridadSeleccionada == valor;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _prioridadSeleccionada = valor;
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
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icono, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? color : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    descripcion,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: color, size: 28),
          ],
        ),
      ),
    );
  }

  Future<void> _enviarReporte() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final dataProvider = Provider.of<DataProvider>(context, listen: false);

      final nuevoReporte = ReporteFalla(
        id: '',
        equipoId: widget.equipo.id,
        equipoNombre: widget.equipo.nombre,
        titulo: _tituloController.text.trim(),
        descripcion: _descripcionController.text.trim(),
        prioridad: _prioridadSeleccionada,
        estado: 'pendiente',
        fotosUrls: _fotosUrls,
        reportadoPor: authProvider.usuario!.uid,
        reportadoPorNombre: authProvider.usuario!.nombre,
        fechaReporte: DateTime.now(),
      );

      final reporteId = await dataProvider.crearReporte(nuevoReporte);

      // ✅ NOTIFICAR A TODOS LOS ADMINS (SIN IMPORTAR LA PRIORIDAD)
      final usuarios = await FirebaseFirestore.instance
          .collection('users')
          .where('rol', isEqualTo: 'admin')
          .get();

      for (var doc in usuarios.docs) {
        await NotificationService().notificarNuevoReporte(
          adminId: doc.id,
          equipoNombre: widget.equipo.nombre,
          reporteId: reporteId,
          prioridad: _prioridadSeleccionada,
        );
      }

      if (!mounted) return;
      
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reporte enviado exitosamente'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al enviar reporte: $e'),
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
    _tituloController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }
}