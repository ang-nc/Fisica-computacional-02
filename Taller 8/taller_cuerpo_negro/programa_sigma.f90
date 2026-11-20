
! ================================================================
! PROGRAMA: programa_sigma
!
! PROPOSITO:
!
! Calcular numericamente la constante de Stefan-Boltzmann
! utilizando el metodo de integracion de Romberg.
!
! Se realizan dos calculos diferentes:
!
! FILA 1:
! Se utiliza un cambio de variable:
!
!       x = t/(1-t)
!
!       t pertenece al intervalo [0,1].
!
! FILA 2:
! Se calcula la integral directamente, sin cambio de variable,
! utilizando el intervalo [0,100].
!
! En ambos casos se utiliza el modulo modulo_romberg.
!
! Finalmente, se comparan los resultados numericos con
! el valor exacto de la integral pi^4/15 y se calcula
! la constante de Stefan-Boltzmann.
!
! ============================================================
program programa_sigma

  ! Importa el modulo modulo_romberg.
  !
  ! Permite utilizar:
  ! - La constante pi.
  ! - La precision dp.
  ! - La subrutina romberg.
  ! - Las funciones y variables publicas del modulo.
  use modulo_romberg

  ! Obliga a declarar todas las variables antes de utilizarlas.
  implicit none

  ! ==============================================================
  ! 1. DEFINICION DE PARAMETROS NUMERICOS
  ! ==============================================================

  ! Define la tolerancia numerica utilizada para determinar
  ! cuando el metodo de Romberg ha alcanzado la convergencia.
  !
  ! El valor 1.0e-8 equivale a 0.00000001.
  !
  ! El sufijo _dp indica que se utiliza doble precision.
  real(dp), parameter :: tol  = 1.0e-8_dp

  ! Establece el numero maximo de niveles de refinamiento
  ! que puede utilizar el metodo de Romberg.
  !
  ! En este caso se permiten hasta 20 niveles.
  integer, parameter :: kmax = 20

  ! ==============================================================
  ! 2. CONSTANTES FISICAS DEL SISTEMA INTERNACIONAL
  ! ==============================================================

  ! Se utilizan las constantes exactas del SI correspondientes
  ! a la redefinicion del Sistema Internacional de 2019.
  !
  ! Estas constantes son necesarias para calcular
  ! la constante de Stefan-Boltzmann.

  ! Constante de Planck.
  !
  ! Relaciona la energia de un foton con su frecuencia.
  ! Unidad: joule por segundo (J s).
  real(dp), parameter :: h_pl = 6.62607015e-34_dp

  ! Velocidad de la luz en el vacio.
  !
  ! Unidad: metros por segundo (m/s).
  real(dp), parameter :: c_luz = 299792458.0_dp

  ! Constante de Boltzmann.
  !
  ! Relaciona la temperatura con la energia termica.
  ! Unidad: joule por kelvin (J/K).
  real(dp), parameter :: k_b = 1.380649e-23_dp

  ! ==============================================================
  ! 3. DECLARACION DE VARIABLES
  ! ==============================================================

  ! Tabla dinamica de Romberg.
  !
  ! Al ser allocatable, su memoria se reserva durante
  ! la ejecucion mediante allocate dentro de la subrutina
  ! romberg.
  !
  ! Contiene las aproximaciones del trapecio y los resultados
  ! de la extrapolacion de Richardson.
  real(dp), allocatable :: S(:,:)

  ! Variables reales utilizadas en los calculos:
  !
  ! ref:
  ! Valor exacto de referencia de la integral.
  !
  ! I1:
  ! Resultado numerico de la integral con cambio de variable.
  !
  ! I2:
  ! Resultado numerico de la integral sin cambio de variable.
  !
  ! prefactor:
  ! Factor fisico que multiplica la integral para obtener
  ! la constante de Stefan-Boltzmann.
  !
  ! sig1:
  ! Constante de Stefan-Boltzmann obtenida con cambio.
  !
  ! sig2:
  ! Constante de Stefan-Boltzmann obtenida sin cambio.
  real(dp) :: ref, I1, I2, prefactor, sig1, sig2

  ! Variables enteras:
  !
  ! k1:
  ! Nivel final de Romberg para el calculo con cambio.
  !
  ! k2:
  ! Nivel final de Romberg para el calculo sin cambio.
  !
  ! ev1:
  ! Numero de evaluaciones del integrando con cambio.
  !
  ! ev2:
  ! Numero de evaluaciones del integrando sin cambio.
  !
  ! u:
  ! Identificador de la unidad del archivo de resultados.
  integer :: k1, k2, ev1, ev2, u

  ! ==============================================================
  ! 4. CALCULO DEL VALOR EXACTO DE REFERENCIA
  ! ==============================================================

  ! La integral matematica que aparece en la ley de Planck es:
  !
  !       Integral desde 0 hasta infinito de:
  !
  !                  x^3
  !                -------- dx
  !                 e^x - 1
  !
  ! Su valor exacto conocido es:
  !
  !       pi^4/15
  !
  ! Este valor se utiliza como referencia para comparar
  ! los resultados obtenidos numericamente.
  !
  ! pi proviene del modulo modulo_romberg.
  ! pi**4 representa pi elevado a la cuarta potencia.
  ref = pi**4/15.0_dp

  ! ==============================================================
  ! 5. CALCULO DEL FACTOR FISICO
  ! ==============================================================

  ! La constante de Stefan-Boltzmann se calcula mediante:
  !
  !       sigma = [2*pi*k_B^4/(h^3*c^2)] * I
  !
  ! Donde:
  !
  ! sigma = constante de Stefan-Boltzmann.
  ! pi    = numero pi.
  ! k_B   = constante de Boltzmann.
  ! h     = constante de Planck.
  ! c     = velocidad de la luz.
  ! I     = integral de Planck.
  !
  ! El prefactor contiene todas las constantes fisicas
  ! y se calcula una sola vez porque no depende del metodo
  ! numerico utilizado.
  prefactor = 2.0_dp*pi*k_b**4/(h_pl**3*c_luz**2)

  ! ==============================================================
  ! 6. PRIMER CALCULO: INTEGRAL CON CAMBIO DE VARIABLE
  ! ==============================================================

  ! Se utiliza el cambio de variable:
  !
  !       x = t/(1-t)
  !
  ! Con este cambio:
  !
  !       dx = dt/(1-t)^2
  !
  ! El intervalo infinito original se transforma
  ! en el intervalo finito:
  !
  !       0 <= t <= 1
  !
  ! Se utiliza la opcion 3 del modulo modulo_romberg,
  ! que corresponde al integrando transformado planck_t.
  !
  ! Argumentos:
  ! 0.0_dp: limite inferior.
  ! 1.0_dp: limite superior.
  ! tol: tolerancia numerica.
  ! kmax: maximo nivel de refinamiento.
  ! 3: seleccion del integrando con cambio de variable.
  ! S: tabla de Romberg.
  ! k1: nivel final alcanzado.
  ! ev1: numero de evaluaciones realizadas.
  call romberg(0.0_dp, 1.0_dp, tol, kmax, 3, S, k1, ev1)

  ! Extrae el resultado final de la tabla de Romberg.
  !
  ! S(k1,k1) corresponde al elemento diagonal del ultimo
  ! nivel alcanzado.
  !
  ! Este elemento contiene la aproximacion extrapolada
  ! de mayor orden disponible en el nivel final.
  I1 = S(k1, k1)

  ! Calcula la constante de Stefan-Boltzmann utilizando
  ! el resultado numerico de la integral con cambio.
  !
  ! Se multiplica el prefactor fisico por la integral I1.
  sig1 = prefactor*I1

  ! Libera la memoria reservada para la tabla S.
  !
  ! Esto permite reutilizar el mismo arreglo dinamico
  ! en el siguiente calculo.
  deallocate(S)

  ! ==============================================================
  ! 7. SEGUNDO CALCULO: INTEGRAL SIN CAMBIO DE VARIABLE
  ! ==============================================================

  ! Ahora se calcula la misma integral sin realizar
  ! ningun cambio de variable.
  !
  ! Se utiliza directamente el integrando:
  !
  !       f(x) = x^3/(e^x - 1)
  !
  ! Como el limite superior de la integral original
  ! es infinito, se utiliza una aproximacion numerica
  ! mediante el intervalo finito [0,100].
  !
  ! Se selecciona la opcion 4 del modulo modulo_romberg,
  ! que corresponde a la funcion planck_x.
  !
  ! Argumentos:
  ! 0.0_dp: limite inferior.
  ! 100.0_dp: limite superior.
  ! tol: tolerancia numerica.
  ! kmax: maximo nivel de refinamiento.
  ! 4: seleccion del integrando sin cambio de variable.
  ! S: tabla de Romberg.
  ! k2: nivel final alcanzado.
  ! ev2: numero de evaluaciones realizadas.
  call romberg(0.0_dp, 100.0_dp, tol, kmax, 4, S, k2, ev2)

  ! Extrae el resultado final de la tabla de Romberg.
  !
  ! Se utiliza nuevamente el elemento diagonal,
  ! correspondiente al ultimo nivel de refinamiento.
  I2 = S(k2, k2)

  ! Calcula la constante de Stefan-Boltzmann utilizando
  ! el resultado numerico de la integral sin cambio.
  sig2 = prefactor*I2

  ! Libera la memoria de la tabla de Romberg.
  !
  ! De esta manera se evita mantener memoria reservada
  ! que ya no se necesita.
  deallocate(S)

  ! ==============================================================
  ! 8. CREACION DEL ARCHIVO DE RESULTADOS
  ! ==============================================================

  ! Abre o crea el archivo resultado_sigma.dat.
  !
  ! newunit asigna automaticamente un identificador
  ! para trabajar con el archivo.
  !
  ! file indica el nombre del archivo.
  !
  ! status='replace' significa que si el archivo ya existe,
  ! se reemplaza por uno nuevo.
  !
  ! action='write' indica que el archivo se utilizara
  ! unicamente para escribir resultados.
  open(newunit=u, file='resultado_sigma.dat', status='replace', action='write')

  ! ==============================================================
  ! 9. ALMACENAMIENTO DEL PRIMER RESULTADO
  ! ==============================================================

  ! Escribe los resultados correspondientes al calculo
  ! con cambio de variable.
  !
  ! Formato:
  !
  ! 2I6:
  ! Escribe dos numeros enteros con ancho de 6 espacios.
  !
  ! 2ES25.15:
  ! Escribe dos numeros reales en notacion cientifica,
  ! con ancho de 25 espacios y 15 decimales.
  !
  ! Los valores almacenados son:
  !
  ! k1: nivel final de Romberg.
  ! ev1: numero de evaluaciones.
  ! I1: resultado de la integral.
  ! sig1: constante de Stefan-Boltzmann.
  write(u, '(2I6,2ES25.15)') k1, ev1, I1, sig1

  ! ==============================================================
  ! 10. ALMACENAMIENTO DEL SEGUNDO RESULTADO
  ! ==============================================================

  ! Escribe los resultados correspondientes al calculo
  ! sin cambio de variable.
  !
  ! Se conserva el mismo formato utilizado anteriormente.
  !
  ! Los valores almacenados son:
  !
  ! k2: nivel final de Romberg.
  ! ev2: numero de evaluaciones.
  ! I2: resultado de la integral.
  ! sig2: constante de Stefan-Boltzmann.
  write(u, '(2I6,2ES25.15)') k2, ev2, I2, sig2

  ! ==============================================================
  ! 11. CIERRE DEL ARCHIVO
  ! ==============================================================

  ! Cierra el archivo resultado_sigma.dat.
  !
  ! Esto finaliza la escritura y libera la unidad
  ! asociada al archivo.
  close(u)

  ! ==============================================================
  ! 12. COMPARACION CON EL VALOR EXACTO DE LA INTEGRAL
  ! ==============================================================

  ! Imprime en pantalla el valor exacto de referencia:
  !
  !       pi^4/15
  !
  ! El formato ES24.15 muestra el numero en notacion
  ! cientifica con 15 cifras decimales.
  print '(a,ES24.15)', 'pi^4/15                 = ', ref

  ! Imprime el resultado obtenido mediante el cambio
  ! de variable y el error absoluto respecto al valor exacto.
  !
  ! abs(I1-ref) calcula:
  !
  !       Error absoluto = |I1 - ref|
  !
  ! ES10.3 presenta el error en notacion cientifica
  ! con tres cifras decimales.
  print '(a,ES24.15,a,ES10.3)', 'Con cambio de variable  = ', I1, '   error = ', abs(I1 - ref)

  ! Imprime el resultado obtenido sin cambio de variable
  ! y su error absoluto respecto al valor exacto.
  !
  ! Esto permite comparar la precision de ambos procedimientos.
  print '(a,ES24.15,a,ES10.3)', 'Sin cambio de variable  = ', I2, '   error = ', abs(I2 - ref)

  ! ==============================================================
  ! 13. IMPRESION DE LOS NIVELES Y EVALUACIONES
  ! ==============================================================

  ! Imprime el nivel final alcanzado por el metodo de Romberg
  ! y el numero de evaluaciones para el calculo con cambio.
  !
  ! I4: entero con ancho de 4 espacios.
  ! I8: entero con ancho de 8 espacios.
  print '(a,I4,a,I8)', 'k_final (con) = ', k1, '   evaluaciones = ', ev1

  ! Imprime el nivel final y el numero de evaluaciones
  ! del calculo sin cambio de variable.
  print '(a,I4,a,I8)', 'k_final (sin) = ', k2, '   evaluaciones = ', ev2

  ! ==============================================================
  ! 14. IMPRESION DE LAS CONSTANTES DE STEFAN-BOLTZMANN
  ! ==============================================================

  ! Muestra en pantalla la constante de Stefan-Boltzmann
  ! obtenida con cambio de variable.
  !
  ! La unidad es:
  !
  !       W m^-2 K^-4
  !
  ! Es decir, vatios por metro cuadrado y kelvin a la
  ! cuarta potencia en el denominador.
  print '(a,ES24.15)', 'sigma (con)  [W m^-2 K^-4] = ', sig1

  ! Muestra en pantalla la constante de Stefan-Boltzmann
  ! obtenida sin cambio de variable.
  !
  ! Este valor puede compararse con el resultado anterior
  ! para analizar la influencia del cambio de variable.
  print '(a,ES24.15)', 'sigma (sin)  [W m^-2 K^-4] = ', sig2

! ================================================================
! FINAL DEL PROGRAMA
!
! Al terminar:
!
! 1. Se calcularon las dos aproximaciones de la integral.
! 2. Se calcularon las dos constantes de Stefan-Boltzmann.
! 3. Se compararon las integrales con pi^4/15.
! 4. Se mostraron los niveles y las evaluaciones.
! 5. Se guardaron los resultados en resultado_sigma.dat.
!
! ================================================================
end program programa_sigma
