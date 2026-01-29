#!/bin/bash

# ============================================================================
# Build script for Phase 2 CFD Solver
# ============================================================================

echo "=================================================="
echo "Building Phase 2 CFD Solver"
echo "=================================================="
echo ""

# Create build directory
mkdir -p build
cd build

# Compilation flags
FFLAGS="-O2 -fdefault-real-8 -std=f2008 -Wall"

echo "Compilation flags: $FFLAGS"
echo ""

# Compile Phase 1 infrastructure modules
echo "Compiling Phase 1 modules..."
gfortran $FFLAGS -c ../src/kinds_module.f90 || exit 1
gfortran $FFLAGS -c ../src/constants_module.f90 || exit 1
gfortran $FFLAGS -c ../src/types_module.f90 || exit 1
gfortran $FFLAGS -c ../src/memory_module.f90 || exit 1
gfortran $FFLAGS -c ../src/io_module.f90 || exit 1
gfortran $FFLAGS -c ../src/primitives_module.f90 || exit 1
gfortran $FFLAGS -c ../src/grid_module.f90 || exit 1
gfortran $FFLAGS -c ../src/metrics_module.f90 || exit 1
gfortran $FFLAGS -c ../src/finite_difference_module.f90 || exit 1
gfortran $FFLAGS -c ../src/flux_module.f90 || exit 1

# Compile turbulence model modules
echo "Compiling turbulence model modules..."
gfortran $FFLAGS -c ../src/turbulence_komega_sst_module.f90 || exit 1
gfortran $FFLAGS -c ../src/turbulence_des_module.f90 || exit 1
gfortran $FFLAGS -c ../src/turbulence_rsm_module.f90 || exit 1

# Compile Phase 2 modules
echo "Compiling Phase 2 modules..."
gfortran $FFLAGS -c ../src/time_integration_module.f90 || exit 1
gfortran $FFLAGS -c ../src/boundary_module.f90 || exit 1
gfortran $FFLAGS -c ../src/shock_capturing_module.f90 || exit 1
gfortran $FFLAGS -c ../src/residual_module.f90 || exit 1

# Link main program
echo "Linking solver..."
gfortran $FFLAGS -o cfd_solver *.o ../src/cfd_solver_main.f90 || exit 1

echo ""
echo "=================================================="
echo "Build successful!"
echo "Executable: ./build/cfd_solver"
echo "Config file: ./config.ini"
echo "Run: cd build && ./cfd_solver ../config.ini"
echo "=================================================="
