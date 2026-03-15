# TuxEscape 

Un juego de acción  donde controlas a Tux para reparar el kernel del sistema.

<p align="center">
  <img src="assets/preview/preview1.jpeg" width="23%" />
  <img src="assets/preview/preview2.jpeg" width="23%" />
  <img src="assets/preview/preview3.jpeg" width="23%" />
  <img src="assets/preview/preview4.jpeg" width="23%" />
</p>

El sistema ha sido contaminado por codigo privativo y fallos críticos. Tux debe navegar por las capas del kernel, esquivando amenazas y recolectando parches vitales para restaurar el orden en el sistema.

## Características
- **Movimiento por Acelerómetro**: Control fluido mediante la inclinación del dispositivo.
- **Powerups de Distribución**:
  - **Fedora**: Disparos multicolores acumulativos.
  - **Debian**: Escudo de protección con aura roja.
  - **Arch Linux**: Súper agilidad y sensibilidad máxima.
  - **Ubuntu**: Limpieza total de procesos (enemigos) en pantalla.

## Tecnologías y Dependencias
- **Flutter & Dart**: Núcleo del motor de juego.
- **sensors_plus**: Interacción con el acelerómetro para detección de movimiento.
- **audioplayers**: Manejo de efectos de sonido y música de fondo.
- **shared_preferences**: Persistencia de registros de profundidad máxima.

## Instalación
1. Clonar el repositorio.
2. Ejecutar `flutter pub get`.
3. Conectar dispositivo Android/iOS y ejecutar `flutter run`.
