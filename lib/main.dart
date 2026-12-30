import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/tarea.dart';
import 'widgets/tarjeta_cristal.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUiOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF090E14),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const MiDiaApp());
}

class MiDiaApp extends StatelessWidget {
  const MiDiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mi Día',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090E14),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF38BDF8),
          secondary: Color(0xFF34D399),
          surface: Color(0xFF111827),
        ),
      ),
      home: const PantallaPrincipal(),
    );
  }
}

class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal>
    with SingleTickerProviderStateMixin {
  int _diaSeleccionado = 0;
  late final AnimationController _pulsoController;
  late final Animation<double> _pulsoAnim;

  final List<String> _etiquetasDias = ['Hoy', 'Mañana', 'Pasado'];

  late final Map<int, List<Tarea>> _agendaPorDia = {
    0: [
      Tarea(
        id: '1',
        titulo: 'Despertar',
        detalle: 'Alarma automática en el Reloj',
        inicio: const TimeOfDay(hour: 7, minute: 30),
        fin: const TimeOfDay(hour: 7, minute: 30),
        tipo: TipoTarea.alarma,
        tieneAlarma: true,
        completada: true,
      ),
      Tarea(
        id: '2',
        titulo: 'Desayunar con calma',
        detalle: 'Comer antes de arrancar el día',
        inicio: const TimeOfDay(hour: 7, minute: 30),
        fin: const TimeOfDay(hour: 7, minute: 50),
        tipo: TipoTarea.comida,
        completada: true,
      ),
      Tarea(
        id: '3',
        titulo: 'Horario de clases',
        detalle: 'Bloque fijo protegido (no se mueve si te atrasas)',
        inicio: const TimeOfDay(hour: 8, minute: 0),
        fin: const TimeOfDay(hour: 12, minute: 30),
        tipo: TipoTarea.clase,
        esFija: true,
      ),
      Tarea(
        id: '4',
        titulo: 'Almuerzo y descanso',
        detalle: 'Recargar energía después de clases',
        inicio: const TimeOfDay(hour: 13, minute: 0),
        fin: const TimeOfDay(hour: 14, minute: 0),
        tipo: TipoTarea.comida,
      ),
      Tarea(
        id: '5',
        titulo: 'Adelantar pendientes y repaso',
        detalle: 'Recordatorio 10 min antes',
        inicio: const TimeOfDay(hour: 15, minute: 30),
        fin: const TimeOfDay(hour: 17, minute: 0),
        tipo: TipoTarea.estudio,
        tieneAlarma: true,
      ),
      Tarea(
        id: '6',
        titulo: 'Resumen de la noche',
        detalle: 'El asistente te preguntará qué planeas para mañana',
        inicio: const TimeOfDay(hour: 21, minute: 0),
        fin: const TimeOfDay(hour: 21, minute: 15),
        tipo: TipoTarea.rutina,
      ),
    ],
    1: [
      Tarea(
        id: 'm1',
        titulo: 'Despertar temprano',
        detalle: 'Alarma programada a las 7:30 AM',
        inicio: const TimeOfDay(hour: 7, minute: 30),
        fin: const TimeOfDay(hour: 7, minute: 30),
        tipo: TipoTarea.alarma,
        tieneAlarma: true,
      ),
      Tarea(
        id: 'm2',
        titulo: 'Desayuno rápido',
        detalle: '20 minutos antes de salir',
        inicio: const TimeOfDay(hour: 7, minute: 30),
        fin: const TimeOfDay(hour: 7, minute: 50),
        tipo: TipoTarea.comida,
      ),
    ],
    2: [],
  };

  List<Tarea> get _tareasActuales => _agendaPorDia[_diaSeleccionado] ?? [];

  @override
  void initState() {
    super.initState();
    _pulsoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _pulsoAnim = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulsoController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulsoController.dispose();
    super.dispose();
  }

  String _saludoSegunHora() {
    final hora = DateTime.now().hour;
    if (hora < 12) return 'Buenos días';
    if (hora < 19) return 'Buenas tardes';
    return 'Buenas noches';
  }

  void _ordenarTareasActuales() {
    _tareasActuales.sort((a, b) => a.minutosInicio.compareTo(b.minutosInicio));
  }

  void _reacomodarPorAtraso(int minutos) {
    int movidas = 0;
    setState(() {
      for (final tarea in _tareasActuales) {
        if (!tarea.completada && !tarea.esFija) {
          tarea.moverMinutos(minutos);
          movidas++;
        }
      }
      _ordenarTareasActuales();
    });

    _mostrarAviso(
      movidas > 0
          ? 'Se corrieron $movidas tareas +$minutos min. Tus horas fijas quedaron intactas.'
          : 'No hay tareas pendientes movibles en este día.',
    );
  }

  void _mostrarAviso(String texto) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto, style: const TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF162230),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color.fromRGBO(255, 255, 255, 0.14)),
        ),
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 105),
      ),
    );
  }

  void _abrirMenuAtraso() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: TarjetaCristal(
          fondoColor: const Color.fromRGBO(15, 23, 36, 0.92),
          borderRadius: 26,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '¿Cuánto te atrasaste?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              const Text(
                'Moveré tus tareas pendientes hacia adelante, pero nunca tocaré tus bloques de clase fija.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _botonTiempoAtraso('+15 min', 15),
                  const SizedBox(width: 10),
                  _botonTiempoAtraso('+30 min', 30),
                  const SizedBox(width: 10),
                  _botonTiempoAtraso('+1 hora', 60),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _botonTiempoAtraso(String label, int minutos) {
    return Expanded(
      child: TarjetaCristal(
        padding: const EdgeInsets.symmetric(vertical: 14),
        borderRadius: 16,
        fondoColor: const Color.fromRGBO(56, 189, 248, 0.14),
        bordeColor: const Color.fromRGBO(56, 189, 248, 0.35),
        onTap: () {
          Navigator.pop(context);
          _reacomodarPorAtraso(minutos);
        },
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF7DD3FC),
            ),
          ),
        ),
      ),
    );
  }

  void _abrirInfoFotoHorario() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: TarjetaCristal(
          fondoColor: const Color.fromRGBO(15, 23, 36, 0.92),
          borderRadius: 26,
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.camera_alt_rounded, color: Color(0xFF38BDF8)),
                  SizedBox(width: 10),
                  Text(
                    'Foto de tu horario de clases',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Este botón quedará activo en la Fase 2. Vas a poder subir la foto de tu horario semanal para que la IA lea tus materias, horas de salida y las guarde como bloques fijos.',
                style: TextStyle(color: Colors.white70, height: 1.45),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF38BDF8),
                    foregroundColor: const Color(0xFF06131F),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Entendido',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _abrirAsistenteOTarea() async {
    final nueva = await showModalBottomSheet<Tarea>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _HojaNuevaTarea(),
    );

    if (nueva != null) {
      setState(() {
        _agendaPorDia[_diaSeleccionado] ??= [];
        _agendaPorDia[_diaSeleccionado]!.add(nueva);
        _ordenarTareasActuales();
      });
      _mostrarAviso('Agregado: ${nueva.titulo} a las ${nueva.horaInicioTexto}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tareas = _tareasActuales;
    final completadas = tareas.where((t) => t.completada).length;
    final progreso = tareas.isEmpty ? 0.0 : completadas / tareas.length;

    return Scaffold(
      body: Stack(
        children: [
          // Fondo atmosférico oscuro limpio (sin tonos recargados)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF080D14),
                  Color(0xFF0F1A28),
                  Color(0xFF091018),
                ],
              ),
            ),
          ),

          // Destellos suaves detrás del cristal para que se note la transparencia
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 240,
              height: 240,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color.fromRGBO(56, 189, 248, 0.22),
                    Color.fromRGBO(56, 189, 248, 0.0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 90,
            left: -70,
            child: Container(
              width: 230,
              height: 230,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color.fromRGBO(52, 211, 153, 0.16),
                    Color.fromRGBO(52, 211, 153, 0.0),
                  ],
                ),
              ),
            ),
          ),

          // Contenido principal
          SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Encabezado
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _saludoSegunHora(),
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tareas.isEmpty
                                ? 'Día libre por ahora'
                                : '$completadas de ${tareas.length} bloques listos',
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                      TarjetaCristal(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        borderRadius: 18,
                        child: Row(
                          children: [
                            const Icon(
                              Icons.notifications_active_rounded,
                              size: 16,
                              color: Color(0xFF38BDF8),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${(progreso * 100).round()}%',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Barra de progreso sutil
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 5,
                      color: const Color.fromRGBO(255, 255, 255, 0.08),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AnimatedFractionallySizedBox(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                          widthFactor: progreso,
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xFF38BDF8), Color(0xFF34D399)],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Selector de días
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: List.generate(_etiquetasDias.length, (index) {
                      final activo = _diaSeleccionado == index;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: index == _etiquetasDias.length - 1 ? 0 : 10,
                          ),
                          child: TarjetaCristal(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            borderRadius: 16,
                            fondoColor: activo
                                ? const Color.fromRGBO(56, 189, 248, 0.18)
                                : const Color.fromRGBO(255, 255, 255, 0.05),
                            bordeColor: activo
                                ? const Color.fromRGBO(56, 189, 248, 0.45)
                                : const Color.fromRGBO(255, 255, 255, 0.10),
                            onTap: () => setState(() => _diaSeleccionado = index),
                            child: Center(
                              child: Text(
                                _etiquetasDias[index],
                                style: TextStyle(
                                  fontWeight: activo
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: activo ? Colors.white : Colors.white60,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 14),

                // Línea de tiempo
                Expanded(
                  child: tareas.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: TarjetaCristal(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.calendar_month_rounded,
                                    size: 42,
                                    color: Color(0xFF38BDF8),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Nada agendado todavía',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Toca el botón central para empezar a armar este día.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.white60),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(18, 6, 18, 130),
                          itemCount: tareas.length,
                          itemBuilder: (context, index) {
                            final tarea = tareas[index];
                            final esUltima = index == tareas.length - 1;
                            return _FilaLineaDeTiempo(
                              tarea: tarea,
                              esUltima: esUltima,
                              onToggle: () {
                                setState(() {
                                  tarea.completada = !tarea.completada;
                                });
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),

          // Barra flotante de cristal abajo
          Positioned(
            left: 18,
            right: 18,
            bottom: 22,
            child: TarjetaCristal(
              borderRadius: 28,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              fondoColor: const Color.fromRGBO(13, 21, 32, 0.78),
              bordeColor: const Color.fromRGBO(255, 255, 255, 0.14),
              blur: 18,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _BotonDock(
                    icono: Icons.camera_alt_rounded,
                    etiqueta: 'Horario',
                    onTap: _abrirInfoFotoHorario,
                  ),
                  ScaleTransition(
                    scale: _pulsoAnim,
                    child: GestureDetector(
                      onTap: _abrirAsistenteOTarea,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF38BDF8), Color(0xFF0EA5E9)],
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color.fromRGBO(56, 189, 248, 0.35),
                              blurRadius: 16,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.mic_rounded,
                              color: Color(0xFF06131F),
                              size: 22,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Agendar',
                              style: TextStyle(
                                color: Color(0xFF06131F),
                                fontWeight: FontWeight.w800,
                                fontSize: 14.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _BotonDock(
                    icono: Icons.update_rounded,
                    etiqueta: 'Me atrasé',
                    onTap: _abrirMenuAtraso,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaLineaDeTiempo extends StatelessWidget {
  final Tarea tarea;
  final bool esUltima;
  final VoidCallback onToggle;

  const _FilaLineaDeTiempo({
    required this.tarea,
    required this.esUltima,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final acento = tarea.colorAcento;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Columna izquierda: hora + línea vertical
          SizedBox(
            width: 66,
            child: Column(
              children: [
                const SizedBox(height: 14),
                Text(
                  tarea.horaInicioTexto.replaceAll(' ', '\n'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                    color: tarea.completada ? Colors.white38 : Colors.white70,
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tarea.completada
                        ? const Color(0xFF34D399)
                        : acento,
                    boxShadow: [
                      BoxShadow(
                        color: tarea.completada
                            ? const Color.fromRGBO(52, 211, 153, 0.45)
                            : const Color.fromRGBO(56, 189, 248, 0.35),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
                if (!esUltima)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(255, 255, 255, 0.12),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Columna derecha: tarjeta de cristal
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 220),
                opacity: tarea.completada ? 0.58 : 1.0,
                child: TarjetaCristal(
                  onTap: onToggle,
                  padding: const EdgeInsets.all(15),
                  borderRadius: 22,
                  fondoColor: tarea.completada
                      ? const Color.fromRGBO(255, 255, 255, 0.03)
                      : const Color.fromRGBO(255, 255, 255, 0.065),
                  bordeColor: tarea.esFija
                      ? const Color.fromRGBO(56, 189, 248, 0.35)
                      : const Color.fromRGBO(255, 255, 255, 0.12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color.fromRGBO(255, 255, 255, 0.07),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(tarea.icono, color: acento, size: 18),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tarea.titulo,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    decoration: tarea.completada
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  tarea.detalle,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.white60,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: tarea.completada
                                  ? const Color(0xFF34D399)
                                  : Colors.transparent,
                              border: Border.all(
                                color: tarea.completada
                                    ? const Color(0xFF34D399)
                                    : Colors.white30,
                                width: 1.6,
                              ),
                            ),
                            child: tarea.completada
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 15,
                                    color: Color(0xFF06131F),
                                  )
                                : null,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _EtiquetaChip(
                            icono: Icons.access_time_rounded,
                            texto: tarea.duracionMinutos == 0
                                ? tarea.horaInicioTexto
                                : '${tarea.horaInicioTexto} - ${tarea.horaFinTexto}',
                          ),
                          _EtiquetaChip(
                            texto: tarea.textoDuracion,
                            colorTexto: acento,
                          ),
                          if (tarea.esFija)
                            const _EtiquetaChip(
                              icono: Icons.lock_outline_rounded,
                              texto: 'Fija',
                              colorTexto: Color(0xFF7DD3FC),
                            ),
                          if (tarea.tieneAlarma)
                            const _EtiquetaChip(
                              icono: Icons.alarm_rounded,
                              texto: 'Alarma',
                              colorTexto: Color(0xFFFBBF24),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EtiquetaChip extends StatelessWidget {
  final IconData? icono;
  final String texto;
  final Color colorTexto;

  const _EtiquetaChip({
    this.icono,
    required this.texto,
    this.colorTexto = Colors.white70,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icono != null) ...[
            Icon(icono, size: 12.5, color: colorTexto),
            const SizedBox(width: 4),
          ],
          Text(
            texto,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: colorTexto,
            ),
          ),
        ],
      ),
    );
  }
}

class _BotonDock extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final VoidCallback onTap;

  const _BotonDock({
    required this.icono,
    required this.etiqueta,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, color: Colors.white70, size: 22),
            const SizedBox(height: 3),
            Text(
              etiqueta,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HojaNuevaTarea extends StatefulWidget {
  const _HojaNuevaTarea();

  @override
  State<_HojaNuevaTarea> createState() => _HojaNuevaTareaState();
}

class _HojaNuevaTareaState extends State<_HojaNuevaTarea> {
  final _tituloCtrl = TextEditingController();
  final _detalleCtrl = TextEditingController();
  TimeOfDay _inicio = TimeOfDay.now();
  int _duracionMin = 30;
  TipoTarea _tipo = TipoTarea.personal;
  bool _esFija = false;
  bool _tieneAlarma = true;

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _detalleCtrl.dispose();
    super.dispose();
  }

  Future<void> _elegirHora() async {
    final elegida = await showTimePicker(
      context: context,
      initialTime: _inicio,
    );
    if (elegida != null) {
      setState(() => _inicio = elegida);
    }
  }

  void _guardar() {
    final titulo = _tituloCtrl.text.trim();
    if (titulo.isEmpty) return;

    final totalFin = (_inicio.hour * 60 + _inicio.minute + _duracionMin) % (24 * 60);
    final fin = TimeOfDay(hour: totalFin ~/ 60, minute: totalFin % 60);

    final nueva = Tarea(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      titulo: titulo,
      detalle: _detalleCtrl.text.trim().isEmpty
          ? 'Agregado manualmente'
          : _detalleCtrl.text.trim(),
      inicio: _inicio,
      fin: fin,
      tipo: _tipo,
      esFija: _esFija,
      tieneAlarma: _tieneAlarma,
    );

    Navigator.pop(context, nueva);
  }

  @override
  Widget build(BuildContext context) {
    final teclado = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 20 + teclado),
      child: TarjetaCristal(
        fondoColor: const Color.fromRGBO(14, 22, 34, 0.94),
        borderRadius: 28,
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Agregar a tu línea de tiempo',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: Colors.white60),
                  ),
                ],
              ),
              const Text(
                'Fase 1: prueba agregando bloques aquí. En la Fase 2 solo tendrás que hablarlo.',
                style: TextStyle(color: Colors.white60, fontSize: 12.5),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _tituloCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Ej: Desayunar, estudiar física, ir al gym...',
                  filled: true,
                  fillColor: const Color.fromRGBO(255, 255, 255, 0.06),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _detalleCtrl,
                decoration: InputDecoration(
                  hintText: 'Nota corta (opcional)',
                  filled: true,
                  fillColor: const Color.fromRGBO(255, 255, 255, 0.06),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TarjetaCristal(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      borderRadius: 14,
                      onTap: _elegirHora,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 18,
                            color: Color(0xFF38BDF8),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            Tarea.formatearHora(_inicio),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(255, 255, 255, 0.06),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color.fromRGBO(255, 255, 255, 0.12),
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _duracionMin,
                          dropdownColor: const Color(0xFF132030),
                          items: const [
                            DropdownMenuItem(value: 0, child: Text('Solo alarma')),
                            DropdownMenuItem(value: 20, child: Text('20 min')),
                            DropdownMenuItem(value: 30, child: Text('30 min')),
                            DropdownMenuItem(value: 60, child: Text('1 hora')),
                            DropdownMenuItem(value: 120, child: Text('2 horas')),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _duracionMin = v);
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: TipoTarea.values.map((t) {
                  final activo = _tipo == t;
                  return ChoiceChip(
                    label: Text(
                      Tarea(
                        id: '',
                        titulo: '',
                        detalle: '',
                        inicio: _inicio,
                        fin: _inicio,
                        tipo: t,
                      ).etiquetaTipo,
                    ),
                    selected: activo,
                    onSelected: (_) => setState(() => _tipo = t),
                    selectedColor: const Color.fromRGBO(56, 189, 248, 0.25),
                    backgroundColor: const Color.fromRGBO(255, 255, 255, 0.05),
                    side: BorderSide(
                      color: activo
                          ? const Color(0xFF38BDF8)
                          : const Color.fromRGBO(255, 255, 255, 0.12),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: CheckboxListTile(
                      value: _esFija,
                      onChanged: (v) => setState(() => _esFija = v ?? false),
                      title: const Text('Hora fija', style: TextStyle(fontSize: 13)),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ),
                  Expanded(
                    child: CheckboxListTile(
                      value: _tieneAlarma,
                      onChanged: (v) => setState(() => _tieneAlarma = v ?? false),
                      title: const Text('Alarma', style: TextStyle(fontSize: 13)),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _guardar,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: const Color(0xFF38BDF8),
                    foregroundColor: const Color(0xFF06131F),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Guardar en el día',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
