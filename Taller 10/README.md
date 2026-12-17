# Taller 10 (B): DFT en Fortran con F2PY y fenómeno de Gibbs

Física Computacional (106018C), Univalle, Semana 10.

Se implementa en Fortran una librería de transformada discreta de Fourier (DFT), se llama desde Python con F2PY y se usa para estudiar el fenómeno de Gibbs en una señal caja de N = 1024 muestras (312 ceros, 400 unos y 312 ceros).

## Contenido

| Archivo | Descripción |
|---|---|
| `T10B_Fourier_Gibbs_ESTUDIANTES_5.ipynb` | Notebook con las Actividades 1 a 4, las respuestas de la sección D y la celda de verificación (3 de 3 PASS). |
| `modulo_fourier.f90` | Módulo Fortran `fourier` con `matriz_dft`, `dft` e `idft`. |
| `FISICA_COMPUTACIONAL__TALLER_10.pdf` | Informe de una página con la plantilla de la asignatura. |

## Requisitos

- Python 3 con `numpy` y `matplotlib`
- `gfortran`
- `meson` y `ninja` (los necesita F2PY en Python 3.12 o superior)

En Colab, la celda de compilación del notebook ya instala `meson` y `ninja`. En local:

```bash
pip install numpy matplotlib meson ninja
```

## Cómo ejecutarlo

1. Abre el notebook y ejecuta las celdas en orden. La celda `%%writefile` crea `modulo_fourier.f90` en la carpeta de trabajo `taller_fourier`.
2. La celda de compilación genera la librería `fou`. Si prefieres hacerlo a mano:

   ```bash
   python -m numpy.f2py -c modulo_fourier.f90 -m fou
   ```

3. Desde Python:

   ```python
   import fou
   X = fou.fourier.dft(x)        # x: arreglo de N elementos
   x2 = fou.fourier.idft(X)
   W = fou.fourier.matriz_dft(N)
   ```

## Qué hace la librería

- `matriz_dft(n)`: matriz de Fourier `W_jk = exp(-2πi mod(jk, n)/n)`. Se usa `mod` para mantener el ángulo en [0, 2π).
- `dft(x)`: calcula `X = W x` con `matmul`.
- `idft(X)`: calcula `x = W^H X / N`.

El costo es de orden N²: con N = 1024 son 1 048 576 multiplicaciones complejas, y si N se duplica el tiempo se multiplica por 4.

## Resultados principales

- `dft` frente a `np.fft.fft` (N = 64): error de 5.6e-15. `idft(dft(x))`: 9.9e-16. `W W^H` frente a `64 I`: 1.1e-14.
- Espectro de la caja frente a la fórmula analítica: error máximo de 1.0e-13.
- Reconstrucciones filtradas reales: parte imaginaria máxima menor que 7.2e-16.

Fenómeno de Gibbs (filtro pasa-bajos que conserva `j ≤ K` y `j ≥ N-K`):

| K | Sobrepaso [%] | K·d | E_K / E_2K |
|---:|---:|---:|---:|
| 8 | 8.37 | 516 | 1.424 |
| 16 | 7.98 | 504 | 1.424 |
| 32 | 8.80 | 496 | 1.399 |
| 64 | 8.91 | 544 | 1.443 |

El sobrepaso no desaparece al aumentar K (el valor límite de la serie de Fourier es 8.95 %). Lo que cambia es la posición del máximo, que se acerca al salto como 1/K, y el error, que baja como K^(-1/2).

## Notas

- Al filtrar hay que conservar ambos extremos del arreglo de coeficientes. Si solo se anulan los últimos, se rompe la simetría `X_{N-j} = conj(X_j)` y la señal reconstruida sale compleja.
- `np.fft.fft` se usó solo para comparar, nunca dentro de la librería.
