! ============================================================================
! MODULE: boundary_module
! ============================================================================
! Purpose: Boundary condition enforcement for CFD solver
!          - Supersonic inflow (fixed primitive values)
!          - Supersonic outflow (extrapolation)
!          - Adiabatic no-slip walls
!          - Symmetry planes
! ============================================================================

MODULE boundary_module
  USE kinds_module
  USE types_module
  USE constants_module
  USE primitives_module
  IMPLICIT NONE
  PRIVATE
  
  PUBLIC :: apply_boundary_conditions
  PUBLIC :: bc_supersonic_inflow
  PUBLIC :: bc_supersonic_outflow
  PUBLIC :: bc_adiabatic_wall
  PUBLIC :: bc_symmetry

CONTAINS

  ! =========================================================================
  ! Subroutine: apply_boundary_conditions
  ! =========================================================================
  ! Main boundary condition driver
  ! Applies specified BC at each domain boundary
  ! =========================================================================
  SUBROUTINE apply_boundary_conditions(flow, grid, params)
    IMPLICIT NONE
    TYPE(flow_variables_t), INTENT(INOUT) :: flow
    TYPE(grid_t), INTENT(IN) :: grid
    TYPE(solver_params_t), INTENT(IN) :: params
    
    ! X-boundaries (inflow/outflow)
    CALL bc_supersonic_inflow(flow, params, 'x_min')
    CALL bc_supersonic_outflow(flow, 'x_max')
    
    ! Y-boundaries (walls or symmetry)
    CALL bc_adiabatic_wall(flow, 'y_min')
    CALL bc_adiabatic_wall(flow, 'y_max')
    
    ! Z-boundaries (symmetry or periodic)
    CALL bc_symmetry(flow, 'z_min')
    CALL bc_symmetry(flow, 'z_max')
    
  END SUBROUTINE apply_boundary_conditions
  
  ! =========================================================================
  ! Subroutine: bc_supersonic_inflow
  ! =========================================================================
  ! Supersonic inflow BC: impose freestream conditions
  ! Sets all ghost cells to freestream primitive values
  ! Converts to conservative and stores in flow%rho, flow%rhou, etc.
  ! =========================================================================
  SUBROUTINE bc_supersonic_inflow(flow, params, boundary)
    IMPLICIT NONE
    TYPE(flow_variables_t), INTENT(INOUT) :: flow
    TYPE(solver_params_t), INTENT(IN) :: params
    CHARACTER(LEN=*), INTENT(IN) :: boundary
    
    INTEGER :: j, k, ng, i_bc
    REAL(wp) :: rho_inf, u_inf, v_inf, w_inf, p_inf, T_inf, a_inf, rho_E_inf
    REAL(wp) :: KE_inf
    
    ! Number of ghost cells (typically 2 for 4th-order FD)
    ng = 2
    
    ! Freestream primitive values (from params)
    rho_inf = params%rho_inf
    u_inf = params%M_inf * SQRT(gamma * gas_constant * params%T_inf)
    v_inf = 0.0_wp
    w_inf = 0.0_wp
    T_inf = params%T_inf
    p_inf = params%p_inf
    a_inf = SQRT(gamma * gas_constant * T_inf)
    
    ! Compute freestream conservative variables
    KE_inf = 0.5_wp * (u_inf**2 + v_inf**2 + w_inf**2)
    rho_E_inf = rho_inf * (p_inf / (rho_inf * (gamma - 1.0_wp)) + KE_inf)
    
    IF (boundary == 'x_min') THEN
      ! Inflow at x=x_min: set ghost cells to freestream
      DO k = 1, flow%nz
        DO j = 1, flow%ny
          DO i_bc = 1, ng
            flow%rho(i_bc, j, k) = rho_inf
            flow%rhou(i_bc, j, k) = rho_inf * u_inf
            flow%rhov(i_bc, j, k) = rho_inf * v_inf
            flow%rhow(i_bc, j, k) = rho_inf * w_inf
            flow%rhoE(i_bc, j, k) = rho_E_inf
            
            ! Store primitive values
            flow%u(i_bc, j, k) = u_inf
            flow%v(i_bc, j, k) = v_inf
            flow%w(i_bc, j, k) = w_inf
            flow%p(i_bc, j, k) = p_inf
            flow%T(i_bc, j, k) = T_inf
            flow%a(i_bc, j, k) = a_inf
          END DO
        END DO
      END DO
    END IF
    
  END SUBROUTINE bc_supersonic_inflow
  
  ! =========================================================================
  ! Subroutine: bc_supersonic_outflow
  ! =========================================================================
  ! Supersonic outflow BC: zero-gradient extrapolation
  ! Copies interior values to ghost cells (no physical constraints)
  ! =========================================================================
  SUBROUTINE bc_supersonic_outflow(flow, boundary)
    IMPLICIT NONE
    TYPE(flow_variables_t), INTENT(INOUT) :: flow
    CHARACTER(LEN=*), INTENT(IN) :: boundary
    
    INTEGER :: j, k, i_bc, i_interior
    INTEGER :: ng
    
    ng = 2  ! 2 ghost cells
    
    IF (boundary == 'x_max') THEN
      ! Outflow at x=x_max: extrapolate from interior
      i_interior = flow%nx - ng
      
      DO k = 1, flow%nz
        DO j = 1, flow%ny
          DO i_bc = flow%nx - ng + 1, flow%nx
            flow%rho(i_bc, j, k) = flow%rho(i_interior, j, k)
            flow%rhou(i_bc, j, k) = flow%rhou(i_interior, j, k)
            flow%rhov(i_bc, j, k) = flow%rhov(i_interior, j, k)
            flow%rhow(i_bc, j, k) = flow%rhow(i_interior, j, k)
            flow%rhoE(i_bc, j, k) = flow%rhoE(i_interior, j, k)
            
            flow%u(i_bc, j, k) = flow%u(i_interior, j, k)
            flow%v(i_bc, j, k) = flow%v(i_interior, j, k)
            flow%w(i_bc, j, k) = flow%w(i_interior, j, k)
            flow%p(i_bc, j, k) = flow%p(i_interior, j, k)
            flow%T(i_bc, j, k) = flow%T(i_interior, j, k)
            flow%a(i_bc, j, k) = flow%a(i_interior, j, k)
          END DO
        END DO
      END DO
    END IF
    
  END SUBROUTINE bc_supersonic_outflow
  
  ! =========================================================================
  ! Subroutine: bc_adiabatic_wall
  ! =========================================================================
  ! Adiabatic no-slip wall BC
  ! Velocity = 0, temperature gradient = 0 (zero heat flux)
  ! Density extrapolated from interior
  ! =========================================================================
  SUBROUTINE bc_adiabatic_wall(flow, boundary)
    IMPLICIT NONE
    TYPE(flow_variables_t), INTENT(INOUT) :: flow
    CHARACTER(LEN=*), INTENT(IN) :: boundary
    
    INTEGER :: i, k, j_bc, j_interior
    INTEGER :: ng
    REAL(wp) :: rho_wall, T_wall, e_wall, rho_E_wall
    
    ng = 2
    
    IF (boundary == 'y_min') THEN
      ! Wall at y=y_min: no-slip adiabatic
      j_interior = 1 + ng
      
      DO k = 1, flow%nz
        DO i = 1, flow%nx
          ! Extrapolate density and temperature from interior
          rho_wall = flow%rho(i, j_interior, k)
          T_wall = flow%T(i, j_interior, k)
          
          ! Internal energy from ideal gas law
          e_wall = flow%p(i, j_interior, k) / (rho_wall * (gamma - 1.0_wp))
          
          ! Total energy (kinetic energy = 0 at wall, no-slip)
          rho_E_wall = rho_wall * e_wall
          
          DO j_bc = 1, ng
            flow%rho(i, j_bc, k) = rho_wall
            flow%rhou(i, j_bc, k) = 0.0_wp  ! u = 0
            flow%rhov(i, j_bc, k) = 0.0_wp  ! v = 0
            flow%rhow(i, j_bc, k) = 0.0_wp  ! w = 0
            flow%rhoE(i, j_bc, k) = rho_E_wall
            
            flow%u(i, j_bc, k) = 0.0_wp
            flow%v(i, j_bc, k) = 0.0_wp
            flow%w(i, j_bc, k) = 0.0_wp
            flow%T(i, j_bc, k) = T_wall
            flow%a(i, j_bc, k) = SQRT(gamma * gas_constant * T_wall)
            flow%p(i, j_bc, k) = rho_wall * gas_constant * T_wall
          END DO
        END DO
      END DO
      
    ELSE IF (boundary == 'y_max') THEN
      ! Wall at y=y_max: no-slip adiabatic
      j_interior = flow%ny - ng
      
      DO k = 1, flow%nz
        DO i = 1, flow%nx
          rho_wall = flow%rho(i, j_interior, k)
          T_wall = flow%T(i, j_interior, k)
          e_wall = flow%p(i, j_interior, k) / (rho_wall * (gamma - 1.0_wp))
          rho_E_wall = rho_wall * e_wall
          
          DO j_bc = flow%ny - ng + 1, flow%ny
            flow%rho(i, j_bc, k) = rho_wall
            flow%rhou(i, j_bc, k) = 0.0_wp
            flow%rhov(i, j_bc, k) = 0.0_wp
            flow%rhow(i, j_bc, k) = 0.0_wp
            flow%rhoE(i, j_bc, k) = rho_E_wall
            
            flow%u(i, j_bc, k) = 0.0_wp
            flow%v(i, j_bc, k) = 0.0_wp
            flow%w(i, j_bc, k) = 0.0_wp
            flow%T(i, j_bc, k) = T_wall
            flow%a(i, j_bc, k) = SQRT(gamma * gas_constant * T_wall)
            flow%p(i, j_bc, k) = rho_wall * gas_constant * T_wall
          END DO
        END DO
      END DO
    END IF
    
  END SUBROUTINE bc_adiabatic_wall
  
  ! =========================================================================
  ! Subroutine: bc_symmetry
  ! =========================================================================
  ! Symmetry boundary condition
  ! Normal derivatives = 0, normal velocity = 0
  ! Implemented as zero-gradient with mirror for normal component
  ! =========================================================================
  SUBROUTINE bc_symmetry(flow, boundary)
    IMPLICIT NONE
    TYPE(flow_variables_t), INTENT(INOUT) :: flow
    CHARACTER(LEN=*), INTENT(IN) :: boundary
    
    INTEGER :: i, j, k_bc, k_interior
    INTEGER :: ng
    
    ng = 2
    
    IF (boundary == 'z_min') THEN
      ! Symmetry at z=z_min
      k_interior = 1 + ng
      
      DO j = 1, flow%ny
        DO i = 1, flow%nx
          DO k_bc = 1, ng
            ! Copy from interior
            flow%rho(i, j, k_bc) = flow%rho(i, j, k_interior)
            flow%rhou(i, j, k_bc) = flow%rhou(i, j, k_interior)
            flow%rhov(i, j, k_bc) = flow%rhov(i, j, k_interior)
            
            ! Mirror normal velocity (rhow)
            flow%rhow(i, j, k_bc) = -flow%rhow(i, j, k_interior)
            
            flow%rhoE(i, j, k_bc) = flow%rhoE(i, j, k_interior)
            
            flow%u(i, j, k_bc) = flow%u(i, j, k_interior)
            flow%v(i, j, k_bc) = flow%v(i, j, k_interior)
            flow%w(i, j, k_bc) = -flow%w(i, j, k_interior)
            flow%p(i, j, k_bc) = flow%p(i, j, k_interior)
            flow%T(i, j, k_bc) = flow%T(i, j, k_interior)
            flow%a(i, j, k_bc) = flow%a(i, j, k_interior)
          END DO
        END DO
      END DO
      
    ELSE IF (boundary == 'z_max') THEN
      ! Symmetry at z=z_max
      k_interior = flow%nz - ng
      
      DO j = 1, flow%ny
        DO i = 1, flow%nx
          DO k_bc = flow%nz - ng + 1, flow%nz
            flow%rho(i, j, k_bc) = flow%rho(i, j, k_interior)
            flow%rhou(i, j, k_bc) = flow%rhou(i, j, k_interior)
            flow%rhov(i, j, k_bc) = flow%rhov(i, j, k_interior)
            flow%rhow(i, j, k_bc) = -flow%rhow(i, j, k_interior)
            flow%rhoE(i, j, k_bc) = flow%rhoE(i, j, k_interior)
            
            flow%u(i, j, k_bc) = flow%u(i, j, k_interior)
            flow%v(i, j, k_bc) = flow%v(i, j, k_interior)
            flow%w(i, j, k_bc) = -flow%w(i, j, k_interior)
            flow%p(i, j, k_bc) = flow%p(i, j, k_interior)
            flow%T(i, j, k_bc) = flow%T(i, j, k_interior)
            flow%a(i, j, k_bc) = flow%a(i, j, k_interior)
          END DO
        END DO
      END DO
    END IF
    
  END SUBROUTINE bc_symmetry
  
END MODULE boundary_module
