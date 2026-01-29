# 📚 Complete Index - In-House CFD Solver for SBLI Studies

## 📍 Start Here

**New to this project?** Read files in this order:

1. **[PHASE_1_COMPLETE.md](PHASE_1_COMPLETE.md)** (10 min read)
   - What was accomplished
   - What you can do now
   - Next steps

2. **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** (5 min scan)
   - Cheat sheet for all modules
   - Common patterns
   - Compilation order

3. **[docs/GOVERNING_EQUATIONS.md](docs/GOVERNING_EQUATIONS.md)** (1 hour read)
   - Physics foundations
   - Equations you're solving
   - Non-dimensionalization

4. **[docs/NUMERICAL_SCHEMES.md](docs/NUMERICAL_SCHEMES.md)** (1 hour read)
   - How you'll discretize the equations
   - Stability & accuracy
   - Why these choices

5. **[docs/TURBULENCE_MODELS.md](docs/TURBULENCE_MODELS.md)** (2 hour read)
   - k-ω SST model details
   - DES framework
   - RSM anisotropic model
   - When to use each

6. **[docs/IMPLEMENTATION_GUIDE.md](docs/IMPLEMENTATION_GUIDE.md)** (20 min read)
   - Module-by-module breakdown
   - Code quality notes
   - Phase 2 roadmap

---

## 🗂️ Project Structure

```
/workspaces/Fortran/
├── README.md                              # Project overview (update pending)
├── PHASE_1_COMPLETE.md                    # Phase 1 completion summary ⭐
├── QUICK_REFERENCE.md                     # Module cheat sheet ⭐
├── INDEX.md                               # This file ⭐
│
├── src/                                   # Fortran source (13 modules)
│   ├── kinds_module.f90                  # Precision (wp, ip kinds)
│   ├── constants_module.f90              # Physics constants & functions
│   ├── types_module.f90                  # Derived types (5 types)
│   ├── memory_module.f90                 # Memory management
│   ├── io_module.f90                     # Configuration I/O
│   ├── primitives_module.f90             # Conservative ↔ Primitive
│   ├── grid_module.f90                   # Grid generation
│   ├── metrics_module.f90                # Metric tensors
│   ├── finite_difference_module.f90      # FD schemes (2nd, 4th, Laplacian)
│   ├── flux_module.f90                   # Euler & viscous fluxes
│   ├── turbulence_komega_sst_module.f90 # k-ω SST model
│   ├── turbulence_des_module.f90         # DES framework
│   └── turbulence_rsm_module.f90         # RSM anisotropic model
│
├── docs/                                  # Comprehensive documentation
│   ├── GOVERNING_EQUATIONS.md            # 3D NS equations, theory
│   ├── NUMERICAL_SCHEMES.md              # Discretization & stability
│   ├── TURBULENCE_MODELS.md              # Model details & selection
│   └── IMPLEMENTATION_GUIDE.md           # Module breakdown & roadmap
│
├── tests/                                 # Test cases (empty, ready to populate)
├── examples/                              # Example configs (empty)
├── output/                                # Results directory (empty)
└── build/                                 # Compiled objects (to be created)
```

---

## 📖 Documentation Map

### Getting Started
- **PHASE_1_COMPLETE.md** - Mission accomplished summary
- **QUICK_REFERENCE.md** - Fast lookup for module usage

### Physics & Theory
- **docs/GOVERNING_EQUATIONS.md**
  - Section 1: Conservative formulation
  - Section 2: Inviscid fluxes
  - Section 3: Viscous fluxes
  - Section 4: Non-dimensional scaling
  - Section 5: Curvilinear coordinates
  - Section 6: Shock-consistent approach

- **docs/NUMERICAL_SCHEMES.md**
  - Section 1: High-order finite differences
  - Section 2: Shock capturing (filtering)
  - Section 3: RK4 time integration
  - Section 4: Stability analysis
  - Section 5: Accuracy vs cost

- **docs/TURBULENCE_MODELS.md**
  - Section 1: Modularity philosophy
  - Section 2: k-ω SST (RANS)
  - Section 3: DES (Hybrid RANS-LES)
  - Section 4: RSM (Anisotropic)
  - Section 5: Model selection
  - Section 6: Implementation roadmap

### Development
- **docs/IMPLEMENTATION_GUIDE.md**
  - Module descriptions
  - Code statistics
  - Learning path
  - Contribution guidelines
  - Phase 2 roadmap

