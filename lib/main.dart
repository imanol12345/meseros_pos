import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MeserosPOSApp());
}

// ==========================================
// CONFIGURACIÓN DE TU API EN SERVIDOR
// ==========================================
const String baseUrl = 'https://laflordelpuerto.shop/api_meseros.php';

// Paleta Negro + Azules y Verdes
const Color kBgNegro = Color(0xFF0A0B0E);
const Color kPanelOscuro = Color(0xFF12161F);
const Color kCardOscura = Color(0xFF181E29);
const Color kAzulPrincipal = Color(0xFF0098FF);
const Color kAzulOscuro = Color(0xFF005999);
const Color kAzulClaro = Color(0xFF38BDF8);
const Color kVerdeEsmeralda = Color(0xFF2ECC71);
const Color kVerdeOscuro = Color(0xFF1E8449);

class MeserosPOSApp extends StatelessWidget {
  const MeserosPOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'La Flor del Puerto - Meseros',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: kBgNegro,
        colorScheme: const ColorScheme.dark(
          primary: kAzulPrincipal,
          secondary: kVerdeEsmeralda,
          surface: kPanelOscuro,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: kPanelOscuro,
          elevation: 0,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: kPanelOscuro,
          selectedItemColor: kAzulClaro,
          unselectedItemColor: Colors.grey,
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

// ==========================================
// 1. PANTALLA DE LOGIN
// ==========================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _cargando = false;

  Future<void> _iniciarSesion() async {
    final usuario = _userCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    if (usuario.isEmpty || pass.isEmpty) {
      _mostrarAlerta('Ingresa usuario y contraseña');
      return;
    }

    setState(() => _cargando = true);
    try {
      final res = await http.post(
        Uri.parse('$baseUrl?accion=login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'usuario': usuario, 'contrasenia': pass}),
      );
      final data = jsonDecode(res.body);
      if (data['ok'] == true && data['usuario'] != null) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomeMeseroScreen(usuario: data['usuario']),
          ),
        );
      } else {
        _mostrarAlerta(data['mensaje'] ?? 'Credenciales incorrectas');
      }
    } catch (e) {
      _mostrarAlerta('Error de conexión: $e');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _mostrarAlerta(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgNegro,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: kPanelOscuro,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: kAzulOscuro),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.set_meal, size: 72, color: kAzulPrincipal),
                const SizedBox(height: 12),
                const Text(
                  'La Flor del Puerto',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const Text(
                  'Módulo de Meseros',
                  style: TextStyle(color: kAzulClaro),
                ),
                const SizedBox(height: 28),
                TextField(
                  controller: _userCtrl,
                  decoration: InputDecoration(
                    labelText: 'Usuario',
                    filled: true,
                    fillColor: kBgNegro,
                    enabledBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: kAzulOscuro),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: kAzulPrincipal),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.person, color: kAzulClaro),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    filled: true,
                    fillColor: kBgNegro,
                    enabledBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: kAzulOscuro),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: kAzulPrincipal),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.lock, color: kAzulClaro),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kAzulPrincipal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: _cargando ? null : _iniciarSesion,
                    child: _cargando
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'ENTRAR',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 2. PANTALLA PRINCIPAL CON PESTAÑAS (MENÚ Y DETALLE DE VENTA)
// ==========================================
class HomeMeseroScreen extends StatefulWidget {
  final Map<String, dynamic> usuario;
  const HomeMeseroScreen({super.key, required this.usuario});

  @override
  State<HomeMeseroScreen> createState() => _HomeMeseroScreenState();
}

class _HomeMeseroScreenState extends State<HomeMeseroScreen> {
  int _tabIndex = 0;

  List<dynamic> categorias = [];
  List<dynamic> productos = [];
  List<dynamic> carrito = [];
  List<dynamic> cuentasPendientes = [];

  // Control de Cuentas Separadas
  bool modoSeparada = false;
  List<String> personas = [];
  String personaSeleccionada = 'General';

  bool cargando = false;
  String filtroBusqueda = '';

  int get idTienda => int.tryParse(widget.usuario['idtienda'].toString()) ?? 1;
  int get idUsuario => int.tryParse(widget.usuario['idusuarios'].toString()) ?? 1;

