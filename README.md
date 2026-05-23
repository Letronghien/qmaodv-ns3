# QMAODV — Multi-Scenario Performance Evaluation in FANET

[![NS-3](https://img.shields.io/badge/NS--3-3.40-blue)](https://www.nsnam.org/) [![Status](https://img.shields.io/badge/status-reproducible-green)]()

Source code, simulation scripts, and experimental data for the paper:

> **"Comprehensive Multi-Scenario Evaluation of QMAODV: A Q-Learning Multipath Routing Protocol for FANET"**
> Le Trong-Hien, Tran Thi-Minh Khoa, Ngo Huu-Dung — Industrial University of Ho Chi Minh City.

This work extends the original QMAODV proposal [ICIT 2025] by conducting a comprehensive 5-family parametric sweep across 1860 simulation runs on NS-3.40.

---

## Key Results

QMAODV-3 outperforms classical reactive baselines (AODV, AOMDV-3, PMAODV-3) across **4 out of 5 operating regimes**:

| Family | Sweep | QMAODV-3 Peak | Margin vs best baseline |
|--------|-------|--------------:|------------------------:|
| **N** (density)    | 5–30 UAVs       | **46.46 %** @ N=12       | +5.0 pp |
| **L** (load)       | 1–20 pps        | **48.64 %** @ 1 pps      | +3.4 pp |
| **S** (speed)      | 5–70 m/s        | **48.06 %** @ 5 m/s      | +4.3 pp |
| **P** (packet size)| 64–1500 B       | **47.12 %** @ 64 B       | +5.6 pp |
| F (flows)          | 1–7 flows       | 58–69 % (last place)     | −4 to −13 pp |

→ See `paper/QMAODV-Extended-Final.docx` for full analysis.

---

## Repository Structure

```
.
├── README.md                          # This file
├── paper/
│   └── QMAODV-Extended-Final.docx     # Full paper (Vietnamese)
├── data/                              # Raw experimental data (1860 runs)
│   ├── family_N_nodes.csv             # 540 rows
│   ├── family_L_load.csv              # 300 rows
│   ├── family_S_speed.csv             # 360 rows
│   ├── family_P_pktsize.csv           # 360 rows
│   └── family_F_flows.csv             # 300 rows
├── figures/                           # 10 PNGs from paper (5 families × {PDR, Delay})
│   ├── Fig_N_PDR.png  Fig_N_Delay.png
│   ├── Fig_L_PDR.png  Fig_L_Delay.png
│   ├── Fig_S_PDR.png  Fig_S_Delay.png
│   ├── Fig_P_PDR.png  Fig_P_Delay.png
│   └── Fig_F_PDR.png  Fig_F_Delay.png
├── files/                             # Custom .h/.cc dropped into ns-3 modules
│   ├── aomdv-multipath-table.{h,cc}   # Multipath route table for AOMDV
│   ├── pmaodv-multipath-table.{h,cc}  # Probabilistic next-hop selector
│   └── qmaodv-qtable.{h,cc}           # Q-learning Q-table implementation
├── src/
│   └── fanet-sim.cc                   # Main simulation driver
└── scripts/
    ├── setup/setup-from-scratch.sh    # One-shot installer on a clean ns-3.40
    ├── run/run-paper-experiments.sh   # Run 5-family parametric sweep
    ├── patches/                       # Python patches that build modules from AODV
    │   ├── apply-aomdv-*.py           # AOMDV multipath patches
    │   ├── apply-pmaodv-*.py          # PMAODV probabilistic selection patches
    │   ├── apply-phase-*.py           # PMAODV phase 2.3a..d
    │   ├── apply-qmaodv-*.py          # QMAODV Q-learning hooks
    │   └── apply-fix-level-*.py       # Stable-alternates validation fixes
    └── plot/
        ├── plot-experiments-5proto.py # 5-protocol plotter (paper-style figures)
        ├── plot-experiments.py        # Generic plotter (14 variants)
        └── aggregate-for-paper.py     # Generate markdown tables from CSV
```

---

## Prerequisites

- NS-3.40 (`ns-allinone-3.40`) installed at `$HOME/ns-allinone-3.40/ns-3.40`
- Python 3.8+ with `matplotlib`, `pandas`
- GCC ≥ 9, CMake ≥ 3.20, ninja-build
- 8 GB RAM minimum, recommended 8 CPU cores for parallel execution

Install Python deps:
```bash
pip install matplotlib pandas --break-system-packages
```

---

## Quick Start (3 commands)

### 1. Setup (10 minutes)

Builds all 4 protocol modules (AODV is stock; AOMDV, PMAODV, QMAODV cloned and patched from AODV) on a clean ns-3.40 installation:

```bash
git clone https://github.com/Letronghien/qmaodv-ns3.git
cd qmaodv-ns3
bash scripts/setup/setup-from-scratch.sh
```

The script auto-detects ns-3.40 at common paths. To specify manually:
```bash
NS3_DIR=/path/to/ns-allinone-3.40/ns-3.40 bash scripts/setup/setup-from-scratch.sh
```

### 2. Reproduce paper results (2–3 hours on 8 cores)

```bash
PROTOCOLS="AODV AOMDV PMAODV QMAODV" SEEDS=15 \
    FAMILIES="N L S P F" \
    bash scripts/run/run-paper-experiments.sh
```

Output: `~/results-paper-<TS>/family_{N,L,S,P,F}_*.csv` (5 CSVs, 1860 rows total).

### 3. Generate figures

```bash
RDIR=$(ls -dt ~/results-paper-* | head -1)
mkdir -p figures-reproduced
for f in N L S P F; do
    case $f in
        N) csv=family_N_nodes.csv ;;
        L) csv=family_L_load.csv ;;
        S) csv=family_S_speed.csv ;;
        P) csv=family_P_pktsize.csv ;;
        F) csv=family_F_flows.csv ;;
    esac
    python3 scripts/plot/plot-experiments-5proto.py $RDIR/$csv figures-reproduced/$f/
done
```

---

## Simulation Configuration (Baseline)

| Parameter | Value |
|-----------|-------|
| Area | 1000 × 1000 m² (Z = 300 m) |
| Mobility | Gauss-Markov 3D, α = 0.85 |
| Velocity | 15–25 m/s |
| MAC | IEEE 802.11 |
| Queue | DropTail (NS-3 default) |
| Traffic | CBR 16 kbps/source, 512 B packets |
| Sim time | 200 s |
| Initial energy | 50 J / UAV |
| Seeds | 15 per configuration |
| QMAODV params | α=0.5, γ=0.7, ε₀=0.1, ε-decay=0.05/s |
| K (max paths) | 3 |

Each family sweeps **one dimension** while keeping the others at baseline. Detailed configurations are in `scripts/run/run-paper-experiments.sh`.

---

## Family-Specific Configurations

| Family | Sweep variable | Values |
|--------|---------------|--------|
| N | `numNodes` | 5, 8, 10, 12, 15, 18, 20, 25, 30 |
| L | `pktInterval` (s) | 1.0, 0.5, 0.25, 0.1, 0.05 |
| S | `meanVelMax` (m/s) | 5, 10, 20, 30, 50, 70 |
| P | `pktSize` (B) | 64, 128, 256, 512, 1024, 1500 |
| F | `numFlows` | 1, 2, 3, 5, 7 |

---

## Citation

If you use this code or data, please cite the paper:

```bibtex
@inproceedings{le2025qmaodv_extended,
  author    = {Le, Trong-Hien and Tran Thi-Minh, Khoa and Ngo, Huu-Dung},
  title     = {Comprehensive Multi-Scenario Evaluation of {QMAODV}: A {Q}-Learning Multipath Routing Protocol for {FANET}},
  booktitle = {Proceedings (to appear)},
  year      = {2026},
  publisher = {IUH},
  address   = {Ho Chi Minh City, Vietnam}
}
```

And the original QMAODV paper:

```bibtex
@inproceedings{le2025qmaodv,
  author    = {Le, Trong-Hien and Tran Thi-Minh, Khoa and Ngo, Huu-Dung},
  title     = {{QMAODV}: A {Q}-Learning-Based Multipath Routing Protocol for {UAV}-Enabled Ad Hoc {IoT} Networks},
  booktitle = {Intelligence of Things: Technologies and Applications (ICIT)},
  year      = {2025}
}
```

---

## Related Work

- **PMAODV** [IAAA 2025]: probabilistic multipath baseline included in this repository
- **AOMDV** [Marina & Das, ICNP 2001]: multipath baseline
- **AODV** [Perkins et al., RFC 3561]: single-path baseline

---

## License

MIT License — see `LICENSE` (free for academic and commercial use; attribution required).

---

## Contact

Le Trong-Hien — `letronghien@iuh.edu.vn`
Industrial University of Ho Chi Minh City, Vietnam.

Issues, questions, and pull requests welcome via GitHub Issues.