---

## 🔬 Source Code Index

### Core Infrastructure (5 modules)
| File | LOC | Purpose |
|------|-----|---------|
| [kinds_module.f90](src/kinds_module.f90) | 35 | Precision definitions |
| [constants_module.f90](src/constants_module.f90) | 60 | Physical constants, Sutherland law |
| [types_module.f90](src/types_module.f90) | 120 | Derived data types |
| [memory_module.f90](src/memory_module.f90) | 140 | Dynamic memory management |
| [io_module.f90](src/io_module.f90) | 90 | Configuration I/O |

### Computational Infrastructure (3 modules)
| File | LOC | Purpose |
|------|-----|---------|
| [primitives_module.f90](src/primitives_module.f90) | 90 | Conservative ↔ Primitive conversion |
| [grid_module.f90](src/grid_module.f90) | 120 | Grid generation (uniform, stretched) |
| [metrics_module.f90](src/metrics_module.f90) | 55 | Metric tensors for coordinates |

### Numerical Methods (2 modules)
| File | LOC | Purpose |
|------|-----|---------|
| [finite_difference_module.f90](src/finite_difference_module.f90) | 110 | High-order FD schemes |
| [flux_module.f90](src/flux_module.f90) | 90 | Euler & viscous flux computation |

### Turbulence Modeling (3 modules)
| File | LOC | Purpose |
|------|-----|---------|
| [turbulence_komega_sst_module.f90](src/turbulence_komega_sst_module.f90) | 85 | k-ω SST RANS |
| [turbulence_des_module.f90](src/turbulence_des_module.f90) | 65 | DES hybrid RANS-LES |
| [turbulence_rsm_module.f90](src/turbulence_rsm_module.f90) | 85 | RSM anisotropic |

---

## 🎯 Key Concepts by Category

### Physics & Equations
- **Non-dimensional form:** Read Section 4 of [docs/GOVERNING_EQUATIONS.md](docs/GOVERNING_EQUATIONS.md)
- **Conservative variables:** Read Section 1 of [docs/GOVERNING_EQUATIONS.md](docs/GOVERNING_EQUATIONS.md)
- **Flux formulations:** Read Sections 2-3 of [docs/GOVERNING_EQUATIONS.md](docs/GOVERNING_EQUATIONS.md)
- **Shock-consistent approach:** Read Section 6 of [docs/GOVERNING_EQUATIONS.md](docs/GOVERNING_EQUATIONS.md)

### Numerical Methods
- **High-order FD:** Read Section 1 of [docs/NUMERICAL_SCHEMES.md](docs/NUMERICAL_SCHEMES.md)
- **Shock capturing:** Read Section 2 of [docs/NUMERICAL_SCHEMES.md](docs/NUMERICAL_SCHEMES.md)
- **Time integration:** Read Section 3 of [docs/NUMERICAL_SCHEMES.md](docs/NUMERICAL_SCHEMES.md)
- **Stability:** Read Section 4 of [docs/NUMERICAL_SCHEMES.md](docs/NUMERICAL_SCHEMES.md)

### Turbulence Models
- **RANS fundamentals:** Read Section 1 of [docs/TURBULENCE_MODELS.md](docs/TURBULENCE_MODELS.md)
- **k-ω SST details:** Read Section 2 of [docs/TURBULENCE_MODELS.md](docs/TURBULENCE_MODELS.md)
- **DES framework:** Read Section 3 of [docs/TURBULENCE_MODELS.md](docs/TURBULENCE_MODELS.md)
- **RSM anisotropy:** Read Section 4 of [docs/TURBULENCE_MODELS.md](docs/TURBULENCE_MODELS.md)
- **Model selection:** Read Section 5 of [docs/TURBULENCE_MODELS.md](docs/TURBULENCE_MODELS.md)

### Implementation
- **Module descriptions:** Read [docs/IMPLEMENTATION_GUIDE.md](docs/IMPLEMENTATION_GUIDE.md)
- **Usage patterns:** Read [QUICK_REFERENCE.md](QUICK_REFERENCE.md)
- **Compilation:** See [QUICK_REFERENCE.md](QUICK_REFERENCE.md) "Compilation Order"

---

## 🚀 Usage Workflows

