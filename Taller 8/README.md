# Taller 8 — Cuerpo negro: constantes de Wien y de Stefan-Boltzmann, y espectro solar

**Curso:** Física Computacional (106018C) · **Semana 8** · **Lenguaje:** Fortran / Python
**Estudiante:** Angie Katherine Nazate Cuaspa

Este taller calcula, con métodos numéricos propios, la constante de desplazamiento de Wien (`b`), la constante de Stefan-Boltzmann (`σ`) y la longitud de onda del máximo del espectro del Sol (`T = 5772 K`), tomado como cuerpo negro.

## Contenido

| Archivo | Parte | Descripción |
|---|---|---|
| `T8_Maximos_Ceros_ESTUDIANTES_4.ipynb` | — | Notebook del taller (código, verificación y respuestas de la sección E) |
| `modulo_ceros.f90` | B | Módulo con `f`, `df` y los métodos de bisección, Newton y secante para `F(x) = x − n(1 − e⁻ˣ)` |
| `programa_wien.f90` | B | Resuelve `n = 5` y `n = 3` con los tres métodos y calcula `b = hc/(k_B x₅)` con la raíz de Newton |
| `modulo_romberg.f90` | C | Integración de Romberg (reutilizada del Taller 7) |
| `programa_sigma.f90` | C | Calcula `I = ∫ x³/(eˣ−1) dx` con y sin cambio de variable `x = t/(1−t)` y de ahí `σ` |
| `maximo_espectro.py` | D | Máximo de `B_λ` del Sol en mallas de 100, 50, 25 y 12.5 nm por tres métodos (a), (b) y (c) |

Los archivos `modulo_ejemplo.f90`, `ejemplo_*.f90`, `ejercicio_secante.f90` y `ejercicio_barrido.f90` son los ejemplos y ejercicios de la parte guiada del notebook.

## Requisitos

- `gfortran` (se usó con `-fcheck=bounds`).
- Python 3 con `numpy`, `scipy` y `matplotlib`.
- Todos los archivos deben estar en la misma carpeta de trabajo (por ejemplo, en Google Colab).

## Cómo ejecutarlo

Desde la carpeta de trabajo (en el notebook, estos comandos van en celdas con `!`):

```bash
# Parte B: ceros y constante de Wien
gfortran -fcheck=bounds -o programa_wien modulo_ceros.f90 programa_wien.f90 && ./programa_wien

# Parte C: Stefan-Boltzmann con Romberg
gfortran -fcheck=bounds -o programa_sigma modulo_romberg.f90 programa_sigma.f90 && ./programa_sigma

# Parte D: máximo del espectro solar
python maximo_espectro.py
```

Después se ejecuta la celda de verificación del notebook (sección F), que no debe modificarse y exige 5 de 5 PASS.

## Archivos de salida

| Archivo | Lo escribe | Contenido |
|---|---|---|
| `resultado_wien.dat` | `programa_wien` | Raíces e iteraciones de los tres métodos para `n = 5` y `n = 3` |
| `iteraciones_wien.dat` | `programa_wien` | Historial de iteraciones de cada método |
| `constante_wien.dat` | `programa_wien` | `x₅`, `x₃` y `b` |
| `resultado_sigma.dat` | `programa_sigma` | Nivel final, evaluaciones, integral y `σ`, con y sin cambio de variable |
| `maximo_espectro.dat` | `maximo_espectro.py` | `λ_max` por malla y método |
| `espectro_solar.png` | `maximo_espectro.py` | Figura del espectro con los máximos |

## Resultados principales

- **Raíces:** `x₅ = 4.9651142317` y `x₃ = 2.8214393721`. Con `n = 5`, la bisección necesita 37 iteraciones, Newton 4 y la secante 5.
- **Constante de Wien:** `b = 2.897771955×10⁻³ m K`, de donde `λ_max = b/T = 502.04 nm`. El máximo por unidad de frecuencia cae en 883.48 nm.
- **Stefan-Boltzmann:** con el cambio de variable, `I = 6.493939402267` (error `2.7×10⁻¹³`, `k = 10`, 1025 evaluaciones) y `σ = 5.670374419×10⁻⁸ W m⁻² K⁻⁴`.
- **Espectro solar (malla de 25 nm):** `λ_max` = 500.000 nm (a), 502.891 nm (b) y 502.042 nm (c).
- **Verificación:** 5 de 5 casos PASS.

## Observaciones

- **Valor inicial de Newton:** desde `x₀ = 0.5` converge a la raíz trivial `x = 0`, que no es el máximo; por eso se usa `x₀ = 10`.
- **Parada prematura de Romberg:** sin cambio de variable en `[0, 100]`, el método se detiene en `k = 1` con `I ≈ 1.6×10⁻¹⁵` en lugar de `π⁴/15 = 6.494`, porque todos los nodos caen en la cola del integrando.
- **Integrando:** se anula para `x ≤ 0` y `x > 700` para evitar el desbordamiento de `eˣ` y el `0/0` en el origen.

## Uso de IA

Se utilizó IA como apoyo para completar y revisar el código, los cálculos y la redacción. Los programas se ejecutaron y verificaron en Google Colab.
