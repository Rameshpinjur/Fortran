! ============================================================================
! MODULE: memory_module
! ============================================================================
! Purpose: Centralized memory allocation/deallocation
! ============================================================================

MODULE memory_module
  USE kinds_module
  USE types_module
  IMPLICIT NONE
  PRIVATE
  
  PUBLIC :: allocate_flow_variables
  PUBLIC :: deallocate_flow_variables
  PUBLIC :: allocate_grid
  PUBLIC :: deallocate_grid
  PUBLIC :: allocate_metrics
  PUBLIC :: deallocate_metrics

CONTAINS

  ! =========================================================================
  ! Subroutine: allocate_flow_variables
  ! =========================================================================
  SUBROUTINE allocate_flow_variables(flow, nx, ny, nz)
    IMPLICIT NONE
    TYPE(flow_variables_t), INTENT(INOUT) :: flow
    INTEGER, INTENT(IN) :: nx, ny, nz
    INTEGER :: stat
    
    flow%nx = nx
    flow%ny = ny
    flow%nz = nz
    
    ! Conservative variables
    ALLOCATE(flow%rho(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate rho"
    
    ALLOCATE(flow%rhou(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate rhou"
    
    ALLOCATE(flow%rhov(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate rhov"
    
    ALLOCATE(flow%rhow(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate rhow"
    
    ALLOCATE(flow%rhoE(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate rhoE"
    
    ! Primitive variables
    ALLOCATE(flow%u(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate u"
    
    ALLOCATE(flow%v(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate v"
    
    ALLOCATE(flow%w(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate w"
    
    ALLOCATE(flow%p(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate p"
    
    ALLOCATE(flow%T(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate T"
    
    ALLOCATE(flow%a(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate a (sound speed)"
    
    ! Initialize to zero
    flow%rho = 0.0_wp
    flow%rhou = 0.0_wp
    flow%rhov = 0.0_wp
    flow%rhow = 0.0_wp
    flow%rhoE = 0.0_wp
    flow%u = 0.0_wp
    flow%v = 0.0_wp
    flow%w = 0.0_wp
    flow%p = 0.0_wp
    flow%T = 0.0_wp
    flow%a = 0.0_wp
    
    ! Viscosity and turbulence fields
    ALLOCATE(flow%mu(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate mu"
    ALLOCATE(flow%mu_t(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate mu_t"
    ALLOCATE(flow%k(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate k"
    ALLOCATE(flow%omega(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate omega"

    ALLOCATE(flow%r_uu(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate r_uu"
    ALLOCATE(flow%r_vv(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate r_vv"
    ALLOCATE(flow%r_ww(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate r_ww"
    ALLOCATE(flow%r_uv(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate r_uv"
    ALLOCATE(flow%r_uw(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate r_uw"
    ALLOCATE(flow%r_vw(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate r_vw"

    flow%mu = 0.0_wp
    flow%mu_t = 0.0_wp
    flow%k = 0.0_wp
    flow%omega = 0.0_wp
    flow%r_uu = 0.0_wp
    flow%r_vv = 0.0_wp
    flow%r_ww = 0.0_wp
    flow%r_uv = 0.0_wp
    flow%r_uw = 0.0_wp
    flow%r_vw = 0.0_wp
    
  END SUBROUTINE allocate_flow_variables
  
  ! =========================================================================
  ! Subroutine: deallocate_flow_variables
  ! =========================================================================
  SUBROUTINE deallocate_flow_variables(flow)
    IMPLICIT NONE
    TYPE(flow_variables_t), INTENT(INOUT) :: flow
    
    IF (ALLOCATED(flow%rho)) DEALLOCATE(flow%rho)
    IF (ALLOCATED(flow%rhou)) DEALLOCATE(flow%rhou)
    IF (ALLOCATED(flow%rhov)) DEALLOCATE(flow%rhov)
    IF (ALLOCATED(flow%rhow)) DEALLOCATE(flow%rhow)
    IF (ALLOCATED(flow%rhoE)) DEALLOCATE(flow%rhoE)
    IF (ALLOCATED(flow%u)) DEALLOCATE(flow%u)
    IF (ALLOCATED(flow%v)) DEALLOCATE(flow%v)
    IF (ALLOCATED(flow%w)) DEALLOCATE(flow%w)
    IF (ALLOCATED(flow%p)) DEALLOCATE(flow%p)
    IF (ALLOCATED(flow%T)) DEALLOCATE(flow%T)
    IF (ALLOCATED(flow%a)) DEALLOCATE(flow%a)
    IF (ALLOCATED(flow%mu)) DEALLOCATE(flow%mu)
    IF (ALLOCATED(flow%mu_t)) DEALLOCATE(flow%mu_t)
    IF (ALLOCATED(flow%k)) DEALLOCATE(flow%k)
    IF (ALLOCATED(flow%omega)) DEALLOCATE(flow%omega)
    IF (ALLOCATED(flow%r_uu)) DEALLOCATE(flow%r_uu)
    IF (ALLOCATED(flow%r_vv)) DEALLOCATE(flow%r_vv)
    IF (ALLOCATED(flow%r_ww)) DEALLOCATE(flow%r_ww)
    IF (ALLOCATED(flow%r_uv)) DEALLOCATE(flow%r_uv)
    IF (ALLOCATED(flow%r_uw)) DEALLOCATE(flow%r_uw)
    IF (ALLOCATED(flow%r_vw)) DEALLOCATE(flow%r_vw)
    
  END SUBROUTINE deallocate_flow_variables
  
  ! =========================================================================
  ! Subroutine: allocate_grid
  ! =========================================================================
  SUBROUTINE allocate_grid(grid, nx, ny, nz)
    IMPLICIT NONE
    TYPE(grid_t), INTENT(INOUT) :: grid
    INTEGER, INTENT(IN) :: nx, ny, nz
    INTEGER :: stat
    
    grid%nx = nx
    grid%ny = ny
    grid%nz = nz
    
    ALLOCATE(grid%x(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate grid%x"
    
    ALLOCATE(grid%y(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate grid%y"
    
    ALLOCATE(grid%z(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate grid%z"
    
    ALLOCATE(grid%dx(nx), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate grid%dx"
    
    ALLOCATE(grid%dy(ny), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate grid%dy"
    
    ALLOCATE(grid%dz(nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate grid%dz"
    
    grid%x = 0.0_wp
    grid%y = 0.0_wp
    grid%z = 0.0_wp
    grid%dx = 0.0_wp
    grid%dy = 0.0_wp
    grid%dz = 0.0_wp
    
  END SUBROUTINE allocate_grid
  
  ! =========================================================================
  ! Subroutine: deallocate_grid
  ! =========================================================================
  SUBROUTINE deallocate_grid(grid)
    IMPLICIT NONE
    TYPE(grid_t), INTENT(INOUT) :: grid
    
    IF (ALLOCATED(grid%x)) DEALLOCATE(grid%x)
    IF (ALLOCATED(grid%y)) DEALLOCATE(grid%y)
    IF (ALLOCATED(grid%z)) DEALLOCATE(grid%z)
    IF (ALLOCATED(grid%dx)) DEALLOCATE(grid%dx)
    IF (ALLOCATED(grid%dy)) DEALLOCATE(grid%dy)
    IF (ALLOCATED(grid%dz)) DEALLOCATE(grid%dz)
    
  END SUBROUTINE deallocate_grid
  
  ! =========================================================================
  ! Subroutine: allocate_metrics
  ! =========================================================================
  SUBROUTINE allocate_metrics(metrics, nx, ny, nz)
    IMPLICIT NONE
    TYPE(metrics_t), INTENT(INOUT) :: metrics
    INTEGER, INTENT(IN) :: nx, ny, nz
    INTEGER :: stat
    
    metrics%nx = nx
    metrics%ny = ny
    metrics%nz = nz
    
    ALLOCATE(metrics%xi_x(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate metrics%xi_x"
    
    ALLOCATE(metrics%xi_y(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate metrics%xi_y"
    
    ALLOCATE(metrics%xi_z(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate metrics%xi_z"
    
    ALLOCATE(metrics%eta_x(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate metrics%eta_x"
    
    ALLOCATE(metrics%eta_y(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate metrics%eta_y"
    
    ALLOCATE(metrics%eta_z(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate metrics%eta_z"
    
    ALLOCATE(metrics%zeta_x(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate metrics%zeta_x"
    
    ALLOCATE(metrics%zeta_y(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate metrics%zeta_y"
    
    ALLOCATE(metrics%zeta_z(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate metrics%zeta_z"
    
    ALLOCATE(metrics%J(nx,ny,nz), STAT=stat)
    IF (stat /= 0) STOP "ERROR: Cannot allocate metrics%J"
    
    ! Initialize to zero
    metrics%xi_x = 0.0_wp
    metrics%xi_y = 0.0_wp
    metrics%xi_z = 0.0_wp
    metrics%eta_x = 0.0_wp
    metrics%eta_y = 0.0_wp
    metrics%eta_z = 0.0_wp
    metrics%zeta_x = 0.0_wp
    metrics%zeta_y = 0.0_wp
    metrics%zeta_z = 0.0_wp
    metrics%J = 1.0_wp
    
  END SUBROUTINE allocate_metrics
  
  ! =========================================================================
  ! Subroutine: deallocate_metrics
  ! =========================================================================
  SUBROUTINE deallocate_metrics(metrics)
    IMPLICIT NONE
    TYPE(metrics_t), INTENT(INOUT) :: metrics
    
    IF (ALLOCATED(metrics%xi_x)) DEALLOCATE(metrics%xi_x)
    IF (ALLOCATED(metrics%xi_y)) DEALLOCATE(metrics%xi_y)
    IF (ALLOCATED(metrics%xi_z)) DEALLOCATE(metrics%xi_z)
    IF (ALLOCATED(metrics%eta_x)) DEALLOCATE(metrics%eta_x)
    IF (ALLOCATED(metrics%eta_y)) DEALLOCATE(metrics%eta_y)
    IF (ALLOCATED(metrics%eta_z)) DEALLOCATE(metrics%eta_z)
    IF (ALLOCATED(metrics%zeta_x)) DEALLOCATE(metrics%zeta_x)
    IF (ALLOCATED(metrics%zeta_y)) DEALLOCATE(metrics%zeta_y)
    IF (ALLOCATED(metrics%zeta_z)) DEALLOCATE(metrics%zeta_z)
    IF (ALLOCATED(metrics%J)) DEALLOCATE(metrics%J)
    
  END SUBROUTINE deallocate_metrics

END MODULE memory_module
