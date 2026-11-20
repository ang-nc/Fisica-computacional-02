
! ================================================================
! MODULO: modulo_ceros
!
! Este modulo contiene las funciones y los metodos numericos
! necesarios para encontrar las raices de una ecuacion no lineal.
!
! Se implementan tres metodos:
! 1. Biseccion.
! 2. Newton-Raphson.
! 3. Secante.
!
! La funcion que se desea resolver es:
!
!       f(x) = x - n(1 - exp(-x))
!
! El objetivo es encontrar un valor de x para el cual f(x) = 0.
! ================================================================

module modulo_ceros

  ! Evita que las variables y procedimientos del modulo sean
  ! accesibles desde otros programas, salvo los que se declaren
  ! explicitamente como publicos.
  implicit none

  ! Por defecto, todos los elementos del modulo son privados.
  private

  ! Define la precision numerica que se utilizara en los calculos.
  ! selected_real_kind(15,307) solicita un tipo real con al menos
  ! 15 digitos decimales de precision y un rango de exponente amplio.
  ! Esto permite reducir los errores de redondeo.
  integer, parameter, public :: dp = selected_real_kind(15, 307)

  ! Establece el numero maximo de iteraciones permitidas para
  ! cada uno de los metodos numericos.
  integer, parameter, public :: maxit = 1000

  ! Permite que estas funciones y subrutinas puedan utilizarse
  ! desde otros programas que importen el modulo.
  public :: f, df, biseccion, newton, secante

