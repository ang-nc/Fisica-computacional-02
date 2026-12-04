! ============================================================
! Módulo:    integracion
! Propósito: reglas compuestas del trapecio y de Simpson para
!            una función muestreada en n puntos equiespaciados.
!            Se compila como librería de Python con F2PY:
!            python -m numpy.f2py -c modulo_integracion.f90 -m integ
! ============================================================
module integracion
  implicit none
contains

  ! trapecio: regla compuesta del trapecio
  !   T = h*[ (y(1) + y(n))/2 + sum(y(2:n-1)) ]
  ! Entradas: n, número de puntos; y(n), valores de la función; h, paso
  ! Salida:   s, integral aproximada (orden h^2)
  ! Si n < 2 no hay intervalos y se devuelve NaN (no se usa stop).
  subroutine trapecio(n, y, h, s)
    integer, intent(in)  :: n
    real(8), intent(in)  :: y(n), h
    real(8), intent(out) :: s
    real(8) :: cero
    if (n < 2) then
       cero = 0.0d0
       s = 0.0d0/cero                         ! NaN: dato inválido
    else
       s = h*(0.5d0*(y(1) + y(n)) + sum(y(2:n-1)))
    end if
  end subroutine trapecio

  ! simpson: regla compuesta de Simpson 1/3
  !   S = h/3*[ y(1) + y(n) + 4*sum(y pares) + 2*sum(y impares interiores) ]
  ! Entradas: n, número de puntos (impar); y(n), valores; h, paso
  ! Salida:   s, integral aproximada (orden h^4)
  ! Si n es par o n < 3 el método no aplica y se devuelve NaN (no se usa stop).
  subroutine simpson(n, y, h, s)
    integer, intent(in)  :: n
    real(8), intent(in)  :: y(n), h
    real(8), intent(out) :: s
    real(8) :: cero
    if (n < 3 .or. mod(n, 2) == 0) then
       cero = 0.0d0
       s = 0.0d0/cero                         ! NaN: dato inválido
    else
       s = h/3.0d0*(y(1) + y(n) + 4.0d0*sum(y(2:n-1:2)) + 2.0d0*sum(y(3:n-2:2)))
    end if
  end subroutine simpson

end module integracion
