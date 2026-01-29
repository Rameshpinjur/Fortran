# Quick Reference Guide - CFD Solver Modules

## 🔧 Module Usage Cheat Sheet

### 1. Precision & Constants
```fortran
USE kinds_module        ! wp, ip for your variables
USE constants_module    ! gamma, Pr, R_gas, etc.

REAL(wp) :: x           ! 64-bit precision
INTEGER :: i            ! Default integer
REAL(wp) :: mu = sutherland_viscosity(T)  ! Temperature-dependent viscosity
REAL(wp) :: a = speed_of_sound(T)         ! Sound speed
REAL(wp) :: k = thermal_conductivity(mu)  ! Heat conductivity
```

### 2. Data Structures
```fortran
USE types_module

TYPE(flow_variables_t) :: flow           ! Flow field (ρ, u, v, w, p, T, a)
TYPE(grid_t) :: grid                     ! Grid (x, y, z, dx, dy, dz)
TYPE(metrics_t) :: metrics               ! Metrics (ξ, η, ζ components, J)
TYPE(solver_params_t) :: params          ! Solver config (Mach, Re, CFL, etc)
TYPE(turbulence_params_t) :: turb_params ! Model coefficients
```

### 3. Memory Management
```fortran
USE memory_module

! Allocate
CALL allocate_flow_variables(flow, nx=100, ny=50, nz=50)
CALL allocate_grid(grid, nx=100, ny=50, nz=50)
CALL allocate_metrics(metrics, nx=100, ny=50, nz=50)

! Use...

! Deallocate
CALL deallocate_flow_variables(flow)
CALL deallocate_grid(grid)
CALL deallocate_metrics(metrics)
```

### 4. Grid Generation
```fortran
USE grid_module

! Uniform Cartesian
CALL generate_cartesian_grid(grid, &
    x_start=0.0_wp, x_end=10.0_wp, &
    y_start=0.0_wp, y_end=1.0_wp, &
    z_start=0.0_wp, z_end=4.0_wp)

! Channel with wall refinement
CALL generate_channel_grid(grid, L_x=10.0_wp, L_z=4.0_wp, y_exponent=1.5_wp)
! y_exponent > 1: clusters points at walls
! y_exponent = 1: uniform
```

### 5. Convert Between Conservative & Primitive
```fortran
USE primitives_module

! Conservative to Primitive (ρ, ρu, ρv, ρw, ρE) → (ρ, u, v, w, p, T, a)
CALL conservative_to_primitive(flow)
! Now: flow%u, flow%v, flow%w available

! Primitive to Conservative (ρ, u, v, w, p) → (ρ, ρu, ρv, ρw, ρE)
CALL primitive_to_conservative(flow)
! Now: flow%rhu, flow%rhov, flow%rhow, flow%rhoE available
```

### 6. Finite Differences (Derivatives)
```fortran
USE finite_difference_module

! 4th-order central difference in x-direction
df_dx = deriv_central_4th_x(f, i, j, k, dx)
! Stencil: (-f(i+2) + 8f(i+1) - 8f(i-1) + f(i-2)) / (12*dx)

! 2nd-order central difference in y-direction
df_dy = deriv_central_2nd_y(f, i, j, k, dy)
! Stencil: (f(i,j+1,k) - f(i,j-1,k)) / (2*dy)

! Laplacian (∇²f)
lap_f = laplacian_3d(f, i, j, k, dx, dy, dz)
! = ∂²f/∂x² + ∂²f/∂y² + ∂²f/∂z²
```

### 7. Flux Computation
```fortran
USE flux_module

! Inviscid (Euler) flux in x-direction
REAL(wp) :: F_x_inv(5)  ! (ρu, ρu² + p, ρuv, ρuw, (ρE + p)u)
CALL compute_flux_inviscid(rho, u, v, w, p, F_x_inv)

! Viscous flux in x-direction
REAL(wp) :: F_x_visc(5)  ! (0, τ_xx, τ_xy, τ_xz, u*τ_xx + q_x)
CALL compute_flux_viscous(rho, u, v, w, T, mu, &
    du_dx, du_dy, du_dz, dv_dx, dv_dy, dv_dz, &
    dw_dx, dw_dy, dw_dz, dT_dx, dT_dy, dT_dz, &
    F_x_visc)
```

### 8. Coordinate Metrics
```fortran
USE metrics_module

! For Cartesian: metrics are trivial (identity)
CALL compute_metrics_cartesian(grid, metrics)
! Sets: ξ_x=1, η_y=1, ζ_z=1; all others = 0; J=1
```

### 9. Turbulence Models

#### k-ω SST (RANS)
```fortran
USE turbulence_komega_sst_module

! Initialize
REAL(wp), ALLOCATABLE :: k(:,:,:), omega(:,:,:)
CALL komega_sst_initialize(k, omega, flow, params, turb_params)

! Compute turbulent viscosity
mu_t = komega_sst_viscosity(rho, k, omega)

! Blending function (determines near-wall vs outer behavior)
F1 = komega_sst_blending(k, omega, y, nu)
```

