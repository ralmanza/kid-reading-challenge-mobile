# 📚 Reto Lectura - Mobile App

Una aplicación móvil gamificada de seguimiento de lectura para niños que utiliza IA para validar resúmenes de lectura.

![Flutter](https://img.shields.io/badge/Flutter-3.10.4-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.10.4-0175C2?logo=dart)
![Riverpod](https://img.shields.io/badge/Riverpod-2.5.1-00A8E1)

---

## 📋 Tabla de Contenidos

- [Descripción](#-descripción)
- [Requisitos Previos](#-requisitos-previos)
- [Instalación](#-instalación)
- [Configuración](#-configuración)
- [Ejecución](#-ejecución)
- [Variables de Entorno](#-variables-de-entorno)
- [Build](#-build)
- [Testing](#-testing)
- [Troubleshooting](#-troubleshooting)

---

## 📖 Descripción

**Reto Lectura** es una aplicación móvil diseñada para incentivar la lectura en niños mediante un sistema de validación de resúmenes asistido por IA. Los niños pueden tomar fotos de sus resúmenes escritos a mano, y la aplicación utiliza inteligencia artificial para evaluar la calidad del contenido y proporcionar retroalimentación personalizada.

---

## 🔧 Requisitos Previos

Antes de comenzar, asegúrate de tener instalado:

- **Flutter SDK:** `>= 3.10.4`
- **Dart SDK:** `>= 3.10.4`
- **Android Studio** o **Xcode** (para emuladores)
- **Git**
- **Un editor de código** (VS Code, Android Studio, IntelliJ)

### Verificar Instalación

```bash
flutter doctor
```

---

## 📥 Instalación

### 1. Clonar el Repositorio

```bash
git clone <repository-url>
cd mobile-app
```

### 2. Instalar Dependencias

```bash
flutter pub get
```

### 3. Verificar Configuración

```bash
flutter doctor -v
```

---

## ⚙️ Configuración

### Variables de Entorno

El proyecto utiliza un archivo `.env` en formato JSON para la configuración.

#### 1. Crear Archivo de Configuración

Copia el archivo de ejemplo:

```bash
cp .env.example .env
```

#### 2. Editar Variables

Edita `.env` con tus valores locales:

```json
{
  "BASE_URL": "http://10.0.2.2:8080",
  "API_TIMEOUT": "60",
  "ENVIRONMENT": "development"
}
```

> **Nota:** `10.0.2.2` es la IP del host desde el emulador Android. Para iOS usa `localhost` o la IP de tu máquina.

#### 3. Configuración para Deployment

En producción, las variables se configuran mediante:

- **CI/CD:** Variables de entorno en GitHub Actions, GitLab CI, etc.
- **Cloud Platforms:** Variables en Heroku, AWS, Google Cloud, etc.
- **Docker:** Variables en `docker-compose.yml` o `.env` del contenedor

**Ejemplo para CI/CD:**

```yaml
# .github/workflows/deploy.yml
env:
  BASE_URL: ${{ secrets.API_BASE_URL }}
  API_TIMEOUT: "30"
  ENVIRONMENT: "production"
```

---

### Configuración de IDEs

#### Android Studio

1. Click en **Run** → **Edit Configurations...**
2. Selecciona tu configuración de Flutter
3. En **Additional run args** agrega:
   ```
   --dart-define-from-file=.env
   ```
4. Click en **Apply** → **OK**

#### VS Code

Crea/edita `.vscode/launch.json`:

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Flutter",
      "request": "launch",
      "type": "dart",
      "args": ["--dart-define-from-file=.env"]
    }
  ]
}
```

---

## 🚀 Ejecución

### Desarrollo Local

```bash
flutter run --dart-define-from-file=.env
```

### Ejecutar en Dispositivo Específico

```bash
# Listar dispositivos
flutter devices

# Ejecutar en dispositivo específico
flutter run -d <device-id> --dart-define-from-file=.env
```

---

## 🔐 Variables de Entorno

### Variables Requeridas

| Variable | Descripción | Ejemplo Desarrollo | Ejemplo Producción |
|----------|-------------|-------------------|-------------------|
| `BASE_URL` | URL base del API | `http://10.0.2.2:8080` | `https://api.retolectura.com` |
| `API_TIMEOUT` | Timeout en segundos | `60` | `30` |
| `ENVIRONMENT` | Ambiente actual | `development` | `production` |

### Archivo `.env` Local

```json
{
  "BASE_URL": "http://10.0.2.2:8080",
  "API_TIMEOUT": "60",
  "ENVIRONMENT": "development"
}
```

### Deployment con Variables de Entorno

En producción, **no uses archivo `.env`**. En su lugar, configura variables de entorno:

**GitHub Actions:**
```yaml
- name: Build APK
  run: flutter build apk --dart-define-from-file=<(echo '${{ secrets.ENV_JSON }}')
```

**Docker:**
```dockerfile
ENV BASE_URL=https://api.retolectura.com
ENV API_TIMEOUT=30
ENV ENVIRONMENT=production
```

**Heroku:**
```bash
heroku config:set BASE_URL=https://api.retolectura.com
heroku config:set API_TIMEOUT=30
heroku config:set ENVIRONMENT=production
```

---

## 🧪 Testing

### Ejecutar Tests

```bash
flutter test
```

### Análisis de Código

```bash
flutter analyze
```

### Formatear Código

```bash
flutter format lib/
```

---

## 🏗️ Build

### Android (APK)

```bash
flutter build apk --dart-define-from-file=.env
```

### Android (App Bundle)

```bash
flutter build appbundle --dart-define-from-file=.env
```

### iOS

```bash
flutter build ios --dart-define-from-file=.env
```

> **Nota:** Para producción, usa variables de entorno del CI/CD en lugar de `.env`

---

## 🐛 Troubleshooting

### Error: "No .env file found"

**Solución:** Crea el archivo `.env` basado en `.env.example`

```bash
cp .env.example .env
```

### Error: "API timeout"

**Solución:** Aumenta el valor de `API_TIMEOUT` en tu archivo `.env`

```json
{
  "API_TIMEOUT": "90"
}
```

### Error: "Connection refused (Android Emulator)"

**Solución:** Usa `10.0.2.2` en lugar de `localhost` para Android Emulator

```json
{
  "BASE_URL": "http://10.0.2.2:8080"
}
```

### Error: "Connection refused (iOS Simulator)"

**Solución:** Usa `localhost` o la IP de tu máquina para iOS Simulator

```json
{
  "BASE_URL": "http://localhost:8080"
}
```

---

## 📝 Contribución

### Workflow

1. Fork el proyecto
2. Crea una rama (`git checkout -b feature/nueva-caracteristica`)
3. Commit tus cambios (`git commit -m 'Agrega nueva característica'`)
4. Push a la rama (`git push origin feature/nueva-caracteristica`)
5. Abre un Pull Request

### Estándares de Código

- Seguir [Effective Dart](https://dart.dev/guides/language/effective-dart)
- Usar `flutter format` antes de commit
- Mantener cobertura de tests
- Documentar funciones públicas

---

## 📄 Licencia

Este proyecto es privado y no está publicado en pub.dev.

---

## 👥 Equipo

Desarrollado con ❤️ para incentivar la lectura en niños.

---

## 🔄 Changelog

### v1.0.0 (2026-02-04)

- ✨ Implementación inicial
- 📸 Captura de resúmenes con cámara/galería
- 🤖 Validación con IA
- 🎨 Sistema de notificaciones animadas
- 📊 Pantalla de resultados con retroalimentación
- 🔧 Configuración simplificada con un solo `.env`
