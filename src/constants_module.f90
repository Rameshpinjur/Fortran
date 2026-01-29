! ============================================================================
! MODULE: constants_module
! ============================================================================
! Purpose: Store physical and mathematical constants used throughout solver
! ============================================================================

MODULE constants_module
  USE kinds_module
  IMPLICIT NONE
  PRIVATE
  
  ! Public constants
  PUBLIC :: pi, euler, gravity
  PUBLIC :: gamma, R_gas, Pr, Cv, Cp
  PUBLIC :: Sutherland_const, Sutherland_T_ref, Sutherland_mu_ref
  
  ! Mathematical constants
  REAL(wp), PARAMETER :: pi = 3.14159265358979323846_wp
  REAL(wp), PARAMETER :: euler = 2.71828182845904523536_wp
  REAL(wp), PARAMETER :: gravity = 9.80665_wp
  
  ! Thermodynamic constants (air, SI units)
  REAL(wp), PARAMETER :: gamma = 1.4_wp                 ! Specific heat ratio
  REAL(wp), PARAMETER :: R_gas = 287.05_wp              ! Gas constant [J/(kg·K)]
  REAL(wp), PARAMETER :: Pr = 0.71_wp                   ! Prandtl number
  REAL(wp), PARAMETER :: Cv = R_gas / (gamma - 1.0_wp)  ! Specific heat at constant volume
  REAL(wp), PARAMETER :: Cp = gamma * Cv                ! Specific heat at constant pressure
  
  ! Sutherland's viscosity law coefficients (air)
  REAL(wp), PARAMETER :: Sutherland_const = 110.0_wp    ! S [K]
  REAL(wp), PARAMETER :: Sutherland_T_ref = 273.15_wp   ! Reference temperature [K]
  REAL(wp), PARAMETER :: Sutherland_mu_ref = 1.716e-5_wp ! Reference viscosity [Pa·s] at T_ref

CONTAINS

  ! Compute speed of sound from temperature (ideal gas)
  REAL(wp) PURE FUNCTION speed_of_sound(T)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: T
    speed_of_sound = SQRT(gamma * R_gas * T)
  END FUNCTION speed_of_sound
  
  ! Sutherland's law for dynamic viscosity
  REAL(wp) PURE FUNCTION sutherland_viscosity(T)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: T
    REAL(wp) :: numerator, denominator
    
    numerator = T ** 1.5_wp * (Sutherland_T_ref + Sutherland_const)
    denominator = Sutherland_T_ref ** 1.5_wp * (T + Sutherland_const)
    
    sutherland_viscosity = Sutherland_mu_ref * (numerator / denominator)
  END FUNCTION sutherland_viscosity
  
  ! Thermal conductivity from viscosity (Chapman-Enskog)
  REAL(wp) PURE FUNCTION thermal_conductivity(mu)
    IMPLICIT NONE
    REAL(wp), INTENT(IN) :: mu
    thermal_conductivity = mu * Cp / Pr
  END FUNCTION thermal_conductivity

END MODULE constants_module
