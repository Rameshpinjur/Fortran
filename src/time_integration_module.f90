! ============================================================================
! MODULE: time_integration_module
! ============================================================================
! Purpose: Time stepping using explicit RK4 + adaptive CFL
! ============================================================================

MODULE time_integration_module
  USE kinds_module
  USE types_module
  USE constants_module
  IMPLICIT NONE
  PRIVATE
  
  PUBLIC :: compute_max_eigenvalue
  PUBLIC :: compute_adaptive_dt
  PUBLIC :: rk4_stage
  PUBLIC :: initialize_solution_stages

CONTAINS

  ! =========================================================================
  ! Function: compute_max_eigenvalue
  ! =========================================================================
  ! Compute maximum eigenvalue for CFL condition: λ = |u| + a (sound speed)
  ! Returns maximum over all grid points
  ! =========================================================================
  REAL(wp) FUNCTION compute_max_eigenvalue(flow) RESULT(lambda_max)
    IMPLICIT NONE
    TYPE(flow_variables_t), INTENT(IN) :: flow
    
    INTEGER :: i, j, k, nx, ny, nz
    REAL(wp) :: lambda_local, u_mag
    
    nx = flow%nx
    ny = flow%ny
    nz = flow%nz
    
    lambda_max = 0.0_wp
    
    DO k = 1, nz
      DO j = 1, ny
        DO i = 1, nx
          ! Magnitude of velocity
          u_mag = SQRT(flow%u(i,j,k)**2 + flow%v(i,j,k)**2 + flow%w(i,j,k)**2)
          
          ! Eigenvalue: |u| + a (speed + sound speed)
          lambda_local = u_mag + flow%a(i,j,k)
          
          ! Track maximum
          IF (lambda_local > lambda_max) THEN
            lambda_max = lambda_local
          END IF
        END DO
      END DO
    END DO
    
  END FUNCTION compute_max_eigenvalue
  
  ! =========================================================================
  ! Subroutine: compute_adaptive_dt
  ! =========================================================================
  ! Compute timestep based on CFL condition
  ! dt = CFL × dx_min / λ_max
  ! with safety factor to ensure stability
  ! =========================================================================
  SUBROUTINE compute_adaptive_dt(flow, grid, params, dt, CFL_actual)
    IMPLICIT NONE
    TYPE(flow_variables_t), INTENT(IN) :: flow
    TYPE(grid_t), INTENT(IN) :: grid
    TYPE(solver_params_t), INTENT(IN) :: params
    REAL(wp), INTENT(OUT) :: dt
    REAL(wp), INTENT(OUT) :: CFL_actual
    
    REAL(wp) :: lambda_max, dx_min, CFL_target
    INTEGER :: i
    
    ! Find minimum grid spacing
    dx_min = MINVAL(grid%dx(1:grid%nx))
    dx_min = MIN(dx_min, MINVAL(grid%dy(1:grid%ny)))
    dx_min = MIN(dx_min, MINVAL(grid%dz(1:grid%nz)))
    
    ! Compute maximum eigenvalue (convection + sound)
    lambda_max = compute_max_eigenvalue(flow)
    
    ! Avoid division by zero
    IF (lambda_max < 1.0e-20_wp) THEN
      lambda_max = 1.0_wp
    END IF
    
    ! Compute timestep
    dt = params%CFL * dx_min / lambda_max
    
    ! Ensure dt is within bounds
    dt = MIN(dt, params%time_final * 0.01_wp)  ! Don't exceed 1% of total time per step
    
    ! Compute actual CFL achieved
    CFL_actual = lambda_max * dt / dx_min
    
    ! Check if CFL exceeded
    IF (CFL_actual > params%CFL_max) THEN
      dt = params%CFL_max * dx_min / lambda_max
      CFL_actual = params%CFL_max
    END IF
    
  END SUBROUTINE compute_adaptive_dt
  
  ! =========================================================================
  ! Subroutine: initialize_solution_stages
  ! =========================================================================
  ! Allocate storage for RK4 stages
  ! =========================================================================
  SUBROUTINE initialize_solution_stages(Q_stages, nx, ny, nz, num_stages)
    IMPLICIT NONE
    REAL(wp), ALLOCATABLE, INTENT(INOUT) :: Q_stages(:,:,:,:,:)
    INTEGER, INTENT(IN) :: nx, ny, nz, num_stages
    INTEGER :: stat
    
    ALLOCATE(Q_stages(nx, ny, nz, 5, num_stages), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate RK4 stages"
    
    Q_stages(:,:,:,:,:) = 0.0_wp
    
  END SUBROUTINE initialize_solution_stages
  
  ! =========================================================================
  ! Subroutine: rk4_stage
  ! =========================================================================
  ! Advance solution by one RK4 stage
  ! Q_new = Q_old - (dt/coeff) * Residual(Q_old)
  ! where coeff = 1 for stages 1,3 and coeff = 2 for stages 2,4
  ! =========================================================================
  SUBROUTINE rk4_stage(Q_old, residual, Q_new, dt, stage_coeff)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: Q_old(:,:,:,:)
    REAL(wp), INTENT(IN) :: residual(:,:,:,:)
    REAL(wp), INTENT(OUT) :: Q_new(:,:,:,:)
    REAL(wp), INTENT(IN) :: dt
    INTEGER, INTENT(IN) :: stage_coeff  ! 1 for stages 1,3; 2 for stages 2,4
    
    INTEGER :: i, j, k, n
    INTEGER :: nx, ny, nz, nvar
    
    nx = SIZE(Q_old, 1)
    ny = SIZE(Q_old, 2)
    nz = SIZE(Q_old, 3)
    nvar = SIZE(Q_old, 4)
    
    ! RK4 update: Q_new = Q_old - (dt/coeff) * residual
    DO n = 1, nvar
      DO k = 1, nz
        DO j = 1, ny
          DO i = 1, nx
            Q_new(i,j,k,n) = Q_old(i,j,k,n) - (dt / REAL(stage_coeff, wp)) * residual(i,j,k,n)
          END DO
        END DO
      END DO
    END DO
    
  END SUBROUTINE rk4_stage
  
END MODULE time_integration_module
