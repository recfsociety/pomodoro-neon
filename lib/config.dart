import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Modo { foco, pausaCurta, pausaLonga }

extension ModoInfo on Modo {
  String get rotulo => switch (this) {
        Modo.foco => 'Foco',
        Modo.pausaCurta => 'Pausa curta',
        Modo.pausaLonga => 'Pausa longa',
      };
}

class Paleta {
  final String nome;
  final Color a; // cor do foco
  final Color b; // cor das pausas
  final Color fundo;
  const Paleta(this.nome, this.a, this.b, this.fundo);
}

const paletas = <Paleta>[
  Paleta('Cyber', Color(0xFF00E5FF), Color(0xFFFF2BD6), Color(0xFF060B14)),
  Paleta('Matrix', Color(0xFF39FF88), Color(0xFFB6FF6B), Color(0xFF020A04)),
  Paleta('Synthwave', Color(0xFFFF5ECD), Color(0xFFFFB347), Color(0xFF14041F)),
  Paleta('Tron', Color(0xFF6FE3FF), Color(0xFFFF9A1F), Color(0xFF00060C)),
  Paleta('Aurora', Color(0xFF50FFBE), Color(0xFFB388FF), Color(0xFF041218)),
];

/// Preferências do usuário (minutos), salvas no aparelho.
class Config {
  final int foco;
  final int curta;
  final int longa;
  final int ciclos;
  final bool autoIniciar;
  final int paleta;

  const Config({
    this.foco = 25,
    this.curta = 5,
    this.longa = 15,
    this.ciclos = 4,
    this.autoIniciar = false,
    this.paleta = 0,
  });

  int segundos(Modo m) => switch (m) {
        Modo.foco => foco * 60,
        Modo.pausaCurta => curta * 60,
        Modo.pausaLonga => longa * 60,
      };

  Config copia({int? foco, int? curta, int? longa, int? ciclos, bool? autoIniciar, int? paleta}) => Config(
        foco: foco ?? this.foco,
        curta: curta ?? this.curta,
        longa: longa ?? this.longa,
        ciclos: ciclos ?? this.ciclos,
        autoIniciar: autoIniciar ?? this.autoIniciar,
        paleta: paleta ?? this.paleta,
      );

  static Config carregar(SharedPreferences sp) => Config(
        foco: sp.getInt('foco') ?? 25,
        curta: sp.getInt('curta') ?? 5,
        longa: sp.getInt('longa') ?? 15,
        ciclos: sp.getInt('ciclos') ?? 4,
        autoIniciar: sp.getBool('autoIniciar') ?? false,
        paleta: sp.getInt('paleta') ?? 0,
      );

  Future<void> salvar(SharedPreferences sp) async {
    await sp.setInt('foco', foco);
    await sp.setInt('curta', curta);
    await sp.setInt('longa', longa);
    await sp.setInt('ciclos', ciclos);
    await sp.setBool('autoIniciar', autoIniciar);
    await sp.setInt('paleta', paleta);
  }
}
