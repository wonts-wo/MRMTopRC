# Sample Outputs

This folder contains one output figure per example script in `examples/`. Ex6 appears in the SoftwareX paper as Fig. 2; the remaining cases are additional demonstrations.

| File | Source script | Paper figure | Description |
|------|---------------|--------------|-------------|
| `Ex1_final.png`      | `examples/run_Ex1_simple_beam.m`       | —      | Ex1 — simply-supported beam, final material distribution (red = concrete, blue = steel) |
| `Ex2_final.png`      | `examples/run_Ex2_mbb.m`               | —      | Ex2 — MBB beam, final material distribution |
| `Ex3_final.png`      | `examples/run_Ex3_Lshape.m`            | —      | Ex3 — L-shaped cantilever with enforced passive void, final material distribution |
| `Ex4_final.png`      | `examples/run_Ex4_cantilever.m`        | —      | Ex4 — cantilever with single tip load, final material distribution |
| `Ex5_final.png`      | `examples/run_Ex5_arch_bridge.m`       | —      | Ex5 — RC arch bridge (Example 4.16) with physical properties, final material distribution |
| `Ex6_final.png`      | `examples/run_Ex6_multispan_girder.m`  | Fig. 2 | Ex6 — bi-material multi-span girder (Example 4.14), free-phase roadway slab |

## Regenerating

Each PNG is produced automatically by the corresponding example script. After running an example, the solver creates a folder named from the inputs in the current working directory (e.g., `MRMTopRC_ex1_n240x40_v0.30_p3_r1.5/`) that contains `final_result.png`, `convergence_graphs.png`, and related outputs. Copy the relevant PNG into this folder with the target filename above.
