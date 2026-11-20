"""
maximo_espectro.py
Maximo del espectro de cuerpo negro del Sol (T = 5772 K) en una malla uniforme
de longitudes de onda en [100, 3000] nm, para pasos de 100, 50, 25 y 12.5 nm.

lambda_max se obtiene de tres maneras:
  (a) mayor valor del arreglo
  (b) cero del spline de la derivada central
  (c) cero de la derivada del spline de B_lambda
En (b) y (c) se conservan los ceros con segunda derivada negativa y, si queda
mas de uno, el mas cercano al resultado de (a).

Entrada : constante_wien.dat  (x5, x3, b [m K])
Salidas : maximo_espectro.dat, espectro_solar.png
"""
import numpy as np
import matplotlib.pyplot as plt
from scipy.interpolate import CubicSpline

# --- Constantes fisicas (SI, CODATA 2019, valores exactos) ---
H  = 6.62607015e-34     # J s
C  = 299792458.0        # m/s
KB = 1.380649e-23       # J/K

T = 5772.0              # K, temperatura efectiva del Sol
LAM_MIN, LAM_MAX = 100.0, 3000.0          # nm
PASOS = [100.0, 50.0, 25.0, 12.5]         # nm


def planck_lambda(lam_nm, T):
    """B_lambda de Planck [W m^-2 sr^-1 nm^-1], con lambda en nm."""
    lam = np.asarray(lam_nm, dtype=float) * 1e-9          # m
    x = H * C / (lam * KB * T)
    B = 2.0 * H * C**2 / lam**5 / np.expm1(x)             # W m^-2 sr^-1 m^-1
    return B * 1e-9                                       # por nm


def malla(paso):
    """Malla uniforme en [LAM_MIN, LAM_MAX] con el paso dado."""
    n = int(round((LAM_MAX - LAM_MIN) / paso)) + 1
    return np.linspace(LAM_MIN, LAM_MAX, n)


def elegir_cero(spl_der, raices, lam_a):
    """Entre los ceros de spl_der, conserva los de segunda derivada negativa
    (maximos) y devuelve el mas cercano a lam_a (nan si no hay ninguno)."""
    raices = np.asarray(raices, dtype=float)
    if raices.size == 0:
        return np.nan
    maximos = raices[spl_der.derivative()(raices) < 0.0]
    if maximos.size == 0:
        return np.nan
    return maximos[np.argmin(np.abs(maximos - lam_a))]


def maximos(lam, B):
    """Devuelve (a, b, c): lambda_max por los tres metodos [nm]."""
    paso = lam[1] - lam[0]

    # (a) mayor valor del arreglo
    lam_a = lam[np.argmax(B)]

    # (b) derivada central en los nodos interiores -> spline -> ceros
    dB = (B[2:] - B[:-2]) / (2.0 * paso)
    spl_dB = CubicSpline(lam[1:-1], dB)
    lam_b = elegir_cero(spl_dB, spl_dB.roots(extrapolate=False), lam_a)

    # (c) spline de B -> derivada del spline -> ceros
    spl_B = CubicSpline(lam, B)
    spl_c = spl_B.derivative()
    lam_c = elegir_cero(spl_c, spl_c.roots(extrapolate=False), lam_a)

    return lam_a, lam_b, lam_c


def main():
    # x5, x3 y b del programa de Fortran
    x5, x3, b = np.atleast_1d(np.loadtxt('constante_wien.dat'))[:3]
    lam_wien = b / T * 1e9                         # nm, lambda_max = b/T
    lam_nu = H * C / (KB * T * x3) * 1e9           # nm, maximo en frecuencia

    filas = []
    resultados = {}
    for paso in PASOS:
        lam = malla(paso)
        B = planck_lambda(lam, T)
        a, bb, c = maximos(lam, B)
        resultados[paso] = (lam, B, a, bb, c)
        filas.append([paso, abs(a - lam_wien), abs(bb - lam_wien), abs(c - lam_wien)])

    np.savetxt('maximo_espectro.dat', np.array(filas),
               fmt=['%8.2f', '%.8e', '%.8e', '%.8e'])

    # --- Resultados en pantalla ---
    print(f'T = {T:.0f} K   x5 = {x5:.10f}   x3 = {x3:.10f}   b = {b:.9e} m K')
    print(f'lambda_max = b/T = {lam_wien:.4f} nm')
    print(f'lambda del maximo en frecuencia = hc/(kB T x3) = {lam_nu:.4f} nm')
    print()
    print('lambda_max encontrado [nm]')
    print(f"{'dl [nm]':>8} {'(a) max':>11} {'(b) spl. der.':>14} {'(c) der. spl.':>14}")
    for paso in PASOS:
        _, _, a, bb, c = resultados[paso]
        print(f'{paso:8.1f} {a:11.4f} {bb:14.4f} {c:14.4f}')
    print()
    print('Error absoluto frente a b/T [nm]')
    print(f"{'dl [nm]':>8} {'(a)':>12} {'(b)':>12} {'(c)':>12}")
    for f_ in filas:
        print(f'{f_[0]:8.1f} {f_[1]:12.6f} {f_[2]:12.6f} {f_[3]:12.6f}')
    print()
    print('Archivos escritos: maximo_espectro.dat, espectro_solar.png')

    # --- Figura: malla de 25 nm ---
    lam, B, a, bb, c = resultados[25.0]
    lam_fino = np.linspace(LAM_MIN, LAM_MAX, 3000)

    fig, ax = plt.subplots(figsize=(8, 5))
    ax.plot(lam_fino, planck_lambda(lam_fino, T), color='0.75', lw=1.5,
            label='$B_\\lambda$ exacta')
    ax.plot(lam, B, 'o', ms=3, color='tab:blue', label='malla de 25 nm')
    ax.axvline(c, color='tab:red', ls='--',
               label=f'$\\lambda_{{\\max}}$ (spline, c) = {c:.1f} nm')
    ax.axvline(lam_wien, color='k', ls=':',
               label=f'$\\lambda_{{\\max}} = b/T$ = {lam_wien:.1f} nm')
    ax.axvline(lam_nu, color='tab:green', ls='-.',
               label=f'$\\lambda = hc/(k_BTx_3)$ = {lam_nu:.1f} nm')
    ax.set_xlabel('$\\lambda$ [nm]')
    ax.set_ylabel('$B_\\lambda$ [W m$^{-2}$ sr$^{-1}$ nm$^{-1}$]')
    ax.set_title(f'Espectro de cuerpo negro del Sol, T = {T:.0f} K')
    ax.set_xlim(LAM_MIN, LAM_MAX)
    ax.legend()
    fig.tight_layout()
    fig.savefig('espectro_solar.png', dpi=200)
    plt.close(fig)


if __name__ == '__main__':
    main()
