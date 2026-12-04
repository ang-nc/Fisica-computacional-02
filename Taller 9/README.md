# Taller 10: librería de integración en Fortran con F2PY

Física Computacional. Se programan la regla compuesta del trapecio y la de
Simpson en un módulo de Fortran, se compilan como librería de Python con F2PY
y se usan desde un notebook para integrar, medir la convergencia y comparar
tiempos.

## Contenido de la carpeta

| Archivo | Descripción |
|---|---|
| `modulo_integracion.f90` | Módulo `integracion` con las subrutinas `trapecio` y `simpson` |
| `T9F2PY_library_students_5.ipynb` | Notebook del taller con las actividades y las respuestas de la sección D |
| `README.md` | Este archivo |

La librería `integ.*.so` se genera al compilar y no se incluye en el repositorio.

## Requisitos

- Python 3.12 o superior con NumPy (incluye F2PY).
- Un compilador de Fortran (`gfortran`), además de `meson` y `ninja`, que
  F2PY usa desde Python 3.12.
- En Google Colab la celda de preparación del notebook deja todo listo.

## Compilación

Desde la carpeta `taller_f2py`:

```bash
python -m numpy.f2py -c modulo_integracion.f90 -m integ
```

Esto genera `integ.*.so` (Linux y Colab) o `integ.*.pyd` (Windows).
Si se modifica el `.f90`, hay que recompilar y **reiniciar el entorno de
ejecución** antes de volver a importar: Python carga la librería una sola
vez por sesión.

## Uso

```python
import numpy as np
from integ import integracion as lib

x = np.linspace(0.0, np.pi, 81)
h = x[1] - x[0]
y = np.sin(x)

print(lib.trapecio(y, h))   # aproxima 2
print(lib.simpson(y, h))    # aproxima 2 (requiere un número impar de puntos)
```

## Subrutinas

Ambas reciben `n` (número de puntos), `y(n)` (valores de la función en puntos
equiespaciados) y `h` (paso), y devuelven la integral en `s`. Todo está en
`real(8)`.

| Subrutina | Fórmula | Orden |
|---|---|---|
| `trapecio` | `h*(0.5*(y(1)+y(n)) + sum(y(2:n-1)))` | h² |
| `simpson` | `h/3*(y(1)+y(n) + 4*sum(y(2:n-1:2)) + 2*sum(y(3:n-2:2)))` | h⁴ |

Si los datos no son válidos (`n < 2` en el trapecio; `n` par o `n < 3` en
Simpson) devuelven NaN. No se usa `stop`, porque detendría el intérprete de
Python.

## Resultados

- **Convergencia** para la integral de sin x entre 0 y π, al duplicar los
  subintervalos: la razón entre errores es ≈ 4 para el trapecio (orden 2) y
  ≈ 16 para Simpson (orden 4).
- **Constante de Stefan-Boltzmann** con Simpson, n = 2001 y el cambio de
  variable x = t/(1−t): la integral I coincide con π⁴/15 y da
  σ ≈ 5.670374 × 10⁻⁸ W m⁻² K⁻⁴.
- **Tiempos** con n = 10⁶ + 1 muestras:

| Implementación | Tiempo [ms] |
|---|---|
| Python puro (ciclo `for`) | 173.401 |
| Fortran (F2PY) | 1.544 |
| `np.trapezoid` | 5.997 |

  El trapecio de Fortran fue 112 veces más rápido que el de Python puro.

## Verificación

La última celda de verificación del notebook importa la librería y prueba las
dos reglas con integrales de valor conocido. No se modifica y debe dar 3 de 3
PASS.

## Notas

- Los procedimientos que se llaman desde Python usan `real(8)`; F2PY no
  reconoce parámetros de módulo como `dp`.
- Las subrutinas parten del trabajo del Taller 7. En Simpson, `n` ahora cuenta
  puntos y no subintervalos, por eso los índices cambian a `y(2:n-1:2)` y
  `y(3:n-2:2)`.
