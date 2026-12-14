#!/usr/bin/env bash
# Gera as pastas android/, windows/, macos/ e web/ (o repositório guarda só o código do app)
set -euo pipefail
cd "$(dirname "$0")/.."
flutter create --platforms=android,windows,macos,web --org com.recinteligent --project-name pomodoro_neon . >/dev/null
troca() { [ -f "$2" ] && sed -i.bak "$1" "$2" && rm -f "$2.bak" || true; }
troca 's/android:label="pomodoro_neon"/android:label="Pomodoro Neon"/' android/app/src/main/AndroidManifest.xml
troca 's#<title>pomodoro_neon</title>#<title>Pomodoro Neon</title>#' web/index.html
troca 's/"name": "pomodoro_neon"/"name": "Pomodoro Neon"/; s/"short_name": "pomodoro_neon"/"short_name": "Pomodoro"/' web/manifest.json
troca 's/L"pomodoro_neon"/L"Pomodoro Neon"/' windows/runner/main.cpp
troca 's/^PRODUCT_NAME = .*/PRODUCT_NAME = Pomodoro Neon/' macos/Runner/Configs/AppInfo.xcconfig
flutter pub get >/dev/null
dart run flutter_launcher_icons >/dev/null || echo "aviso: não consegui gerar os ícones (o app usa o ícone padrão)"
echo "plataformas prontas"
