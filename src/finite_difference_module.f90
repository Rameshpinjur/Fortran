! ============================================================================
! MODULE: finite_difference_module
! ============================================================================
! Purpose: High-order finite difference schemes for spatial derivatives
! ============================================================================

MODULE finite_difference_module
  USE kinds_module
  IMPLICIT NONE
  PRIVATE
  
  PUBLIC :: deriv_central_4th_x
  PUBLIC :: deriv_central_4th_y
  PUBLIC :: deriv_central_4th_z
  PUBLIC :: deriv_central_2nd_x
  PUBLIC :: deriv_central_2nd_y
  PUBLIC :: deriv_central_2nd_z
  PUBLIC :: laplacian_3d

CONTAINS

  ! =========================================================================
  ! Function: deriv_central_4th_x
  ! =========================================================================
  ! 4th-order central difference in x-direction
  ! f'[i] = (-f[i+2] + 8*f[i+1] - 8*f[i-1] + f[i-2]) / (12*dx)
  ! =========================================================================
  REAL(wp) PURE FUNCTION deriv_central_4th_x(f, i, j, k, dx) RESULT(df_dx)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: f(:,:,:)
    INTEGER, INTENT(IN) :: i, j, k
    REAL(wp), INTENT(IN) :: dx
    
    df_dx = (-f(i+2,j,k) + 8.0_wp*f(i+1,j,k) - 8.0_wp*f(i-1,j,k) + f(i-2,j,k)) / (12.0_wp * dx)
    
  END FUNCTION deriv_central_4th_x
  
  ! =========================================================================
  ! Function: deriv_central_4th_y
  ! =========================================================================
  ! 4th-order central difference in y-direction
  ! =========================================================================
  REAL(wp) PURE FUNCTION deriv_central_4th_y(f, i, j, k, dy) RESULT(df_dy)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: f(:,:,:)
    INTEGER, INTENT(IN) :: i, j, k
    REAL(wp), INTENT(IN) :: dy
    
    df_dy = (-f(i,j+2,k) + 8.0_wp*f(i,j+1,k) - 8.0_wp*f(i,j-1,k) + f(i,j-2,k)) / (12.0_wp * dy)
    
  END FUNCTION deriv_central_4th_y
  
  ! =========================================================================
  ! Function: deriv_central_4th_z
  ! =========================================================================
  ! 4th-order central difference in z-direction
  ! =========================================================================
  REAL(wp) PURE FUNCTION deriv_central_4th_z(f, i, j, k, dz) RESULT(df_dz)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: f(:,:,:)
    INTEGER, INTENT(IN) :: i, j, k
    REAL(wp), INTENT(IN) :: dz
    
    df_dz = (-f(i,j,k+2) + 8.0_wp*f(i,j,k+1) - 8.0_wp*f(i,j,k-1) + f(i,j,k-2)) / (12.0_wp * dz)
    
  END FUNCTION deriv_central_4th_z
  
  ! =========================================================================
  ! Function: deriv_central_2nd_x
  ! =========================================================================
  ! 2nd-order central difference in x-direction
  ! f'[i] = (f[i+1] - f[i-1]) / (2*dx)
  ! =========================================================================
  REAL(wp) PURE FUNCTION deriv_central_2nd_x(f, i, j, k, dx) RESULT(df_dx)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: f(:,:,:)
    INTEGER, INTENT(IN) :: i, j, k
    REAL(wp), INTENT(IN) :: dx
    
    df_dx = (f(i+1,j,k) - f(i-1,j,k)) / (2.0_wp * dx)
    
  END FUNCTION deriv_central_2nd_x
  
  ! =========================================================================
  ! Function: deriv_central_2nd_y
  ! =========================================================================
  ! 2nd-order central difference in y-direction
  ! =========================================================================
  REAL(wp) PURE FUNCTION deriv_central_2nd_y(f, i, j, k, dy) RESULT(df_dy)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: f(:,:,:)
    INTEGER, INTENT(IN) :: i, j, k
    REAL(wp), INTENT(IN) :: dy
    
    df_dy = (f(i,j+1,k) - f(i,j-1,k)) / (2.0_wp * dy)
    
  END FUNCTION deriv_central_2nd_y
  
  ! =========================================================================
  ! Function: deriv_central_2nd_z
  ! =========================================================================
  ! 2nd-order central difference in z-direction
  ! =========================================================================
  REAL(wp) PURE FUNCTION deriv_central_2nd_z(f, i, j, k, dz) RESULT(df_dz)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: f(:,:,:)
    INTEGER, INTENT(IN) :: i, j, k
    REAL(wp), INTENT(IN) :: dz
    
    df_dz = (f(i,j,k+1) - f(i,j,k-1)) / (2.0_wp * dz)
    
  END FUNCTION deriv_central_2nd_z
  
  ! =========================================================================
  ! Function: laplacian_3d
  ! =========================================================================
  ! 2nd-order Laplacian: ∇²f = ∂²f/∂x² + ∂²f/∂y² + ∂²f/∂z²
  ! =========================================================================
  REAL(wp) PURE FUNCTION laplacian_3d(f, i, j, k, dx, dy, dz) RESULT(lap)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: f(:,:,:)
    INTEGER, INTENT(IN) :: i, j, k
    REAL(wp), INTENT(IN) :: dx, dy, dz
    REAL(wp) :: d2f_dx2, d2f_dy2, d2f_dz2
    
    ! Second derivatives (central difference)
    d2f_dx2 = (f(i+1,j,k) - 2.0_wp*f(i,j,k) + f(i-1,j,k)) / (dx**2)
    d2f_dy2 = (f(i,j+1,k) - 2.0_wp*f(i,j,k) + f(i,j-1,k)) / (dy**2)
    d2f_dz2 = (f(i,j,k+1) - 2.0_wp*f(i,j,k) + f(i,j,k-1)) / (dz**2)
    
    lap = d2f_dx2 + d2f_dy2 + d2f_dz2
    
  END FUNCTION laplacian_3d

END MODULE finite_difference_module
