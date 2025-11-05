import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:pixelartapp/pixel.dart';

void main() {
  runApp(MainApp());
}

class MainApp extends StatefulWidget {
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
  static const int gridSize = 16;
  List<List<Color>> pixeles = List.generate(
    gridSize,
    (_) => List.generate(gridSize, (_) => Color.fromARGB(255, 255, 255, 255)),
  );

  Operaciones _selectedOperacion = Operaciones.normal;

  @override
  void initState() {
    super.initState();
  }

  TextEditingController rcontroller = TextEditingController();
  TextEditingController gcontroller = TextEditingController();
  TextEditingController bcontroller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 50,
                width: 450,
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black),
                        color: Color.fromARGB(
                          255,
                          coloractual[0],
                          coloractual[1],
                          coloractual[2],
                        ),
                      ),
                      width: 50,
                      height: 50,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: rcontroller,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: 'Rojo',
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: gcontroller,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: 'Verde',
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: bcontroller,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: 'Azul',
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          coloractual = [
                            int.parse(rcontroller.text),
                            int.parse(gcontroller.text),
                            int.parse(bcontroller.text),
                          ];
                          print("color actual es $coloractual");
                        });
                      },
                      child: Icon(Icons.refresh),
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
                height: 300,
                width: 300,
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
                          Color nuevoColor = aplicarOperacion(
                            Color.fromARGB(
                              255,
                              coloractual[0],
                              coloractual[1],
                              coloractual[2],
                            ),
                            pixeles[row][col],
                            _selectedOperacion,
                          );
                          setState(() {
                            pixeles[row][col] = nuevoColor;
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
    );
  }

  Color aplicarOperacion(Color pixelnuevo, Color pixelfondo, Operaciones op) {
    // Normalize colors to 0-1 range for calculations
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
        resultR = (r1 - r2).abs();
        resultG = (g1 - g2).abs();
        resultB = (b1 - b2).abs();
        break;
      case Operaciones.sobreexposicion:
        resultR = (r1 - r2).abs();
        resultG = (g1 - g2).abs();
        resultB = (b1 - b2).abs();
        break;
      case Operaciones.superponer:
        resultR = r1 < 0.5 ? 2 * r1 * r2 : 1 - 2 * (1 - r1) * (1 - r2);
        resultG = g1 < 0.5 ? 2 * g1 * g2 : 1 - 2 * (1 - g1) * (1 - g2);
        resultB = b1 < 0.5 ? 2 * b1 * b2 : 1 - 2 * (1 - b1) * (1 - b2);
        break;
    }
    
    // Convert back to 0-255 range and create Color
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
        buffer.write('${(pixel.r * 255).round()}, ${(pixel.g * 255).round()}, ${(pixel.b * 255).round()}');
        if (j < pixeles[i].length - 1) buffer.write(', ');
      }
      buffer.write(']');
      if (i < pixeles.length - 1) buffer.write(',');
      buffer.write('\n');
    }
    buffer.write(']');
    print('Canvas exported:');
    print(buffer.toString());
  }}