### Workflow 1: Learning the Physics
1. Read [docs/GOVERNING_EQUATIONS.md](docs/GOVERNING_EQUATIONS.md) (focus on Sections 1-3)
2. Examine [src/flux_module.f90](src/flux_module.f90) to see equations implemented
3. Read [docs/NUMERICAL_SCHEMES.md](docs/NUMERICAL_SCHEMES.md) Section 1
4. Examine [src/finite_difference_module.f90](src/finite_difference_module.f90)

### Workflow 2: Understanding Turbulence Models
1. Read [docs/TURBULENCE_MODELS.md](docs/TURBULENCE_MODELS.md) (all sections)
2. Study [src/turbulence_komega_sst_module.f90](src/turbulence_komega_sst_module.f90)
3. Study [src/turbulence_des_module.f90](src/turbulence_des_module.f90)
4. Study [src/turbulence_rsm_module.f90](src/turbulence_rsm_module.f90)
5. Plan Phase 2: decide which model to implement first

### Workflow 3: Setting Up Your First Simulation
1. Read [QUICK_REFERENCE.md](QUICK_REFERENCE.md) "Pattern 1: Initialize Everything"
2. Copy template code
3. Compile modules (see [QUICK_REFERENCE.md](QUICK_REFERENCE.md) "Compilation Order")
4. Write simple initialization
5. Test with known values (flat plate, uniform flow)

### Workflow 4: Adding a New Turbulence Model
1. Read [docs/TURBULENCE_MODELS.md](docs/TURBULENCE_MODELS.md) for model equations
2. Copy [src/turbulence_komega_sst_module.f90](src/turbulence_komega_sst_module.f90) as template
3. Implement your model's initialization & source terms
4. Update main solver to call your module
5. Validate against known solutions

### Workflow 5: Extending to New Discretization
1. Read [docs/NUMERICAL_SCHEMES.md](docs/NUMERICAL_SCHEMES.md)
2. Add new FD functions to [src/finite_difference_module.f90](src/finite_difference_module.f90)
3. Test pure functions independently
4. Integrate into time-stepping loop

---

## 📊 Statistics

| Category | Count | Details |
|----------|-------|---------|
| **Source Files** | 13 | Fortran 2008 modules |
| **Source LOC** | ~1,210 | Compiled code |
| **Doc Files** | 7 | Markdown + this index |
| **Doc LOC** | ~6,000 | Comprehensive theory & guidance |
| **Doc:Code Ratio** | 5:1 | Education-focused! |
| **Pure Functions** | ~15 | Fast, parallelizable |
| **Subroutines** | ~35 | Main algorithms |
| **Derived Types** | 5 | Well-structured data |
| **Module Interdependencies** | ~15 | Clean architecture |

---

## ✅ Checklist: What to Do Now

- [ ] Read [PHASE_1_COMPLETE.md](PHASE_1_COMPLETE.md) (10 min)
- [ ] Scan [QUICK_REFERENCE.md](QUICK_REFERENCE.md) (5 min)
- [ ] Read [docs/GOVERNING_EQUATIONS.md](docs/GOVERNING_EQUATIONS.md) (1 hour)
- [ ] Read [docs/NUMERICAL_SCHEMES.md](docs/NUMERICAL_SCHEMES.md) (1 hour)
- [ ] Read [docs/TURBULENCE_MODELS.md](docs/TURBULENCE_MODELS.md) (2 hours)
- [ ] Compile all modules (5 min)
- [ ] Study [src/types_module.f90](src/types_module.f90) (30 min)
- [ ] Study [src/primitives_module.f90](src/primitives_module.f90) (20 min)
- [ ] Write first test program (initialization + conversion)
- [ ] Read [docs/IMPLEMENTATION_GUIDE.md](docs/IMPLEMENTATION_GUIDE.md) (20 min)

**Total learning time:** ~6-7 hours  
**Payoff:** Deep CFD/turbulence intuition + your own research foundation

---

## 🔗 Cross-References Quick Links

### By Topic

**Need to understand k-ω SST?**
- Theory: [docs/TURBULENCE_MODELS.md](docs/TURBULENCE_MODELS.md) Section 2
- Implementation: [src/turbulence_komega_sst_module.f90](src/turbulence_komega_sst_module.f90)
- Usage: [QUICK_REFERENCE.md](QUICK_REFERENCE.md) "k-ω SST (RANS)"

