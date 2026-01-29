# Turbulence Modeling Architecture

## 1. Design Philosophy: Modularity & Switchability

The solver treats turbulence models as **interchangeable modules**:

```
SOLVER CORE
    ↓
SELECT_TURBULENCE_MODEL
    ├─ CALL TURB_KOMEGA_SST     ← k-ω SST (RANS baseline)
    ├─ CALL TURB_DES             ← DES (Hybrid RANS-LES)
    ├─ CALL TURB_RSM             ← RSM (Anisotropy)
    └─ (Future) DNS/LES/DDES
    ↓
COMPUTE_TURBULENT_VISCOSITY (or RSM stress)
    ↓
UPDATE_FLUXES
    ↓
TIME_INTEGRATION
```

**Rationale:**
- Allows quick comparison of models on same problem
- Facilitates model development and debugging
- Enables progressive validation strategy
- Supports parametric studies

---

## 2. k-ω SST (Shear Stress Transport) RANS Model

### 2.1 Physical Basis

The k-ω SST model is a **two-equation eddy-viscosity model** designed to predict:
- Wall-bounded shear flows (accurate near walls)
- Free-shear regions (via blending)
- Moderate adverse pressure gradients

**Key insight:** Combines k-ε (outer region, grid-independent) with k-ω (inner region, wall-consistent) via blending function.

### 2.2 Transport Equations

**Turbulent kinetic energy (k):**
$$\frac{\partial (\rho k)}{\partial t} + \frac{\partial (\rho u_i k)}{\partial x_i} = P_k - \beta^* \rho \omega k + \frac{\partial}{\partial x_i}\left[(\mu + \sigma_k \mu_t)\frac{\partial k}{\partial x_i}\right]$$

**Specific dissipation rate (ω):**
$$\frac{\partial (\rho \omega)}{\partial t} + \frac{\partial (\rho u_i \omega)}{\partial x_i} = \alpha \frac{\omega}{k} P_k - \beta \rho \omega^2 + \frac{\partial}{\partial x_i}\left[(\mu + \sigma_\omega \mu_t)\frac{\partial \omega}{\partial x_i}\right] + 2(1-F_1)\sigma_{\omega,2} \rho \frac{1}{\omega}\frac{\partial k}{\partial x_i}\frac{\partial \omega}{\partial x_i}$$

where:
- $P_k = \mu_t S_{ij}S_{ij}$ = production of kinetic energy
- $S_{ij}$ = strain rate tensor
- $\beta^*, \alpha, \beta$ = model constants
- $F_1$ = blending function (near-wall: 1, outer region: 0)

### 2.3 Turbulent Viscosity & Blending

**Eddy viscosity:**
$$\mu_t = \frac{\rho k}{\omega_t}$$

where the effective dissipation rate is:
$$\omega_t = \max(\omega, \Omega \sqrt{F_2})$$

**Blending function (two-part):**

$$F_1 = \tanh(\arg_1^4), \quad \arg_1 = \min\left(\max\left(\frac{\sqrt{k}}{\beta^* \omega y}, \frac{500 \nu}{y^2 \omega}\right), \frac{4 \sigma_{\omega,2} k}{C_{D,k\omega} y^2}\right)$$

$$F_2 = \tanh(\arg_2^2), \quad \arg_2 = \max\left(\frac{2\sqrt{k}}{\beta^* \omega y}, \frac{500 \nu}{y^2 \omega}\right)$$

where:
- $y$ = wall-normal distance
- $C_{D,k\omega}$ = cross-diffusion term coefficient
- $\Omega = \sqrt{2\omega_{ij}\omega_{ij}}$ = vorticity magnitude

### 2.4 Model Constants (Menter 2003)

**Region 1 (near-wall, $F_1 \to 1$):**
- $\sigma_k^{(1)} = 0.85, \sigma_\omega^{(1)} = 0.5$
- $\beta^{(1)} = 0.075, \beta^* = 0.09$
- $\alpha^{(1)} = 0.31$

**Region 2 (outer, $F_1 \to 0$):**
- $\sigma_k^{(2)} = 1.0, \sigma_\omega^{(2)} = 0.856$
- $\beta^{(2)} = 0.0828, \alpha^{(2)} = 0.44$

**Blended coefficients:**
$$\phi = F_1 \phi^{(1)} + (1-F_1)\phi^{(2)}$$

### 2.5 Boundary Conditions

**At no-slip wall (adiabatic):**
- $k = 0$
- $\omega = 6\nu / (0.075 y_1^2)$ where $y_1$ = first cell center height
- Alternative: $\omega = 60\nu / y_1^2$ (more conservative)

**At symmetry:**
- $\partial k / \partial n = 0$
- $\partial \omega / \partial n = 0$

