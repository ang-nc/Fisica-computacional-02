
! ================================================================
! PROGRAMA: programa_wien
!
! Este programa utiliza los metodos numericos implementados
! en el modulo modulo_ceros para encontrar las raices de
! la ecuacion:
!
!       f(x) = x - n(1 - e^(-x))
!
! Se utilizan tres metodos numericos:
! 1. Biseccion.
! 2. Newton-Raphson.
! 3. Secante.
!
! Se realizan los calculos para n = 5 y n = 3.
!
! Finalmente, se utiliza la raiz obtenida mediante Newton
! para calcular la constante de desplazamiento de Wien:
!
!       b = h*c/(kB*x5)
!
! Los resultados se almacenan en tres archivos:
! - resultado_wien.dat
! - iteraciones_wien.dat
! - constante_wien.dat
! ================================================================

program programa_wien

  ! Importa el modulo modulo_ceros.
  ! Esto permite utilizar las funciones f y df, y los metodos
  ! numericos biseccion, newton y secante.
  use modulo_ceros

  ! Obliga a declarar todas las variables antes de utilizarlas.
  implicit none

  ! ==============================================================
  ! 1. DECLARACION DE CONSTANTES
  ! ==============================================================

  ! Define la tolerancia numerica utilizada por los metodos.
  ! El valor 1.0e-10 representa 0.0000000001.
  ! El sufijo _dp indica que se utiliza la precision definida
  ! en el modulo modulo_ceros.
  real(dp), parameter :: eps = 1.0e-10_dp

  ! Constantes fisicas del Sistema Internacional.
  ! Se utilizan para calcular la constante de desplazamiento
  ! de Wien.

  ! Constante de Planck.
  ! Su valor representa la relacion entre la energia
  ! de un foton y su frecuencia.
  ! Unidad: joule por segundo (J s).
  real(dp), parameter :: h  = 6.62607015e-34_dp

  ! Velocidad de la luz en el vacio.
  ! Unidad: metros por segundo (m/s).
  real(dp), parameter :: cl = 299792458.0_dp

  ! Constante de Boltzmann.
  ! Relaciona la temperatura con la energia termica.
  ! Unidad: joule por kelvin (J/K).
  real(dp), parameter :: kb = 1.380649e-23_dp

  ! Numero maximo de aproximaciones que se pueden almacenar
  ! para cada metodo numerico en el arreglo de historial.
  integer, parameter :: nh = 200

  ! ==============================================================
  ! 2. DECLARACION DE VARIABLES
  ! ==============================================================

  ! Arreglo que almacena las aproximaciones obtenidas durante
  ! las iteraciones de cada metodo numerico.
  ! Su capacidad maxima es de 200 valores.
  real(dp) :: hist(nh), x5, x3, r, b

  ! it: almacena el numero de iteraciones de cada metodo.
  ! k: contador utilizado para recorrer los tres metodos.
  ! m: contador que permite realizar los calculos para n=5 y n=3.
  ! n: parametro entero de la funcion matematica.
  integer  :: it, k, m, n

  ! Variables que identifican los archivos de salida.
  ! Cada una representa una unidad de archivo diferente.
  integer  :: u_res, u_it, u_cte

  ! Arreglo que almacena el numero de iteraciones de los
  ! tres metodos numericos.
  !
  ! nit(1): iteraciones de biseccion.
  ! nit(2): iteraciones de Newton.
  ! nit(3): iteraciones de secante.
  integer  :: nit(3)

  ! Arreglo que almacena las raices aproximadas obtenidas
  ! mediante los tres metodos numericos.
  !
  ! raices(1): raiz obtenida por biseccion.
  ! raices(2): raiz obtenida por Newton.
  ! raices(3): raiz obtenida por secante.
  real(dp) :: raices(3)

  ! ==============================================================
  ! 3. APERTURA DE ARCHIVOS
  ! ==============================================================

  ! Abre o crea el archivo resultado_wien.dat.
  !
  ! newunit asigna automaticamente un identificador de unidad.
  ! file indica el nombre del archivo.
  ! status='replace' crea el archivo o reemplaza uno existente.
  ! action='write' permite escribir informacion en el archivo.
  !
  ! En este archivo se guardaran las raices y el numero
  ! de iteraciones de cada metodo.
  open(newunit=u_res, file='resultado_wien.dat',   status='replace', action='write')

  ! Abre o crea el archivo iteraciones_wien.dat.
  !
  ! En este archivo se guardara el historial de aproximaciones
  ! obtenidas en cada iteracion de los tres metodos.
  open(newunit=u_it,  file='iteraciones_wien.dat', status='replace', action='write')

  ! Abre o crea el archivo constante_wien.dat.
  !
  ! En este archivo se almacenaran:
  ! - La raiz correspondiente a n=5.
  ! - La raiz correspondiente a n=3.
  ! - La constante de desplazamiento de Wien.
  open(newunit=u_cte, file='constante_wien.dat',   status='replace', action='write')

  ! ==============================================================
  ! 4. CICLO PRINCIPAL PARA LOS VALORES DE n
  ! ==============================================================

  ! Este ciclo permite realizar los calculos dos veces:
  !
  ! Primera repeticion: n = 5.
  ! Segunda repeticion: n = 3.
  !
  ! La variable m controla cual de los dos valores se utiliza.
  do m = 1, 2

     ! Comprueba si se esta realizando la primera repeticion.
     if (m == 1) then

        ! Si m es igual a 1, se asigna n = 5.
        n = 5

     else

        ! Si m no es igual a 1, se asigna n = 3.
        n = 3

     end if

     ! ===========================================================
     ! 5. PRIMER METODO: BISECCION
     ! ===========================================================

     ! Inicializa todos los elementos del arreglo hist en cero.
     ! Esto evita conservar valores de una ejecucion anterior.
     hist = 0.0_dp

     ! Ejecuta el metodo de biseccion.
     !
     ! Argumentos:
     ! n: parametro de la funcion.
     ! 1.0_dp: extremo izquierdo del intervalo.
     ! 10.0_dp: extremo derecho del intervalo.
     ! eps: tolerancia numerica.
     ! r: variable donde se almacena la raiz.
     ! it: variable donde se almacena el numero de iteraciones.
     ! hist: arreglo donde se guardan las aproximaciones.
     !
     ! El intervalo inicial es [1,10].
     call biseccion(n, 1.0_dp, 10.0_dp, eps, r, it, hist)

     ! Guarda la raiz obtenida por biseccion en la primera
     ! posicion del arreglo de raices.
     raices(1) = r

     ! Guarda el numero de iteraciones de biseccion.
     nit(1) = it

     ! Comprueba si n es igual a 5.
     ! Si es asi, escribe las aproximaciones obtenidas
     ! por biseccion en el archivo iteraciones_wien.dat.
     if (n == 5) call escribir_hist(1, it)

     ! ===========================================================
     ! 6. SEGUNDO METODO: NEWTON-RAPHSON
     ! ===========================================================

     ! Reinicia el arreglo de historial.
     hist = 0.0_dp

     ! Ejecuta el metodo de Newton-Raphson.
     !
     ! Argumentos:
     ! n: parametro de la funcion.
     ! 10.0_dp: aproximacion inicial x0.
     ! eps: tolerancia.
     ! r: raiz aproximada obtenida.
     ! it: numero de iteraciones.
     ! hist: arreglo para almacenar las aproximaciones.
     !
     ! Newton utiliza la funcion y su derivada para calcular
     ! nuevas aproximaciones a la raiz.
     call newton(n, 10.0_dp, eps, r, it, hist)

     ! Guarda la raiz obtenida por Newton en la segunda
     ! posicion del arreglo de raices.
     raices(2) = r

     ! Guarda el numero de iteraciones de Newton.
     nit(2) = it

     ! Si n es igual a 5, almacena el historial de Newton
     ! en el archivo de iteraciones.
     if (n == 5) call escribir_hist(2, it)

     ! ===========================================================
     ! 7. TERCER METODO: SECANTE
     ! ===========================================================

     ! Reinicia el arreglo de historial antes de ejecutar
     ! el siguiente metodo numerico.
     hist = 0.0_dp

     ! Ejecuta el metodo de la secante.
     !
     ! Argumentos:
     ! n: parametro de la funcion.
     ! 10.0_dp: primera aproximacion inicial.
     ! 9.0_dp: segunda aproximacion inicial.
     ! eps: tolerancia.
     ! r: raiz aproximada.
     ! it: numero de iteraciones.
     ! hist: arreglo de aproximaciones.
     !
     ! A diferencia de Newton, la secante no necesita
     ! calcular explicitamente la derivada.
     ! Utiliza dos aproximaciones iniciales.
     call secante(n, 10.0_dp, 9.0_dp, eps, r, it, hist)

     ! Guarda la raiz obtenida por secante en la tercera
     ! posicion del arreglo de raices.
     raices(3) = r

     ! Guarda el numero de iteraciones de la secante.
     nit(3) = it

     ! Si n es igual a 5, almacena el historial de la secante.
     if (n == 5) call escribir_hist(3, it)

     ! ===========================================================
     ! 8. ESCRITURA DE LOS RESULTADOS DE LOS TRES METODOS
     ! ==============================================================

     ! Este ciclo recorre las tres posiciones de los arreglos.
     ! En cada repeticion escribe la raiz y sus iteraciones.
     do k = 1, 3

        ! Escribe los resultados en resultado_wien.dat.
        !
        ! Formato:
        ! 2I4: escribe dos numeros enteros con ancho de 4 espacios.
        ! ES25.15: escribe un numero real en notacion cientifica,
        !          con ancho de 25 espacios y 15 decimales.
        ! I6: escribe un entero con ancho de 6 espacios.
        !
        ! Los datos escritos son:
        ! n, identificador del metodo, raiz, iteraciones.
        write(u_res, '(2I4,ES25.15,I6)') n, k, raices(k), nit(k)

     end do

     ! ===========================================================
     ! 9. ALMACENAMIENTO DE LAS RAICES OBTENIDAS POR NEWTON
     ! ==============================================================

     ! Si n es igual a 5, guarda la raiz obtenida por Newton
     ! en la variable x5.
     if (n == 5) x5 = raices(2)   ! x5 por Newton

     ! Si n es igual a 3, guarda la raiz obtenida por Newton
     ! en la variable x3.
     if (n == 3) x3 = raices(2)   ! x3 por Newton

  ! Finaliza el ciclo que realiza los calculos para n=5 y n=3.
  end do

  ! ==============================================================
  ! 10. CUARTO CALCULO: NEWTON CON OTRA APROXIMACION INICIAL
  ! ==============================================================

  ! Ejecuta nuevamente el metodo de Newton-Raphson para n=5,
  ! pero ahora utilizando una aproximacion inicial diferente:
  !
  !       x0 = 0.5
  !
  ! Esto permite observar el comportamiento del metodo cuando
  ! se utiliza un punto inicial distinto.
  !
  ! No se proporciona el arreglo hist, por lo que no se
  ! almacena el historial de esta ejecucion.
  call newton(5, 0.5_dp, eps, r, it)

  ! Escribe el resultado adicional en el archivo resultado_wien.dat.
  !
  ! n = 5.
  ! Metodo = 4, identificador asignado a esta prueba adicional.
  ! r = raiz obtenida.
  ! it = numero de iteraciones.
  write(u_res, '(2I4,ES25.15,I6)') 5, 4, r, it

  ! ==============================================================
  ! 11. CALCULO DE LA CONSTANTE DE DESPLAZAMIENTO DE WIEN
  ! ==============================================================

  ! Utiliza la expresion:
  !
  !             h*c
  !       b = --------
  !             kB*x5
  !
  ! Donde:
  ! h  = constante de Planck.
  ! c  = velocidad de la luz.
  ! kB = constante de Boltzmann.
  ! x5 = raiz obtenida mediante Newton para n=5.
  !
  ! El resultado corresponde a la constante de desplazamiento
  ! de Wien, que relaciona la temperatura de un cuerpo negro
  ! con la longitud de onda de maxima intensidad de radiacion.
  b = h * cl / (kb * x5)

  ! Escribe tres valores en el archivo constante_wien.dat:
  !
  ! 1. x5: raiz obtenida para n=5.
  ! 2. x3: raiz obtenida para n=3.
  ! 3. b: constante de desplazamiento de Wien.
  !
  ! El formato 3ES25.15 escribe tres numeros reales
  ! en notacion cientifica.
  write(u_cte, '(3ES25.15)') x5, x3, b

  ! ==============================================================
  ! 12. CIERRE DE LOS ARCHIVOS
  ! ==============================================================

  ! Cierra el archivo donde se almacenaron las raices
  ! y el numero de iteraciones.
  close(u_res)

  ! Cierra el archivo donde se almacenaron las aproximaciones
  ! de cada iteracion.
  close(u_it)

  ! Cierra el archivo donde se almacenaron las raices x5, x3
  ! y la constante de desplazamiento de Wien.
  close(u_cte)

