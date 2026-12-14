import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'anel.dart';
import 'config.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PomodoroApp());
}

class PomodoroApp extends StatelessWidget {
  const PomodoroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pomodoro Neon',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.dark, useMaterial3: true, colorSchemeSeed: const Color(0xFF00E5FF)),
      home: const TelaPomodoro(),
    );
  }
}

class TelaPomodoro extends StatefulWidget {
  const TelaPomodoro({super.key});

  @override
  State<TelaPomodoro> createState() => _TelaPomodoroState();
}

class _TelaPomodoroState extends State<TelaPomodoro> {
  Config cfg = Config();
  Modo modo = Modo.foco;
  late int restante = cfg.segundos(modo); // segundos que faltam
  bool rodando = false;
  bool flash = false;
  DateTime? fim;
  Timer? timer;
  int focosNoCiclo = 0; // focos concluídos desde a última pausa longa
  int hoje = 0; // pomodoros concluídos hoje
  SharedPreferences? prefs;

  Paleta get p => paletas[cfg.paleta % paletas.length];
  int get total => cfg.segundos(modo);
  double get progresso => total == 0 ? 0 : 1 - restante / total;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final sp = await SharedPreferences.getInstance();
    final c = Config.carregar(sp);
    final dataSalva = sp.getString('hoje_data');
    final hojeStr = _hojeStr();
    if (!mounted) return;
    setState(() {
      prefs = sp;
      cfg = c;
      hoje = dataSalva == hojeStr ? (sp.getInt('hoje_qtd') ?? 0) : 0;
      if (!rodando) restante = cfg.segundos(modo);
    });
  }

  String _hojeStr() {
    final d = DateTime.now();
    return '${d.year}-${d.month}-${d.day}';
  }

  void _salvarHoje() {
    prefs?.setString('hoje_data', _hojeStr());
    prefs?.setInt('hoje_qtd', hoje);
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  // ------------------------------------------------------------------ controle do timer
  void iniciar() {
    if (rodando) return;
    fim = DateTime.now().add(Duration(seconds: restante));
    timer?.cancel();
    timer = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
    setState(() => rodando = true);
  }

  void pausar() {
    timer?.cancel();
    setState(() => rodando = false);
  }

  void alternar() => rodando ? pausar() : iniciar();

  void resetar() {
    timer?.cancel();
    setState(() {
      rodando = false;
      restante = total;
    });
  }

  void _tick() {
    final f = fim;
    if (f == null) return;
    final ms = f.difference(DateTime.now()).inMilliseconds;
    final s = math.max(0, (ms / 1000).ceil());
    if (s != restante) setState(() => restante = s);
    if (ms <= 0) concluir();
  }

  void concluir({bool pulado = false}) {
    timer?.cancel();
    final eraFoco = modo == Modo.foco;
    if (eraFoco && !pulado) {
      hoje++;
      focosNoCiclo++;
      _salvarHoje();
    }
    if (!pulado) {
      SystemSound.play(SystemSoundType.alert);
      HapticFeedback.heavyImpact();
      setState(() => flash = true);
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => flash = false);
      });
    }
    Modo proximo;
    if (eraFoco) {
      if (focosNoCiclo >= cfg.ciclos) {
        proximo = Modo.pausaLonga;
        focosNoCiclo = 0;
      } else {
        proximo = Modo.pausaCurta;
      }
    } else {
      proximo = Modo.foco;
    }
    setState(() {
      modo = proximo;
      rodando = false;
      restante = cfg.segundos(proximo);
    });
    if (cfg.autoIniciar && !pulado) iniciar();
  }

  void trocarModo(Modo m) {
    timer?.cancel();
    setState(() {
      modo = m;
      rodando = false;
      restante = cfg.segundos(m);
    });
  }

  void atualizarConfig(Config nova) {
    setState(() {
      cfg = nova;
      if (!rodando) restante = cfg.segundos(modo);
    });
    final sp = prefs;
    if (sp != null) cfg.salvar(sp);
  }

  // ------------------------------------------------------------------ interface
  String _mmss(int s) => '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final cor = modo == Modo.foco ? p.a : p.b;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.space): alternar,
        const SingleActivator(LogicalKeyboardKey.keyR): resetar,
        const SingleActivator(LogicalKeyboardKey.keyN): () => concluir(pulado: true),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: p.fundo,
          body: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.2),
                radius: 1.1,
                colors: [Color.lerp(p.fundo, cor, flash ? 0.35 : 0.12)!, p.fundo],
              ),
            ),
            child: SafeArea(
              child: LayoutBuilder(builder: (context, box) {
                final lado = math.min(box.maxWidth, box.maxHeight);
                final tamAnel = (lado * 0.62).clamp(220.0, 420.0).toDouble();
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _cabecalho(cor),
                        const SizedBox(height: 18),
                        _seletorModo(cor),
                        const SizedBox(height: 26),
                        _anel(tamAnel, cor),
                        const SizedBox(height: 26),
                        _controles(cor),
                        const SizedBox(height: 22),
                        _ciclos(cor),
                        const SizedBox(height: 10),
                        Text(
                          'Hoje: $hoje ${hoje == 1 ? 'pomodoro' : 'pomodoros'} · ${hoje * cfg.foco} min de foco',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cabecalho(Color cor) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Row(
        children: [
          Text('POMODORO',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 4, color: p.a, shadows: [
                Shadow(color: p.a, blurRadius: 14),
              ])),
          const SizedBox(width: 8),
          Text('NEON',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w300, letterSpacing: 4, color: p.b, shadows: [
                Shadow(color: p.b, blurRadius: 14),
              ])),
          const Spacer(),
          IconButton(
            key: const Key('config'),
            tooltip: 'Ajustes',
            onPressed: _abrirAjustes,
            icon: Icon(Icons.tune_rounded, color: Colors.white.withValues(alpha: 0.8)),
          ),
        ],
      ),
    );
  }

  Widget _seletorModo(Color cor) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: Modo.values.map((m) {
        final ativo = m == modo;
        final c = m == Modo.foco ? p.a : p.b;
        return GestureDetector(
          onTap: () => trocarModo(m),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: ativo ? c.withValues(alpha: 0.16) : Colors.transparent,
              border: Border.all(color: ativo ? c : Colors.white.withValues(alpha: 0.18)),
              boxShadow: ativo ? [BoxShadow(color: c.withValues(alpha: 0.45), blurRadius: 14)] : null,
            ),
            child: Text(m.rotulo,
                style: TextStyle(color: ativo ? c : Colors.white70, fontWeight: ativo ? FontWeight.w700 : FontWeight.w400)),
          ),
        );
      }).toList(),
    );
  }

  Widget _anel(double tam, Color cor) {
    return SizedBox(
      width: tam,
      height: tam,
      child: CustomPaint(
        painter: AnelPainter(progresso: progresso, a: cor, b: modo == Modo.foco ? p.b : p.a, brilho: flash ? 1.6 : 1.0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _mmss(restante),
                key: const Key('tempo'),
                style: TextStyle(
                  fontSize: tam * 0.2,
                  fontWeight: FontWeight.w200,
                  color: Colors.white,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  shadows: [Shadow(color: cor, blurRadius: 20)],
                ),
              ),
              Text(modo.rotulo.toUpperCase(),
                  key: const Key('modo'),
                  style: TextStyle(color: cor, letterSpacing: 4, fontSize: tam * 0.045, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _controles(Color cor) {
    Widget redondo({required Key key, required IconData icone, required VoidCallback onTap, required String dica, double tam = 52}) {
      return Tooltip(
        message: dica,
        child: InkResponse(
          key: key,
          onTap: onTap,
          radius: tam / 2 + 6,
          child: Container(
            width: tam,
            height: tam,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: 0.25))),
            child: Icon(icone, color: Colors.white70),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        redondo(key: const Key('resetar'), icone: Icons.replay_rounded, onTap: resetar, dica: 'Recomeçar (R)'),
        const SizedBox(width: 28),
        Tooltip(
          message: rodando ? 'Pausar (espaço)' : 'Iniciar (espaço)',
          child: InkResponse(
            key: const Key('play'),
            onTap: alternar,
            radius: 52,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 86,
              height: 86,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [cor, Color.lerp(cor, p.b, 0.5)!]),
                boxShadow: [BoxShadow(color: cor.withValues(alpha: rodando ? 0.7 : 0.4), blurRadius: rodando ? 30 : 18)],
              ),
              child: Icon(rodando ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 46, color: p.fundo),
            ),
          ),
        ),
        const SizedBox(width: 28),
        redondo(key: const Key('pular'), icone: Icons.skip_next_rounded, onTap: () => concluir(pulado: true), dica: 'Pular (N)'),
      ],
    );
  }

  Widget _ciclos(Color cor) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(cfg.ciclos, (i) {
        final feito = i < focosNoCiclo;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 5),
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: feito ? p.a : Colors.transparent,
            border: Border.all(color: p.a.withValues(alpha: feito ? 1 : 0.4), width: 1.5),
            boxShadow: feito ? [BoxShadow(color: p.a, blurRadius: 10)] : null,
          ),
        );
      }),
    );
  }

  void _abrirAjustes() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xF2101622),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setModal) {
        void mudar(Config c) {
          atualizarConfig(c);
          setModal(() {});
        }

        Widget slider(String rotulo, int valor, int min, int max, ValueChanged<int> onChanged, {String sufixo = ' min'}) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$rotulo: $valor$sufixo', style: const TextStyle(color: Colors.white70)),
              Slider(
                value: valor.toDouble(),
                min: min.toDouble(),
                max: max.toDouble(),
                divisions: max - min,
                activeColor: p.a,
                onChanged: (v) => onChanged(v.round()),
              ),
            ],
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ajustes', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: p.a)),
              const SizedBox(height: 12),
              slider('Foco', cfg.foco, 5, 90, (v) => mudar(cfg.copia(foco: v))),
              slider('Pausa curta', cfg.curta, 1, 30, (v) => mudar(cfg.copia(curta: v))),
              slider('Pausa longa', cfg.longa, 5, 60, (v) => mudar(cfg.copia(longa: v))),
              slider('Focos até a pausa longa', cfg.ciclos, 2, 8, (v) => mudar(cfg.copia(ciclos: v)), sufixo: ''),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: p.a,
                title: const Text('Iniciar a próxima etapa automaticamente'),
                value: cfg.autoIniciar,
                onChanged: (v) => mudar(cfg.copia(autoIniciar: v)),
              ),
              const SizedBox(height: 8),
              const Text('Tema', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(paletas.length, (i) {
                  final pal = paletas[i];
                  final ativo = i == cfg.paleta;
                  return GestureDetector(
                    onTap: () => mudar(cfg.copia(paleta: i)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: pal.fundo,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: ativo ? pal.a : Colors.white24, width: ativo ? 2 : 1),
                        boxShadow: ativo ? [BoxShadow(color: pal.a.withValues(alpha: 0.5), blurRadius: 12)] : null,
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Container(width: 14, height: 14, decoration: BoxDecoration(color: pal.a, shape: BoxShape.circle)),
                        const SizedBox(width: 4),
                        Container(width: 14, height: 14, decoration: BoxDecoration(color: pal.b, shape: BoxShape.circle)),
                        const SizedBox(width: 8),
                        Text(pal.nome, style: const TextStyle(color: Colors.white)),
                      ]),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 14),
              Text('Atalhos no computador: espaço = iniciar/pausar · R = recomeçar · N = pular',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.45), fontSize: 12)),
            ],
          ),
        );
      }),
    );
  }
}
