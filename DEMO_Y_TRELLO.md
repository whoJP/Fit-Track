# Evidencias para la entrega del MVP

## Recorrido funcional a demostrar

1. Abrir la app FitTrack.
2. Crear una cuenta nueva (correo + contraseña + objetivo).
3. Ver el Home con resumen vacío.
4. Ir a **Rutinas** → crear una rutina (ej. "Tren superior") con 2–3 ejercicios.
5. Ir a **Nueva sesión** → completar series/reps/peso → guardar.
6. Ir a **Medidas** → registrar peso y cintura → guardar.
7. Volver al Home y mostrar última sesión + última medida.
8. Cerrar sesión e iniciar de nuevo para mostrar autenticación persistente/logout.

## Checklist de la consigna

- [x] Flujo principal funcionando (auth + rutinas + sesión + medidas)
- [x] Uso de autenticación (Firebase Auth)
- [x] Integración con base de datos en la nube (Cloud Firestore)
- [x] Uso de ramas y pull requests (`feature/mvp-auth-training` → `main`)
- [x] Evidencias de contribuciones individuales en GitHub (commits + PR)
- [ ] Actualización del tablero Trello (hacer manualmente)
- [x] Demostración de al menos un recorrido funcional

## Actualizar Trello

Tablero: https://trello.com/invite/b/6b103f17ae468e7b62d49be6/ATTI7283b72f2666e8b2ce02da6f5d20b0d2C9C71F84/fit-track

Mover/crear tarjetas a **Completado** o **En revisión**:

- Configurar proyecto Flutter
- Configurar Firebase Auth + Firestore
- Pantallas de login/registro
- Módulo de rutinas
- Registro de sesión de entrenamiento
- Registro de medidas corporales
- Home con resumen
- Abrir Pull Request del MVP
