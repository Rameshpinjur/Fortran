! ============================================================================
! MODULE: grid_module
! ============================================================================
! Purpose: Grid generation and manipulation
! ============================================================================

MODULE grid_module
  USE kinds_module
  USE types_module
  USE constants_module
  IMPLICIT NONE
  PRIVATE
  
  PUBLIC :: generate_cartesian_grid
  PUBLIC :: generate_channel_grid
  PUBLIC :: generate_uniform_spacing

CONTAINS

  ! =========================================================================
  ! Subroutine: generate_uniform_spacing
  ! =========================================================================
  ! Generate uniform spacing array
  ! =========================================================================
  SUBROUTINE generate_uniform_spacing(x, n, x_start, x_end)
    IMPLICIT NONE
    REAL(wp), INTENT(OUT) :: x(:)
    INTEGER, INTENT(IN) :: n
    REAL(wp), INTENT(IN) :: x_start, x_end
    INTEGER :: i
    REAL(wp) :: dx
    
    dx = (x_end - x_start) / REAL(n-1, wp)
    
    DO i = 1, n
      x(i) = x_start + REAL(i-1, wp) * dx
    END DO
    
  END SUBROUTINE generate_uniform_spacing
  
  ! =========================================================================
  ! Subroutine: generate_cartesian_grid
  ! =========================================================================
  ! Generate simple Cartesian grid (uniform in all directions)
  ! =========================================================================
  SUBROUTINE generate_cartesian_grid(grid, &
                                    x_start, x_end, &
                                    y_start, y_end, &
                                    z_start, z_end)
    IMPLICIT NONE
    TYPE(grid_t), INTENT(INOUT) :: grid
    REAL(wp), INTENT(IN) :: x_start, x_end
    REAL(wp), INTENT(IN) :: y_start, y_end
    REAL(wp), INTENT(IN) :: z_start, z_end
    
    INTEGER :: i, j, k, nx, ny, nz
    REAL(wp), ALLOCATABLE :: x_1d(:), y_1d(:), z_1d(:)
    
    nx = grid%nx
    ny = grid%ny
    nz = grid%nz
    
    ! Generate 1D coordinates
    ALLOCATE(x_1d(nx))
    ALLOCATE(y_1d(ny))
    ALLOCATE(z_1d(nz))
    
    CALL generate_uniform_spacing(x_1d, nx, x_start, x_end)
    CALL generate_uniform_spacing(y_1d, ny, y_start, y_end)
    CALL generate_uniform_spacing(z_1d, nz, z_start, z_end)
    
    ! Fill 3D coordinates
    DO k = 1, nz
      DO j = 1, ny
        DO i = 1, nx
          grid%x(i,j,k) = x_1d(i)
          grid%y(i,j,k) = y_1d(j)
          grid%z(i,j,k) = z_1d(k)
        END DO
      END DO
    END DO
    
    ! Store 1D spacings
    grid%dx(1) = x_1d(2) - x_1d(1)
    grid%dy(1) = y_1d(2) - y_1d(1)
    grid%dz(1) = z_1d(2) - z_1d(1)
    
    DO i = 2, nx
      grid%dx(i) = x_1d(i) - x_1d(i-1)
    END DO
    DO j = 2, ny
      grid%dy(j) = y_1d(j) - y_1d(j-1)
    END DO
    DO k = 2, nz
      grid%dz(k) = z_1d(k) - z_1d(k-1)
    END DO
    
    DEALLOCATE(x_1d, y_1d, z_1d)
    
    PRINT *, "Cartesian grid generated:"
    PRINT *, "  Domain: [", x_start, ",", x_end, "] x [", y_start, ",", y_end, "] x [", z_start, ",", z_end, "]"
    PRINT *, "  Resolution: ", nx, " x ", ny, " x ", nz
    
  END SUBROUTINE generate_cartesian_grid
  
  ! =========================================================================
  ! Subroutine: generate_channel_grid
  ! =========================================================================
  ! Generate grid for rectangular channel with wall-normal refinement
  ! Channel: [0, L_x] x [0, 1] x [0, L_z] (non-dimensional)
  ! =========================================================================
  SUBROUTINE generate_channel_grid(grid, L_x, L_z, y_exponent)
    IMPLICIT NONE
    TYPE(grid_t), INTENT(INOUT) :: grid
    REAL(wp), INTENT(IN) :: L_x, L_z
    REAL(wp), INTENT(IN) :: y_exponent  ! Exponent for wall-normal stretching (1.0 = uniform)
    
    INTEGER :: i, j, k, nx, ny, nz
    REAL(wp) :: dy_uniform
    
    nx = grid%nx
    ny = grid%ny
    nz = grid%nz
    
    ! Streamwise (x) direction: uniform
    DO i = 1, nx
      grid%dx(i) = L_x / REAL(nx-1, wp)
    END DO
    
    ! Spanwise (z) direction: uniform
    DO k = 1, nz
      grid%dz(k) = L_z / REAL(nz-1, wp)
    END DO
    
    ! Wall-normal (y) direction: stretched grid
    ! y[j] = (j-1)^y_exponent / (ny-1)^y_exponent
    DO j = 1, ny
      grid%dy(j) = (REAL(j-1, wp) ** y_exponent) / (REAL(ny-1, wp) ** y_exponent)
      if (j > 1) then
        grid%dy(j) = grid%dy(j) - grid%dy(j-1)
      endif
    END DO
    
    ! Fill 3D coordinates
    DO k = 1, nz
      DO j = 1, ny
        DO i = 1, nx
          grid%x(i,j,k) = REAL(i-1, wp) * L_x / REAL(nx-1, wp)
          IF (j == 1) THEN
            grid%y(i,j,k) = 0.0_wp
          ELSE
            grid%y(i,j,k) = grid%y(i,j-1,k) + grid%dy(j)
          END IF
          grid%z(i,j,k) = REAL(k-1, wp) * L_z / REAL(nz-1, wp)
        END DO
      END DO
    END DO
    
    PRINT *, "Channel grid generated:"
    PRINT *, "  Streamwise length L_x = ", L_x
    PRINT *, "  Spanwise length L_z = ", L_z
    PRINT *, "  Wall-normal refinement exponent = ", y_exponent
    PRINT *, "  Resolution: ", nx, " x ", ny, " x ", nz
    PRINT *, "  First cell spacing (y): ", grid%dy(1)
    
  END SUBROUTINE generate_channel_grid

END MODULE grid_module
