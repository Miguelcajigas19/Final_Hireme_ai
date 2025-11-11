# HireMe AI

Aplicación Flutter para optimización de CV busqueda de ofertas laborales y preparación de entrevistas con IA.

## Características

- 📄 Análisis inteligente de CV con Gemini AI
- 🎯 Simulador de entrevistas personalizado
- ⚖️ Comparación de ofertas de empleo
- ☁️ Almacenamiento seguro en Supabase
- 🔐 Autenticación de usuarios
- 📱 Interfaz moderna con Material Design 3

## Configuración del Proyecto

### 1. Dependencias de Flutter

El proyecto utiliza las siguientes dependencias principales:

```yaml
dependencies:
  flutter:
    sdk: flutter

  cupertino_icons: ^1.0.8
  google_generative_ai: ^0.4.0
  supabase_flutter: ^2.0.0
  file_picker: ^10.3.3
  syncfusion_flutter_pdf: ^26.2.14
  provider: ^6.1.0
  http: ^1.2.0
  shared_preferences: ^2.2.0
  flutter_markdown_plus: any
  url_launcher: ^6.2.0
```

### 2. Configuración de Supabase

#### Crear proyecto en Supabase

1. Ve a [supabase.com](https://supabase.com) y crea una cuenta
2. Crea un nuevo proyecto
3. Espera a que se configure completamente

#### Configurar Base de Datos

Ejecuta estas consultas SQL en el **SQL Editor** de Supabase:

```sql
-- Crear tabla para CVs
CREATE TABLE cvs (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id TEXT NOT NULL,
  content TEXT NOT NULL,
  filename TEXT NOT NULL,
  file_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Crear tabla para análisis de CV
CREATE TABLE cv_analyses (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  cv_id UUID REFERENCES cvs(id) ON DELETE CASCADE,
  analysis_result TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Crear tabla para sesiones de entrevista
CREATE TABLE interview_sessions (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  cv_id UUID REFERENCES cvs(id) ON DELETE CASCADE,
  session_data TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Crear tabla para métricas de uso
CREATE TABLE usage_metrics (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  action TEXT NOT NULL,
  details TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Crear índices para mejor rendimiento
CREATE INDEX idx_cvs_user_id ON cvs(user_id);
CREATE INDEX idx_cv_analyses_cv_id ON cv_analyses(cv_id);
CREATE INDEX idx_interview_sessions_cv_id ON interview_sessions(cv_id);
```

#### Configurar Storage

1. Ve a **Storage** en el panel lateral
2. Crea un nuevo bucket llamado `cvs`
3. Ve a **Policies** dentro del bucket `cvs`
4. Selecciona "For full customization"
5. Crea las siguientes políticas ejecutando cada una en el **SQL Editor**:

```sql
-- Política para subir archivos
CREATE POLICY "Users can upload CV files" ON storage.objects
FOR INSERT WITH CHECK (
  bucket_id = 'cvs' 
  AND auth.role() = 'authenticated'
);

-- Política para ver archivos
CREATE POLICY "Users can view CV files" ON storage.objects
FOR SELECT USING (
  bucket_id = 'cvs' 
  AND auth.role() = 'authenticated'
);



#### Configurar Autenticación

1. Ve a **Authentication > Settings**
2. En "Site URL", pon: `http://localhost:3000` (para desarrollo local)
3. En "Redirect URLs", agrega: `http://localhost:3000`
4. Las configuraciones de email están listas por defecto

### 3. Configuración de la Aplicación

#### Variables de Configuración

Edita el archivo `lib/config.dart` con tus claves:

```dart
class AppConfig {
  static const String geminiApiKey = 'TU_GEMINI_API_KEY_AQUI';
  static const String supabaseUrl = 'TU_SUPABASE_URL_AQUI';
  static const String supabaseAnonKey = 'TU_SUPABASE_ANON_KEY_AQUI';
}
```

#### Cómo obtener las claves:

- **Gemini API Key**: Ve a [Google AI Studio](https://makersuite.google.com/app/apikey) y crea una API key
- **Supabase URL**: En tu proyecto Supabase, ve a Settings > API > Project URL
- **Supabase Anon Key**: En tu proyecto Supabase, ve a Settings > API > Project API keys > anon public

### 4. Ejecutar la Aplicación

```bash
# Instalar dependencias
flutter pub get

# Ejecutar en Chrome (desarrollo web)
flutter run -d chrome

# O ejecutar en dispositivo móvil
flutter run
```

## Estructura del Proyecto

```
lib/
├── config.dart              # Configuraciones de API
├── main.dart               # Punto de entrada de la app
├── providers/
│   ├── app_provider.dart   # Provider principal de la app
│   └── auth_provider.dart  # Provider de autenticación
├── screens/
│   ├── home_screen.dart    # Pantalla principal
│   ├── login_screen.dart   # Pantalla de login/registro
│   ├── cv_analysis_screen.dart
│   ├── interview_simulator_screen.dart
│   ├── job_comparison_screen.dart
│   └── settings_screen.dart
├── services/
│   ├── gemini_service.dart # Servicio de Gemini AI
│   ├── pdf_service.dart    # Servicio de procesamiento PDF
│   └── supabase_service.dart # Servicio de Supabase
└── widgets/               # Componentes reutilizables
```

## Funcionalidades

### Análisis de CV
- Sube tu CV en formato PDF
- Recibe análisis detallado con Gemini AI
- Sugerencias de mejora y optimización

### Simulador de Entrevistas
- Preguntas personalizadas basadas en tu CV
- Preparación para entrevistas técnicas
- Retroalimentación instantánea

### Comparación de Empleos
- Compara múltiples ofertas de trabajo
- Análisis de salarios y beneficios
- Decisiones informadas

## Solución de Problemas

### Error: "Could not find the 'file_url' column"
- Ejecuta: `ALTER TABLE cvs ADD COLUMN file_url TEXT;`

### Error: "Developer Mode required"
- Ejecuta: `start ms-settings:developers`

### Error de compilación con CardTheme
- Cambia `CardTheme` por `CardThemeData`

## Contribución

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## Licencia

Este proyecto está bajo la Licencia MIT - ver el archivo [LICENSE](LICENSE) para más detalles.
