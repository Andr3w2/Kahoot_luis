import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../services/auth_service.dart';

class CrearCuestionarioScreen extends StatefulWidget {
  final int maestroId;

  const CrearCuestionarioScreen({super.key, required this.maestroId});

  @override
  State<CrearCuestionarioScreen> createState() =>
      _CrearCuestionarioScreenState();
}

class _CrearCuestionarioScreenState extends State<CrearCuestionarioScreen> {
  final _tituloCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();
  String _areaSeleccionada = 'Lectura';
  String _tiempoLimite = '20';
  bool _guardando = false;

  final List<String> _areas = [
    'Lenguajes',
    'Lectura',
    'Escritura',
    'Gramática',
    'Comunicación',
  ];

  final List<Map<String, dynamic>> _preguntas = [
    {
      'enunciado': TextEditingController(),
      'opciones': List.generate(4, (_) => TextEditingController()),
      'indiceCorrecta': 0,
    },
  ];

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _descripcionCtrl.dispose();
    for (final p in _preguntas) {
      (p['enunciado'] as TextEditingController).dispose();
      for (final opt in (p['opciones'] as List<TextEditingController>)) {
        opt.dispose();
      }
    }
    super.dispose();
  }

  void _agregarPregunta() {
    setState(() {
      _preguntas.add({
        'enunciado': TextEditingController(),
        'opciones': List.generate(4, (_) => TextEditingController()),
        'indiceCorrecta': 0,
      });
    });
  }

  Future<void> _guardarCuestionario() async {
    if (_tituloCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe un título para el cuestionario')),
      );
      return;
    }

    setState(() => _guardando = true);

    try {
      final descripcionFinal = _descripcionCtrl.text.trim().isEmpty
          ? 'Área: $_areaSeleccionada'
          : '${_descripcionCtrl.text.trim()} ($_areaSeleccionada)';

      final payload = {
        'titulo': _tituloCtrl.text.trim(),
        'descripcion': descripcionFinal,
        'idDocente': widget.maestroId,
        'estado': 'Esperando',
        'preguntas': _preguntas.map((p) {
          final opcionesCtrl = p['opciones'] as List<TextEditingController>;
          final int indiceCorrecta = p['indiceCorrecta'] as int;

          return {
            'texto': (p['enunciado'] as TextEditingController).text.trim(),
            'tiempoLimite': _tiempoLimite,
            'opcionesRespuesta': List.generate(opcionesCtrl.length, (idx) {
              return {
                'texto': opcionesCtrl[idx].text.trim(),
                'esCorrecta': idx == indiceCorrecta ? '1' : '0',
              };
            }),
          };
        }).toList(),
      };

      final response = await http.post(
        Uri.parse('${AuthService.baseUrl}/cuestionarios'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          mounted) {
        Navigator.pop(context, true);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error del servidor (${response.statusCode}): ${response.body}',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error de conexión: $e')));
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Cuestionario'),
        backgroundColor: const Color(0xFF46178F),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _tituloCtrl,
            decoration: const InputDecoration(
              labelText: 'Título del cuestionario',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descripcionCtrl,
            decoration: const InputDecoration(
              labelText: 'Descripción (opcional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String>(
                  initialValue: _areaSeleccionada,
                  decoration: const InputDecoration(
                    labelText: 'Área de Español',
                    border: OutlineInputBorder(),
                  ),
                  items: _areas
                      .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _areaSeleccionada = val);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _tiempoLimite,
                  decoration: const InputDecoration(
                    labelText: 'Tiempo (s)',
                    border: OutlineInputBorder(),
                  ),
                  items: ['10', '15', '20', '30', '45', '60']
                      .map(
                        (t) => DropdownMenuItem(value: t, child: Text('${t}s')),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _tiempoLimite = val);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...List.generate(_preguntas.length, (i) {
            final p = _preguntas[i];
            final opciones = p['opciones'] as List<TextEditingController>;
            final correcta = p['indiceCorrecta'] as int;

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pregunta ${i + 1}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: p['enunciado'] as TextEditingController,
                      decoration: const InputDecoration(
                        labelText: 'Enunciado de la pregunta',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    RadioGroup<int>(
                      groupValue: correcta,
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => p['indiceCorrecta'] = val);
                        }
                      },
                      child: Column(
                        children: List.generate(4, (j) {
                          return Row(
                            children: [
                              Radio<int>(value: j),
                              Expanded(
                                child: TextField(
                                  controller: opciones[j],
                                  decoration: InputDecoration(
                                    labelText: 'Opción ${j + 1}',
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          OutlinedButton.icon(
            onPressed: _agregarPregunta,
            icon: const Icon(Icons.add_circle_outline),
            label: const Text('Agregar otra pregunta'),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _guardando ? null : _guardarCuestionario,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF26890C),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.save),
            label: Text(_guardando ? 'Guardando...' : 'Guardar Cuestionario'),
          ),
        ],
      ),
    );
  }
}
