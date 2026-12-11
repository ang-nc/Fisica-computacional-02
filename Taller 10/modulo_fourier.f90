module fourier
    implicit none
    integer, parameter :: dp = 8
    real(dp), parameter :: pi = 3.14159265358979323846_dp
contains

    subroutine matriz_dft(n, w)
        ! Matriz de Fourier: w(j,k) = exp(-2 pi i (j-1)(k-1)/n)
        integer, intent(in) :: n
        complex(8), intent(out) :: w(n, n)
        integer :: j, k
        real(8) :: ang
        do k = 1, n
            do j = 1, n
                ! mod(...) deja el angulo en [0, 2 pi) y evita crecimiento del error
                ang = -2.0_dp*pi*real(mod((j-1)*(k-1), n), dp)/real(n, dp)
                w(j, k) = cmplx(cos(ang), sin(ang), kind=dp)
            end do
        end do
    end subroutine matriz_dft

    subroutine dft(n, x, xf)
        ! xf = W x
        integer, intent(in) :: n
        complex(8), intent(in) :: x(n)
        complex(8), intent(out) :: xf(n)
        complex(8), allocatable :: w(:, :)
        allocate(w(n, n))
        call matriz_dft(n, w)
        xf = matmul(w, x)
        deallocate(w)
    end subroutine dft

    subroutine idft(n, xf, x)
        ! x = W^H xf / n
        integer, intent(in) :: n
        complex(8), intent(in) :: xf(n)
        complex(8), intent(out) :: x(n)
        complex(8), allocatable :: w(:, :)
        allocate(w(n, n))
        call matriz_dft(n, w)
        x = matmul(conjg(transpose(w)), xf)/real(n, dp)
        deallocate(w)
    end subroutine idft

end module fourier