contains

  ! ==============================================================
  ! 1. FUNCION ORIGINAL f(x)
  ! ==============================================================

  ! Define la funcion matematica:
  !
  !       f(x) = x - n(1 - e^(-x))
  !
  ! Esta es la funcion cuya raiz se quiere encontrar.
  !
  ! pure indica que la funcion no modifica variables externas
  ! ni produce efectos secundarios.
  !
  ! x: valor real donde se evalua la funcion.
  ! n: parametro entero de la ecuacion.
  ! y: resultado de evaluar la funcion.
  pure function f(x, n) result(y)

    ! Declara x como dato de entrada y utiliza precision dp.
    real(dp), intent(in) :: x

    ! Declara n como parametro entero de entrada.
    integer,  intent(in) :: n

    ! Declara y como variable real que almacenara el resultado.
    real(dp) :: y

    ! Evalua la expresion matematica.
    ! real(n,dp) convierte el entero n al tipo real de precision dp.
    ! exp(-x) calcula la funcion exponencial e^(-x).
    y = x - real(n, dp) * (1.0_dp - exp(-x))

  ! Finaliza la definicion de la funcion.
  end function f


  ! ==============================================================
  ! 2. DERIVADA DE LA FUNCION df(x)
  ! ==============================================================

  ! Define la primera derivada de la funcion original:
  !
  !       f'(x) = 1 - n e^(-x)
  !
  ! Esta derivada es necesaria para aplicar el metodo de
  ! Newton-Raphson.
  !
  ! x: punto donde se evalua la derivada.
  ! n: parametro entero de la ecuacion.
  ! y: resultado de evaluar la derivada.
  pure function df(x, n) result(y)

    ! Recibe el valor de x como dato de entrada.
    real(dp), intent(in) :: x

    ! Recibe el parametro n como entero.
    integer,  intent(in) :: n

    ! Variable que almacenara el resultado de la derivada.
    real(dp) :: y

    ! Calcula la derivada de la funcion.
    y = 1.0_dp - real(n, dp) * exp(-x)

  ! Finaliza la funcion derivada.
  end function df


  ! ==============================================================
  ! 3. METODO DE BISECCION
  ! ==============================================================

  ! Este metodo permite aproximar una raiz de la funcion
  ! utilizando un intervalo inicial [a,b].
  !
  ! Para aplicarlo, se necesita que:
  !
  !       f(a)*f(b) <= 0
  !
  ! Es decir, debe existir un cambio de signo en los extremos
  ! del intervalo, suponiendo que la funcion sea continua.
  !
  ! El procedimiento consiste en:
  ! 1. Calcular el punto medio del intervalo.
  ! 2. Evaluar la funcion en ese punto.
  ! 3. Identificar en que mitad se encuentra el cambio de signo.
  ! 4. Repetir hasta alcanzar la tolerancia establecida.
  !
  ! n: parametro de la funcion.
  ! a0,b0: extremos iniciales del intervalo.
  ! eps: tolerancia de error.
  ! raiz: aproximacion final de la raiz.
  ! iter: numero de iteraciones realizadas.
  ! hist: arreglo opcional que almacena las aproximaciones.
  subroutine biseccion(n, a0, b0, eps, raiz, iter, hist)

    ! Parametro entero que recibe la funcion.
    integer,  intent(in)  :: n

    ! Extremos iniciales del intervalo y tolerancia.
    real(dp), intent(in)  :: a0, b0, eps

    ! Variable de salida que almacena la raiz aproximada.
    real(dp), intent(out) :: raiz

    ! Variable de salida que almacena las iteraciones.
    integer,  intent(out) :: iter

    ! Arreglo opcional para guardar las aproximaciones
    ! obtenidas durante cada iteracion.
    real(dp), intent(out), optional :: hist(:)

    ! Variables locales:
    ! a y b representan los extremos actuales del intervalo.
    ! c representa el punto medio del intervalo.
    real(dp) :: a, b, c

    ! Inicializa los extremos con los valores recibidos.
    a = a0
    b = b0

    ! Inicializa el contador de iteraciones en cero.
    iter = 0

    ! Comprueba que los extremos tengan signos opuestos
    ! o que alguno de ellos sea exactamente una raiz.
    ! Si ambos valores tienen el mismo signo, el metodo
    ! no puede garantizar una raiz dentro del intervalo.
    if (f(a, n) * f(b, n) > 0.0_dp) stop 'biseccion: f(a) y f(b) tienen el mismo signo'

    ! Inicia el ciclo de iteraciones.
    do

      ! Aumenta el contador en una unidad.
      iter = iter + 1

      ! Comprueba que no se supere el maximo permitido.
      if (iter > maxit) stop 'biseccion: se excedio el maximo de iteraciones'

      ! Calcula el punto medio del intervalo:
      !
      !       c = (a+b)/2
      !
      ! Este punto divide el intervalo en dos partes iguales.
      c = 0.5_dp * (a + b)

      ! Comprueba si el usuario proporciono el arreglo hist.
      if (present(hist)) then

        ! Verifica que exista espacio disponible en el arreglo
        ! antes de guardar la aproximacion.
        if (iter <= size(hist)) hist(iter) = c

      end if

      ! Criterio de parada:
      ! Si la distancia entre el extremo derecho y el punto medio
      ! es menor o igual a la tolerancia, se termina el proceso.
      if (b - c <= eps) exit

      ! Evalua si existe un cambio de signo entre a y c.
      ! Si el producto es negativo o cero, la raiz esta
      ! en la primera mitad del intervalo.
      if (f(a, n) * f(c, n) <= 0.0_dp) then

        ! Actualiza el extremo derecho.
        ! El nuevo intervalo sera [a,c].
        b = c

      else

        ! Si no existe cambio de signo entre a y c,
        ! la raiz se encuentra en la segunda mitad.
        ! El nuevo intervalo sera [c,b].
        a = c

      end if

    ! Repite hasta que se cumpla el criterio de parada.
    end do

    ! Guarda el ultimo punto medio como raiz aproximada.
    raiz = c

  ! Finaliza el procedimiento de biseccion.
  end subroutine biseccion


  ! ==============================================================
  ! 4. METODO DE NEWTON-RAPHSON
  ! ==============================================================

  ! Este metodo encuentra una raiz utilizando la funcion
  ! original y su primera derivada.
  !
  ! Se parte de una aproximacion inicial x0 y se utiliza
  ! la formula iterativa:
  !
  !       x_(k+1) = x_k - f(x_k)/f'(x_k)
  !
  ! Geometricamente, se utiliza la recta tangente a la curva
  ! en el punto actual para obtener una nueva aproximacion.
  !
  ! El procedimiento se repite hasta que la diferencia
  ! entre dos aproximaciones consecutivas sea menor que eps.
  !
  ! n: parametro de la funcion.
  ! x0: aproximacion inicial.
  ! eps: tolerancia de error.
  ! raiz: raiz aproximada.
  ! iter: numero de iteraciones.
  ! hist: arreglo opcional con las aproximaciones.
  subroutine newton(n, x0, eps, raiz, iter, hist)

    ! Recibe el parametro entero de la funcion.
    integer,  intent(in)  :: n

    ! Recibe el punto inicial y la tolerancia.
    real(dp), intent(in)  :: x0, eps

    ! Variable de salida que contiene la raiz aproximada.
    real(dp), intent(out) :: raiz

    ! Contador de iteraciones.
    integer,  intent(out) :: iter

    ! Arreglo opcional para almacenar las aproximaciones.
    real(dp), intent(out), optional :: hist(:)

    ! x almacena la aproximacion actual.
    ! xn almacena la nueva aproximacion.
    real(dp) :: x, xn

    ! Inicializa la aproximacion con el valor inicial x0.
    x = x0

    ! Inicializa el contador de iteraciones.
    iter = 0

    ! Inicia el ciclo iterativo.
    do

      ! Incrementa el numero de iteraciones.
      iter = iter + 1

      ! Verifica que no se supere el maximo permitido.
      if (iter > maxit) stop 'newton: se excedio el maximo de iteraciones'

      ! Comprueba que la derivada no sea cero.
      ! Si f'(x) = 0, no se puede realizar la division
      ! de la formula de Newton-Raphson.
      if (df(x, n) == 0.0_dp) stop 'newton: derivada nula'

      ! Aplica la formula de Newton-Raphson:
      !
      !       xn = x - f(x)/f'(x)
      !
      ! Obtiene una nueva aproximacion a la raiz.
      xn = x - f(x, n) / df(x, n)

      ! Comprueba si se solicito almacenar el historial.
      if (present(hist)) then

        ! Verifica que el arreglo tenga espacio suficiente.
        ! Guarda la nueva aproximacion en la posicion iter.
        if (iter <= size(hist)) hist(iter) = xn

      end if

      ! Criterio de parada:
      ! Calcula la diferencia absoluta entre la nueva
      ! aproximacion y la aproximacion anterior.
      !
      ! Si es menor que eps, se considera alcanzada
      ! la tolerancia y se termina el procedimiento.
      if (abs(xn - x) < eps) exit

      ! Actualiza x con la nueva aproximacion.
      ! Esta sera utilizada en la siguiente iteracion.
      x = xn

    ! Repite el procedimiento hasta cumplir la tolerancia.
    end do

    ! Guarda la ultima aproximacion obtenida como raiz.
    raiz = xn

  ! Finaliza el metodo de Newton-Raphson.
  end subroutine newton


  ! ==============================================================
  ! 5. METODO DE LA SECANTE
  ! ==============================================================

  ! Este metodo permite encontrar una raiz utilizando dos
  ! aproximaciones iniciales, sin necesidad de calcular
  ! explicitamente la derivada de la funcion.
  !
  ! Se basa en construir una recta secante entre dos puntos
  ! de la curva y utilizar su interseccion con el eje x.
  !
  ! La formula iterativa es:
  !
  !       x_(k+1) = x_k - f(x_k)*(x_k-x_(k-1))
  !                       / (f(x_k)-f(x_(k-1)))
  !
  ! El proceso se repite hasta que la diferencia entre
  ! dos aproximaciones consecutivas sea menor que eps.
  !
  ! n: parametro de la funcion.
  ! x0,x1: dos aproximaciones iniciales.
  ! eps: tolerancia de error.
  ! raiz: raiz aproximada.
  ! iter: numero de iteraciones.
  ! hist: arreglo opcional de aproximaciones.
  subroutine secante(n, x0, x1, eps, raiz, iter, hist)

    ! Recibe el parametro entero de la funcion.
    integer,  intent(in)  :: n

    ! Recibe las dos aproximaciones iniciales y la tolerancia.
    real(dp), intent(in)  :: x0, x1, eps

    ! Variable de salida para almacenar la raiz.
    real(dp), intent(out) :: raiz

    ! Variable que almacena el numero de iteraciones.
    integer,  intent(out) :: iter

    ! Arreglo opcional para guardar las aproximaciones.
    real(dp), intent(out), optional :: hist(:)

    ! xa: aproximacion anterior.
    ! xb: aproximacion actual.
    ! xn: nueva aproximacion calculada.
    ! fa: valor de la funcion evaluada en xa.
    ! fb: valor de la funcion evaluada en xb.
    real(dp) :: xa, xb, xn, fa, fb

    ! Inicializa las dos aproximaciones.
    xa = x0
    xb = x1

    ! Inicializa el contador.
    iter = 0

    ! Inicia el ciclo iterativo.
    do

      ! Incrementa el contador de iteraciones.
      iter = iter + 1

      ! Comprueba que no se supere el maximo de iteraciones.
      if (iter > maxit) stop 'secante: se excedio el maximo de iteraciones'

      ! Evalua la funcion en la aproximacion anterior.
      fa = f(xa, n)

      ! Evalua la funcion en la aproximacion actual.
      fb = f(xb, n)

      ! Comprueba que los valores de la funcion sean diferentes.
      ! Si fb = fa, el denominador de la formula es cero
      ! y no se puede realizar la division.
      if (fb == fa) stop 'secante: division por cero'

      ! Aplica la formula del metodo de la secante:
      !
      !       xn = xb - fb*(xb-xa)/(fb-fa)
      !
      ! Esta expresion calcula la interseccion de la recta
      ! secante con el eje horizontal.
      xn = xb - fb * (xb - xa) / (fb - fa)

      ! Comprueba si el usuario proporciono el historial.
      if (present(hist)) then

        ! Verifica que exista espacio en el arreglo.
        ! Almacena la nueva aproximacion en la posicion iter.
        if (iter <= size(hist)) hist(iter) = xn

      end if

      ! Criterio de parada:
      ! Si la diferencia entre la nueva aproximacion xn
      ! y la aproximacion actual xb es menor que eps,
      ! se considera que se alcanzo la precision deseada.
      if (abs(xn - xb) < eps) exit

      ! Actualiza las aproximaciones para la siguiente iteracion.
      !
      ! La aproximacion actual pasa a ser la anterior.
      xa = xb

      ! La nueva aproximacion pasa a ser la actual.
      xb = xn

    ! Repite el procedimiento hasta alcanzar la tolerancia.
    end do

    ! Guarda la ultima aproximacion calculada como raiz.
    raiz = xn

  ! Finaliza el metodo de la secante.
  end subroutine secante

! ================================================================
! FINAL DEL MODULO
!
! El modulo queda disponible para ser utilizado desde otros
! programas Fortran mediante la instruccion:
!
!       use modulo_ceros
!
! De esta manera se pueden utilizar las funciones f y df,
! asi como los tres metodos numericos implementados.
! ================================================================
end module modulo_ceros
