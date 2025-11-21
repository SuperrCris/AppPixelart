import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:pixelartapp/pixel.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

void main() {
  runApp(MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<StatefulWidget> createState() => Lienzo();
}

enum Operaciones {
  normal,
  multiplicacion,
  adicion,
  aclarar,
  oscurecer,
  diferencia,
  subexposicion,
  sobreexposicion,
  superponer,
}

class Lienzo extends State<MainApp> {
  List<int> coloractual = [255, 255, 255];
  static const int gridSize = 24;
  List<List<Color>> pixeles = List.generate(
    gridSize,
    (_) => List.generate(gridSize, (_) => Color.fromARGB(255, 255, 255, 255)),
  );

  Operaciones _selectedOperacion = Operaciones.normal;
  List<Map<String, dynamic>> notificationHistory = [];
  int brushSize = 1;
  TextEditingController brushController = TextEditingController(text: '1');

  @override
  void initState() {
    super.initState();
  }

  void _removeNotification(String id) {
    setState(() {
      notificationHistory.removeWhere((n) => n['id'] == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        textTheme: TextTheme(
          bodyLarge: TextStyle(color: Colors.black),
          bodyMedium: TextStyle(color: Colors.black),
          bodySmall: TextStyle(color: Colors.black),
        ),
      ),
      home: Stack(
        children: [
          Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Color actual: ', style: TextStyle(color: Colors.black)),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black, width: 2),
                            color: Color.fromARGB(
                              255,
                              coloractual[0],
                              coloractual[1],
                              coloractual[2],
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'RGB(${coloractual[0]},${coloractual[1]},${coloractual[2]})',
                          style: TextStyle(color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      DropdownButton<Operaciones>(
                        value: _selectedOperacion,
                        items: Operaciones.values.map((op) {
                          return DropdownMenuItem<Operaciones>(
                            value: op,
                            child: Text(op.toString().split('.').last),
                          );
                        }).toList(),
                        onChanged: (Operaciones? newValue) {
                          setState(() {
                            _selectedOperacion = newValue!;
                          });
                        },
                      ),
                      SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: exportarLienzo,
                        child: Text('Exportar'),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 500,
                    width: 500,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black),
                      ),
                      child: GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: gridSize,
                        ),
                        padding: EdgeInsets.all(0),
                        itemCount: gridSize * gridSize,
                        itemBuilder: (context, index) {
                          int row = index ~/ gridSize;
                          int col = index % gridSize;
                          return Pixel(
                            color: pixeles[row][col],
                            index: index,
                            accion: () {
                              Color colorNuevo = Color.fromARGB(
                                255,
                                coloractual[0],
                                coloractual[1],
                                coloractual[2],
                              );

                              // Apply brush to multiple pixels
                              List<List<int>> affectedPixels = [];
                              int halfBrush = brushSize ~/ 2;
                              
                              for (int i = -halfBrush; i <= halfBrush; i++) {
                                for (int j = -halfBrush; j <= halfBrush; j++) {
                                  int newRow = row + i;
                                  int newCol = col + j;
                                  if (newRow >= 0 && newRow < gridSize && newCol >= 0 && newCol < gridSize) {
                                    affectedPixels.add([newRow, newCol]);
                                  }
                                }
                              }

                              // Show notification only for center pixel
                              Color colorAnterior = pixeles[row][col];
                              Color resultado = aplicarOperacion(
                                colorNuevo,
                                colorAnterior,
                                _selectedOperacion,
                              );

                              Widget operacion = getOperacionString(
                                colorNuevo,
                                colorAnterior,
                                resultado,
                                _selectedOperacion,
                              );
                              String notificationId = DateTime.now()
                                  .millisecondsSinceEpoch
                                  .toString();

                              setState(() {
                                // Paint all affected pixels
                                for (var coords in affectedPixels) {
                                  Color pixelAnterior = pixeles[coords[0]][coords[1]];
                                  pixeles[coords[0]][coords[1]] = aplicarOperacion(
                                    colorNuevo,
                                    pixelAnterior,
                                    _selectedOperacion,
                                  );
                                }

                                notificationHistory.insert(0, {
                                  'id': notificationId,
                                  'message': operacion,
                                });
                                if (notificationHistory.length > 5) {
                                  notificationHistory.removeLast();
                                }
                              });

                              Future.delayed(Duration(seconds: 10), () {
                                _removeNotification(notificationId);
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Color Picker at bottom-right
          Positioned(
            right: 16,
            bottom: 16,
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 255,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Selector de Color',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Tamaño:', style: TextStyle(color: Colors.black,fontSize: 12), ),
                      SizedBox(width: 8),
                      SizedBox(
                        width: 50,
                        height: 30,
                        child: TextField(
                          controller: brushController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                          ),
                          onChanged: (value) {
                            int? size = int.tryParse(value);
                            if (size != null && size > 0 && size <= 10) {
                              setState(() {
                                brushSize = size;
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  ColorPicker(
                    portraitOnly: true,
                    
                    pickerColor: Color.fromARGB(
                      255,
                      coloractual[0],
                      coloractual[1],
                      coloractual[2],
                    ),
                    onColorChanged: (Color color) {
                      setState(() {
                        coloractual = [color.red, color.green, color.blue];
                      });
                    },
                    pickerAreaHeightPercent: 0.7,
                    displayThumbColor: true,
                    enableAlpha: false,
                    labelTypes: [],
                  ),
                ],
              ),
            ),
            ),
          ),
          // Notification Overlay at bottom-left
          Positioned(
            left: 16,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: notificationHistory
                  .map(
                    (notification) => Container(
                      margin: EdgeInsets.only(top: 4),
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(221, 246, 254, 255),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: notification['message'],
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Color aplicarOperacion(Color pixelnuevo, Color pixelfondo, Operaciones op) {
    double r1 = pixelnuevo.r;
    double g1 = pixelnuevo.g;
    double b1 = pixelnuevo.b;

    double r2 = pixelfondo.r;
    double g2 = pixelfondo.g;
    double b2 = pixelfondo.b;

    double resultR, resultG, resultB;

    switch (op) {
      case Operaciones.multiplicacion:
        resultR = r1 * r2;
        resultG = g1 * g2;
        resultB = b1 * b2;
        break;
      case Operaciones.adicion:
        resultR = math.min(r1 + r2, 1.0);
        resultG = math.min(g1 + g2, 1.0);
        resultB = math.min(b1 + b2, 1.0);
        break;
      case Operaciones.normal:
        resultR = r1;
        resultG = g1;
        resultB = b1;
        break;
      case Operaciones.aclarar:
        resultR = math.max(r1, r2);
        resultG = math.max(g1, g2);
        resultB = math.max(b1, b2);
        break;
      case Operaciones.oscurecer:
        resultR = math.min(r1, r2);
        resultG = math.min(g1, g2);
        resultB = math.min(b1, b2);
        break;
      case Operaciones.diferencia:
        resultR = (r1 - r2).abs();
        resultG = (g1 - g2).abs();
        resultB = (b1 - b2).abs();
        break;
      case Operaciones.subexposicion:
        resultR = r2 == 1.0 ? 1.0 : math.min(r1 / (1.0 - r2), 1.0);
        resultG = g2 == 1.0 ? 1.0 : math.min(g1 / (1.0 - g2), 1.0);
        resultB = b2 == 1.0 ? 1.0 : math.min(b1 / (1.0 - b2), 1.0);
        break;
      case Operaciones.sobreexposicion:
        resultR = r1 == 0.0 ? 0.0 : math.max(1.0 - (1.0 - r2) / r1, 0.0);
        resultG = g1 == 0.0 ? 0.0 : math.max(1.0 - (1.0 - g2) / g1, 0.0);
        resultB = b1 == 0.0 ? 0.0 : math.max(1.0 - (1.0 - b2) / b1, 0.0);
        break;
      case Operaciones.superponer:
        resultR = r1 < 0.5 ? 2 * r1 * r2 : 1 - 2 * (1 - r1) * (1 - r2);
        resultG = g1 < 0.5 ? 2 * g1 * g2 : 1 - 2 * (1 - g1) * (1 - g2);
        resultB = b1 < 0.5 ? 2 * b1 * b2 : 1 - 2 * (1 - b1) * (1 - b2);
        break;
    }

    return Color.fromARGB(
      255,
      (resultR * 255).round().clamp(0, 255),
      (resultG * 255).round().clamp(0, 255),
      (resultB * 255).round().clamp(0, 255),
    );
  }

  void exportarLienzo() {
    StringBuffer buffer = StringBuffer('[\n');
    for (int i = 0; i < pixeles.length; i++) {
      buffer.write('  [');
      for (int j = 0; j < pixeles[i].length; j++) {
        var pixel = pixeles[i][j];
        buffer.write(
          '${(pixel.r * 255).round()}, ${(pixel.g * 255).round()}, ${(pixel.b * 255).round()}',
        );
        if (j < pixeles[i].length - 1) buffer.write(', ');
      }
      buffer.write(']');
      if (i < pixeles.length - 1) buffer.write(',');
      buffer.write('\n');
    }
    buffer.write(']');
    print('Canvas exported:');
    print(buffer.toString());
  }

  Widget getOperacionString(
    Color nuevo,
    Color anterior,
    Color resultado,
    Operaciones op,
  ) {
    int r1 = (nuevo.r * 255).round();
    int g1 = (nuevo.g * 255).round();
    int b1 = (nuevo.b * 255).round();

    int r2 = (anterior.r * 255).round();
    int g2 = (anterior.g * 255).round();
    int b2 = (anterior.b * 255).round();

    int rr = (resultado.r * 255).round();
    int gr = (resultado.g * 255).round();
    int br = (resultado.b * 255).round();

    Widget wR1 = pixelInfo(r1, g1, b1);
    Widget wR2 = pixelInfo(r2, g2, b2);
    Widget wRRes = pixelInfo(rr, gr, br);

    switch (op) {
      case Operaciones.multiplicacion:
        return Row(
          spacing: 8,
          children: [
            wR1,
            const Text("*", style: TextStyle(color: Colors.black)),
            wR2,
            const Text('=', style: TextStyle(color: Colors.black)),
            wRRes,
          ],
        );

      case Operaciones.adicion:
        return Row(
          spacing: 8,
          children: [
            wR1,
            const Text("+", style: TextStyle(color: Colors.black)),
            wR2,
            const Text('=', style: TextStyle(color: Colors.black)),
            wRRes,
          ],
        );
      case Operaciones.normal:
        return Row(
          spacing: 8,
          children: [
            wR1,
            wR2,
            const Text('=', style: TextStyle(color: Colors.black)),
            wRRes,
          ],
        );
      case Operaciones.aclarar:
        return Row(
          spacing: 8,
          children: [
             Text('max(', style: TextStyle(color: Colors.black, decoration: TextDecoration.none), ),
            wR1,
             Text(',', style: TextStyle(color: Colors.black, decoration: TextDecoration.none  )),
            wR2,
             Text(')', style: TextStyle(color: Colors.black, decoration: TextDecoration.none)),
             Text('=', style: TextStyle(color: Colors.black, decoration: TextDecoration.none)),
            wRRes,
          ],
        );
      case Operaciones.oscurecer:
        return Row(
          spacing: 8,
          children: [
            const Text('min(', style: TextStyle(color: Colors.black)),
            wR1,
            const Text(',', style: TextStyle(color: Colors.black)),
            wR2,
            const Text(')', style: TextStyle(color: Colors.black)),
            const Text('=', style: TextStyle(color: Colors.black)),
            wRRes,
          ],
        );
      case Operaciones.diferencia:
        return Row(
          spacing: 8,
          children: [
            const Text('|', style: TextStyle(color: Colors.black)),
            wR1,
            const Text('-', style: TextStyle(color: Colors.black)),
            wR2,
            const Text('|', style: TextStyle(color: Colors.black)),
            const Text('=', style: TextStyle(color: Colors.black)),
            wRRes,
          ],
        );
      case Operaciones.subexposicion:
        return Row(
          spacing: 8,
          children: [
            wR1,
            const Text('÷', style: TextStyle(color: Colors.black)),
            const Text('(1-', style: TextStyle(color: Colors.black)),
            wR2,
            const Text(')', style: TextStyle(color: Colors.black)),
            const Text('=', style: TextStyle(color: Colors.black)),
            wRRes,
          ],
        );
      case Operaciones.sobreexposicion:
        return Row(
          spacing: 8,
          children: [
            const Text('1-(1-', style: TextStyle(color: Colors.black)),
            wR2,
            const Text(')÷', style: TextStyle(color: Colors.black)),
            wR1,
            const Text('=', style: TextStyle(color: Colors.black)),
            wRRes,
          ],
        );
      case Operaciones.superponer:
        return Row(
          spacing: 8,
          children: [
            const Text('overlay(', style: TextStyle(color: Colors.black)),
            wR1,
            const Text(',', style: TextStyle(color: Colors.black)),
            wR2,
            const Text(')', style: TextStyle(color: Colors.black)),
            const Text('=', style: TextStyle(color: Colors.black)),
            wRRes,
          ],
        );
    }
  }
}

Widget pixelInfo(int r, int g, int b) {
  double tam = 60;
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Container(height: tam, width: tam, color: Color.fromARGB(255, r, g, b)),
      Text("($r,$g,$b)", style: TextStyle(color: Colors.black, fontSize: 12)),
    ],
  );
}
