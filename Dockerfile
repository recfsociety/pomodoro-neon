# Pomodoro Neon (versão Web) — roda igual no Windows, Mac e Linux
# 1) compila o app Flutter para Web
FROM --platform=$BUILDPLATFORM ghcr.io/cirruslabs/flutter:stable AS build
WORKDIR /app
COPY . .
RUN bash scripts/preparar_plataformas.sh && flutter build web --release

# 2) serve com nginx (imagem pequena, amd64 e arm64)
FROM nginx:alpine
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 80
