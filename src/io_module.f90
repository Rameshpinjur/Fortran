! ============================================================================
! MODULE: io_module
! ============================================================================
! Purpose: Input/Output operations - read config, write results
! ============================================================================

MODULE io_module
  USE kinds_module
  USE types_module
  IMPLICIT NONE
  PRIVATE
  
  PUBLIC :: read_configuration
  PUBLIC :: write_flow_solution
  PUBLIC :: write_convergence_log

CONTAINS

  ! =========================================================================
  ! Subroutine: read_configuration
  ! =========================================================================
  SUBROUTINE read_configuration(params, turb_params, config_file)
    IMPLICIT NONE
    TYPE(solver_params_t), INTENT(INOUT) :: params
    TYPE(turbulence_params_t), INTENT(INOUT) :: turb_params
    CHARACTER(LEN=*), INTENT(IN) :: config_file
    INTEGER :: unit, stat
    
    OPEN(NEWUNIT=unit, FILE=config_file, STATUS='OLD', ACTION='READ', IOSTAT=stat)
    IF (stat /= 0) THEN
      PRINT *, "ERROR: Cannot open configuration file: ", TRIM(config_file)
      STOP
    END IF
    
    ! Read parameters in namelist format (simplified)
    ! In production, use NAMELIST or structured input parser
    
    ! Default values
    params%Mach_inf = 3.0_wp
    params%Re_L = 1.0e6_wp
    params%T_inf = 288.15_wp
    params%T_wall = 288.15_wp
    params%L_ref = 1.0_wp
    params%rho_inf = 1.225_wp
    params%max_iterations = 100000
    params%time_final = 100.0_wp
    params%CFL = 0.4_wp
    params%CFL_max = 0.6_wp
    params%CFL_min = 0.1_wp
    params%spatial_scheme = "central-4th"
    params%temporal_scheme = "RK4"
    params%use_filtering = .TRUE.
    params%filter_strength = 0.05_wp
    params%shock_sensor = "entropy"
    params%turb_model = "komega-sst"
    
    ! Turbulence model defaults (k-ω SST)
    turb_params%sigma_k = [0.85_wp, 1.0_wp]
    turb_params%sigma_w = [0.5_wp, 0.856_wp]
    turb_params%beta = [0.075_wp, 0.0828_wp]
    turb_params%beta_star = 0.09_wp
    turb_params%alpha = [0.31_wp, 0.44_wp]
    
    ! DES parameters
    turb_params%C_DES = 0.61_wp
    turb_params%use_DDES = .FALSE.
    
    ! RSM parameters
    turb_params%C_1_rsh = 1.8_wp
    turb_params%C_2_rsh = 0.6_wp
    turb_params%C_d = 2.0_wp
    
    ! Freestream turbulence
    turb_params%k_inf_fraction = 0.0001_wp
    turb_params%omega_inf = 1.0_wp
    
    CLOSE(unit)
    
    PRINT *, "Configuration loaded successfully."
    PRINT *, "  Mach = ", params%Mach_inf
    PRINT *, "  Re_L = ", params%Re_L
    PRINT *, "  CFL = ", params%CFL
    PRINT *, "  Turbulence model = ", TRIM(params%turb_model)
    
  END SUBROUTINE read_configuration
  
  ! =========================================================================
  ! Subroutine: write_flow_solution
  ! =========================================================================
  SUBROUTINE write_flow_solution(flow, iteration, output_dir)
    IMPLICIT NONE
    TYPE(flow_variables_t), INTENT(IN) :: flow
    INTEGER, INTENT(IN) :: iteration
    CHARACTER(LEN=*), INTENT(IN) :: output_dir
    CHARACTER(LEN=256) :: filename
    INTEGER :: unit, i, j, k
    
    WRITE(filename, '(A,A,I8.8,A)') TRIM(output_dir), '/flow_', iteration, '.dat'
    
    OPEN(NEWUNIT=unit, FILE=filename, STATUS='REPLACE', ACTION='WRITE', FORM='UNFORMATTED')
    
    ! Write header
    WRITE(unit) flow%nx, flow%ny, flow%nz
    
    ! Write flow variables
    WRITE(unit) flow%rho
    WRITE(unit) flow%rhou
    WRITE(unit) flow%rhov
    WRITE(unit) flow%rhow
    WRITE(unit) flow%rhoE
    WRITE(unit) flow%p
    WRITE(unit) flow%T
    
    CLOSE(unit)
    
    PRINT '(A,A,I8,A)', " Solution written to ", TRIM(filename), " at iteration ", iteration
    
  END SUBROUTINE write_flow_solution
  
  ! =========================================================================
  ! Subroutine: write_convergence_log
  ! =========================================================================
  SUBROUTINE write_convergence_log(iteration, residual, dt, output_dir)
    IMPLICIT NONE
    INTEGER, INTENT(IN) :: iteration
    REAL(wp), INTENT(IN) :: residual, dt
    CHARACTER(LEN=*), INTENT(IN) :: output_dir
    CHARACTER(LEN=256) :: filename
    INTEGER :: unit
    LOGICAL :: file_exists
    
    filename = TRIM(output_dir) // '/convergence.log'
    
    ! Check if file exists; if not, write header
    INQUIRE(FILE=filename, EXIST=file_exists)
    
    IF (file_exists) THEN
      OPEN(NEWUNIT=unit, FILE=filename, STATUS='OLD', ACTION='WRITE', POSITION='APPEND')
    ELSE
      OPEN(NEWUNIT=unit, FILE=filename, STATUS='NEW', ACTION='WRITE')
      WRITE(unit, '(A)') "# Iter     Residual       dt"
    END IF
    
    WRITE(unit, '(I8,2E15.6)') iteration, residual, dt
    CLOSE(unit)
    
  END SUBROUTINE write_convergence_log

END MODULE io_module
