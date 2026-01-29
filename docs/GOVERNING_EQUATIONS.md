# Governing Equations and Mathematical Framework

## 1. Three-Dimensional Compressible Navier-Stokes Equations

### 1.1 Conservative Formulation

The 3D compressible Navier-Stokes equations in conservative form are written as:

$$\frac{\partial Q}{\partial t} + \frac{\partial F_i}{\partial x_i} = 0$$

where repeated indices imply summation (Einstein convention) over spatial dimensions (i = 1, 2, 3 for x, y, z).

**Conservative vector:**
$$Q = (\rho, \rho u, \rho v, \rho w, \rho E)^T$$

where:
- $\rho$ = density
- $u, v, w$ = velocity components in x, y, z directions
- $E$ = specific total energy per unit mass

### 1.2 Inviscid (Euler) Fluxes

The inviscid flux components are:

$$F_i^{inv} = (\rho u_i, \rho u u_i + p\delta_{1i}, \rho v u_i + p\delta_{2i}, \rho w u_i + p\delta_{3i}, (\rho E + p)u_i)^T$$

where:
- $p$ = static pressure
- $u_i$ = velocity component in the i-th direction
- $\delta_{ij}$ = Kronecker delta

**Thermodynamic relations (ideal gas):**
$$p = \rho R T = (\gamma - 1) \rho e$$

$$E = e + \frac{1}{2}(u^2 + v^2 + w^2) = \frac{p}{(\gamma-1)\rho} + \frac{1}{2}(u^2 + v^2 + w^2)$$

where $\gamma = 1.4$ is the specific heat ratio for air.

### 1.3 Viscous Fluxes

The viscous stress tensor is defined as:

$$\tau_{ij} = 2\mu S_{ij} - \frac{2}{3}\mu \frac{\partial u_k}{\partial x_k} \delta_{ij}$$

where the strain rate tensor is:

$$S_{ij} = \frac{1}{2}\left(\frac{\partial u_i}{\partial x_j} + \frac{\partial u_j}{\partial x_i}\right)$$

The viscous flux components are:

$$F_i^{visc} = (0, \tau_{1i}, \tau_{2i}, \tau_{3i}, u_j\tau_{ji} + q_i)^T$$

where the heat flux is defined via Fourier's law:

$$q_i = -k \frac{\partial T}{\partial x_i}$$

with thermal conductivity $k$ given by Sutherland's law:

$$\frac{\mu}{\mu_{ref}} = \left(\frac{T}{T_{ref}}\right)^{3/2} \frac{T_{ref} + S}{T + S}$$

where $S \approx 110 K$ for air.

## 2. Non-Dimensional Formulation

All equations are solved in non-dimensional form using reference scales:

$$\tilde{\rho} = \frac{\rho}{\rho_{\infty}}, \quad \tilde{u}_i = \frac{u_i}{a_{\infty}}, \quad \tilde{x}_i = \frac{x_i}{L_{ref}}, \quad \tilde{t} = \frac{t a_{\infty}}{L_{ref}}$$

where:
- $\rho_{\infty}$ = reference (freestream) density
- $a_{\infty}$ = reference speed of sound
- $L_{ref}$ = reference length (e.g., channel height)

**Dimensionless numbers:**
- **Reynolds number:** $Re = \frac{\rho_{\infty} a_{\infty} L_{ref}}{\mu_{\infty}}$
- **Mach number:** $M_{\infty} = \frac{u_{\infty}}{a_{\infty}}$
- **Prandtl number:** $Pr = \frac{c_p \mu}{k}$ (typically 0.71 for air)

After non-dimensionalization, the non-dimensional NS equations retain their form:

$$\frac{\partial \tilde{Q}}{\partial \tilde{t}} + \frac{\partial \tilde{F}_i}{\partial \tilde{x}_i} = \frac{1}{Re}\frac{\partial \tilde{F}_i^{visc}}{\partial \tilde{x}_i}$$

## 3. Generalized Curvilinear Coordinates

For body-fitted meshes, we transform from Cartesian $(x, y, z)$ to computational coordinates $(\xi, \eta, \zeta)$ using:

$$\frac{\partial}{\partial x_i} = \xi_{x_i}\frac{\partial}{\partial \xi} + \eta_{x_i}\frac{\partial}{\partial \eta} + \zeta_{x_i}\frac{\partial}{\partial \zeta}$$

**Metric terms (contravariant basis vectors):**
$$\xi_{x_i} = \frac{\partial \xi}{\partial x_i}, \quad \eta_{x_i} = \frac{\partial \eta}{\partial x_i}, \quad \zeta_{x_i} = \frac{\partial \zeta}{\partial x_i}$$

The Jacobian of the transformation is:

$$J = \left|\frac{\partial(x, y, z)}{\partial(\xi, \eta, \zeta)}\right|^{-1}$$

In transformed coordinates, the conservative equations become:

$$\frac{\partial Q}{\partial t} + \frac{1}{J}\left(\frac{\partial (F_\xi)}{\partial \xi} + \frac{\partial (F_\eta)}{\partial \eta} + \frac{\partial (F_\zeta)}{\partial \zeta}\right) = 0$$

where transformed fluxes incorporate metric terms:

$$F_\xi = J \left(\xi_x F_x + \xi_y F_y + \xi_z F_z\right)$$

## 4. Shock-Consistent Formulation

For supersonic flows with shocks, the solver uses:

1. **Non-dissipative flux formulation** (central differences as baseline)
2. **Filtering-based stabilization** to capture shock discontinuities
3. **Optional artificial diffusivity** (switchable) near shock zones

The modified equation includes a shock-capturing term:

$$\frac{\partial Q}{\partial t} + \frac{\partial F_i}{\partial x_i} = \frac{1}{Re}\frac{\partial F_i^{visc}}{\partial x_i} + \epsilon_{SC}(Q) \nabla^2 Q$$

where $\epsilon_{SC}(Q)$ is shock-sensor dependent artificial diffusivity (Laplacian or higher-order).

## 5. Turbulence Modeling Interface

The viscous flux modification for turbulent flows:

$$F_i^{visc,turb} = 2(\mu + \mu_t) S_{ij} - \frac{2}{3}(\mu + \mu_t)\frac{\partial u_k}{\partial x_k}\delta_{ij}$$

where $\mu_t$ is the turbulent (eddy) viscosity computed from the selected turbulence model:

- **RANS (k-ω SST):** $\mu_t = \rho k / \omega$ with blending
- **RANS (RSM):** Direct Reynolds stress computation, no scalar viscosity
- **DES:** $\mu_t = \rho k / \omega_{DES}$ with grid-based length scale

## 6. Summary of Equation Structure

| Component | Equation | Reference |
|-----------|----------|-----------|
| Time derivative | $\partial Q/\partial t$ | Explicit RK4 |
| Inviscid fluxes | $F_i^{inv}(Q)$ | Central differences |
| Viscous fluxes | $F_i^{visc}(\mu, T, Q)$ | Central differences + compact |
| Turbulent closure | $\mu_t(k, \omega, \text{model})$ | Model-dependent |
| Shock capturing | $\epsilon_{SC}$ filter/sensor | Filtering-based |
| Metrics (curvilinear) | $J, \xi_{x_i}, \eta_{x_i}, \zeta_{x_i}$ | Mesh preprocessing |

---

**Why this approach matters for SBLI:**
- Conservative formulation ensures shock-capturing capability
- Curvilinear coordinates handle corner geometry accurately
- Modular turbulence interface allows seamless model switching
- Non-dimensional equations enable parameter studies across regimes
