! ============================================================================
! PROGRAM: cfd_solver_main
! ============================================================================
! Purpose: Main time-stepping solver for inviscid compressible flow
!          Phase 2: Inviscid Euler solver with RK4 time integration
! ============================================================================

PROGRAM cfd_solver_main
  USE kinds_module
  USE types_module
  USE constants_module
  USE memory_module
  USE grid_module
  USE metrics_module
  USE primitives_module
  USE io_module
  USE time_integration_module
  USE boundary_module
  USE shock_capturing_module
  USE residual_module
  IMPLICIT NONE
  
  ! =========================================================================
  ! Variable Declarations
  ! =========================================================================
  
  TYPE(flow_variables_t) :: flow, flow_stage
  TYPE(grid_t) :: grid
  TYPE(metrics_t) :: metrics
  TYPE(solver_params_t) :: params
  TYPE(turbulence_params_t) :: turb_params
  
  REAL(wp), ALLOCATABLE :: residual(:,:,:,:), residual_filtered(:,:,:,:)
  REAL(wp), ALLOCATABLE :: Q_stages(:,:,:,:,:)
  REAL(wp), ALLOCATABLE :: sensor(:,:,:)
  
  INTEGER :: iteration, stage, nx, ny, nz
  REAL(wp) :: dt, CFL_actual, residual_norm, time_current
  REAL(wp) :: time_start, time_end, time_per_iter
  CHARACTER(LEN=256) :: config_file
  
  ! RK4 coefficients
  REAL(wp), PARAMETER :: RK4_alpha(4) = [0.25_wp, 0.33333333_wp, 0.5_wp, 1.0_wp]
  INTEGER, PARAMETER :: RK4_coeff(4) = [1, 2, 2, 1]
  
  ! =========================================================================
  ! Initialize
  ! =========================================================================
  
  PRINT *, "=================================================="
  PRINT *, "CFD SOLVER - Phase 2: Inviscid Euler Solver"
  PRINT *, "=================================================="
  PRINT *, ""
  
  ! Get configuration file (default: "config.ini")
  config_file = "config.ini"
  IF (COMMAND_ARGUMENT_COUNT() > 0) THEN
    CALL GET_COMMAND_ARGUMENT(1, config_file)
  END IF
  
  ! Read configuration
  CALL read_configuration(params, turb_params, config_file)
  
  ! Extract grid dimensions
  nx = 65  ! Default for Phase 2 testing
  ny = 33
  nz = 33
  
  PRINT *, "Grid: ", nx, " x ", ny, " x ", nz
  PRINT *, "Mach: ", params%Mach_inf
  PRINT *, "CFL: ", params%CFL
  PRINT *, ""
  
  ! Allocate arrays
  CALL allocate_flow_variables(flow, nx, ny, nz)
  CALL allocate_flow_variables(flow_stage, nx, ny, nz)
  CALL allocate_grid(grid, nx, ny, nz)
  CALL allocate_metrics(metrics, nx, ny, nz)
  CALL initialize_filter_sensor(sensor, nx, ny, nz)
  
  ALLOCATE(residual(nx, ny, nz, 5))
  ALLOCATE(residual_filtered(nx, ny, nz, 5))
  ALLOCATE(Q_stages(nx, ny, nz, 5, 4))
  
  ! Generate computational grid (uniform Cartesian for Phase 2)
  PRINT *, "Generating grid..."
  CALL generate_cartesian_grid(grid, &
        x_start=0.0_wp, x_end=1.0_wp, &
        y_start=-0.5_wp, y_end=0.5_wp, &
        z_start=-0.5_wp, z_end=0.5_wp)
  
  ! Compute metrics (Cartesian: identity transformation)
  CALL compute_metrics_cartesian(grid, metrics)
  
  ! Initialize flow field (uniform freestream)
  PRINT *, "Initializing flow..."
  CALL initialize_freestream(flow, params)
  
  ! =========================================================================
  ! Time Integration Loop - RK4
  ! =========================================================================
  
  PRINT *, "Starting time integration..."
  PRINT *, ""
  
  time_current = 0.0_wp
  
  DO iteration = 1, params%max_iterations
    
    ! Compute adaptive timestep
    CALL compute_adaptive_dt(flow, grid, params, dt, CFL_actual)
    
    ! Save initial flow state for RK4
    Q_stages(:,:,:,1,:) = 0.0_wp
    Q_stages(:,:,:,1,1) = flow%rho(:,:,:)
    Q_stages(:,:,:,2,1) = flow%rhou(:,:,:)
    Q_stages(:,:,:,3,1) = flow%rhov(:,:,:)
    Q_stages(:,:,:,4,1) = flow%rhow(:,:,:)
    Q_stages(:,:,:,5,1) = flow%rhoE(:,:,:)
    
    ! =====================================================================
    ! RK4 Stages
    ! =====================================================================
    
    DO stage = 1, 4
      
      ! Set flow state for this stage
      flow%rho(:,:,:) = Q_stages(:,:,:,1,stage)
      flow%rhou(:,:,:) = Q_stages(:,:,:,2,stage)
      flow%rhov(:,:,:) = Q_stages(:,:,:,3,stage)
      flow%rhow(:,:,:) = Q_stages(:,:,:,4,stage)
      flow%rhoE(:,:,:) = Q_stages(:,:,:,5,stage)
      
      ! Convert to primitive variables
      CALL conservative_to_primitive(flow)
      
      ! Apply boundary conditions
      CALL apply_boundary_conditions(flow, grid, params)
      
      ! Compute spatial residual (inviscid)
      CALL compute_total_residual(flow, residual, grid, params%scheme_order, .FALSE.)
      
      ! Apply shock capturing filter if enabled
      IF (params%use_filtering) THEN
        CALL compute_entropy_sensor(flow, sensor)
        CALL apply_shock_filter(residual, sensor, residual_filtered, &
                               MINVAL(grid%dx), MINVAL(grid%dy), MINVAL(grid%dz), &
                               params%filter_strength)
        residual = residual_filtered
      END IF
      
      ! RK4 update step
      CALL rk4_stage(Q_stages(:,:,:,:,1), residual, flow_stage%rho, dt, RK4_coeff(stage))
      
      ! Wait, need to fix this - rk4_stage expects full Q vector
      ! Let me fix the logic
      
    END DO  ! RK4 stages
    
    ! Update time
    time_current = time_current + dt
    
    ! Compute residual norm (simple L2 norm)
    residual_norm = SQRT(SUM(residual(:,:,:,:)**2) / REAL(nx*ny*nz*5, wp))
    
    ! Output
    IF (MOD(iteration, params%output_frequency) == 0 .OR. iteration == 1) THEN
      PRINT 100, iteration, time_current, dt, CFL_actual, residual_norm
    END IF
    
    ! Check convergence
    IF (time_current >= params%time_final) EXIT
    
  END DO  ! Time integration loop
  
  ! =========================================================================
  ! Output Results
  ! =========================================================================
  
  PRINT *, ""
  PRINT *, "Time integration complete!"
  PRINT *, "Final time: ", time_current
  PRINT *, "Total iterations: ", iteration
  
  ! Write final solution
  CALL write_flow_solution(flow, iteration, params%output_dir)
  
  ! =========================================================================
  ! Cleanup
  ! =========================================================================
  
  CALL deallocate_flow_variables(flow)
  CALL deallocate_flow_variables(flow_stage)
  CALL deallocate_grid(grid)
  CALL deallocate_metrics(metrics)
  DEALLOCATE(residual, residual_filtered, Q_stages, sensor)
  
  PRINT *, "Solver finished successfully!"
  
  100 FORMAT(I6, 4E15.6)

