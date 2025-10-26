import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/data_provider.dart';
import '../../models/usuario_model.dart';

class GestionarUsuariosScreen extends StatelessWidget {
  const GestionarUsuariosScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestionar Usuarios'),
      ),
      body: StreamBuilder<List<Usuario>>(
        stream: dataProvider.obtenerUsuarios(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final usuarios = snapshot.data ?? [];

          if (usuarios.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('No hay usuarios registrados', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
                  const SizedBox(height: 8),
                  Text('Toca el botón + para agregar uno', style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: usuarios.length,
            itemBuilder: (context, index) {
              final usuario = usuarios[index];
              return _buildUsuarioCard(context, usuario);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CrearUsuarioScreen()),
          );
        },
        icon: const Icon(Icons.person_add),
        label: const Text('Nuevo Usuario'),
      ),
    );
  }

  Widget _buildUsuarioCard(BuildContext context, Usuario usuario) {
    Color rolColor;
    IconData rolIcon;
    
    switch (usuario.rol) {
      case 'admin':
        rolColor = Colors.red;
        rolIcon = Icons.admin_panel_settings;
        break;
      case 'tecnico':
        rolColor = Colors.blue;
        rolIcon = Icons.engineering;
        break;
      case 'usuario':
        rolColor = Colors.green;
        rolIcon = Icons.person;
        break;
      default:
        rolColor = Colors.grey;
        rolIcon = Icons.person;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: rolColor.withOpacity(0.2),
          child: Icon(rolIcon, color: rolColor),
        ),
        title: Text(
          usuario.nombre,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(usuario.email, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: rolColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: rolColor),
              ),
              child: Text(
                usuario.rol.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: rolColor,
                ),
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'editar',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 20),
                  SizedBox(width: 8),
                  Text('Editar Rol'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'eliminar',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 20, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Eliminar', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'editar') {
              _mostrarDialogoEditarRol(context, usuario);
            } else if (value == 'eliminar') {
              _confirmarEliminar(context, usuario);
            }
          },
        ),
        onTap: () => _mostrarDetalleUsuario(context, usuario),
      ),
    );
  }

  void _mostrarDetalleUsuario(BuildContext context, Usuario usuario) {
    Color rolColor;
    IconData rolIcon;
    
    switch (usuario.rol) {
      case 'admin':
        rolColor = Colors.red;
        rolIcon = Icons.admin_panel_settings;
        break;
      case 'tecnico':
        rolColor = Colors.blue;
        rolIcon = Icons.engineering;
        break;
      default:
        rolColor = Colors.green;
        rolIcon = Icons.person;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: rolColor.withOpacity(0.2),
              child: Icon(rolIcon, color: rolColor),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(usuario.nombre)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetalleItem('Email', usuario.email),
            _buildDetalleItem('Rol', usuario.rol.toUpperCase()),
            _buildDetalleItem('UID', usuario.uid),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetalleItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoEditarRol(BuildContext context, Usuario usuario) {
    String nuevoRol = usuario.rol;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Editar rol de ${usuario.nombre}'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<String>(
                  title: const Row(
                    children: [
                      Icon(Icons.person, color: Colors.green, size: 20),
                      SizedBox(width: 8),
                      Text('Usuario'),
                    ],
                  ),
                  value: 'usuario',
                  groupValue: nuevoRol,
                  onChanged: (value) {
                    setState(() {
                      nuevoRol = value!;
                    });
                  },
                ),
                RadioListTile<String>(
                  title: const Row(
                    children: [
                      Icon(Icons.engineering, color: Colors.blue, size: 20),
                      SizedBox(width: 8),
                      Text('Técnico'),
                    ],
                  ),
                  value: 'tecnico',
                  groupValue: nuevoRol,
                  onChanged: (value) {
                    setState(() {
                      nuevoRol = value!;
                    });
                  },
                ),
                RadioListTile<String>(
                  title: const Row(
                    children: [
                      Icon(Icons.admin_panel_settings, color: Colors.red, size: 20),
                      SizedBox(width: 8),
                      Text('Administrador'),
                    ],
                  ),
                  value: 'admin',
                  groupValue: nuevoRol,
                  onChanged: (value) {
                    setState(() {
                      nuevoRol = value!;
                    });
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final dataProvider = Provider.of<DataProvider>(context, listen: false);
              try {
                await dataProvider.actualizarRolUsuario(usuario.uid, nuevoRol);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Rol actualizado exitosamente'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _confirmarEliminar(BuildContext context, Usuario usuario) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    // No permitir que el admin se elimine a sí mismo
    if (usuario.uid == authProvider.usuario?.uid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No puedes eliminar tu propia cuenta'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Usuario'),
        content: Text('¿Estás seguro de eliminar a "${usuario.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              final dataProvider = Provider.of<DataProvider>(context, listen: false);
              try {
                await dataProvider.eliminarUsuario(usuario.uid);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Usuario eliminado'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// Pantalla para crear nuevos usuarios
class CrearUsuarioScreen extends StatefulWidget {
  const CrearUsuarioScreen({Key? key}) : super(key: key);

  @override
  State<CrearUsuarioScreen> createState() => _CrearUsuarioScreenState();
}

class _CrearUsuarioScreenState extends State<CrearUsuarioScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  String _rolSeleccionado = 'usuario';
  bool _isLoading = false;
  bool _mostrarPassword = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo Usuario')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre Completo',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Requerido';
                  if (!value!.contains('@')) return 'Email inválido';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(_mostrarPassword ? Icons.visibility : Icons.visibility_off),
                    onPressed: () {
                      setState(() {
                        _mostrarPassword = !_mostrarPassword;
                      });
                    },
                  ),
                ),
                obscureText: !_mostrarPassword,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Requerido';
                  if (value!.length < 6) return 'Mínimo 6 caracteres';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              
              const Text(
                'Selecciona el rol:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              
              _buildRolCard(
                titulo: 'Usuario',
                descripcion: 'Puede reportar fallas de equipos',
                icono: Icons.person,
                color: Colors.green,
                valor: 'usuario',
              ),
              const SizedBox(height: 8),
              
              _buildRolCard(
                titulo: 'Técnico',
                descripcion: 'Puede ver equipos y realizar mantenimientos',
                icono: Icons.engineering,
                color: Colors.blue,
                valor: 'tecnico',
              ),
              const SizedBox(height: 8),
              
              _buildRolCard(
                titulo: 'Administrador',
                descripcion: 'Acceso total al sistema',
                icono: Icons.admin_panel_settings,
                color: Colors.red,
                valor: 'admin',
              ),
              const SizedBox(height: 24),
              
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _crearUsuario,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Crear Usuario'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRolCard({
    required String titulo,
    required String descripcion,
    required IconData icono,
    required Color color,
    required String valor,
  }) {
    final isSelected = _rolSeleccionado == valor;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _rolSeleccionado = valor;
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
              child: Icon(icono, color: color, size: 28),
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

  Future<void> _crearUsuario() async {
    if (!_formKey.currentState!.validate()) return;

    // Mostrar advertencia al admin
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Advertencia'),
        content: const Text(
          'Al crear un usuario nuevo, se cerrará tu sesión y tendrás que volver a iniciar sesión.\n\n¿Deseas continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      await authProvider.registrarUsuario(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        nombre: _nombreController.text.trim(),
        rol: _rolSeleccionado,
      );

      if (!mounted) return;
      
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Usuario creado exitosamente. Por favor, inicia sesión nuevamente.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 5),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      
      String errorMessage = 'Error: $e';
      
      // Personalizar mensajes de error
      if (e.toString().contains('email-already-in-use')) {
        errorMessage = 'Este correo ya está registrado';
      } else if (e.toString().contains('weak-password')) {
        errorMessage = 'La contraseña es muy débil';
      } else if (e.toString().contains('invalid-email')) {
        errorMessage = 'Correo electrónico inválido';
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}