#### DES (Hybrid RANS-LES)
```fortran
USE turbulence_des_module

! Initialize
CALL des_initialize(flow, params, turb_params)

! Compute DES length scale
d_des = des_length_scale(d_sst, dx, dy, dz, C_DES)
! Selects: min(SST_lengthscale, C_DES * grid_spacing)
! Near walls: d_des ≈ d_sst (RANS)
! Far from walls: d_des ≈ C_DES*Δ (LES)

! Modify dissipation for grid-based switching
CALL des_modify_dissipation(omega_original, omega_des, k, dx, dy, dz, C_DES)
```

#### RSM (Reynolds Stress Model - Anisotropic)
```fortran
USE turbulence_rsm_module

! Initialize stress components
REAL(wp), ALLOCATABLE :: uu(:,:,:), vv(:,:,:), ww(:,:,:)
REAL(wp), ALLOCATABLE :: uv(:,:,:), uw(:,:,:), vw(:,:,:)
CALL rsm_initialize(uu, vv, ww, uv, uw, vw, flow, turb_params)

! Compute source terms (production, pressure-strain, dissipation)
CALL rsm_source_terms(uu, vv, ww, uv, uw, vw, flow, metrics, &
    P_uu, P_vv, P_ww, P_uv, P_uw, P_vw)
```

### 10. I/O
```fortran
USE io_module

! Read configuration from file
CALL read_configuration(params, turb_params, "cfd.config")

! Write solution to file
CALL write_flow_solution(flow, iteration, "output")

! Log convergence
CALL write_convergence_log(iteration, residual, dt, "output")
```

---

## 📊 Common Patterns

### Pattern 1: Initialize Everything
```fortran
PROGRAM cfd_main
  USE kinds_module
  USE constants_module
  USE types_module
  USE memory_module
  USE grid_module
  USE primitives_module
  
  IMPLICIT NONE
  
  TYPE(flow_variables_t) :: flow
  TYPE(grid_t) :: grid
  TYPE(metrics_t) :: metrics
  TYPE(solver_params_t) :: params
  TYPE(turbulence_params_t) :: turb_params
  
  ! Read parameters
  CALL read_configuration(params, turb_params, "cfd.config")
  
  ! Allocate
  CALL allocate_flow_variables(flow, 100, 50, 50)
  CALL allocate_grid(grid, 100, 50, 50)
  CALL allocate_metrics(metrics, 100, 50, 50)
  
  ! Generate grid
  CALL generate_channel_grid(grid, 10.0_wp, 4.0_wp, 1.5_wp)
  
  ! Compute metrics
  CALL compute_metrics_cartesian(grid, metrics)
  
  ! Initialize flow (set primitives, convert to conservative)
  flow%rho = 1.0_wp
  flow%u = 2.0_wp
  flow%v = 0.0_wp
  flow%w = 0.0_wp
  flow%p = 1.0_wp / (gamma - 1.0_wp)
  CALL primitive_to_conservative(flow)
  
  ! Use flow...
  
  ! Clean up
  CALL deallocate_flow_variables(flow)
  CALL deallocate_grid(grid)
  CALL deallocate_metrics(metrics)
  
END PROGRAM cfd_main
```

### Pattern 2: Compute Residual
```fortran
! In time-stepping loop:
REAL(wp) :: residual

residual = 0.0_wp
DO k = 2, nz-1
  DO j = 2, ny-1
    DO i = 2, nx-1
      ! Compute residuals (time derivatives, flux divergences)
      drho_dt = -(dF_x/dx + dG_y/dy + dH_z/dz)
      residual = residual + ABS(drho_dt)
    END DO
  END DO
END DO

residual = residual / REAL(nx * ny * nz, wp)
PRINT *, "Iteration ", iter, ": Residual = ", residual
```

### Pattern 3: Apply Turbulence Model
```fortran
! In each RK stage (at each grid point):
IF (params%turb_model == "komoga-sst") THEN
  mu_t = komoga_sst_viscosity(rho(i,j,k), k(i,j,k), omega(i,j,k))
ELSE IF (params%turb_model == "des") THEN
  d_des = des_length_scale(d_sst, dx(i), dy(j), dz(k), C_DES)
  mu_t = rho(i,j,k) * k(i,j,k) / omega_des(i,j,k)
ELSE IF (params%turb_model == "rsm") THEN
  ! Use RSM stress directly (don't compute scalar mu_t)
  tau_turb(i,j,k,:,:) = [uu, vv, ww, uv, uw, vw]
END IF

! Compute viscous flux with total viscosity
mu_total = mu_laminar + mu_t
CALL compute_flux_viscous(..., mu_total, ...)
```

---

## 🚨 Common Mistakes to Avoid

