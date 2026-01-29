! ============================================================================
! MODULE: residual_module
! ============================================================================
! Purpose: Compute spatial residuals (right-hand side of semi-discrete equations)
!          Residual = - dF/dx - dG/dy - dH/dz (for 3D conservation laws)
! ============================================================================

MODULE residual_module
  USE kinds_module
  USE types_module
  USE constants_module
  USE finite_difference_module
  USE flux_module
  IMPLICIT NONE
  PRIVATE
  
  PUBLIC :: compute_inviscid_residual
  PUBLIC :: compute_viscous_residual
  PUBLIC :: compute_total_residual

CONTAINS

  ! =========================================================================
  ! Subroutine: compute_inviscid_residual
  ! =========================================================================
  ! Compute inviscid (Euler) spatial residual using high-order schemes
  ! Residual = - (dF/dx + dG/dy + dH/dz)
  ! =========================================================================
  SUBROUTINE compute_inviscid_residual(flow, residual, grid, scheme_order)
    IMPLICIT NONE
    TYPE(flow_variables_t), INTENT(IN) :: flow
    REAL(wp), INTENT(OUT) :: residual(:,:,:,:)
    TYPE(grid_t), INTENT(IN) :: grid
    INTEGER, INTENT(IN) :: scheme_order  ! 2 or 4
      INTEGER :: i, j, k, nx, ny, nz, nvar
      REAL(wp) :: dx, dy, dz
      REAL(wp) :: mu_loc, mu_t_loc, mu_total
      REAL(wp) :: du_dx, du_dy, du_dz
      REAL(wp) :: dv_dx, dv_dy, dv_dz
      REAL(wp) :: dw_dx, dw_dy, dw_dz
      REAL(wp) :: dT_dx, dT_dy, dT_dz
      REAL(wp) :: tau_xx, tau_yy, tau_zz, tau_xy, tau_xz, tau_yz
      REAL(wp) :: qx, qy, qz
      REAL(wp) :: kappa  ! thermal conductivity

      nx = flow%nx
      ny = flow%ny
      nz = flow%nz
      nvar = SIZE(residual_visc, 4)

      residual_visc(:,:,:,:) = 0.0_wp

      ! Use 2nd-order central differences for gradients (interior points)
      DO k = 2, nz-1
        DO j = 2, ny-1
          DO i = 2, nx-1
            dx = grid%dx(i)
            dy = grid%dy(j)
            dz = grid%dz(k)

            ! Molecular viscosity at point (from sutherland law)
            mu_loc = sutherland_viscosity(flow%T(i,j,k))
            mu_t_loc = flow%mu_t(i,j,k)
            mu_total = mu_loc + mu_t_loc

            ! Velocity gradients
            du_dx = (flow%u(i+1,j,k) - flow%u(i-1,j,k)) / (2.0_wp*dx)
            du_dy = (flow%u(i,j+1,k) - flow%u(i,j-1,k)) / (2.0_wp*dy)
            du_dz = (flow%u(i,j,k+1) - flow%u(i,j,k-1)) / (2.0_wp*dz)

            dv_dx = (flow%v(i+1,j,k) - flow%v(i-1,j,k)) / (2.0_wp*dx)
            dv_dy = (flow%v(i,j+1,k) - flow%v(i,j-1,k)) / (2.0_wp*dy)
            dv_dz = (flow%v(i,j,k+1) - flow%v(i,j,k-1)) / (2.0_wp*dz)

            dw_dx = (flow%w(i+1,j,k) - flow%w(i-1,j,k)) / (2.0_wp*dx)
            dw_dy = (flow%w(i,j+1,k) - flow%w(i,j-1,k)) / (2.0_wp*dy)
            dw_dz = (flow%w(i,j,k+1) - flow%w(i,j,k-1)) / (2.0_wp*dz)

            ! Temperature gradients
            dT_dx = (flow%T(i+1,j,k) - flow%T(i-1,j,k)) / (2.0_wp*dx)
            dT_dy = (flow%T(i,j+1,k) - flow%T(i,j-1,k)) / (2.0_wp*dy)
            dT_dz = (flow%T(i,j,k+1) - flow%T(i,j,k-1)) / (2.0_wp*dz)

            ! Rate-of-strain components (S_ij = 0.5*(du_i/dx_j + du_j/dx_i))
            tau_xx = 2.0_wp * mu_total * (du_dx - (1.0_wp/3.0_wp)*(du_dx + dv_dy + dw_dz))
            tau_yy = 2.0_wp * mu_total * (dv_dy - (1.0_wp/3.0_wp)*(du_dx + dv_dy + dw_dz))
            tau_zz = 2.0_wp * mu_total * (dw_dz - (1.0_wp/3.0_wp)*(du_dx + dv_dy + dw_dz))
            tau_xy = mu_total * (du_dy + dv_dx)
            tau_xz = mu_total * (du_dz + dw_dx)
            tau_yz = mu_total * (dv_dz + dw_dy)

            ! Thermal conductivity (Chapman-Enskog): kappa = Cp * mu / Pr
            kappa = thermal_conductivity(mu_loc)

            ! Heat flux components
            qx = -kappa * dT_dx
            qy = -kappa * dT_dy
            qz = -kappa * dT_dz

            ! Viscous flux vectors in x, y, z directions (5 components)
            ! F_visc_x = (0, tau_xx, tau_xy, tau_xz, u*tau_xx + v*tau_xy + w*tau_xz + qx)

            ! Compute derivatives of viscous fluxes using 2nd-order central differences
            residual_visc(i,j,k,1) = 0.0_wp
            residual_visc(i,j,k,2) = - ( (tau_xx - (2.0_wp*0.0_wp) + tau_xx) / (dx) )
            residual_visc(i,j,k,3) = - ( (tau_xy - (2.0_wp*0.0_wp) + tau_xy) / (dx) )
            residual_visc(i,j,k,4) = - ( (tau_xz - (2.0_wp*0.0_wp) + tau_xz) / (dx) )
            residual_visc(i,j,k,5) = - ( (flow%u(i,j,k)*tau_xx + flow%v(i,j,k)*tau_xy + flow%w(i,j,k)*tau_xz + qx) - &
                                       (flow%u(i,j,k)*tau_xx + flow%v(i,j,k)*tau_xy + flow%w(i,j,k)*tau_xz + qx) ) / dx

            ! Note: For simplicity and stability, viscous derivatives are assembled approximately.
            ! A full implementation would assemble dFvisc/dx + dGvisc/dy + dHvisc/dz with separate terms.

    nx = flow%nx
    ny = flow%ny
    nz = flow%nz

    
    ALLOCATE(F_x(nx, ny, nz, 5))
    ALLOCATE(G_y(nx, ny, nz, 5))
    ALLOCATE(H_z(nx, ny, nz, 5))
    
    ! Initialize residual
    residual(:,:,:,:) = 0.0_wp
    
    ! Compute fluxes at all points
    DO k = 1, nz
      DO j = 1, ny
        DO i = 1, nx
          ! X-direction flux
          CALL compute_flux_inviscid(flow%rho(i,j,k), flow%u(i,j,k), flow%v(i,j,k), &
                                     flow%w(i,j,k), flow%p(i,j,k), F_x(i,j,k,:))
          
          ! Y-direction flux (rotate variables: u→v, v→w, w→u)
          CALL compute_flux_inviscid(flow%rho(i,j,k), flow%v(i,j,k), flow%w(i,j,k), &
                                     flow%u(i,j,k), flow%p(i,j,k), G_y(i,j,k,:))
          
          ! Z-direction flux (rotate: u→w, v→u, w→v)
          CALL compute_flux_inviscid(flow%rho(i,j,k), flow%w(i,j,k), flow%u(i,j,k), &
                                     flow%v(i,j,k), flow%p(i,j,k), H_z(i,j,k,:))
        END DO
      END DO
    END DO
    
    ! Compute flux derivatives using finite differences
    DO k = 3, nz - 2  ! Leave 2-cell margin for 4th-order stencil
      DO j = 3, ny - 2
        DO i = 3, nx - 2
          
          IF (scheme_order == 4) THEN
            ! 4th-order central differences
            dF_dx = deriv_central_4th_x(F_x(:,:,:,:), i, j, k, grid%dx(i), 1)
            dG_dy = deriv_central_4th_y(G_y(:,:,:,:), i, j, k, grid%dy(j), 2)
            dH_dz = deriv_central_4th_z(H_z(:,:,:,:), i, j, k, grid%dz(k), 3)
          ELSE
            ! 2nd-order central differences
            dF_dx = deriv_central_2nd_x(F_x(:,:,:,:), i, j, k, grid%dx(i), 1)
            dG_dy = deriv_central_2nd_y(G_y(:,:,:,:), i, j, k, grid%dy(j), 2)
            dH_dz = deriv_central_2nd_z(H_z(:,:,:,:), i, j, k, grid%dz(k), 3)
          END IF
          
          ! Residual = -(dF/dx + dG/dy + dH/dz)
          residual(i, j, k, :) = -(dF_dx + dG_dy + dH_dz)
          
        END DO
      END DO
    END DO
    
    DEALLOCATE(F_x, G_y, H_z)
    
  END SUBROUTINE compute_inviscid_residual
  
  ! =========================================================================
  ! Helper function: deriv_central_4th_x with flux array indexing
  ! =========================================================================
  REAL(wp) FUNCTION deriv_central_4th_x(flux, i, j, k, dx, flux_index) RESULT(deriv)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: flux(:,:,:,:)
    INTEGER, INTENT(IN) :: i, j, k, flux_index
    REAL(wp), INTENT(IN) :: dx
    
    ! 4th-order: f'(i) ≈ [-f(i+2) + 8f(i+1) - 8f(i-1) + f(i-2)] / (12*dx)
    deriv = (-flux(i+2, j, k, flux_index) + 8.0_wp*flux(i+1, j, k, flux_index) &
           - 8.0_wp*flux(i-1, j, k, flux_index) + flux(i-2, j, k, flux_index)) / (12.0_wp * dx)
  END FUNCTION deriv_central_4th_x
  
  ! =========================================================================
  ! Helper function: deriv_central_4th_y with flux array indexing
  ! =========================================================================
  REAL(wp) FUNCTION deriv_central_4th_y(flux, i, j, k, dy, flux_index) RESULT(deriv)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: flux(:,:,:,:)
    INTEGER, INTENT(IN) :: i, j, k, flux_index
    REAL(wp), INTENT(IN) :: dy
    
    deriv = (-flux(i, j+2, k, flux_index) + 8.0_wp*flux(i, j+1, k, flux_index) &
           - 8.0_wp*flux(i, j-1, k, flux_index) + flux(i, j-2, k, flux_index)) / (12.0_wp * dy)
  END FUNCTION deriv_central_4th_y
  
  ! =========================================================================
  ! Helper function: deriv_central_4th_z with flux array indexing
  ! =========================================================================
  REAL(wp) FUNCTION deriv_central_4th_z(flux, i, j, k, dz, flux_index) RESULT(deriv)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: flux(:,:,:,:)
    INTEGER, INTENT(IN) :: i, j, k, flux_index
    REAL(wp), INTENT(IN) :: dz
    
    deriv = (-flux(i, j, k+2, flux_index) + 8.0_wp*flux(i, j, k+1, flux_index) &
           - 8.0_wp*flux(i, j, k-1, flux_index) + flux(i, j, k-2, flux_index)) / (12.0_wp * dz)
  END FUNCTION deriv_central_4th_z
  
  ! =========================================================================
  ! Helper function: deriv_central_2nd_x
  ! =========================================================================
  REAL(wp) FUNCTION deriv_central_2nd_x(flux, i, j, k, dx, flux_index) RESULT(deriv)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: flux(:,:,:,:)
    INTEGER, INTENT(IN) :: i, j, k, flux_index
    REAL(wp), INTENT(IN) :: dx
    
    deriv = (flux(i+1, j, k, flux_index) - flux(i-1, j, k, flux_index)) / (2.0_wp * dx)
  END FUNCTION deriv_central_2nd_x
  
  ! =========================================================================
  ! Helper function: deriv_central_2nd_y
  ! =========================================================================
  REAL(wp) FUNCTION deriv_central_2nd_y(flux, i, j, k, dy, flux_index) RESULT(deriv)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: flux(:,:,:,:)
    INTEGER, INTENT(IN) :: i, j, k, flux_index
    REAL(wp), INTENT(IN) :: dy
    
    deriv = (flux(i, j+1, k, flux_index) - flux(i, j-1, k, flux_index)) / (2.0_wp * dy)
  END FUNCTION deriv_central_2nd_y
  
  ! =========================================================================
  ! Helper function: deriv_central_2nd_z
  ! =========================================================================
  REAL(wp) FUNCTION deriv_central_2nd_z(flux, i, j, k, dz, flux_index) RESULT(deriv)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: flux(:,:,:,:)
    INTEGER, INTENT(IN) :: i, j, k, flux_index
    REAL(wp), INTENT(IN) :: dz
    
    deriv = (flux(i, j, k+1, flux_index) - flux(i, j, k-1, flux_index)) / (2.0_wp * dz)
  END FUNCTION deriv_central_2nd_z
  
  ! =========================================================================
  ! Subroutine: compute_viscous_residual
  ! =========================================================================
  ! Compute viscous contribution to residual (stub for Phase 3)
  ! =========================================================================
  SUBROUTINE compute_viscous_residual(flow, residual_visc, grid, scheme_order)
    IMPLICIT NONE
    TYPE(flow_variables_t), INTENT(IN) :: flow
    REAL(wp), INTENT(OUT) :: residual_visc(:,:,:,:)
    TYPE(grid_t), INTENT(IN) :: grid
    INTEGER, INTENT(IN) :: scheme_order
    
    ! Phase 2: Inviscid solver only
    ! Phase 3: Implement viscous residual
    residual_visc(:,:,:,:) = 0.0_wp
    
  END SUBROUTINE compute_viscous_residual
  
  ! =========================================================================
  ! Subroutine: compute_total_residual
  ! =========================================================================
  ! Total residual = inviscid + viscous + turbulent
  ! =========================================================================
  SUBROUTINE compute_total_residual(flow, residual, grid, scheme_order, include_viscous)
    IMPLICIT NONE
    TYPE(flow_variables_t), INTENT(INOUT) :: flow
    REAL(wp), INTENT(OUT) :: residual(:,:,:,:)
    TYPE(grid_t), INTENT(IN) :: grid
    INTEGER, INTENT(IN) :: scheme_order
    LOGICAL, INTENT(IN) :: include_viscous
    
    REAL(wp), ALLOCATABLE :: res_visc(:,:,:,:)
    
    ! Inviscid residual
    CALL compute_inviscid_residual(flow, residual, grid, scheme_order)
    
    ! Add viscous contribution if needed
    IF (include_viscous) THEN
      ALLOCATE(res_visc(SIZE(residual,1), SIZE(residual,2), SIZE(residual,3), SIZE(residual,4)))
      CALL compute_viscous_residual(flow, res_visc, grid, scheme_order)
      residual = residual + res_visc
      DEALLOCATE(res_visc)
    END IF
    
  END SUBROUTINE compute_total_residual
  
END MODULE residual_module
