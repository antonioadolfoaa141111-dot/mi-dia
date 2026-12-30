import 'package:flutter/material.dart';

enum TipoTarea {
  alarma,
  clase,
  comida,
  estudio,
  rutina,
  personal,
}

class Tarea {
  final String id;
  final String titulo;
  final String detalle;
  TimeOfDay inicio;
  TimeOfDay fin;
  final TipoTarea tipo;
  final bool esFija;
  final bool tieneAlarma;
  bool completada;

  Tarea({
    required this.id,
    required this.titulo,
    required this.detalle,
    required this.inicio,
    required this.fin,
    required this.tipo,
    this.esFija = false,
    this.tieneAlarma = false,
    this.completada = false,
  });

  int get minutosInicio => inicio.hour * 60 + inicio.minute;
  int get minutosFin => fin.hour * 60 + fin.minute;

  int get duracionMinutos {
    final diff = minutosFin - minutosInicio;
    return diff > 0 ? diff : 0;
  }

  String get textoDuracion {
    final mins = duracionMinutos;
    if (mins == 0) return 'Alarma';
    if (mins < 60) return '$mins min';
    final horas = mins ~/ 60;
    final resto = mins % 60;
    return resto == 0 ? '${horas}h' : '${horas}h ${resto}m';
  }

  String get horaInicioTexto => formatearHora(inicio);
  String get horaFinTexto => formatearHora(fin);

  static String formatearHora(TimeOfDay t) {
    final hora12 = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final min = t.minute.toString().padLeft(2, '0');
    final amPm = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hora12:$min $amPm';
  }

  void moverMinutos(int extra) {
    inicio = _sumarMinutos(inicio, extra);
    fin = _sumarMinutos(fin, extra);
  }

  static TimeOfDay _sumarMinutos(TimeOfDay hora, int extra) {
    final total = (hora.hour * 60 + hora.minute + extra) % (24 * 60);
    return TimeOfDay(hour: total ~/ 60, minute: total % 60);
  }

  Color get colorAcento {
    switch (tipo) {
      case TipoTarea.alarma:
        return const Color(0xFFF59E0B); // Ámbar cálido
      case TipoTarea.clase:
        return const Color(0xFF38BDF8); // Azul cielo
      case TipoTarea.comida:
        return const Color(0xFF34D399); // Verde menta
      case TipoTarea.estudio:
        return const Color(0xFF60A5FA); // Azul claro
      case TipoTarea.rutina:
        return const Color(0xFF2DD4BF); // Turquesa suave
      case TipoTarea.personal:
        return const Color(0xFF94A3B8); // Gris acero limpio
    }
  }

  IconData get icono {
    switch (tipo) {
      case TipoTarea.alarma:
        return Icons.alarm_rounded;
      case TipoTarea.clase:
        return Icons.school_rounded;
      case TipoTarea.comida:
        return Icons.restaurant_rounded;
      case TipoTarea.estudio:
        return Icons.menu_book_rounded;
      case TipoTarea.rutina:
        return Icons.repeat_rounded;
      case TipoTarea.personal:
        return Icons.bolt_rounded;
    }
  }

  String get etiquetaTipo {
    switch (tipo) {
      case TipoTarea.alarma:
        return 'Despertar';
      case TipoTarea.clase:
        return 'Clase fija';
      case TipoTarea.comida:
        return 'Comida';
      case TipoTarea.estudio:
        return 'Estudio';
      case TipoTarea.rutina:
        return 'Rutina';
      case TipoTarea.personal:
        return 'Personal';
    }
  }
}