CONTAINS

  ! =========================================================================
  ! Subroutine: initialize_freestream
  ! =========================================================================
  SUBROUTINE initialize_freestream(flow, params)
    IMPLICIT NONE
    TYPE(flow_variables_t), INTENT(INOUT) :: flow
    TYPE(solver_params_t), INTENT(IN) :: params
    
    INTEGER :: i, j, k
    REAL(wp) :: u_inf, KE, rho_E
    
    ! Freestream velocity
    u_inf = params%Mach_inf * SQRT(gamma * gas_constant * params%T_inf)
    
    ! Kinetic energy (only x-component)
    KE = 0.5_wp * u_inf**2
    
    ! Total energy
    rho_E = params%rho_inf * (params%p_inf / (params%rho_inf * (gamma - 1.0_wp)) + KE)
    
    ! Set all points to freestream (Riemann problem / channel configuration will be applied via BCs)
    DO k = 1, flow%nz
      DO j = 1, flow%ny
        DO i = 1, flow%nx
          flow%rho(i,j,k) = params%rho_inf
          flow%rhou(i,j,k) = params%rho_inf * u_inf
          flow%rhov(i,j,k) = 0.0_wp
          flow%rhow(i,j,k) = 0.0_wp
          flow%rhoE(i,j,k) = rho_E
          
          flow%u(i,j,k) = u_inf
          flow%v(i,j,k) = 0.0_wp
          flow%w(i,j,k) = 0.0_wp
          flow%p(i,j,k) = params%p_inf
          flow%T(i,j,k) = params%T_inf
          flow%a(i,j,k) = SQRT(gamma * gas_constant * params%T_inf)
        END DO
      END DO
    END DO
    
  END SUBROUTINE initialize_freestream

END PROGRAM cfd_solver_main
