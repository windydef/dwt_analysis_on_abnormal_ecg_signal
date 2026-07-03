# DWT-Based PVC Abnormality Detection in ECG Signals

A desktop application that detects **PVC (Premature Ventricular Contraction)** beats in ECG using a **dyadic wavelet transform** implemented via the **à trous (algorithme à trous / Mallat) filter-bank** with a **quadratic-spline** mother wavelet, followed by squaring, moving-average smoothing, and zero-crossing/threshold detection. Built with Embarcadero Delphi (Object Pascal) with a multi-panel GUI showing all 5 decomposition scales.

---

## Method summary

The pipeline implements the Li–Zheng–Tai / Bahoura dyadic-wavelet approach for ECG characteristic-point detection:

```
ECG (.txt, MIT-BIH record 100, lead MLII)
   │
   ▼
Crop  [sample 4752 : 7935]  →  3183 samples
   │
   ▼
Build filter bank Q_j(w), j = 1..5   (à trous: cascade of G and dilated H filters)
   │
   ▼
Wavelet coefficients W_(2^j) f for scales 2^1 .. 2^5   (Mallat algorithm)
   │
   ▼
Squaring  →  Moving-average (MAV) smoothing per scale
   │
   ▼
Zero-crossing + threshold (= 4.7)  →  flag PVC vs normal beats
```

The wavelet is a quadratic spline with compact support, defined in the frequency domain (the report gives `ψ̂(w) = iw·(sin(w/4)/(w/4))⁴`), with filters `H(w) = e^{jw/2}·cos³(w/2)` and `G(w) = 4e^{jw/2}·sin(w/2)`. The `Q_j(w)` equivalent filters are the products of dilated `H` and a `G` stage, matching the printed `Q[j,i]` recurrences.

**Provenance of the method [High confidence — verified]:** the equations, scale assignments, and quadratic-spline wavelet are the **Li, Zheng & Tai (1995)** dyadic-WT ECG delineator, as also used by **Bahoura, Hassani & Hubin (1997)** — the report's single cited reference. Both are real papers (see References). This is a legitimate, well-established method, which puts this project on firmer footing than a from-scratch heuristic.

---

## Dataset

| Property | Value |
|---|---|
| Source | PhysioNet **MIT-BIH Arrhythmia Database**, record **100**, lead **MLII** |
| Native sampling rate | **360 Hz** [High confidence — verified below] |
| Crop window | samples 4752–7935 (3183 samples) |
| Target abnormality | PVC (premature ventricular contraction) |

Crop arithmetic verified: 7935 − 4752 = 3183 ✓.

---

## Data provenance & reproducibility

- **MIT-BIH Arrhythmia Database, record 100, lead MLII**, PhysioNet. [High confidence — the report states this and record 100's first channel being MLII at 360 Hz is verified.]
- The database is openly available on PhysioNet under its standard license — cite Moody & Mark (2001) and the PhysioNet resource (Goldberger et al., 2000) if redistributing any derived data. Verify current license terms before bundling `.txt` extracts in the repo. **This needs verification** (terms can change).
- Record 100 ships with beat-by-beat `.atr` annotations — use them for the quantified validation recommended in review item #4.

---

## References

1. **M. Bahoura, M. Hassani, M. Hubin (1997).** *DSP implementation of wavelet transform for real-time ECG waveforms detection and heart rate analysis.* Computer Methods and Programs in Biomedicine, 52(1), 35–44. DOI: 10.1016/S0169-2607(97)01780-X. (The report's sole reference; its citation string is OCR-garbled — corrected here.) [High confidence — verified via PubMed PMID 9034668.]
2. **C. Li, C. Zheng, C. Tai (1995).** *Detection of ECG characteristic points using wavelet transforms.* IEEE Transactions on Biomedical Engineering, 42(1), 21–28. (The original source of the quadratic-spline dyadic-WT method and the 2³–2⁵ scale assignments this project implements. Not cited in the report but should be — it is the primary methodological source.) [High confidence — verified.]
3. **G.B. Moody, R.G. Mark (2001).** *The impact of the MIT-BIH Arrhythmia Database.* IEEE Eng. Med. Biol. Mag., 20(3), 45–50. (Database citation.) [High confidence — verified.]

---

## Author

**Windy Deftia M**  
Created in: 2019

Biomedical Engineering  
Institut Teknologi Sepuluh Nopember (ITS)

Course: Non-Stationary Signal Analysis

---

## Disclaimer

Academic signal-processing exercise. This detector is not validated for clinical use and must not be used for diagnosis.
