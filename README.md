<div align="center">

<img src="assets/icone.png" width="120" alt="ícone">

# Pomodoro Neon

**Timer Pomodoro com visual neon, para Android, Windows, macOS e Web, tudo com o mesmo código em Flutter.**

[![Build](https://github.com/recfsociety/pomodoro-neon/actions/workflows/build.yml/badge.svg)](https://github.com/recfsociety/pomodoro-neon/actions/workflows/build.yml)
![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?logo=android&logoColor=white)
![Windows](https://img.shields.io/badge/Windows-0078D6?logo=windows&logoColor=white)
![macOS](https://img.shields.io/badge/macOS-000?logo=apple&logoColor=white)
![Web](https://img.shields.io/badge/Web-GitHub%20Pages-222?logo=githubpages&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white)

### [▶ Abrir no navegador](https://recfsociety.github.io/pomodoro-neon/) · [⬇ Baixar instaladores](https://github.com/recfsociety/pomodoro-neon/releases/latest)

<img src="docs/tela-web.png" alt="Pomodoro Neon rodando" width="420">

</div>

## Recursos
- ⏱ **Foco, pausa curta e pausa longa**, com troca automática e uma pausa longa a cada N focos.
- 🌀 **Anel de progresso neon**, com brilho, marcas de minuto e um flash ao terminar cada etapa.
- 🎨 **5 temas**: Cyber, Matrix, Synthwave, Tron e Aurora.
- ⚙️ **Tempos ajustáveis**, com opção de começar a próxima etapa sozinho.
- 📅 **Contador do dia**: pomodoros e minutos de foco.
- ⌨️ **Atalhos no computador**: `espaço` inicia/pausa, `R` recomeça e `N` pula.
- 💾 Tudo fica salvo no próprio aparelho. Sem conta e sem internet.

## Instalar

| Plataforma | Como |
|---|---|
| 🤖 Android | baixe o `pomodoro-neon-android.apk` em [Releases](https://github.com/recfsociety/pomodoro-neon/releases/latest) e instale (permita "fontes desconhecidas") |
| 🪟 Windows | baixe o `pomodoro-neon-windows.zip`, descompacte e abra o `pomodoro_neon.exe` |
| 🍎 macOS | baixe o `pomodoro-neon-macos.zip`, descompacte, clique com o botão direito no app e escolha **Abrir** |
| 🌐 Web | [recfsociety.github.io/pomodoro-neon](https://recfsociety.github.io/pomodoro-neon/) |
| 🐳 Docker | `docker run -d -p 8080:80 ghcr.io/recfsociety/pomodoro-neon:latest` → http://localhost:8080 |

> Os instaladores para Windows e macOS não são assinados, por isso o sistema avisa na primeira vez que você abre.

## Rodar o código
Precisa do [Flutter](https://docs.flutter.dev/get-started/install) (canal stable).
```bash
git clone https://github.com/recfsociety/pomodoro-neon.git
cd pomodoro-neon
bash scripts/preparar_plataformas.sh   # gera as pastas android/ windows/ macos/ web/ e os ícones
flutter run -d macos                   # ou: -d windows, -d chrome, ou um celular Android conectado
flutter test
```

O repositório guarda **só o código do app** (`lib/`). As pastas de cada plataforma são geradas pelo script, e o GitHub Actions compila tudo automaticamente:

```
lib/
├── main.dart     tela, timer e ajustes
├── anel.dart     anel de progresso neon (CustomPainter)
└── config.dart   temas, modos e preferências salvas
```

## Licença
MIT

<div align="center"><sub>Feito por <a href="https://github.com/recfsociety">Otimar Moura</a> · Rec Inteligent</sub></div>