**At freestream:**
- $k = k_\infty = 0.0001 |U_\infty|^2$ (typical)
- $\omega = \omega_\infty = U_\infty / L_{turb}$ where $L_{turb}$ = turbulence length scale

### 2.6 Why SST for SBLI Baseline?

| Aspect | Advantage |
|--------|-----------|
| Wall treatment | Integrated wall functions, avoids damping functions |
| Separation | Predicts mild separation reasonably well |
| Shock interaction | Less oscillatory than k-ε near gradients |
| Cost | Relatively low (2 equations) |
| Limitations | Isotropic viscosity, underestimates anisotropy in corners |

---

## 3. DES (Detached Eddy Simulation) - Hybrid RANS-LES

### 3.1 Concept: Automatic Grid-Based Switching

**Motivation:** RANS is cheap but inaccurate for 3D separation; LES is accurate but expensive everywhere.

**Solution:** Use RANS near walls (where mesh is coarse) and LES away from walls (where mesh is fine).

### 3.2 DES Formulation Based on k-ω SST

**Modified dissipation scale:**
$$\tilde{\omega} = \omega + (1 - F_1) \frac{1}{\sigma_d} \frac{1}{d^2} \frac{\partial k}{\partial x_i}\frac{\partial k}{\partial x_i}$$

where $d$ is the **DES length scale:**
$$d = \min(d_{SST}, C_{DES} \Delta)$$

with:
- $d_{SST} = \sqrt{k} / (\beta^* \omega)$ = SST length scale (RANS)
- $\Delta = \max(\Delta x, \Delta y, \Delta z)$ = grid filter width
- $C_{DES} = 0.61$ = DES constant

**Behavior:**
- **Near walls** ($y < C_{DES}\Delta$): $d \approx d_{SST}$ → RANS mode
- **Away from walls** ($y > C_{DES}\Delta$): $d \approx C_{DES}\Delta$ → LES mode (enhanced dissipation destruction)

### 3.3 LES vs RANS in DES

In LES region, the lengthscale limiter forces resolution-dependent behavior:

$$\mu_t^{DES} = \rho k / \tilde{\omega} = \rho k / \left[\omega + (1-F_1)\frac{1}{\sigma_d d^2}\nabla^2 k\right]$$

Fine grid ($\Delta x \to 0$) → $\mu_t \to 0$ → Nearly Euler solver → resolves turbulent eddies

Coarse grid ($\Delta x$ large) → $\mu_t$ moderate → RANS behavior

### 3.4 DES Advantages for SBLI

| Aspect | Why Important |
|--------|---------------|
| Free-shear separation | LES-like resolution captures vortex dynamics |
| Corner recirculation | Grid-stretched near walls, fine away → natural hybrid |
| Shock-turbulence | LES in shock-interaction zone, RANS in BL |
| Cost | ~1-2× RANS cost vs 100× LES |

### 3.5 DES Limitations & Remedies

**Problem 1:** Grid-induced separation (GIS)
- DES switches to RANS prematurely in coarse grids
- Remedy: DDES variant (Spalart 2006) with $F_d$ blending

**Problem 2:** Modeled stress depletion
- Insufficient resolved/modeled stress in transition region
- Remedy: Ensure smooth $F_1$ transition, adequate grid

**Implementation:** For this solver, use standard DES initially; upgrade to DDES if needed.

---

## 4. RSM (Reynolds Stress Model) - Anisotropy

### 4.1 Why RSM for Corner Flows?

**k-ω SST weakness:** Isotropic eddy viscosity
$$\tau_{ij} = 2\mu_t S_{ij}$$

assumes turbulent stress proportional to mean strain. **Fails in:**
- Corner flows (stress misaligned with strain)
- Secondary flows (3D separation)
- Separation bubbles (reverse flow)

**RSM strength:** Solves for individual stress components
$$\overline{u_i' u_j'} \text{ (6 independent components)}$$

Captures turbulence anisotropy → physics-based closure → better corner dynamics

### 4.2 RSM Transport Equations

For each component $\overline{u_i'u_j'} = \langle u_i'u_j'\rangle$:

$$\frac{\partial \overline{u_i'u_j'}}{\partial t} + U_k\frac{\partial \overline{u_i'u_j'}}{\partial x_k} = -\overline{u_i'u_k'}\frac{\partial U_j}{\partial x_k} - \overline{u_j'u_k'}\frac{\partial U_i}{\partial x_k} - C_1 \epsilon \frac{\overline{u_i'u_j'}}{k} + C_2 \frac{\epsilon}{k}[\overline{u_i'u_k'}\frac{\partial U_j}{\partial x_k} + \overline{u_j'u_k'}\frac{\partial U_i}{\partial x_k}]$$
$$+ \pi_{ij}^{(pressure)} + D_{ij}^{(diffusion)} - \epsilon_{ij}^{(dissipation)}$$

