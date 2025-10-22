enum DetectionClasses { Camisas, Gorros, Pantalones, Zapatos }

extension DetectionClassesExtension on DetectionClasses {
  String get label {
    switch (this) {
      case DetectionClasses.Camisas:
        return "Camisas";
      case DetectionClasses.Gorros:
        return "Gorros";
      case DetectionClasses.Pantalones:
        return "Pantalones";
      case DetectionClasses.Zapatos:
        return "Zapatos";
    }
  }
}
