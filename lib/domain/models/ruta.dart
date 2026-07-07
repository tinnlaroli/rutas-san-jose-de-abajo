enum Ruta {
  barreal,
  santaElena;

  String get dbValue => switch (this) {
        Ruta.barreal => 'barreal',
        Ruta.santaElena => 'santa_elena',
      };

  static Ruta fromDb(String value) => switch (value) {
        'barreal' => Ruta.barreal,
        'santa_elena' => Ruta.santaElena,
        _ => throw ArgumentError('Ruta desconocida: $value'),
      };

  String get etiqueta => switch (this) {
        Ruta.barreal => 'Barreal',
        Ruta.santaElena => 'Santa Elena',
      };
}