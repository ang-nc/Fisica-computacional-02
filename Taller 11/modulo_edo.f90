! ============================================================
! Modulo:    edo
! Proposito: resolver la caida con arrastre del aire
!               dv/dt = g (1 - v^2/vt^2),  v(0) = v0
!            con Euler, RK2 (punto medio) y RK4.
! Se compila con F2PY como la libreria "edof":
!    python -m numpy.f2py -c modulo_edo.f90 -m edof
! Uso desde Python:
!    edof.edo.f(t, v)
!    edof.edo.paso(metodo, t, v, h)
!    t, v = edof.edo.resolver(metodo, h, n, v0)
! metodo: 1 = Euler, 2 = RK2, 3 = RK4.
! Cualquier otro valor de metodo devuelve NaN.
! ============================================================
module edo
  implicit none

  real(8), parameter :: g  = 9.81d0     ! aceleracion de la gravedad [m/s^2]
  real(8), parameter :: vt = 50.0d0     ! velocidad terminal [m/s]

contains

  ! ------------------------------------------------------------
  ! f: tasa de cambio dv/dt = g (1 - v^2/vt^2)
  ! Entradas: t [s] (no aparece en f, la ecuacion es autonoma), v [m/s]
  ! ------------------------------------------------------------
  real(8) function f(t, v)
    real(8), intent(in) :: t, v
    f = g*(1.0d0 - v**2/vt**2)
  end function f

  ! ------------------------------------------------------------
  ! paso: avanza un paso h desde (t, v) con el metodo elegido
  ! Entradas: metodo (1 Euler, 2 RK2, 3 RK4), t, v, h
  ! Salida:   v en t + h
  ! ------------------------------------------------------------
  real(8) function paso(metodo, t, v, h)
    integer, intent(in) :: metodo
    real(8), intent(in) :: t, v, h
    real(8) :: k1, k2, k3, k4, cero

    select case (metodo)
    case (1)                                    ! Euler
       k1 = f(t, v)
       paso = v + h*k1
    case (2)                                    ! RK2 (punto medio)
       k1 = f(t, v)
       k2 = f(t + h/2.0d0, v + h/2.0d0*k1)
       paso = v + h*k2
    case (3)                                    ! RK4
       k1 = f(t, v)
       k2 = f(t + h/2.0d0, v + h/2.0d0*k1)
       k3 = f(t + h/2.0d0, v + h/2.0d0*k2)
       k4 = f(t + h, v + h*k3)
       paso = v + h/6.0d0*(k1 + 2.0d0*k2 + 2.0d0*k3 + k4)
    case default                                ! metodo no valido: NaN
       cero = 0.0d0
       paso = cero/cero
    end select
  end function paso

  ! ------------------------------------------------------------
  ! resolver: n pasos de tamano h desde t = 0 con v(0) = v0
  ! Entradas: metodo, h, n, v0
  ! Salidas:  t(n+1) y v(n+1), con t(i) = (i-1) h
  ! ------------------------------------------------------------
  subroutine resolver(metodo, h, n, v0, t, v)
    integer, intent(in)  :: metodo, n
    real(8), intent(in)  :: h, v0
    real(8), intent(out) :: t(n+1), v(n+1)
    integer :: i

    do i = 1, n + 1
       t(i) = real(i - 1, 8)*h                  ! t = 0, h, 2h, ..., n h
    end do

    v(1) = v0                                   ! condicion inicial
    do i = 1, n
       v(i+1) = paso(metodo, t(i), v(i), h)     ! se usa el t del inicio del paso
    end do
  end subroutine resolver

end module edo
