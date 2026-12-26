# Coquito Jump

Coquito, un gato negro, vuela entre chimeneas y antenas en una noche de ciudad. Un arcade de un solo botón
hecho con **Godot 4.8**.

<p align="center">
  <img src="docs/gameplay.webp" width="288" alt="Partida de Coquito Jump: el gato pasa entre chimeneas y antenas hasta chocar">
</p>

## Qué tiene

- **5 Coquitos** que se desbloquean sumando puntos entre partidas: Clásico, Ojos verdes (25), Bufanda (75),
  Sombrero (150) y Rey (300).
- **Medallas** de bronce, plata y oro al llegar a 10, 25 y 50 puntos en una partida.
- **Dificultad progresiva:** cada 10 puntos todo va más rápido y los huecos se estrechan, hasta un límite.
- **Récord** guardado en tu equipo, pausa y opciones de música y sonidos.
- Arte, música y efectos originales.

<p align="center">
  <img src="docs/menu.png" width="240" alt="Menú principal">
  <img src="docs/coquitos.png" width="240" alt="Selector de Coquitos">
  <img src="docs/resultado.png" width="240" alt="Resultado con medalla de plata">
</p>

## Jugar

Necesitas [Godot 4.8](https://godotengine.org/download). Abre `project.godot` y pulsa F5.

| Acción | Controles |
|---|---|
| Aletear | Espacio, clic o toque |
| Pausa | Esc, P o el botón de pausa |

---

## Para desarrollar

| Carpeta | Contenido |
|---|---|
| [assets/](assets/) | Sprites, audio, fuente y tema de la interfaz |
| [data/](data/) | Ajustes del juego y catálogo de Coquitos, editables desde el inspector |
| [docs/](docs/) | Imágenes de este README |
| [scenes/](scenes/) | Escenas; la principal es `game.tscn` |
| [scripts/](scripts/) | Código en GDScript |
| [tools/](tools/) | Generadores de arte y audio, y prueba automática |

Para exportar, usa *Proyecto > Exportar* en Godot: ya están configurados **Web** y **Windows**.

## Créditos

Ver [CREDITS.md](CREDITS.md).
