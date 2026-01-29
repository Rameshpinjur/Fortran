# Numerical Discretization Schemes

## 1. Spatial Discretization

### 1.1 High-Order Finite Difference Schemes

#### Central Difference (2nd & 4th Order)

**2nd-order central:**
$$\frac{\partial f}{\partial x}\bigg|_i \approx \frac{f_{i+1} - f_{i-1}}{2\Delta x}$$

**4th-order central (5-point stencil):**
$$\frac{\partial f}{\partial x}\bigg|_i \approx \frac{-f_{i+2} + 8f_{i+1} - 8f_{i-1} + f_{i-2}}{12\Delta x}$$

**Error:** $O(\Delta x^4)$ for smooth flows

**Advantages:**
- Non-dissipative (preserves high-frequency content)
- Preferred for eddy-resolving simulations
- Lower effective viscosity than upwind schemes

**Disadvantages:**
- Unstable for discontinuities (shocks)
- Requires shock-capturing/filtering

### 1.2 Shock Capturing via Filtering

**Approach 1: Differential Filtering**
$$f_{filt,i} = f_i - \epsilon \nabla^2 f_i = f_i - \epsilon(f_{i+1} - 2f_i + f_{i-1})/\Delta x^2$$

where $\epsilon$ is sensor-based:
$$\epsilon_i = \max(0, c \rho_{i+1} - 2\rho_i + \rho_{i-1}| / (\rho_{i+1} + 2\rho_i + \rho_{i-1}))$$

**Approach 2: Artificial Viscosity (Persson & Peraire)**
$$F_i^{shock} = -\epsilon(k_e)(u_{i+1} - u_{i-1})$$

where $k_e$ is element-wise entropy indicator.

### 1.3 Compact Schemes (Optional Enhancement)

**4th-order compact (tridiagonal stencil):**
$$\frac{1}{4}f'_{i-1} + f'_i + \frac{1}{4}f'_{i+1} = \frac{3}{4}\frac{f_{i+1} - f_{i-1}}{2\Delta x}$$

**Advantages:**
- Better spectral resolution than standard central differences
- Smaller stencil (3-point vs 5-point)
- Still non-dissipative

**Disadvantage:**
- Requires solution of tridiagonal system each direction
- Higher memory bandwidth

---

## 2. Temporal Discretization

### 2.1 Explicit 4th-Order Runge-Kutta (RK4)

Most stable explicit scheme for time advancement:

$$Q^{(0)} = Q^n$$

$$Q^{(1)} = Q^{(0)} - \frac{\Delta t}{2} L(Q^{(0)})$$

$$Q^{(2)} = Q^{(0)} - \frac{\Delta t}{2} L(Q^{(1)})$$

$$Q^{(3)} = Q^{(0)} - \Delta t \, L(Q^{(2)})$$

$$Q^{n+1} = Q^{(0)} - \frac{\Delta t}{6}\left[L(Q^{(0)}) + 2L(Q^{(1)}) + 2L(Q^{(2)}) + L(Q^{(3)})\right]$$

where $L(Q)$ is the spatial residual (negative flux divergence).

**Properties:**
- Order of accuracy: 4th order in time
- Stability region: nearly circular in complex plane
- Maximum stable $CFL \approx 2.83$ for pure advection

### 2.2 CFL-Based Adaptive Timestepping

**Courant-Friedrichs-Lewy (CFL) condition:**
$$\Delta t_{max} = CFL \times \frac{\Delta x_{min}}{|u_{max}| + a_{max}}$$

where:
- $\Delta x_{min}$ = minimum grid spacing
- $|u_{max}|$ = maximum velocity magnitude
- $a_{max}$ = maximum sound speed

**Adaptive algorithm:**
```
1. Compute max eigenvalue λ_max = |u_i| + a in each cell
2. Find global λ_global = max(λ_max)
3. Set Δt = CFL × Δx_min / λ_global
4. Safety factor: multiply by 0.95 for margin
5. Check for NaN/Inf, reduce CFL if needed
```