**Components:**

1. **Production:** Shear generation
   $$P_{ij} = -\overline{u_i'u_k'}\frac{\partial U_j}{\partial x_k} - \overline{u_j'u_k'}\frac{\partial U_i}{\partial x_k}$$

2. **Pressure-strain correlation:** Redistribution
   $$\pi_{ij} = -C_1 \epsilon \frac{\overline{u_i'u_j'}}{k} + C_2 \frac{\epsilon}{k}[\overline{u_i'u_k'}\frac{\partial U_j}{\partial x_k} + \overline{u_j'u_k'}\frac{\partial U_i}{\partial x_k}]$$
   
   (Rotta-based model; higher-order alternatives exist)

3. **Turbulent diffusion:**
   $$D_{ij} = \frac{\partial}{\partial x_k}\left[(\mu + \mu_t/\sigma_k)\frac{\partial \overline{u_i'u_j'}}{\partial x_k}\right]$$

4. **Dissipation tensor:**
   $$\epsilon_{ij} = C_d \epsilon \frac{\overline{u_i'u_j'}}{k}$$
   
   where $\epsilon = C_\mu k^2/(\nu \omega)$ from diagnostic k-ω eqn

### 4.3 RSM Model Constants

| Parameter | Value | Note |
|-----------|-------|------|
| $C_1$ | 1.8 | Pressure-strain slow part |
| $C_2$ | 0.6 | Pressure-strain rapid part |
| $C_d$ | 2.0 | Dissipation anisotropy scaling |
| $\sigma_k$ | 0.82 | Turbulent Prandtl (diffusion) |
| $C_\mu$ | 0.09 | Length scale closure |

### 4.4 RSM Closure Equations

**Turbulent kinetic energy (diagnostic):**
$$k = \frac{1}{2}\overline{u_i'u_i'}$$

**Dissipation rate (diagnostic):**
$$\epsilon = C_\mu \frac{k^2}{\nu \omega} \quad \text{or solve } \frac{\partial \epsilon}{\partial t} + \ldots$$

(Usually diagnosed from k-ω balance for efficiency)

### 4.5 Advantages & Limitations

| Aspect | RSM | k-ω SST |
|--------|-----|---------|
| Corner anisotropy | ✓ Excellent | ✗ Poor (isotropic) |
| Separation | ✓ Good | ○ Moderate |
| Cost | ✗ High (7 equations) | ✓ Low (2) |
| Convergence | ○ Slower | ✓ Faster |
| Robustness | ○ Needs tuning | ✓ Robust |
| Memory | ✗ 2D array | ✓ 1D array |

**Recommendation:** Use RSM for detailed corner-flow studies; k-ω SST for quick surveys.

---

## 5. Turbulence Model Selection Logic

```
IF problem = "inviscid supersonic channel" THEN
    MODEL = none (Euler solver)
    
ELSEIF problem = "laminar boundary layer" THEN
    MODEL = none (solve Navier-Stokes only)
    
ELSEIF problem = "turbulent flat plate" OR "channel with passive turbulence" THEN
    MODEL = k-ω SST (baseline RANS)
    USE wall_functions = .FALSE.  ! Resolve boundary layer
    
ELSEIF problem = "3D corner separation" OR "complex topology" THEN
    MODEL = RSM (capture anisotropy)
    USE_GRID-ALIGNED_STRESS = .TRUE.
    
ELSEIF problem = "SBLI with large separation" OR "shock-corner" THEN
    MODEL = DES (hybrid RANS-LES)
    GRID_STRATEGY = wall_refined, outer_coarse
    K_DES = 0.61
    
ELSEIF future = .TRUE. THEN
    ! DDES (improved DES)
    ! Transition models (eN method)
    ! ? RSM-DES hybrid (captures anisotropy + LES resolution)
ENDIF
```

---

## 6. Implementation Roadmap

### Stage 1: k-ω SST (Weeks 1-3)
- Transport equations + source terms
- Blending functions
- Wall boundary conditions
- Validation: flat plate, channel

### Stage 2: DES (Weeks 4-5)
- Add grid-based lengthscale
- Modify dissipation via $\tilde{\omega}$
- Test SBLI coarse-grid behavior

### Stage 3: RSM (Weeks 6-8)
- All 6 stress components
- Pressure-strain closure
- Wall boundary conditions (stress anisotropy)
- Compare k-ω SST vs RSM on corner flow

### Stage 4: Integration & Shock-Corner (Weeks 9+)
- DES + Shock-capturing
- RSM + Shock interaction
- Full SBLI problem

---

**Summary:** Each model is a separate module `TURB_*.f90` that computes turbulent viscosity (or stress for RSM) given flow state. Solver calls selected module each RK4 substep. This design enables rapid model comparison and validates turbulence physics across flow regimes.
