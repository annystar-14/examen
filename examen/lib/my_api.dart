import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl = "http://miapiunach.somee.com/api/productos";

  
  Future<List<dynamic>> getProductos() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Error al obtener productos: ${response.statusCode}');
    }
  }

 
  Future<void> addProducto(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: json.encode({
        'nombre': data['nombre'],
        'precio': data['precio'],
        'existencia': data['existencia'],
      }),
    );
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Error al agregar producto: ${response.statusCode}\n${response.body}');
    }
  }

 
  Future<List<dynamic>> buscarProducto(String nombre) async {
    final response = await http.get(Uri.parse('$baseUrl?nombre=$nombre'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else if (response.statusCode == 404) {
      return [];
    } else {
      throw Exception('Error al buscar producto: ${response.statusCode}');
    }
  }

 
  Future<void> deleteProducto(dynamic id) async {
  final url = '$baseUrl/$id'; 
  final response = await http.delete(Uri.parse(url));
  if (response.statusCode != 200 && response.statusCode != 204) {
    throw Exception('Error al eliminar producto: ${response.statusCode}');
  }
}


 Future<void> updateProducto(dynamic id, Map<String, dynamic> data) async {
  final url = '$baseUrl/$id'; 
  final response = await http.put(
    Uri.parse(url),
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
    body: json.encode({
      'nombre': data['nombre'],
      'precio': data['precio'],
      'existencia': data['existencia'],
    }),
  );
  if (response.statusCode != 200 && response.statusCode != 204) {
    throw Exception('Error al actualizar producto: ${response.statusCode}');
  }
}

}
