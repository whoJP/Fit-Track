# FitTrack

Aplicación móvil de acondicionamiento físico (Flutter + Firebase).

## MVP actual

Flujo funcional:

1. Registro / inicio de sesión (Firebase Auth)
2. Home con resumen de progreso
3. Creación y listado de rutinas
4. Registro de sesión (series, repeticiones y peso)
5. Registro de medidas corporales (peso, cintura, pecho, brazos, cadera)

## Stack

- Flutter / Dart
- Firebase Authentication (email/password)
- Cloud Firestore
- GitHub + Trello

## Cómo ejecutar

1. Asegura tener Flutter instalado.
2. Configura Firebase con FlutterFire (`flutterfire configure`) si aún no existe `lib/firebase_options.dart`.
3. Instala dependencias:

```bash
flutter pub get
```

4. Ejecuta en emulador o dispositivo:

```bash
flutter run
```

## Demo sugerida

1. Crear cuenta nueva
2. Crear una rutina (ej. Tren superior)
3. Registrar una sesión con pesos
4. Registrar una medida corporal
5. Volver al Home y mostrar el resumen

## Trello

Actualizar el tablero moviendo las tarjetas del MVP a **Completado** / **En revisión** según corresponda:

https://trello.com/invite/b/6b103f17ae468e7b62d49be6/ATTI7283b72f2666e8b2ce02da6f5d20b0d2C9C71F84/fit-track
