import 'package:flutter/material.dart';
import '../models/pais.dart';
import '../services/pais_service.dart';

class ConsultaPaisesScreen extends StatefulWidget {
  const ConsultaPaisesScreen({super.key});

  @override
  State<ConsultaPaisesScreen> createState() => _ConsultaPaisesScreenState();
}

class _ConsultaPaisesScreenState extends State<ConsultaPaisesScreen> {
  final PaisService _paisService = PaisService();
  final TextEditingController _busquedaCtrl = TextEditingController();

  List<Pais> _paises = [];
  bool _cargando = true;
  String? _mensajeError;

  @override
  void initState() {
    super.initState();
    _cargarListaInicial();
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarListaInicial() async {
    setState(() {
      _cargando = true;
      _mensajeError = null;
    });

    try {
      final resultados = await _paisService.obtenerPaises();
      setState(() {
        _paises = resultados;
        _cargando = false;
      });
    } catch (e) {
      setState(() {
        _mensajeError = e.toString().replaceAll('Exception: ', '');
        _paises = [];
        _cargando = false;
      });
    }
  }

  Future<void> _buscarPais() async {
    final texto = _busquedaCtrl.text.trim();
    if (texto.isEmpty) {
      _cargarListaInicial();
      return;
    }

    setState(() {
      _cargando = true;
      _mensajeError = null;
    });

    try {
      final resultados = await _paisService.buscarPaisPorNombre(texto);
      setState(() {
        _paises = resultados;
        _cargando = false;
      });
    } catch (e) {
      setState(() {
        _mensajeError = e.toString().replaceAll('Exception: ', '');
        _paises = [];
        _cargando = false;
      });
    }
  }

  void _mostrarDetallePais(Pais pais) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            if (pais.banderaUrl.isNotEmpty)
              Image.network(pais.banderaUrl, width: 40, height: 28, fit: BoxFit.cover),
            const SizedBox(width: 10),
            Expanded(child: Text(pais.nombre)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _filaDato('Nombre oficial:', pais.nombreOficial),
            _filaDato('Código:', pais.codigo),
            _filaDato('Capital:', pais.capital),
            _filaDato('Región:', pais.region),
            _filaDato('Población:', '${pais.population} habitantes'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _filaDato(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87, fontSize: 15),
          children: [
            TextSpan(text: '$etiqueta ', style: const TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(text: valor),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consulta de Países'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Recargar lista',
            onPressed: () {
              _busquedaCtrl.clear();
              _cargarListaInicial();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _busquedaCtrl,
                    decoration: InputDecoration(
                      hintText: 'Ej. Peru, Canada, Japan...',
                      labelText: 'Buscar país por nombre',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.public),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _busquedaCtrl.clear();
                          _cargarListaInicial();
                        },
                      ),
                    ),
                    onSubmitted: (_) => _buscarPais(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _buscarPais,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                  ),
                  child: const Icon(Icons.search),
                ),
              ],
            ),
          ),
          Expanded(
            child: _construirCuerpo(),
          ),
        ],
      ),
    );
  }

  Widget _construirCuerpo() {
    if (_cargando) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Consultando información de países...'),
          ],
        ),
      );
    }

    if (_mensajeError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 54),
              const SizedBox(height: 12),
              Text(
                _mensajeError!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _cargarListaInicial,
                icon: const Icon(Icons.refresh),
                label: const Text('Volver a intentar'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: _paises.length,
      itemBuilder: (context, index) {
        final pais = _paises[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            onTap: () => _mostrarDetallePais(pais),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: pais.banderaUrl.isNotEmpty
                  ? Image.network(
                      pais.banderaUrl,
                      width: 55,
                      height: 38,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.flag, size: 38),
                    )
                  : const Icon(Icons.flag, size: 38),
            ),
            title: Text(
              '${pais.nombre} (${pais.codigo})',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'Oficial: ${pais.nombreOficial}\n'
              'Capital: ${pais.capital} • Región: ${pais.region}\n'
              'Población: ${pais.population}',
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}