  double get totalCarrito =>
      carrito.fold(0.0, (sum, item) => sum + (item['subtotal'] as double));

  @override
  void initState() {
    super.initState();
    _cargarMenu();
    _cargarCuentasPendientes();
  }

  Future<void> _cargarMenu() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl?accion=menu&idtienda=$idTienda'));
      final data = jsonDecode(res.body);
      if (data['ok'] == true && mounted) {
        setState(() {
          categorias = data['categorias'] ?? [];
          productos = data['productos'] ?? [];
        });
      }
    } catch (e) {
      _notificar('Error cargando menú: $e');
    }
  }

  Future<void> _cargarCuentasPendientes() async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl?accion=cuentas_pendientes&idtienda=$idTienda&idusuario=$idUsuario'),
      );
      final data = jsonDecode(res.body);
      if (data['ok'] == true && mounted) {
        setState(() {
          cuentasPendientes = data['cuentas'] ?? [];
        });
      }
    } catch (e) {
      debugPrint('Error cargando cuentas: $e');
    }
  }

  void _notificar(String msg, {Color color = Colors.redAccent}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  void _agregarAlCarrito(Map<String, dynamic> prod, Map<String, dynamic> opcion, double cant) {
    if (cant <= 0) return;
    final cliente = modoSeparada ? personaSeleccionada : 'General';
    if (modoSeparada && cliente == 'General') {
      _notificar('Agrega y selecciona una persona primero');
      return;
    }

    final int idPrecio = int.parse(opcion['id_precio'].toString());
    final double precio = double.parse(opcion['precio'].toString());

    setState(() {
      final idx = carrito.indexWhere((item) =>
          item['id_precio'] == idPrecio &&
          item['cliente'] == cliente &&
          (item['descripcion'] as String).isEmpty);

      if (idx >= 0) {
        carrito[idx]['cantidad'] = (carrito[idx]['cantidad'] as double) + cant;
        carrito[idx]['subtotal'] =
            double.parse((carrito[idx]['cantidad'] * precio).toStringAsFixed(2));
      } else {
        carrito.add({
          'id_precio': idPrecio,
          'nombre': prod['nombre'],
          'tamanio': opcion['tamanio'],
          'precio': precio,
          'cantidad': cant,
          'subtotal': double.parse((cant * precio).toStringAsFixed(2)),
          'cliente': cliente,
          'descripcion': '',
        });
      }
    });
    _notificar(
      'Agregado: ${prod['nombre']} (${opcion['tamanio']})',
      color: kVerdeOscuro,
    );
  }

  Future<bool> _enviarVenta(String tipoPedido) async {
    if (carrito.isEmpty || cargando) return false;
    setState(() => cargando = true);

    try {
      final res = await http.post(
        Uri.parse('$baseUrl?accion=guardar_venta'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'idusuario': idUsuario,
          'idtienda': idTienda,
          'tipo_pedido': tipoPedido,
          'carrito': carrito,
        }),
      );
      final data = jsonDecode(res.body);
      if (data['ok'] == true) {
        setState(() {
          carrito.clear();
          personas.clear();
          personaSeleccionada = 'General';
          modoSeparada = false;
        });
        await _cargarCuentasPendientes();
        _notificar('Orden enviada correctamente ($tipoPedido)', color: kVerdeOscuro);
        return true;
      } else {
        _notificar(data['mensaje'] ?? 'Error al guardar orden');
      }
    } catch (e) {
      _notificar('Error de red: $e');
    } finally {
      if (mounted) setState(() => cargando = false);
    }
    return false;
  }

  Future<void> _gestionarDetalle({
    required String subaccion,
    required int idventa,
    int iddetalleventa = 0,
    int idpreciotamanio = 0,
    double cantidad = 0,
    String cliente = 'General',
  }) async {
    if (cargando) return;
    setState(() => cargando = true);
    try {
      final res = await http.post(
        Uri.parse('$baseUrl?accion=gestionar_detalle'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'subaccion': subaccion,
          'idventa': idventa,
          'iddetalleventa': iddetalleventa,
          'idpreciotamanio': idpreciotamanio,
          'cantidad': cantidad,
          'idtienda': idTienda,
          'cliente': cliente,
        }),
      );
      final data = jsonDecode(res.body);
      if (data['ok'] == true) {
        await _cargarCuentasPendientes();
      } else {
        _notificar(data['mensaje'] ?? 'Error al actualizar');
      }
    } catch (e) {
      _notificar('Error de red: $e');
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgNegro,
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.water, color: kAzulClaro, size: 22),
            const SizedBox(width: 8),
            Text('Mesero: ${widget.usuario['nombre']}'),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: kAzulOscuro, height: 1),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: kAzulClaro),
            onPressed: () {
              _cargarMenu();
              _cargarCuentasPendientes();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            ),
          ),
        ],
      ),
      body: _tabIndex == 0 ? _buildVistaMenu() : _buildVistaDetalleVentas(),
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton.extended(
              backgroundColor: kVerdeEsmeralda,
              foregroundColor: kBgNegro,
              onPressed: _abrirModalCarrito,
              icon: const Icon(Icons.shopping_cart),
              label: Text(
                '\$${totalCarrito.toStringAsFixed(2)} (${carrito.length})',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: kAzulOscuro, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _tabIndex,
          selectedItemColor: kAzulClaro,
          unselectedItemColor: Colors.grey,
          onTap: (i) {
            setState(() => _tabIndex = i);
            if (i == 1) _cargarCuentasPendientes();
          },
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.restaurant_menu),
              label: 'Menú',
            ),
            BottomNavigationBarItem(
              icon: Badge(
                backgroundColor: kVerdeEsmeralda,
                textColor: kBgNegro,
                label: Text('${cuentasPendientes.length}'),
                child: const Icon(Icons.receipt_long),
              ),
              label: 'Detalle Ventas',
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // VISTA 1: MENÚ + SELECTOR DE CUENTAS SEPARADAS
  // ==========================================
  Widget _buildVistaMenu() {
    final nombreCtrl = TextEditingController();

    return Column(
      children: [
        // Buscador
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Buscar platillo...',
              prefixIcon: const Icon(Icons.search, color: kAzulClaro),
              isDense: true,
              filled: true,
              fillColor: kPanelOscuro,
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: kAzulOscuro),
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: kAzulPrincipal),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onChanged: (val) => setState(() => filtroBusqueda = val.toLowerCase()),
          ),
        ),
        // Selector Individual vs Cuentas Separadas
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: kPanelOscuro,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: kAzulOscuro),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Cuenta Individual')),
                      selected: !modoSeparada,
                      selectedColor: kAzulPrincipal,
                      backgroundColor: kCardOscura,
                      labelStyle: TextStyle(
                        color: !modoSeparada ? Colors.white : Colors.white70,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) => setState(() {
                        modoSeparada = false;
                        personaSeleccionada = 'General';
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Cuentas Separadas')),
                      selected: modoSeparada,
                      selectedColor: kVerdeEsmeralda,
                      backgroundColor: kCardOscura,
                      labelStyle: TextStyle(
                        color: modoSeparada ? kBgNegro : Colors.white70,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) => setState(() {
                        modoSeparada = true;
                        personaSeleccionada = personas.isNotEmpty ? personas.first : 'General';
                      }),
                    ),
                  ),
                ],
              ),
              if (modoSeparada) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: nombreCtrl,
                        decoration: InputDecoration(
                          hintText: 'Nombre comensal...',
                          isDense: true,
                          filled: true,
                          fillColor: kBgNegro,
                          enabledBorder: OutlineInputBorder(
                            borderSide: const BorderSide(color: kAzulOscuro),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: const BorderSide(color: kVerdeEsmeralda),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kVerdeEsmeralda,
                        foregroundColor: kBgNegro,
                      ),
                      onPressed: () {
                        final n = nombreCtrl.text.trim();
                        if (n.isNotEmpty && !personas.contains(n)) {
                          setState(() {
                            personas.add(n);
                            personaSeleccionada = n;
                          });
                          nombreCtrl.clear();
                        }
                      },
                      child: const Text('Agregar', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                if (personas.isNotEmpty)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: personas.map((p) {
                        final sel = personaSeleccionada == p;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(p),
                            selected: sel,
                            selectedColor: kAzulPrincipal,
                            backgroundColor: kCardOscura,
                            labelStyle: TextStyle(
                              color: sel ? Colors.white : Colors.white70,
                              fontWeight: FontWeight.bold,
                            ),
                            onSelected: (_) => setState(() => personaSeleccionada = p),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ],
          ),
        ),
        // Listado por categorías
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 85),
            itemCount: categorias.length,
            itemBuilder: (context, index) {
              final cat = categorias[index];
              final idCat = int.parse(cat['idcategoria'].toString());
              final prodsCat = productos.where((p) {
                final coincideCat = int.parse(p['idcategoria'].toString()) == idCat;
                final coincideBusq = filtroBusqueda.isEmpty ||
                    p['nombre'].toString().toLowerCase().contains(filtroBusqueda);
                return coincideCat && coincideBusq;
              }).toList();

              if (prodsCat.isEmpty) return const SizedBox.shrink();

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: kPanelOscuro,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: kAzulOscuro.withOpacity(0.6)),
                ),
                child: ExpansionTile(
                  initiallyExpanded: filtroBusqueda.isNotEmpty,
                  iconColor: kAzulClaro,
                  collapsedIconColor: kAzulClaro,
                  title: Text(
                    cat['nombre'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: kAzulClaro,
                    ),
                  ),
                  children: prodsCat
                      .map((prod) => _ProductoCard(
                            producto: prod,
                            onAgregar: (opcion, cant) => _agregarAlCarrito(prod, opcion, cant),
                          ))
                      .toList(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ==========================================
  // VISTA 2: MODAL DEL CARRITO (SHEET)
  // ==========================================
  void _abrirModalCarrito() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kPanelOscuro,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final grupos = <String, dynamic>{};
            for (int i = 0; i < carrito.length; i++) {
              final cli = carrito[i]['cliente'] as String;
              grupos.putIfAbsent(cli, () => <int>[]).add(i);
            }

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.85,
              maxChildSize: 0.95,
              builder: (_, scrollCtrl) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Carrito de Orden',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: kAzulClaro,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() => carrito.clear());
                              setModalState(() {});
                            },
                            child: const Text('Vaciar', style: TextStyle(color: Colors.redAccent)),
                          ),
                        ],
                      ),
                      const Divider(color: kAzulOscuro),
                      Expanded(
                        child: carrito.isEmpty
                            ? const Center(child: Text('El carrito está vacío'))
                            : ListView(
                                controller: scrollCtrl,
                                children: grupos.entries.map((entry) {
                                  final cliente = entry.key;
                                  final List<dynamic> indices = entry.value;
                                  final subCliente = indices.fold(
                                      0.0, (s, idx) => s + (carrito[idx]['subtotal'] as double));

                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: kAzulOscuro.withOpacity(0.35),
                                          borderRadius: BorderRadius.circular(6),
                                          border: const Border(
                                            left: BorderSide(color: kAzulPrincipal, width: 3),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              cliente == 'General'
                                                  ? 'Orden General'
                                                  : 'Cliente: $cliente',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: kAzulClaro,
                                              ),
                                            ),
                                            Text(
                                              'Subtotal: \$${subCliente.toStringAsFixed(2)}',
                                              style: const TextStyle(
                                                color: kVerdeEsmeralda,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      ...indices.map((idx) {
                                        final item = carrito[idx];
                                        return Card(
                                          color: kCardOscura,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                            side: BorderSide(color: kAzulOscuro.withOpacity(0.5)),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(10),
                                            child: Column(
                                              children: [
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        '${item['cantidad']}x ${item['nombre']} (${item['tamanio']})',
                                                        style: const TextStyle(
                                                            fontWeight: FontWeight.bold),
                                                      ),
                                                    ),
                                                    Text(
                                                      '\$${(item['subtotal'] as double).toStringAsFixed(2)}',
                                                      style: const TextStyle(
                                                        color: kVerdeEsmeralda,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                    IconButton(
                                                      icon: const Icon(Icons.delete,
                                                          color: Colors.redAccent),
                                                      onPressed: () {
                                                        setState(() => carrito.removeAt(idx));
                                                        setModalState(() {});
                                                      },
                                                    ),
                                                  ],
                                                ),
                                                TextFormField(
                                                  initialValue: item['descripcion'],
                                                  decoration: const InputDecoration(
                                                    hintText: 'Nota cocina (sin cebolla, etc.)...',
                                                    isDense: true,
                                                    filled: true,
                                                    fillColor: kBgNegro,
                                                  ),
                                                  onChanged: (val) =>
                                                      carrito[idx]['descripcion'] = val,
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }),
                                    ],
                                  );
                                }).toList(),
                              ),
                      ),
                      const Divider(color: kAzulOscuro),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('TOTAL MESA:',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(
                            '\$${totalCarrito.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: kVerdeEsmeralda,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kVerdeEsmeralda,
                                foregroundColor: kBgNegro,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              icon: const Icon(Icons.chair),
                              label: const Text('LOCAL',
                                  style: TextStyle(fontWeight: FontWeight.bold)),
                              onPressed: cargando
                                  ? null
                                  : () async {
                                      final ok = await _enviarVenta('local');
                                      if (ok && context.mounted) Navigator.pop(context);
                                    },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kAzulPrincipal,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              icon: const Icon(Icons.shopping_bag),
                              label: const Text('LLEVAR',
                                  style: TextStyle(fontWeight: FontWeight.bold)),
                              onPressed: cargando
                                  ? null
                                  : () async {
                                      final ok = await _enviarVenta('llevar');
                                      if (ok && context.mounted) Navigator.pop(context);
                                    },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  // ==========================================
  // VISTA 3: DETALLE DE VENTA / CUENTAS PENDIENTES
  // ==========================================
  Widget _buildVistaDetalleVentas() {
    if (cuentasPendientes.isEmpty) {
      return RefreshIndicator(
        color: kAzulPrincipal,
        onRefresh: _cargarCuentasPendientes,
        child: ListView(
          children: const [
            SizedBox(height: 140),
            Center(
              child: Text(
                'No tienes cuentas pendientes activas',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: kAzulPrincipal,
      onRefresh: _cargarCuentasPendientes,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: cuentasPendientes.length,
        itemBuilder: (context, index) {
          final cuenta = cuentasPendientes[index];
          final int idVenta = int.parse(cuenta['idventa'].toString());
          final List<dynamic> detalles = cuenta['detalles'] ?? [];

          final porCliente = <String, dynamic>{};
          for (var d in detalles) {
            final c = (d['cliente'] ?? 'General').toString();
            porCliente.putIfAbsent(c, () => <dynamic>[]).add(d);
          }

          return Card(
            color: kPanelOscuro,
            margin: const EdgeInsets.only(bottom: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: kAzulOscuro),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${cuenta['titulo']} • ${cuenta['hora']}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: kAzulClaro,
                        ),
                      ),
                      Text(
                        '\$${double.parse(cuenta['total'].toString()).toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: kVerdeEsmeralda,
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: kAzulOscuro),
                  ...porCliente.entries.map((entry) {
                    final List<dynamic> itemsCliente = entry.value;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (entry.key != 'General')
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              '👤 ${entry.key}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: kAzulClaro,
                              ),
                            ),
                          ),
                        ...itemsCliente.map((det) {
                          final int idDet = int.parse(det['iddetalleventa'].toString());
                          final double cant = double.parse(det['cantidad'].toString());
                          final double sub = double.parse(det['subtotal'].toString());

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('${det['producto']} (${det['tamanio']})'),
                                      Text(
                                        '\$${sub.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          color: kVerdeEsmeralda,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.remove_circle, color: Colors.redAccent),
                                  onPressed: cargando
                                      ? null
                                      : () => _gestionarDetalle(
                                            subaccion: 'actualizar_cantidad',
                                            idventa: idVenta,
                                            iddetalleventa: idDet,
                                            cantidad: -1,
                                          ),
                                ),
                                Text(
                                  cant % 1 == 0 ? cant.toInt().toString() : cant.toString(),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle, color: kVerdeEsmeralda),
                                  onPressed: cargando
                                      ? null
                                      : () => _gestionarDetalle(
                                            subaccion: 'actualizar_cantidad',
                                            idventa: idVenta,
                                            iddetalleventa: idDet,
                                            cantidad: 1,
                                          ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    );
                  }),
                  const Divider(color: kAzulOscuro),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: kAzulClaro,
                          side: const BorderSide(color: kAzulPrincipal),
                        ),
                        icon: const Icon(Icons.add),
                        label: const Text('Añadir'),
                        onPressed: () => _abrirModalAnadirProducto(idVenta, cuenta['titulo']),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kVerdeEsmeralda,
                          foregroundColor: kBgNegro,
                        ),
                        icon: const Icon(Icons.check),
                        label: const Text(
                          'Enviar a Caja',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onPressed: cargando
                            ? null
                            : () => _gestionarDetalle(
                                  subaccion: 'pagar_cuenta',
                                  idventa: idVenta,
                                ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _abrirModalAnadirProducto(int idVenta, String titulo) {
    final clienteCtrl = TextEditingController(text: 'General');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kPanelOscuro,
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.8,
          builder: (_, scrollCtrl) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Añadir a $titulo',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: kAzulClaro,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: clienteCtrl,
                    decoration: InputDecoration(
                      labelText: 'Persona (dejar General si es individual)',
                      filled: true,
                      fillColor: kBgNegro,
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: kAzulOscuro),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollCtrl,
                      itemCount: productos.length,
                      itemBuilder: (_, i) {
                        final prod = productos[i];
                        final List<dynamic> precios = prod['precios'] ?? [];
                        return ExpansionTile(
                          iconColor: kAzulClaro,
                          collapsedIconColor: kAzulClaro,
                          title: Text(prod['nombre']),
                          children: precios.map((op) {
                            return ListTile(
                              title: Text(op['tamanio']),
                              trailing: Text(
                                '\$${double.parse(op['precio'].toString()).toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: kVerdeEsmeralda,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              onTap: () async {
                                Navigator.pop(ctx);
                                await _gestionarDetalle(
                                  subaccion: 'agregar_nuevo_producto',
                                  idventa: idVenta,
                                  idpreciotamanio: int.parse(op['id_precio'].toString()),
                                  cantidad: 1,
                                  cliente: clienteCtrl.text.trim(),
                                );
                              },
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ==========================================
// WIDGET DE PRODUCTO EN EL MENÚ
// ==========================================
class _ProductoCard extends StatefulWidget {
  final Map<String, dynamic> producto;
  final void Function(Map<String, dynamic> opcion, double cantidad) onAgregar;

  const _ProductoCard({required this.producto, required this.onAgregar});

  @override
  State<_ProductoCard> createState() => _ProductoCardState();
}

class _ProductoCardState extends State<_ProductoCard> {
  final _cantidades = <int, double>{};

  @override
  Widget build(BuildContext context) {
    final List<dynamic> precios = widget.producto['precios'] ?? [];
    return Card(
      color: kCardOscura,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: kAzulOscuro.withOpacity(0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.producto['nombre'],
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Colors.white,
              ),
            ),
            const Divider(color: kAzulOscuro),
            ...precios.map((op) {
              final int idP = int.parse(op['id_precio'].toString());
              final double cant = _cantidades[idP] ?? 1.0;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(op['tamanio'], style: const TextStyle(color: Colors.white70)),
                          Text(
                            '\$${double.parse(op['precio'].toString()).toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: kVerdeEsmeralda,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove, size: 18, color: kAzulClaro),
                      onPressed: () {
                        if (cant > 0.5) setState(() => _cantidades[idP] = cant - 0.5);
                      },
                    ),
                    Text(
                      cant % 1 == 0 ? cant.toInt().toString() : cant.toString(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, size: 18, color: kAzulClaro),
                      onPressed: () => setState(() => _cantidades[idP] = cant + 0.5),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_shopping_cart, color: kVerdeEsmeralda),
                      onPressed: () {
                        widget.onAgregar(op, cant);
                        setState(() => _cantidades[idP] = 1.0);
                      },
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}