! ================================================================
! 13. PROCEDIMIENTOS INTERNOS
! ================================================================

! contains permite definir procedimientos internos que pueden
! utilizar las variables declaradas en el programa principal.
contains

  ! ==============================================================
  ! SUBRUTINA: escribir_hist
  ! ==============================================================

  ! Esta subrutina se encarga de guardar en el archivo
  ! iteraciones_wien.dat las aproximaciones obtenidas durante
  ! cada iteracion de los metodos numericos.
  !
  ! met: identificador del metodo numerico.
  ! nitr: numero total de iteraciones realizadas.
  !
  ! Los identificadores son:
  ! 1 = Biseccion.
  ! 2 = Newton-Raphson.
  ! 3 = Secante.
  subroutine escribir_hist(met, nitr)

    ! Recibe el identificador del metodo y el numero
    ! de iteraciones como datos de entrada.
    integer, intent(in) :: met, nitr

    ! Variable entera utilizada como contador.
    ! Permite recorrer las posiciones del historial.
    integer :: j

    ! Inicia un ciclo desde la primera iteracion hasta
    ! la ultima iteracion realizada.
    do j = 1, nitr

       ! Escribe una linea en el archivo iteraciones_wien.dat.
       !
       ! Formato:
       ! 2I5: dos numeros enteros con ancho de 5 espacios.
       ! ES25.15: un numero real en notacion cientifica.
       !
       ! Los datos almacenados son:
       ! met: identificador del metodo.
       ! j: numero de iteracion.
       ! hist(j): aproximacion obtenida en esa iteracion.
       write(u_it, '(2I5,ES25.15)') met, j, hist(j)

    ! Finaliza el ciclo de escritura del historial.
    end do

  ! Finaliza la subrutina.
  end subroutine escribir_hist

! ================================================================
! FIN DEL PROGRAMA
! ================================================================
end program programa_wien