### ❌ Mistake 1: Forgetting to Deallocate
```fortran
! WRONG:
TYPE(flow_variables_t) :: flow
CALL allocate_flow_variables(flow, 100, 50, 50)
! ... use flow ...
! No deallocate → memory leak!

! RIGHT:
CALL allocate_flow_variables(flow, 100, 50, 50)
! ... use flow ...
CALL deallocate_flow_variables(flow)
```

### ❌ Mistake 2: Not Converting Between Primitive/Conservative
```fortran
! WRONG:
flow%p = ...  ! Set pressure
flow%u = ...  ! Set velocity
! flow%rho, flow%rhou, flow%rhoE are stale!

! RIGHT:
flow%rho = ...
flow%u = ...
flow%p = ...
CALL primitive_to_conservative(flow)  ! Updates ρu, ρv, ρw, ρE
```

### ❌ Mistake 3: Boundary Issues with Finite Differences
```fortran
! WRONG: 4th-order stencil at i=2
df_dx = deriv_central_4th_x(f, i=2, j, k, dx)
! Need f(i-2), f(i-1), f(i), f(i+1), f(i+2)
! But i-2=0 doesn't exist!

! RIGHT: Use 4th-order only for i=3 to nx-2
DO i = 3, nx-2
  df_dx(i) = deriv_central_4th_x(f, i, j, k, dx)
END DO
! Use lower-order or BC at i=2 and i=nx-1
```

### ❌ Mistake 4: Array Index Out of Bounds
```fortran
! WRONG:
DO i = 1, nx
  df_dx = deriv_central_4th_x(f, i, j, k, dx)  ! i+2 might exceed nx!
END DO

! RIGHT:
DO i = 2, nx-1
  df_dx = deriv_central_2nd_x(f, i, j, k, dx)  ! Safe: uses i±1
END DO
! Or:
DO i = 3, nx-2
  df_dx = deriv_central_4th_x(f, i, j, k, dx)  ! Safe: uses i±2
END DO
```

---

## 📈 Performance Tips

### Tip 1: Use Pure Functions
```fortran
! Pure functions can be inlined & parallelized
REAL(wp) PURE FUNCTION speed_of_sound(T)
  ! No I/O, no global state modification
END FUNCTION

! In tight loops:
!$OMP PARALLEL DO
DO i = 1, n
  a(i) = speed_of_sound(T(i))  ! Can be fast!
END DO
!$OMP END PARALLEL DO
```

### Tip 2: Allocate Once, Reuse
```fortran
! SLOW: Allocate/deallocate every timestep
DO iter = 1, max_iter
  ALLOCATE(du_dx(...))
  du_dx = deriv_central_4th_x(u)
  DEALLOCATE(du_dx)
END DO

! FAST: Allocate once
REAL(wp), ALLOCATABLE :: du_dx(:,:,:)
ALLOCATE(du_dx(...))
DO iter = 1, max_iter
  du_dx(:,:,:) = 0.0_wp  ! Reset
  du_dx(:,:,:) = deriv_central_4th_x(u)
END DO
DEALLOCATE(du_dx)
```

### Tip 3: Use Contiguous Arrays
```fortran
! In Fortran, arrays are column-major (first index varies fastest)
! This is SLOW:
DO i = 1, nx    ! Jumping through memory
  DO j = 1, ny
    DO k = 1, nz
      x = f(i, j, k)
    END DO
  END DO
END DO

! This is FAST (accesses memory sequentially):
DO k = 1, nz
  DO j = 1, ny
    DO i = 1, nx
      x = f(i, j, k)
    END DO
  END DO
END DO
```

---

## 🔗 Module Dependency Tree

```
kinds_module (base)
    ↓
constants_module
types_module
    ↓
memory_module ← depends on (types)
io_module ← depends on (types)
primitives_module ← depends on (constants, types)
grid_module
metrics_module
finite_difference_module (pure math, no deps)
flux_module ← depends on (constants)
turbulence_komega_sst_module ← depends on (kinds, types)
turbulence_des_module ← depends on (kinds, types)
turbulence_rsm_module ← depends on (kinds, types, constants)
```

---

## 📋 Compilation Order

```bash
# Compile in this order (dependencies first):
gfortran -c kinds_module.f90
gfortran -c constants_module.f90
gfortran -c types_module.f90
gfortran -c memory_module.f90
gfortran -c io_module.f90
gfortran -c primitives_module.f90
gfortran -c grid_module.f90
gfortran -c metrics_module.f90
gfortran -c finite_difference_module.f90
gfortran -c flux_module.f90
gfortran -c turbulence_komega_sst_module.f90
gfortran -c turbulence_des_module.f90
gfortran -c turbulence_rsm_module.f90

# Then compile your main program (after Phase 2 complete):
# gfortran -c time_integration_module.f90
# gfortran -c boundary_module.f90
# gfortran -c shock_capturing_module.f90
# gfortran -c cfd_solver_main.f90

# Link all .o files:
# gfortran *.o -o cfd_solver
```

---

**This is your roadmap to productive CFD development!**  
For detailed physics & equations, see `docs/` folder.  
For implementation details, see module headers in `src/`.
