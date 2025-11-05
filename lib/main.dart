import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:pixelartapp/pixel.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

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
                        accion: () async {
                          List<int> nuevoColor = await enviarComandoAOctave(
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
                            pixeles[row][col] = Color.fromARGB(
                              nuevoColor[0],
                              nuevoColor[1],
                              nuevoColor[2],
                              nuevoColor[3],
                            );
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

  Future<List<int>> enviarComandoAOctave(
    Color pixelnuevo,
    Color pixelfondo,
    Operaciones op,
  ) async {
    String comando;
    StringBuffer res = StringBuffer();
    res.write(
      "A=[${pixelnuevo.r},${pixelnuevo.g},${pixelnuevo.b}];B=[${pixelfondo.r},${pixelfondo.g},${pixelfondo.b}];resultado=",
    );
    switch (op) {
      
      case Operaciones.multiplicacion:
        res.write("A.*B");
        break;
      case Operaciones.adicion:
        res.write("min(A+B,1)");
        break;
      case Operaciones.normal:
        res.write("A");
        break;
      case Operaciones.aclarar:
        res.write("max(A,B)");
        break;
      case Operaciones.oscurecer:
        res.write("min(A,B)");
        break;
      case Operaciones.diferencia:
        res.write("abs(A-B)");
        break;
      case Operaciones.subexposicion:
        res.write("abs(A-B)");
        break;
      case Operaciones.sobreexposicion:
        res.write("abs(A-B)");
        break;
      case Operaciones.superponer:
        res.write("(A<0.5).*(2.*A.*B)+(A>=0.5).*(1-2.*(1-A).*(1-B))");
        break;
    }
    res.write(";disp(resultado*255);");
    comando = res.toString();
    print("comando: $comando");
    var url = Uri.parse('http://localhost:8080/operacion-en-octave');
    var body = jsonEncode({"command": comando});
    try {
      var response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );
      print('Respuesta: ${response.body}');
      final decoded = jsonDecode(response.body);
      final outputStr = decoded['salida'] as String;
      print("decodificado: $outputStr");
final regex = RegExp(r"octave:\d+>\s+((?:\d+(?:\.\d+)?\s+){2}\d+(?:\.\d+)?)");
final match = regex.firstMatch(outputStr.trim());

if (match != null) {
  final numerosStr = match.group(1)!; 
  final numeros = numerosStr
      .trim()
      .split(RegExp(r"\s+")) 
      .map((s) => double.parse(s).round())
      .toList();
  print("numeros: ${numeros}");
      List<int> nuevoColor = numeros.toList();
      nuevoColor.insert(0, 255);
      return nuevoColor; 
} else {
      print("No se encontraron números en la salida.");}
return [0, 0, 0, 0];
    } catch (e) {
      print('Error sending to server: $e');
      return [0, 0, 0, 0];
    }
  }

  Future<void> guardarLienzoEnJSON() async {
    StringBuffer buffer = StringBuffer('[');
    for (int i = 0; i < pixeles.length; i++) {
      buffer.write('[');
      for (int j = 0; j < pixeles[i].length; j++) {
        var pixel = pixeles[i][j];
        buffer.write('${pixel.r} ${pixel.g} ${pixel.b}');
        if (j < pixeles[i].length - 1) buffer.write('; ');
      }
      buffer.write(']');
      if (i < pixeles.length - 1) buffer.write(',\n');
    }
    buffer.write(']');
    String octaveMatrix = buffer.toString();
    print(octaveMatrix);
  }}


