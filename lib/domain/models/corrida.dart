import 'fuente_registro.dart';
import 'ruta.dart';

class Corrida {
  const Corrida({
    required this.id,
    required this.ruta,
    required this.fecha,
    required this.horaRegistrada,
    this.horaBoton,
    required this.diaSemana,
    required this.fuente,
    required this.creadoEn,
    this.editadoEn,
  });

  final String id;
  final Ruta ruta;
  final DateTime fecha; // solo fecha (sin hora)
  final DateTime horaRegistrada; // fecha + hora del paso
  final DateTime? horaBoton;
  final int diaSemana; // DateTime.monday..DateTime.sunday
  final FuenteRegistro fuente;
  final DateTime creadoEn;
  final DateTime? editadoEn;

  Corrida copyWith({
    String? id,
    Ruta? ruta,
    DateTime? fecha,
    DateTime? horaRegistrada,
    DateTime? horaBoton,
    int? diaSemana,
    FuenteRegistro? fuente,
    DateTime? creadoEn,
    DateTime? editadoEn,
  }) {
    return Corrida(
      id: id ?? this.id,
      ruta: ruta ?? this.ruta,
      fecha: fecha ?? this.fecha,
      horaRegistrada: horaRegistrada ?? this.horaRegistrada,
      horaBoton: horaBoton ?? this.horaBoton,
      diaSemana: diaSemana ?? this.diaSemana,
      fuente: fuente ?? this.fuente,
      creadoEn: creadoEn ?? this.creadoEn,
      editadoEn: editadoEn ?? this.editadoEn,
    );
  }
}