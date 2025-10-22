import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'classes.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class Classifier {

  late Interpreter _interpreter;
  static const String modelFile = "assets/model.tflite";

  Future<void> loadModel({Interpreter? interpreter}) async {
    try {
      _interpreter = interpreter ??
          await Interpreter.fromAsset(
            modelFile,
            options: InterpreterOptions()..threads = 4,
          );

      _interpreter.allocateTensors();
    } catch (e) {
      print("Error while creating interpreter: $e");
    }
  }

  Interpreter get interpreter => _interpreter;

  Future<DetectionClasses> predict(img.Image image) async {
    img.Image resizedImage = img.copyResize(image, width: 400, height: 400);

    Float32List inputBytes = Float32List(1 * 400 * 400 * 3);
    int pixelIndex = 0;
    for (int y = 0; y < resizedImage.height; y++) {
      for (int x = 0; x < resizedImage.width; x++) {
        img.Pixel pixel = resizedImage.getPixel(x, y);
        // SIN normalizar - el modelo lo hace internamente
        inputBytes[pixelIndex++] = pixel.r.toDouble();
        inputBytes[pixelIndex++] = pixel.g.toDouble();
        inputBytes[pixelIndex++] = pixel.b.toDouble();
      }
    }

    final output = Float32List(1 * 4).reshape([1, 4]);
    final input = inputBytes.reshape([1, 400, 400, 3]);

    interpreter.run(input, output);

    final predictionResult = output[0] as List<double>;

    // DEBUG: Imprime las probabilidades
    print("Predicciones: $predictionResult");
    print("Clases: ${DetectionClasses.values.map((e) => e.label).toList()}");

    double maxElement = predictionResult.reduce(
          (double maxElement, double element) =>
      element > maxElement ? element : maxElement,
    );

    int predictedIndex = predictionResult.indexOf(maxElement);
    print("Predicción: ${DetectionClasses.values[predictedIndex].label} con ${(maxElement * 100).toStringAsFixed(2)}% de probabilidad");

    return DetectionClasses.values[predictedIndex];
  }
}
