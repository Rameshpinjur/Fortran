! ============================================================================
! MODULE: flux_module
! ============================================================================
! Purpose: Compute inviscid and viscous fluxes
! ============================================================================

MODULE flux_module
  USE kinds_module
  USE constants_module
  USE types_module
  IMPLICIT NONE
  PRIVATE
  
  PUBLIC :: compute_flux_inviscid
  PUBLIC :: compute_flux_viscous

CONTAINS

  ! =========================================================================
  ! Subroutine: compute_flux_inviscid
  ! =========================================================================
  ! Compute inviscid (Euler) fluxes in x-direction at a point
  ! F_x = (rho*u, rho*u^2 + p, rho*u*v, rho*u*w, (rho*E + p)*u)
  ! =========================================================================
  SUBROUTINE compute_flux_inviscid(rho, u, v, w, p, F_x)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: rho, u, v, w, p
    REAL(wp), INTENT(OUT) :: F_x(5)
    
    F_x(1) = rho * u
    F_x(2) = rho * u * u + p
    F_x(3) = rho * u * v
    F_x(4) = rho * u * w
    F_x(5) = (rho * (0.5_wp*(u**2 + v**2 + w**2) + p/((gamma-1.0_wp)*rho)) + p) * u
    
  END SUBROUTINE compute_flux_inviscid
  
  ! =========================================================================
  ! Subroutine: compute_flux_viscous
  ! =========================================================================
  ! Compute viscous fluxes in x-direction
  ! Includes stress tensor and heat flux
  ! =========================================================================
  SUBROUTINE compute_flux_viscous(rho, u, v, w, T, mu, &
                                  du_dx, du_dy, du_dz, &
                                  dv_dx, dv_dy, dv_dz, &
                                  dw_dx, dw_dy, dw_dz, &
                                  dT_dx, dT_dy, dT_dz, &
                                  F_x_visc)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: rho, u, v, w, T, mu
    REAL(wp), INTENT(IN) :: du_dx, du_dy, du_dz
    REAL(wp), INTENT(IN) :: dv_dx, dv_dy, dv_dz
    REAL(wp), INTENT(IN) :: dw_dx, dw_dy, dw_dz
    REAL(wp), INTENT(IN) :: dT_dx, dT_dy, dT_dz
    REAL(wp), INTENT(OUT) :: F_x_visc(5)
    
    REAL(wp) :: divu, tau_xx, tau_xy, tau_xz
    REAL(wp) :: k, q_x
    
    ! Divergence of velocity
    divu = du_dx + dv_dy + dw_dz
    
    ! Stress tensor components (tau_ij = 2*mu*S_ij - 2/3*mu*div(u)*delta_ij)
    tau_xx = 2.0_wp*mu*du_dx - (2.0_wp/3.0_wp)*mu*divu
    tau_xy = mu*(du_dy + dv_dx)
    tau_xz = mu*(du_dz + dw_dx)
    
    ! Thermal conductivity from viscosity (Sutherland)
    k = mu * Cp / Pr
    
    ! Heat flux (Fourier's law)
    q_x = -k * dT_dx
    
    ! Viscous fluxes
    F_x_visc(1) = 0.0_wp
    F_x_visc(2) = tau_xx
    F_x_visc(3) = tau_xy
    F_x_visc(4) = tau_xz
    F_x_visc(5) = u*tau_xx + v*tau_xy + w*tau_xz + q_x
    
  END SUBROUTINE compute_flux_viscous

END MODULE flux_module
