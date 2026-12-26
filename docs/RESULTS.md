# Executed verification results

26 December 2026: [GitHub Actions run](https://github.com/hrushikeshgalagali/apb-design-verification/actions/runs/51909245413), commit `af8d9febbdfdb00313177a3a21aa837855de2037`.

```
APB PASS wait=0 seed=17 transfers=321 reads=34 writes=16 errors=271 partial=15 wait_cycles=0
APB PASS wait=0 seed=42 transfers=321 reads=35 writes=19 errors=267 partial=15 wait_cycles=0
APB PASS wait=0 seed=2026 transfers=321 reads=46 writes=24 errors=251 partial=21 wait_cycles=0
APB PASS wait=2 seed=17 transfers=321 reads=34 writes=16 errors=271 partial=15 wait_cycles=642
APB PASS wait=2 seed=42 transfers=321 reads=35 writes=19 errors=267 partial=15 wait_cycles=642
APB PASS wait=2 seed=2026 transfers=321 reads=46 writes=24 errors=251 partial=21 wait_cycles=642
APB PASS wait=4 seed=17 transfers=321 reads=34 writes=16 errors=271 partial=15 wait_cycles=1284
APB PASS wait=4 seed=42 transfers=321 reads=35 writes=19 errors=267 partial=15 wait_cycles=1284
APB PASS wait=4 seed=2026 transfers=321 reads=46 writes=24 errors=251 partial=21 wait_cycles=1284
```

9/9 runs, 2,889 transactions; 345 successful reads, 177 successful writes, 2,367 expected errors, 153 partial writes. Generic Yosys synthesis: 522 cells at default settings, zero structural problems; register memory mapped to discrete registers. CI uploaded a VCD waveform artifact. No formal proof, functional coverage percentage, physical FPGA validation or UVM run claimed.
