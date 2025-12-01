import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../widgets/producto_card.dart';
import '../widgets/barra_navegacion.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indiceNavegacion = 0;

  // 1. Variable de estado para la categoría seleccionada
  String _categoriaSeleccionada = 'Todos';

  // 2. Lista centralizada de categorías
  final List<String> _categorias = [
    'Todos',
    'Electrónica',
    'Fotografía',
    'Accesorios',
  ];

  // 3. Método (getter) para obtener solo los productos que coinciden
  List<Producto> get _productosFiltrados {
    if (_categoriaSeleccionada == 'Todos') {
      return productosEjemplo; // Retorna todo si es 'Todos'
    }
    // Filtra la lista comparando la propiedad 'categoria' del modelo
    return productosEjemplo
        .where((producto) => producto.categoria == _categoriaSeleccionada)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: _buildAppBar(context),
      // COLUMN: Estructura principal vertical
      body: Column(
        children: [
          // Contenido principal (se expande)
          Expanded(child: _buildContenidoPrincipal()),
          // Barra de navegación (altura fija)
          BarraNavegacion(
            indiceActual: _indiceNavegacion,
            onTap: (indice) {
              setState(() {
                _indiceNavegacion = indice;
              });
            },
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    // MEDIAQUERY: Obtener información del dispositivo
    final screenWidth = MediaQuery.of(context).size.width;

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      // ROW dentro del título para layout horizontal
      title: Row(
        children: [
          const Icon(Icons.store, color: Colors.blue),
          const SizedBox(width: 8),
          const Text(
            'Mi Tienda',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          // Mostrar ancho de pantalla (para debug/aprendizaje)
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${screenWidth.toInt()}px',
              style: TextStyle(color: Colors.blue[700], fontSize: 12),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Colors.black),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 250,
      color: Colors.white,
      // Usamos la lista de categorías definida arriba
      child: ListView.builder(
        itemCount: _categorias.length,
        itemBuilder: (context, index) {
          final categoria = _categorias[index];
          final esSeleccionada = _categoriaSeleccionada == categoria;

          return ListTile(
            leading: Icon(
              // Cambiamos el icono si está seleccionado para darle feedback visual
              esSeleccionada ? Icons.check_circle : Icons.category_outlined,
              color: esSeleccionada ? Colors.blue : Colors.grey,
            ),
            title: Text(
              categoria,
              style: TextStyle(
                color: esSeleccionada ? Colors.blue : Colors.black,
                fontWeight: esSeleccionada
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
            // PROPIEDAD CLAVE: Colorea el fondo si está seleccionado
            selected: esSeleccionada,
            selectedTileColor: Colors.blue.withValues(alpha: 0.1),

            // Lógica de interacción
            onTap: () {
              setState(() {
                _categoriaSeleccionada = categoria;
              });
            },
          );
        },
      ),
    );
  }

  Widget _buildContenidoPrincipal() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Si el ancho es >= 900px (Desktop)
        if (constraints.maxWidth >= 900) {
          // Cambiar layout a Row [cite: 125]
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Sidebar [cite: 126]
              _buildSidebar(),

              // 2. Contenido Principal con Expanded
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildEncabezado(),
                      const SizedBox(height: 20),
                      // NOTA: En desktop ocultamos las categorías horizontales
                      // porque ya tenemos el sidebar.
                      const Text(
                        'Productos Destacados',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildGridProductos(),
                    ],
                  ),
                ),
              ),
            ],
          );
        }

        // Si es < 900px (Móvil/Tablet): Mantener layout original [cite: 130, 131]
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildEncabezado(),
              const SizedBox(height: 20),
              _buildCategorias(), // Mantener categorías horizontales [cite: 132]
              const SizedBox(height: 20),
              const Text(
                'Productos Destacados',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildGridProductos(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEncabezado() {
    // LAYOUTBUILDER: Construye UI según el espacio disponible
    return LayoutBuilder(
      builder: (context, constraints) {
        // Si el ancho es mayor a 600px, mostrar en ROW
        if (constraints.maxWidth > 600) {
          return Row(
            children: [
              Expanded(child: _buildBannerPrincipal()),
              const SizedBox(width: 16),
              Expanded(child: _buildBannerSecundario()),
            ],
          );
        }
        // Si no, mostrar solo el banner principal
        return _buildBannerPrincipal();
      },
    );
  }

  Widget _buildBannerPrincipal() {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[700]!, Colors.blue[400]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      // STACK: Texto superpuesto sobre el fondo
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  '¡Ofertas de Temporada!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Hasta 50% de descuento',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Ver ofertas'),
                ),
              ],
            ),
          ),
          // Icono decorativo posicionado
          Positioned(
            right: 20,
            bottom: 20,
            child: Icon(
              Icons.local_offer,
              size: 80,
              color: Colors.white.withValues(alpha: 0.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerSecundario() {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: Colors.orange[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_shipping, size: 40, color: Colors.orange[700]),
            const SizedBox(height: 8),
            Text(
              'Envío Gratis',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.orange[900],
              ),
            ),
            Text(
              'En compras +\$50',
              style: TextStyle(color: Colors.orange[700]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorias() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categorias.length, // Usar nuestra lista variable
        itemBuilder: (context, index) {
          final categoria = _categorias[index];
          // Verificar contra la variable de estado
          final esSeleccionado = _categoriaSeleccionada == categoria;

          return Container(
            margin: const EdgeInsets.only(right: 12),
            child: ElevatedButton(
              onPressed: () {
                // Actualizar estado al presionar
                setState(() {
                  _categoriaSeleccionada = categoria;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: esSeleccionado ? Colors.blue : Colors.white,
                foregroundColor: esSeleccionado ? Colors.white : Colors.black,
                elevation: esSeleccionado ? 2 : 0,
                side: BorderSide(
                  color: esSeleccionado ? Colors.blue : Colors.grey[300]!,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(categoria),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGridProductos() {
    // LAYOUTBUILDER: Determinar número de columnas según el ancho
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calcular columnas según el ancho disponible
        int columnas;
        double childAspectRatio;

        if (constraints.maxWidth >= 1200) {
          // Desktop grande: 4 columnas
          columnas = 4;
          childAspectRatio = 0.75;
        } else if (constraints.maxWidth >= 900) {
          // Desktop: 3 columnas
          columnas = 3;
          childAspectRatio = 0.75;
        } else if (constraints.maxWidth >= 600) {
          // Tablet: 3 columnas
          columnas = 3;
          childAspectRatio = 0.7;
        } else {
          // Móvil: 2 columnas
          columnas = 2;
          childAspectRatio = 0.65;
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columnas,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: childAspectRatio,
          ),
          itemCount: _productosFiltrados.length,

          itemBuilder: (context, index) {
            // CAMBIO 2: Obtener el producto de la lista filtrada
            final producto = _productosFiltrados[index];
            return ProductoCard(producto: producto);
          },
        );
      },
    );
  }
}
