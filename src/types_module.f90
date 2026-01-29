! ============================================================================
! MODULE: types_module
! ============================================================================
! Purpose: Define derived types for flow variables, grid, and solver state
! ============================================================================

MODULE types_module
  USE kinds_module
  IMPLICIT NONE
  PRIVATE
  
  PUBLIC :: flow_variables_t
  PUBLIC :: grid_t
  PUBLIC :: metrics_t
  PUBLIC :: solver_params_t
  PUBLIC :: turbulence_params_t
  
  ! =========================================================================
  ! Type: flow_variables_t
  ! Description: Conservative and primitive flow variables at grid points
  ! =========================================================================
  TYPE :: flow_variables_t
    ! Conservative variables Q = (rho, rho*u, rho*v, rho*w, rho*E)
    REAL(wp), ALLOCATABLE :: rho(:,:,:)        ! Density
    REAL(wp), ALLOCATABLE :: rhou(:,:,:)       ! Momentum x
    REAL(wp), ALLOCATABLE :: rhov(:,:,:)       ! Momentum y
    REAL(wp), ALLOCATABLE :: rhow(:,:,:)       ! Momentum z
    REAL(wp), ALLOCATABLE :: rhoE(:,:,:)       ! Total energy
    
    ! Primitive variables (for convenience)
    REAL(wp), ALLOCATABLE :: u(:,:,:)          ! Velocity x
    REAL(wp), ALLOCATABLE :: v(:,:,:)          ! Velocity y
    REAL(wp), ALLOCATABLE :: w(:,:,:)          ! Velocity z
    REAL(wp), ALLOCATABLE :: p(:,:,:)          ! Static pressure
    REAL(wp), ALLOCATABLE :: T(:,:,:)          ! Static temperature
    REAL(wp), ALLOCATABLE :: a(:,:,:)          ! Speed of sound
    
    ! Grid dimensions
    INTEGER :: nx, ny, nz
    
    ! Molecular & turbulent viscosity
    REAL(wp), ALLOCATABLE :: mu(:,:,:)    ! molecular viscosity (from Sutherland)
    REAL(wp), ALLOCATABLE :: mu_t(:,:,:)  ! turbulent eddy viscosity

    ! Turbulence scalars (for RANS models)
    REAL(wp), ALLOCATABLE :: k(:,:,:)     ! turbulent kinetic energy
    REAL(wp), ALLOCATABLE :: omega(:,:,:) ! specific dissipation rate

    ! Reynolds stress components (RSM)
    REAL(wp), ALLOCATABLE :: r_uu(:,:,:)  ! <u'u'>
    REAL(wp), ALLOCATABLE :: r_vv(:,:,:)
    REAL(wp), ALLOCATABLE :: r_ww(:,:,:)
    REAL(wp), ALLOCATABLE :: r_uv(:,:,:)
    REAL(wp), ALLOCATABLE :: r_uw(:,:,:)
    REAL(wp), ALLOCATABLE :: r_vw(:,:,:)
    
  END TYPE flow_variables_t
  
  ! =========================================================================
  ! Type: grid_t
  ! Description: Grid coordinates and connectivity
  ! =========================================================================
  TYPE :: grid_t
    ! Physical coordinates
    REAL(wp), ALLOCATABLE :: x(:,:,:), y(:,:,:), z(:,:,:)
    
    ! Computational coordinates (xi, eta, zeta)
    ! Stored implicitly via index (i,j,k)
    
    ! Grid dimensions
    INTEGER :: nx, ny, nz
    
    ! Grid spacing (uniform or variable)
    REAL(wp), ALLOCATABLE :: dx(:), dy(:), dz(:)
    
  END TYPE grid_t
  
  ! =========================================================================
  ! Type: metrics_t
  ! Description: Metric tensor for coordinate transformation
  ! For generalized curvilinear: dx_i/d(xi, eta, zeta)
  ! =========================================================================
  TYPE :: metrics_t
    ! Contravariant metric components (first derivatives)
    REAL(wp), ALLOCATABLE :: xi_x(:,:,:), xi_y(:,:,:), xi_z(:,:,:)
    REAL(wp), ALLOCATABLE :: eta_x(:,:,:), eta_y(:,:,:), eta_z(:,:,:)
    REAL(wp), ALLOCATABLE :: zeta_x(:,:,:), zeta_y(:,:,:), zeta_z(:,:,:)
    
    ! Jacobian determinant (J = dV_physical / dV_computational)
    REAL(wp), ALLOCATABLE :: J(:,:,:)
    
    ! Grid dimensions
    INTEGER :: nx, ny, nz
    
  END TYPE metrics_t
  
  ! =========================================================================
  ! Type: solver_params_t
  ! Description: Solver configuration and numerical parameters
  ! =========================================================================
  TYPE :: solver_params_t
    ! Physical parameters
    REAL(wp) :: Mach_inf              ! Freestream Mach number
    REAL(wp) :: M_inf                 ! Alternative name for Mach_inf
    REAL(wp) :: Re_L                  ! Reynolds number based on reference length
    REAL(wp) :: T_inf                 ! Freestream temperature [K]
    REAL(wp) :: T_wall                ! Wall temperature [K]
    REAL(wp) :: L_ref                 ! Reference length [m]
    REAL(wp) :: rho_inf               ! Freestream density [kg/m^3]
    REAL(wp) :: p_inf                 ! Freestream pressure [Pa]
    
    ! Numerical parameters
    INTEGER  :: max_iterations        ! Maximum time steps
    REAL(wp) :: time_final            ! Final simulation time (non-dimensional)
    REAL(wp) :: CFL                   ! Courant-Friedrichs-Lewy number
    REAL(wp) :: CFL_max               ! Maximum allowable CFL
    REAL(wp) :: CFL_min               ! Minimum allowable CFL
    
    ! Spatial scheme
    CHARACTER(LEN=32) :: spatial_scheme  ! "central-2nd", "central-4th", "compact-4th"
    INTEGER :: scheme_order           ! 2 or 4 (for code convenience)
    
    ! Temporal scheme
    CHARACTER(LEN=32) :: temporal_scheme ! "RK4" (4th-order Runge-Kutta)
    
    ! Shock capturing
    LOGICAL  :: use_filtering         ! Enable shock capturing filter
    REAL(wp) :: filter_strength       ! Shock filter strength (epsilon)
    CHARACTER(LEN=32) :: shock_sensor ! "entropy", "pressure-gradient"
    
    ! Turbulence model
    CHARACTER(LEN=32) :: turb_model   ! "none", "komega-sst", "des", "rsm"
    LOGICAL  :: use_viscous           ! Include viscous terms
    
    ! Output parameters
    INTEGER  :: output_frequency      ! Output every N iterations
    CHARACTER(LEN=256) :: output_dir  ! Output directory
    
  END TYPE solver_params_t
  
  ! =========================================================================
  ! Type: turbulence_params_t
  ! Description: Turbulence model parameters (k-ω SST, DES, RSM)
  ! =========================================================================
  TYPE :: turbulence_params_t
    ! k-ω SST model constants
    REAL(wp) :: sigma_k(2)            ! (1) inner, (2) outer region
    REAL(wp) :: sigma_w(2)
    REAL(wp) :: beta(2)
    REAL(wp) :: beta_star
    REAL(wp) :: alpha(2)
    
    ! DES parameters
    REAL(wp) :: C_DES                 ! DES constant (typically 0.61)
    LOGICAL  :: use_DDES              ! Use DDES variant (improved)
    
    ! RSM parameters
    REAL(wp) :: C_1_rsh               ! Pressure-strain coefficient (slow)
    REAL(wp) :: C_2_rsh               ! Pressure-strain coefficient (rapid)
    REAL(wp) :: C_d                   ! Dissipation anisotropy
    
    ! Freestream turbulence
    REAL(wp) :: k_inf_fraction        ! k_inf = k_inf_fraction * |U_inf|^2
    REAL(wp) :: omega_inf             ! Freestream omega
    
  END TYPE turbulence_params_t

END MODULE types_module
