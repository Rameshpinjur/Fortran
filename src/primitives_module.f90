! ============================================================================
! MODULE: primitives_module
! ============================================================================
! Purpose: Conversion between conservative and primitive variables
! ============================================================================

MODULE primitives_module
  USE kinds_module
  USE constants_module
  IMPLICIT NONE
  PRIVATE
  
  PUBLIC :: conservative_to_primitive
  PUBLIC :: primitive_to_conservative
  PUBLIC :: compute_sound_speed

CONTAINS

  ! =========================================================================
  ! Subroutine: conservative_to_primitive
  ! =========================================================================
  ! Convert conservative variables Q = (rho, rhou, rhov, rhow, rhoE) 
  ! to primitive variables (rho, u, v, w, p, T, a)
  ! =========================================================================
  SUBROUTINE conservative_to_primitive(flow)
    IMPLICIT NONE
    TYPE(flow_variables_t), INTENT(INOUT) :: flow
    INTEGER :: i, j, k
    REAL(wp) :: kinetic_energy, internal_energy
    
    DO k = 1, flow%nz
      DO j = 1, flow%ny
        DO i = 1, flow%nx
          
          ! Velocity components
          flow%u(i,j,k) = flow%rhou(i,j,k) / flow%rho(i,j,k)
          flow%v(i,j,k) = flow%rhov(i,j,k) / flow%rho(i,j,k)
          flow%w(i,j,k) = flow%rhow(i,j,k) / flow%rho(i,j,k)
          
          ! Kinetic energy
          kinetic_energy = 0.5_wp * (flow%u(i,j,k)**2 + flow%v(i,j,k)**2 + flow%w(i,j,k)**2)
          
          ! Internal energy (total energy minus kinetic)
          internal_energy = flow%rhoE(i,j,k) / flow%rho(i,j,k) - kinetic_energy
          
          ! Pressure (ideal gas law)
          flow%p(i,j,k) = (gamma - 1.0_wp) * flow%rho(i,j,k) * internal_energy
          
          ! Temperature
          flow%T(i,j,k) = flow%p(i,j,k) / (flow%rho(i,j,k) * R_gas)
          
          ! Speed of sound
          flow%a(i,j,k) = SQRT(gamma * R_gas * flow%T(i,j,k))
          
        END DO
      END DO
    END DO
    
  END SUBROUTINE conservative_to_primitive
  
  ! =========================================================================
  ! Subroutine: primitive_to_conservative
  ! =========================================================================
  ! Convert primitive variables (rho, u, v, w, p) to conservative Q
  ! =========================================================================
  SUBROUTINE primitive_to_conservative(flow)
    IMPLICIT NONE
    TYPE(flow_variables_t), INTENT(INOUT) :: flow
    INTEGER :: i, j, k
    REAL(wp) :: kinetic_energy, internal_energy
    
    DO k = 1, flow%nz
      DO j = 1, flow%ny
        DO i = 1, flow%nx
          
          ! Momentum
          flow%rhou(i,j,k) = flow%rho(i,j,k) * flow%u(i,j,k)
          flow%rhov(i,j,k) = flow%rho(i,j,k) * flow%v(i,j,k)
          flow%rhow(i,j,k) = flow%rho(i,j,k) * flow%w(i,j,k)
          
          ! Kinetic energy
          kinetic_energy = 0.5_wp * (flow%u(i,j,k)**2 + flow%v(i,j,k)**2 + flow%w(i,j,k)**2)
          
          ! Internal energy
          internal_energy = flow%p(i,j,k) / ((gamma - 1.0_wp) * flow%rho(i,j,k))
          
          ! Total energy per unit mass
          flow%rhoE(i,j,k) = flow%rho(i,j,k) * (internal_energy + kinetic_energy)
          
        END DO
      END DO
    END DO
    
    ! Recompute primitives to ensure consistency
    CALL conservative_to_primitive(flow)
    
  END SUBROUTINE primitive_to_conservative
  
  ! =========================================================================
  ! Function: compute_sound_speed
  ! =========================================================================
  ! Compute sound speed from temperature
  ! =========================================================================
  REAL(wp) PURE FUNCTION compute_sound_speed(T)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: T
    compute_sound_speed = SQRT(gamma * R_gas * T)
  END FUNCTION compute_sound_speed

END MODULE primitives_module