**Need to understand DES?**
- Theory: [docs/TURBULENCE_MODELS.md](docs/TURBULENCE_MODELS.md) Section 3
- Implementation: [src/turbulence_des_module.f90](src/turbulence_des_module.f90)
- Usage: [QUICK_REFERENCE.md](QUICK_REFERENCE.md) "DES (Hybrid RANS-LES)"

**Need to understand finite differences?**
- Theory: [docs/NUMERICAL_SCHEMES.md](docs/NUMERICAL_SCHEMES.md) Section 1
- Implementation: [src/finite_difference_module.f90](src/finite_difference_module.f90)
- Usage: [QUICK_REFERENCE.md](QUICK_REFERENCE.md) "Finite Differences (Derivatives)"

**Need to understand fluxes?**
- Theory: [docs/GOVERNING_EQUATIONS.md](docs/GOVERNING_EQUATIONS.md) Sections 2-3
- Implementation: [src/flux_module.f90](src/flux_module.f90)
- Usage: [QUICK_REFERENCE.md](QUICK_REFERENCE.md) "Flux Computation"

---

## 🎓 Learning Pathways

### For CFD Beginners
Start with physics fundamentals:
1. [docs/GOVERNING_EQUATIONS.md](docs/GOVERNING_EQUATIONS.md) Section 1-3 (equations)
2. [src/primitives_module.f90](src/primitives_module.f90) (see physics applied)
3. [docs/NUMERICAL_SCHEMES.md](docs/NUMERICAL_SCHEMES.md) Section 1 (how to discretize)
4. [src/finite_difference_module.f90](src/finite_difference_module.f90) (stencils)

### For Numerics Specialists
Focus on discretization & stability:
1. [docs/NUMERICAL_SCHEMES.md](docs/NUMERICAL_SCHEMES.md) (all sections)
2. [docs/GOVERNING_EQUATIONS.md](docs/GOVERNING_EQUATIONS.md) Section 5-6 (coordinates & shocks)
3. [src/finite_difference_module.f90](src/finite_difference_module.f90)
4. [src/flux_module.f90](src/flux_module.f90)

### For Turbulence Researchers
Deep-dive into model physics:
1. [docs/TURBULENCE_MODELS.md](docs/TURBULENCE_MODELS.md) (all sections)
2. Each turbulence module: [src/turbulence_*.f90](src/)
3. Plan Phase 2 implementation
4. Design validation studies

### For PhD Students
Comprehensive path (you need this all):
1. All of GOVERNING_EQUATIONS (physics foundation)
2. All of NUMERICAL_SCHEMES (how to solve)
3. All of TURBULENCE_MODELS (advanced topic)
4. All source files (implementation)
5. Plan Phase 2 → Phase 6 (research timeline)

---

## 📞 Troubleshooting

**Q: How do I compile the modules?**  
A: See [QUICK_REFERENCE.md](QUICK_REFERENCE.md) "Compilation Order"

**Q: What's the difference between k-ω SST and DES?**  
A: Read [docs/TURBULENCE_MODELS.md](docs/TURBULENCE_MODELS.md) Sections 2-3

**Q: How do I use the conservative↔primitive conversion?**  
A: See [QUICK_REFERENCE.md](QUICK_REFERENCE.md) "Convert Between Conservative & Primitive"

**Q: What goes in Phase 2?**  
A: See [PHASE_1_COMPLETE.md](PHASE_1_COMPLETE.md) "Next Phase (Phase 2)"

**Q: How do I add my own turbulence model?**  
A: See [docs/IMPLEMENTATION_GUIDE.md](docs/IMPLEMENTATION_GUIDE.md) "How to Extend"

**Q: What are the module dependencies?**  
A: See [QUICK_REFERENCE.md](QUICK_REFERENCE.md) "Module Dependency Tree"

---

## 🎯 Next Steps After Reading

**Week 1:** Understand the foundation
- Read all documentation
- Compile modules
- Study source code

**Week 2-3:** Phase 2 development
- Implement time_integration_module
- Implement boundary_module
- Implement shock_capturing_module

**Week 4:** First executable
- Write cfd_solver_main.f90
- Run inviscid Euler solver
- Validate on supersonic channel

**Week 5+:** Turbulence & research
- Complete k-ω SST implementation
- Validate on canonical cases
- Move toward SBLI research

---

**Created:** January 29, 2026  
**Status:** Phase 1 Complete ✅  
**Ready for:** Phase 2 & Beyond 🚀

For detailed information, refer to specific documentation files linked throughout this index.
