import 'package:flutter/material.dart';
import 'my_api.dart';

class ListaProductos extends StatefulWidget {
  const ListaProductos({super.key});

  @override
  _ListaProductosState createState() => _ListaProductosState();
}

class _ListaProductosState extends State<ListaProductos> {
  final api = ApiService();
  final TextEditingController _searchController = TextEditingController();
  List productos = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    cargarProductos('');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void cargarProductos(String query) async {
    setState(() => isLoading = true);
    try {
      List data;
      if (query.isEmpty) {
        data = await api.getProductos();
      } else {
        data = await api.buscarProducto(query);
      }
      setState(() => productos = data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error de conexión: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void eliminarProducto(dynamic id) async {
    try {
      await api.deleteProducto(id);
      cargarProductos(_searchController.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Producto eliminado con éxito!')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al eliminar: $e')),
      );
    }
  }

  void mostrarDialogoAgregar() {
    final nombreController = TextEditingController();
    final precioController = TextEditingController();
    final existenciaController = TextEditingController(text: '0');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Agregar Producto 🛒'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreController,
                  decoration: const InputDecoration(hintText: 'Nombre'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: precioController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'Precio'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: existenciaController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'Existencia'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: const Text('Guardar'),
              onPressed: () async {
                final data = {
                  'nombre': nombreController.text,
                  'precio': double.tryParse(precioController.text) ?? 0.0,
                  'existencia': int.tryParse(existenciaController.text) ?? 0,
                };
                try {
                  await api.addProducto(data);
                  if (mounted) Navigator.pop(context);
                  cargarProductos('');
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error al agregar: $e')),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  void mostrarDialogoActualizar(Map<String, dynamic> producto) {
    final id = producto['id'] ?? producto['Id'];
    final nombreController = TextEditingController(text: producto['nombre'] ?? producto['Nombre']);
    final precioController = TextEditingController(text: (producto['precio'] ?? producto['Precio']).toString());
    final existenciaController = TextEditingController(text: (producto['existencia'] ?? producto['Existencia']).toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Editar ${nombreController.text} ✏️'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: nombreController,
                  decoration: const InputDecoration(hintText: 'Nombre'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: precioController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'Precio'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: existenciaController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'Existencia'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: const Text('Actualizar'),
              onPressed: () async {
                final data = {
                  'nombre': nombreController.text,
                  'precio': double.tryParse(precioController.text) ?? 0.0,
                  'existencia': int.tryParse(existenciaController.text) ?? 0,
                };
                try {
                  await api.updateProducto(id, data);
                  if (mounted) Navigator.pop(context);
                  cargarProductos('');
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error al actualizar: $e')),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  Widget _iconoProducto(String nombre) {
    final lower = nombre.toLowerCase();
    if (lower.contains('hamburguesa')) return const Icon(Icons.lunch_dining, color: Colors.amber);
    if (lower.contains('coca') || lower.contains('refresco')) return const Icon(Icons.local_drink, color: Colors.blue);
    if (lower.contains('papa')) return const Icon(Icons.fastfood, color: Colors.orange);
    if (lower.contains('leche')) return const Icon(Icons.local_cafe, color: Colors.white70);
    return const Icon(Icons.shopping_basket, color: Colors.greenAccent);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Inventarios UNACH 🏷️"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => cargarProductos(''),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => cargarProductos(value),
              decoration: const InputDecoration(
                hintText: 'Buscar producto...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
              ),
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : productos.isEmpty
                    ? const Center(child: Text('No hay productos disponibles 💤'))
                    : ListView.builder(
                        itemCount: productos.length,
                        itemBuilder: (context, index) {
                          final p = productos[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            child: ListTile(
                              leading: _iconoProducto((p['nombre'] ?? p['Nombre']).toString()),
                              title: Text(
                                p['nombre'] ?? p['Nombre'] ?? 'Sin nombre',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                'Precio: \$${p['precio'] ?? p['Precio']} | Existencia: ${p['existencia'] ?? p['Existencia']}',
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => eliminarProducto(p['id'] ?? p['Id']),
                              ),
                              onTap: () => mostrarDialogoActualizar(p),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
        backgroundColor: Colors.green,
        onPressed: mostrarDialogoAgregar,
      ),
    );
  }
}