**Target CFL:**
- Inviscid flows: CFL = 0.4-0.6 (RK4 stable up to ~2.8)
- Viscous flows: CFL = 0.1-0.3 (tighter for boundary layers)

---

## 3. Stability and Accuracy Analysis

### 3.1 CFL Stability for Central Differences + RK4

**Pure advection:** $\partial u/\partial t + c \partial u/\partial x = 0$

Stability constraint: $CFL = c \Delta t / \Delta x \leq 2.83$

**Diffusion:** $\partial u/\partial t = \nu \partial^2 u/\partial x^2$

Stability constraint: $r = \nu \Delta t / \Delta x^2 \leq 4.0$ (RK4)

**Convection-diffusion (mixed):**
$$CFL < 2.83, \quad r < 4.0$$

Both constraints must be satisfied simultaneously.

### 3.2 Accuracy vs Cost Trade-Off

| Scheme | Order | Stencil | Dissipation | Cost | Notes |
|--------|-------|---------|-------------|------|-------|
| Central 2nd | 2 | 3-pt | Non- | Low | Baseline, needs filtering |
| Central 4th | 4 | 5-pt | Non- | Low+ | Preferred for LES/DES |
| Compact 4th | 4 | 3-pt | Non- | Med | Better spectral, tridiagonal cost |
| Upwind 1st | 1 | 2-pt | High | Very Low | Too dissipative for turbulence |
| Upwind 3rd | 3 | 4-pt | Med | Low+ | Good for RANS, not ideal for DES |

**Why central for eddy-resolving methods:**
- Turbulent kinetic energy resides in high frequencies
- Upwind/dissipative schemes artificially damp turbulence
- Central schemes preserve energetic scales → better physics

### 3.3 Shock-Capturing Stability

Filtering-based approach stability:
$$f_{filtered} = f - \epsilon \nabla^2 f$$

**Condition for monotonicity preservation:**
$$0 < \epsilon < \frac{\Delta x^2}{4}$$

For shock sensors with $\epsilon \sim O(\Delta x^2)$, this is naturally satisfied.

---

## 4. Implementation Strategy

### Phase 1: Inviscid Solver
- Central 4th-order differences
- RK4 time integration
- Filtering-based shock capture
- Test on inviscid supersonic channel

### Phase 2: Viscous Solver
- Add viscous fluxes (central differences)
- Reduce CFL for stability
- Verify convergence to laminar solutions

### Phase 3: Turbulent Flow (RANS k-ω SST)
- Add turbulence model source terms
- Near-wall modifications
- Validate on flat plate, channel

### Phase 4: Eddy-Resolving (DES)
- Implement grid-based length scale
- Verify LES behavior in free-shear regions
- RANS near walls

### Phase 5: Advanced (RSM, Shock-Corner)
- Reynolds stress transport
- Anisotropy preservation
- SBLI test case

---

## 5. Key Numerical Parameters

| Parameter | Value | Tuning |
|-----------|-------|--------|
| **CFL** | 0.4 (viscous), 0.6 (inviscid) | Reduce if unstable |
| **Filter strength** | $c = 0.05-0.1$ | Increase near shocks |
| **Compact scheme?** | Optional (Phase 3+) | Cost vs accuracy |
| **Grid ratio** | $\Delta y^+ < 1$ at walls | Very fine near walls |
| **Domain extent** | 30-50H (height) | Avoid domain boundary effects |

---

**Why these choices matter for SBLI:**
- Non-dissipative central schemes preserve turbulent fluctuations essential for corner vortex dynamics
- RK4 provides smooth time integration stable for implicit geometry (corners)
- Sensor-based filtering only activates near shocks, preserving laminar/turbulent structure elsewhere
- Adaptive CFL keeps time-stepping efficient while maintaining stability
