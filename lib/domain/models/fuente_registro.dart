enum FuenteRegistro {
  boton,
  manual,
  referido;

  String get dbValue => name;

  static FuenteRegistro fromDb(String value) =>
      FuenteRegistro.values.firstWhere((f) => f.name == value);
}