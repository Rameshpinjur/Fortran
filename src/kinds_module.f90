! ============================================================================
! MODULE: kinds_module
! ============================================================================
! Purpose: Define precision kinds for floating-point and integer types
! Usage: USE kinds_module
! ============================================================================

MODULE kinds_module
  IMPLICIT NONE
  PRIVATE
  
  ! Public precision kinds
  PUBLIC :: wp, ip, lp
  
  ! Single and double precision
  INTEGER, PARAMETER :: sp = SELECTED_REAL_KIND(6, 37)    ! Single precision
  INTEGER, PARAMETER :: dp = SELECTED_REAL_KIND(15, 307)  ! Double precision
  
  ! Working precision (set to dp for production CFD)
  INTEGER, PARAMETER :: wp = dp
  
  ! Integer kinds
  INTEGER, PARAMETER :: ip = KIND(1)        ! Default integer (usually 32-bit)
  INTEGER, PARAMETER :: lp = SELECTED_INT_KIND(18)  ! Long integer for large arrays
  
  ! Real precision info
  REAL(wp), PARAMETER :: eps_machine = EPSILON(1.0_wp)
  REAL(wp), PARAMETER :: huge_val = HUGE(1.0_wp)
  REAL(wp), PARAMETER :: tiny_val = TINY(1.0_wp)

END MODULE kinds_module
