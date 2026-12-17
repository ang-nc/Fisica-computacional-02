# Taller 11 — Caída con arrastre del aire (EDO con Euler, RK2 y RK4)

Física Computacional (106018C). Lenguajes: Fortran y Python.

## Problema

Un paracaidista cae con arrastre del aire proporcional a $v^2$:

$$\frac{dv}{dt} = g\left(1 - \frac{v^2}{v_t^2}\right), \qquad v(0) = 0,$$

con $g = 9.81$ m/s² y $v_t = 50$ m/s. La solución analítica,
$v(t) = v_t \tanh(g t / v_t)$, se usa solo para comparar con los métodos numéricos.

## Archivos

| Archivo | Contenido |
|---|---|
| `modulo_edo.f90` | Módulo Fortran `edo`: función `f`, función `paso` y subrutina `resolver` (Euler, RK2 y RK4). |
| `EDO_RungeKutta_ESTUDIANTES.ipynb` | Notebook con la compilación, las actividades 1 a 4, la verificación y las respuestas de la sección D. |
| `informe_taller11.tex` | Reporte de una página (plantilla del curso). |

## Cómo ejecutarlo

1. Abrir el notebook en Google Colab y ejecutar las celdas en orden.
2. La celda `%%writefile modulo_edo.f90` crea el módulo en la carpeta `taller_edo`.
3. La celda de compilación genera la librería `edof` con F2PY. Equivale a:

   ```bash
   python -m numpy.f2py -c modulo_edo.f90 -m edof
   ```

   Se requiere `gfortran` y `numpy`. Después de compilar, hay que reiniciar el entorno y volver a ejecutar las celdas de preparación.
4. Ejecutar las actividades 1 a 4 y la celda de verificación.

Para usar la librería desde Python:

```python
import edof

edof.edo.f(t, v)                       # dv/dt
edof.edo.paso(metodo, t, v, h)         # un paso de tamaño h
t, v = edof.edo.resolver(metodo, h, n, v0)   # n pasos desde t = 0
```

`metodo`: 1 = Euler, 2 = RK2 (punto medio), 3 = RK4. Cualquier otro valor devuelve NaN.

## Resultados principales

| Caso | Valor obtenido | Referencia | Error relativo |
|---|---|---|---|
| Euler, $v(10)$ con $h = 1$ s [m/s] | 48.984612 | 48.062108 | 1.92 % |
| RK2, $v(10)$ con $h = 1$ s [m/s] | 47.950977 | 48.062108 | 0.231 % |
| RK4, $v(10)$ con $h = 1$ s [m/s] | 48.061162 | 48.062108 | 1.97e-3 % |
| RK4, $t_{99}$ con $h = 0.1$ s [s] | 13.4897 | 13.4896 | 1.34e-3 % |

- Orden de convergencia (pendientes log-log del error en $t = 10$ s): 0.99 (Euler), 2.04 (RK2) y 4.04 (RK4).
- RK4 con $h = 0.1$ s: error máximo de $1.11\times10^{-7}$ m/s en $[0, 30]$ s.
- Euler es inestable si $h > 2/\lambda = 5.10$ s, con $\lambda = 2g/v_t$.

## Uso de herramientas de IA

Se usó IA para corregir algunos errores de compilación y mejorar la redacción.
