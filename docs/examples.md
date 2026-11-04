# Examples

Six structural scenarios are predefined. Set `example` in the function call to select.

## Material properties

The subscripts c and s denote the compression-preferring (concrete) and
tension-preferring (steel) material, following the paper; in the code the
Poisson ratios ν_c and ν_s use the ASCII `opts` field names `nu_c` and `nu_s`.

| Examples | E_c | E_s | ν_c | ν_s |
|-----------|-----|-----|------|------|
| Ex1 – Ex4 | 1 | 4 | 0.20 | 0.30 |
| Ex5 | 42 000 MPa | 200 000 MPa | 0.20 | 0.30 |
| Ex6 | 40 000 MPa | 200 000 MPa | 0.20 | 0.30 |

Examples 1–4 use a normalized bi-material ratio (E_s / E_c = 4, approximating the reinforced-concrete stiffness ratio ~ 200 000 / 42 000). Examples 5 and 6 use physical properties; the solver internally rescales them to E_c = 1, E_s = E_s / E_c to keep the OC bisection numerically stable (topology optimization is scale-invariant in E, so the layout is preserved).

---

## Diagram legend

The schematic for each case below uses the following symbols (gravity points down):

```
   ↓            point load          (single downward force P)
   ↓ ↓ ↓ ↓      distributed load    (uniform load, UDL)
   ▲            pinned support      (u_x = u_y = 0)
   ▲ + (o)      roller support      (u_y = 0 only, free to slide)
   ▓ ║          fixed edge        (all DOF = 0, fully built-in)
   ═══          fixed-solid region  (kept as concrete throughout)
   · · ·        passive void        (material removed / kept empty)
```

Diagrams are schematic (aspect ratio not to scale); node/column indices follow the source in `MRMTopRC.m`.

---

## Ex1 — Simply-Supported Beam, Center Load

```matlab
MRMTopRC(240, 40, 0.30, 3, 1.5, 1);
```

- **Supports**: pinned at bottom-left corner, roller at bottom-right corner
- **Load**: downward point load at top-center
- **Domain**: rectangular, nelx × nely

```
                     ↓ P
        ┌────────────────────────┐
        │                        │
        │         domain         │
        │                        │
        └────────────────────────┘
        ▲                        ▲(o)
       pin                     roller
    (u_x=u_y=0)               (u_y=0)
```

---

## Ex2 — MBB Beam

```matlab
MRMTopRC(120, 40, 0.30, 3, 1.5, 2);
```

- **Supports**: symmetric left edge (x-constrained), roller at bottom-right
- **Load**: downward point load at top-left

```
       ↓ P
      ╎┌────────────────────────┐
      ╎│                        │   ╎ = symmetry plane
      ╎│         domain         │       (u_x = 0, whole left edge)
      ╎│                        │
      ╎└────────────────────────┘
                                ▲(o)
                              roller
                              (u_y=0)
```

Note: the left symmetry plane represents the mid-span of the full MBB beam; only the left half is modeled.

---

## Ex3 — L-Shaped Cantilever

```matlab
MRMTopRC(100, 100, 0.40, 3, 1.5, 3);
```

- **Supports**: top edge of the vertical bar fixed (columns 1 to round(0.4*nelx)+1)
- **Load**: downward point load at the right end, row round(0.6*nely)+1
- **Void region**: upper-right (x > 0.4*nelx, y < 0.6*nely) — fixed as void throughout optimization

```
      ▓▓▓▓▓▓▓  fixed (top of left bar)
      ┌──────┐· · · · · · · · · · · ·┐
      │      ·                       ·
      │      ·      passive void      ·
      │      ·                       ·
      ├──────┴───────────────────────┤ ← ↓ P  (right end)
      │      L-shaped domain          │
      └───────────────────────────────┘
```

---

## Ex4 — Cantilever, Single Tip Load

```matlab
MRMTopRC(200, 100, 0.30, 3, 1.5, 4);
```

- **Supports**: left edge fully fixed (all left-column nodes fixed in both x and y)
- **Load**: downward point load at the right-bottom corner
- **Domain**: rectangular, nelx × nely (2:1 aspect recommended)

```
      ▓║┌────────────────────────┐
      ▓║│                        │
      ▓║│         domain         │
      ▓║│                        │
      ▓║└────────────────────────┘
      fixed                    ↓ P
     (left edge)            (right-bottom)
```

---

## Ex5 — RC Arch Bridge (Example 4.16)

```matlab
MRMTopRC(320, 100, 0.25, 3, 1.5, 5);
```

- **Supports**: pinned at bottom-left and bottom-right corners
- **Load**: uniform distributed load along the top edge (roadway deck)
- **Fixed regions**: row 1 held as concrete road deck; rectangle under the deck as void (free span for the arch)
- **Material properties**: physical — E_c = 42 000 MPa, E_s = 200 000 MPa, ν_c = 0.20, ν_s = 0.30
- **Reference**: Gaganelis, Mark & Forman (2022), Example 4.16

```
       ↓ ↓ ↓ ↓ ↓ ↓ ↓ ↓ ↓ ↓ ↓ ↓ ↓ ↓     UDL along the roadway (top)
      ┌═══════════════════════════════┐  ← deck (fixed solid, row 1)
      │        · · · void · · ·        │
      │      ·                   ·      │     free span → arch forms
      │    ·                       ·    │
      └───────────────────────────────┘
      ▲                               ▲
     pin                             pin
   (u_x=u_y=0)                    (u_x=u_y=0)
```

---

## Ex6 — Bi-Material Multi-Span Girder (Example 4.14)

```matlab
MRMTopRC(200, 40, 0.20, 3, 1.5, 6);
```

- **Domain**: 100 m × 20 m composite river bridge → **200 × 40 elements** (a_e = 0.5 m)
- **Spans**: three fields — outer 20 m + midspan 60 m + outer 20 m
- **Supports**: four bearings below the slab at x = 0, 20, 80, 100 m → node columns 1, 0.2·nelx+1, 0.8·nelx+1, nelx+1; a **pin** at x = 0 (u_x = u_y = 0) and **rollers** at the other three (u_y = 0), as in Fig. 4.25 of the reference
- **Load**: uniform distributed load pushing the roadway slab (bottom row) downward
- **Fixed regions**: bottom row held as **fixed-solid** roadway slab — density fixed at 1, **but phase (ϕ) is free** so the slab may be steel (tension zones, e.g. midspan) or concrete (compression zones, e.g. outer fields). No void region: the whole design space lies above the slab.
- **Material properties**: physical — E_c = 40 000 MPa, E_s = 200 000 MPa, ν_c = 0.20, ν_s = 0.30
- **Reference**: Gaganelis, Mark & Forman (2022), Example 4.14
- **Expected result**: a concrete compression arch spanning the midspan, roadway suspended by steel ties, concrete pylon-like struts above the intermediate bearings.

```
      ┌───────────────────────────────────────────┐
      │              (design space above)          │
      │   ↓  ↓  ↓  ↓  ↓  ↓  ↓  ↓  ↓  ↓  ↓  ↓  ↓     │  UDL on roadway slab
      │═══════════════════════════════════════════│  ← slab (fixed solid, ϕ free)
      ▲            ▲                 ▲            ▲
     x=0        x=20 m            x=80 m       x=100 m
     pin         roller            roller       roller   (1 pin + 3 rollers)
     |◄─ 20 m ──►|◄────── 60 m ─────►|◄─ 20 m ──►|
```
