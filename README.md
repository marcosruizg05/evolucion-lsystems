# Evolución de L-systems con un algoritmo evolutivo

Dada una forma objetivo (un cuadrado, una estrella, un corazón o un fractal clásico), un **algoritmo evolutivo** busca la **regla de un L-system** y el **ángulo de giro** cuyo dibujo mejor se le parece. Está escrito en **MATLAB** sin toolboxes.

Es la práctica 1 de *Softcomputing* (4º curso del Grado en Ingeniería Informática, Universidad de Alcalá, 2026).

![MATLAB](https://img.shields.io/badge/MATLAB-R2020a%2B-orange)
![Sin toolboxes](https://img.shields.io/badge/toolboxes-ninguna-lightgrey)

![Formas objetivo (arriba) y mejor fractal encontrado (abajo)](resultados/formas_contorno/galeria_formas.png)

## El problema

Un L-system parte del axioma `F+F+F` y reescribe cada `F` con una regla, por ejemplo `F -> F+F-F-F+F`, hasta tener una cadena de 10.000 símbolos. Una "tortuga" la dibuja: `F` avanza, `+` y `-` giran un ángulo fijo.

El algoritmo tiene que encontrar la regla (de 3 a 15 símbolos) y el ángulo que mejor reproducen la forma objetivo. La calidad se mide con la **distancia de Chamfer** entre el dibujo y el objetivo, rasterizados en una rejilla de 64×64. `D = 0` significa que los dos dibujos son idénticos.

## El algoritmo

- **Codificación:** cadenas de `F`, `+` y `-` de longitud variable, con reparación de individuos no válidos.
- **Operadores:** selección por torneo (k = 3), elitismo, cruce de un punto y mutación puntual.
- **Mejoras**, añadidas y evaluadas una a una en un estudio de ablación:
  - **búsqueda local** sobre los mejores individuos, con simplificación de giros redundantes (`+-`, `-+`);
  - **diversidad:** eliminación de duplicados y mutaciones de inserción, borrado, espejo y duplicación de bloques;
  - **reinicios** de la población tras 20 generaciones sin mejora;
  - **ángulo evolutivo:** probado como estrategia evolutiva con autoadaptación de σ y descartado en favor del barrido.
- **Barrido de ángulos:** el método completo prueba los ángulos 360/k (k = 3…12), con varias semillas por ángulo, elige el mejor y se detiene en cuanto encuentra una solución exacta.

## Resultados

**Estudio de ablación.** Se buscó la curva de Koch cuadrada con 10 semillas por configuración. El modelo básico no llega nunca a la solución exacta; el modelo final (H: diversidad + búsqueda local + reinicios) la encuentra en el **90 %** de las ejecuciones, con un tiempo medio similar al del modelo básico.

![Comparación de configuraciones](resultados/ablacion/comparacion.png)

**Evolución de la mejor regla** para la estrella, a 72°:

![Galería de evolución de la estrella](resultados/main_estrella/galeria_evolucion.png)

**Recuperación de fractales desconocidos.** A partir de 10 reglas aleatorias, el método recupera **7 de forma exacta** o con una regla equivalente (D = 0). Otras 2 quedan muy cerca con el ángulo correcto.

![Recuperación de fractales desconocidos](resultados/recuperacion/galeria_recuperacion.png)

**Fractales clásicos:** la curva de Minkowski y el copo de Koch.

<img src="resultados/fractales_clasicos/galeria_formas.png" alt="Minkowski y copo de Koch" width="420">

## Cómo ejecutarlo

Requisitos: **MATLAB R2020a o posterior**. No necesita ninguna toolbox.

1. Abre `main.m` en MATLAB. No hace falta cambiar de carpeta: el script añade él mismo las rutas.
2. Pulsa **Run** (F5).

Con la configuración que trae busca la **curva de Koch cuadrada** en modo barrido y tarda menos de un minuto. Por pantalla muestra la tabla ángulo → D, el ángulo elegido y la mejor regla. Las figuras se guardan en `resultados/<nombre_ejecucion>/`.

### Parámetros principales (en `main.m`)

| Parámetro | Valores | Para qué sirve |
|---|---|---|
| `modo_angulo` | `'barrido'` / `'fijo'` | Probar todos los ángulos, o solo `param.angulo` (unos 10 s) |
| `tipo_objetivo` | `'koch_cuadrada'`, `'koch_triangular'`, `'triangulo'`, `'cuadrado'`, `'hexagono'`, `'estrella'`, `'circulo'`, `'corazon'`, `'minkowski'`, `'copo_koch'`, `'regla'` | Forma que hay que dibujar |
| `param.N` | 50 | Tamaño de la población (mínimo 20) |
| `param.generaciones` | 150 | Máximo de generaciones por ejecución |
| `nombre_ejecucion` | texto | Carpeta donde se guardan los resultados |

Para usar como objetivo cualquier otra regla:

```matlab
tipo_objetivo = 'regla';
opciones_objetivo = struct('regla', 'F+F-F-F+F', 'angulo', 90);
```

El resto de parámetros (probabilidades de los operadores, búsqueda local, reinicios…) están documentados en `evolutivo/parametros_por_defecto.m`. La configuración final está en `evolutivo/parametros_modelo_final.m`.

### Experimentos

`experimentos/exp1` … `exp12` reproducen todas las tablas y figuras del estudio. Los resultados ya calculados están en `resultados/`, así que cada experimento se carga en segundos. Para recalcular uno desde cero, pon `recalcular = true` al principio del script; algunos tardan más de una hora.

| Experimento | Qué estudia |
|---|---|
| exp1 | Modelo básico con 10 semillas |
| exp2 | Ablación de las mejoras (configuraciones A–H) |
| exp3 | Generalización a la curva de Koch triangular |
| exp4 | Correlación fitness-distancia de las métricas |
| exp5 | Ángulo evolutivo |
| exp6, exp9 | Barrido de ángulos y validación del método completo |
| exp7 | Reinicios |
| exp8, exp8b | Tamaño de población |
| exp10 | Formas geométricas |
| exp11 | Fractales clásicos |
| exp12 | Recuperación de 10 fractales desconocidos |

## Estructura

```
main.m          Punto de entrada
lsystem/        Expansión de la regla, tortuga y dibujo
fitness/        Formas objetivo y función objetivo (Chamfer)
evolutivo/      Algoritmo evolutivo, operadores, búsqueda local, barrido de ángulos y parámetros
graficas/       Funciones que dibujan los resultados
experimentos/   Experimentos exp1–exp12
pruebas/        Pruebas de cada bloque y de rendimiento
resultados/     Resultados (.mat) y figuras ya calculados
```

## Autor

**Marcos Ruiz Gómez**: [GitHub](https://github.com/marcosruizg05)
