! ============================================================================
! MODULE: shock_capturing_module
! ============================================================================
! Purpose: Shock-capturing filters for stabilizing central difference schemes
!          - Entropy sensor (detects discontinuities)
!          - Adaptive filter (applies diffusion where needed)
!          - Persson-Peraire approach for modal filtering
! ============================================================================

MODULE shock_capturing_module
  USE kinds_module
  USE types_module
  USE constants_module
  USE finite_difference_module
  IMPLICIT NONE
  PRIVATE
  
  PUBLIC :: compute_entropy_sensor
  PUBLIC :: apply_shock_filter
  PUBLIC :: initialize_filter_sensor

CONTAINS

  ! =========================================================================
  ! Subroutine: initialize_filter_sensor
  ! =========================================================================
  ! Initialize filter sensor arrays
  ! =========================================================================
  SUBROUTINE initialize_filter_sensor(sensor, nx, ny, nz)
    IMPLICIT NONE
    REAL(wp), ALLOCATABLE, INTENT(INOUT) :: sensor(:,:,:)
    INTEGER, INTENT(IN) :: nx, ny, nz
    INTEGER :: stat
    
    ALLOCATE(sensor(nx, ny, nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate entropy sensor"
    
    sensor(:,:,:) = 0.0_wp
    
  END SUBROUTINE initialize_filter_sensor
  
  ! =========================================================================
  ! Subroutine: compute_entropy_sensor
  ! =========================================================================
  ! Compute entropy-based shock sensor
  ! Detects pressure jumps using non-linear pressure gradient
  ! Sensor value between 0 (smooth) and 1 (shock region)
  !
  ! s_i = |p[i+1] - 2*p[i] + p[i-1]| / (p[i+1] + 2*p[i] + p[i-1])
  !
  ! High values (close to 1) indicate shock/discontinuity
  ! Low values (close to 0) indicate smooth region
  ! =========================================================================
  SUBROUTINE compute_entropy_sensor(flow, sensor)
    IMPLICIT NONE
    TYPE(flow_variables_t), INTENT(IN) :: flow
    REAL(wp), INTENT(OUT) :: sensor(:,:,:)
    
    INTEGER :: i, j, k, nx, ny, nz
    REAL(wp) :: numerator, denominator, eps
    
    nx = flow%nx
    ny = flow%ny
    nz = flow%nz
    
    eps = 1.0e-20_wp  ! Avoid division by zero
    
    ! Compute sensor in interior (avoid boundaries with 1-cell margin)
    DO k = 2, nz - 1
      DO j = 2, ny - 1
        DO i = 2, nx - 1
          
          ! Numerator: absolute value of pressure Laplacian
          numerator = ABS(flow%p(i+1, j, k) - 2.0_wp * flow%p(i, j, k) + flow%p(i-1, j, k))
          
          ! Denominator: sum of pressures
          denominator = ABS(flow%p(i+1, j, k)) + 2.0_wp * ABS(flow%p(i, j, k)) &
                      + ABS(flow%p(i-1, j, k)) + eps
          
          ! Sensor value: 0 (smooth) to 1 (shock)
          sensor(i, j, k) = numerator / denominator
          
          ! Clamp to [0,1]
          sensor(i, j, k) = MIN(1.0_wp, MAX(0.0_wp, sensor(i, j, k)))
          
        END DO
      END DO
    END DO
    
    ! Set boundary values to interior neighbors (no filtering at boundaries)
    DO k = 1, nz
      DO j = 1, ny
        sensor(1, j, k) = sensor(2, j, k)
        sensor(nx, j, k) = sensor(nx-1, j, k)
      END DO
    END DO
    
    DO k = 1, nz
      DO i = 1, nx
        sensor(i, 1, k) = sensor(i, 2, k)
        sensor(i, ny, k) = sensor(i, ny-1, k)
      END DO
    END DO
    
    DO j = 1, ny
      DO i = 1, nx
        sensor(i, j, 1) = sensor(i, j, 2)
        sensor(i, j, nz) = sensor(i, j, nz-1)
      END DO
    END DO
    
  END SUBROUTINE compute_entropy_sensor
  
  ! =========================================================================
  ! Subroutine: apply_shock_filter
  ! =========================================================================
  ! Apply adaptive filtering to residuals based on entropy sensor
  ! Filter strength increases where sensor indicates shock
  !
  ! Strategy: Apply Laplacian-based diffusion term
  ! Filter_residual = residual + ε(sensor) * Δ * residual
  ! where ε(sensor) = α * sensor^β  (typically α=0.05, β=2)
  !
  ! This adds diffusion that vanishes in smooth regions and activates near shocks
  ! =========================================================================
  SUBROUTINE apply_shock_filter(residual, sensor, residual_filtered, dx, dy, dz, alpha_filter)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: residual(:,:,:,:)
    REAL(wp), INTENT(IN) :: sensor(:,:,:)
    REAL(wp), INTENT(OUT) :: residual_filtered(:,:,:,:)
    REAL(wp), INTENT(IN) :: dx, dy, dz
    REAL(wp), INTENT(IN) :: alpha_filter  ! Filter strength (typically 0.05-0.1)
    
    INTEGER :: i, j, k, n, nx, ny, nz, nvar
    REAL(wp) :: filter_strength, laplacian_residual
    
    nx = SIZE(residual, 1)
    ny = SIZE(residual, 2)
    nz = SIZE(residual, 3)
    nvar = SIZE(residual, 4)
    
    ! Initialize filtered residual
    residual_filtered = residual
    
    ! Apply filter in interior points (avoid boundaries)
    DO n = 1, nvar
      DO k = 2, nz - 1
        DO j = 2, ny - 1
          DO i = 2, nx - 1
            
            ! Filter strength based on entropy sensor
            ! f(s) = α * s^2  (quadratic scaling to focus on strong shocks)
            filter_strength = alpha_filter * sensor(i, j, k)**2
            
            ! If filter strength is meaningful, apply Laplacian
            IF (filter_strength > 1.0e-8_wp) THEN
              
              ! Compute Laplacian of residual using 2nd-order central differences
              ! ∇²f = ∂²f/∂x² + ∂²f/∂y² + ∂²f/∂z²
              laplacian_residual = &
                (residual(i+1, j, k, n) - 2.0_wp*residual(i, j, k, n) + residual(i-1, j, k, n)) / (dx**2) &
              + (residual(i, j+1, k, n) - 2.0_wp*residual(i, j, k, n) + residual(i, j-1, k, n)) / (dy**2) &
              + (residual(i, j, k+1, n) - 2.0_wp*residual(i, j, k, n) + residual(i, j, k-1, n)) / (dz**2)
              
              ! Apply filter: res_filtered = res + ε * Δ * res
              ! This is effectively adding diffusion to the residual
              residual_filtered(i, j, k, n) = residual(i, j, k, n) + filter_strength * laplacian_residual
              
            END IF
            
          END DO
        END DO
      END DO
    END DO
    
    ! Boundary points: copy unfiltered residual
    residual_filtered(1, :, :, :) = residual(1, :, :, :)
    residual_filtered(nx, :, :, :) = residual(nx, :, :, :)
    residual_filtered(:, 1, :, :) = residual(:, 1, :, :)
    residual_filtered(:, ny, :, :) = residual(:, ny, :, :)
    residual_filtered(:, :, 1, :) = residual(:, :, 1, :)
    residual_filtered(:, :, nz, :) = residual(:, :, nz, :)
    
  END SUBROUTINE apply_shock_filter
  
END MODULE shock_capturing_module
