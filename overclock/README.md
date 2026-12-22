# overclock/

`*.patch` here are applied **only** when a build is run with `OC=1` (workflow
input "overclock"). Real overclocking on MT8768 is in the **device tree**, not
Kconfig — you edit the CPU/GPU OPP (operating-points) tables.

## ⚠️ Read first
- MT8768 is 8×Cortex‑A53. Stock top bin on the T220 is ~2.0 GHz (little) / ~2.3 GHz
  (big) — check `/sys/devices/system/cpu/cpufreq/policy*/scaling_available_frequencies`
  on the running device first.
- Raising `opp-hz` without matching `opp-microvolt` = instability or SoC damage.
  This SoC has **no per-OPP voltage override from userspace** — the values baked
  into the DT are it. Stay **conservative**: one or two extra OPP steps, +5–10 %.
- Thermals: the T220 is a passively-cooled tablet in a plastic shell. It will
  throttle hard. OC mostly buys burst responsiveness, not sustained throughput.
- Every OC build is a boot-partition flash. Bench only, Odin ready.

## Where the tables live
After a checkout the source is in `kernel/`:
```
kernel/arch/arm64/boot/dts/mediatek/mt6768.dtsi          # base SoC
kernel/arch/arm64/boot/dts/mediatek/*gta7litewifi*.dts   # board
```
Look for `cpu_opp_table_0` / `cpu_opp_table_1` (or `opp_table_little` /
`opp_table_big`) and the Mali `gpu_opp_table`.

## `10-cpu-opp.patch` (to be written, conservative)
- add 1–2 OPP nodes above the current top on each cluster (+~5–8 %),
  reusing the highest existing `opp-microvolt`
- optionally raise the Mali GPU top OPP one step
- leave thermal trip points **as-is** (throttling still protects the chip)

## Runtime (no reflash) alternative
If you just want a mild, reversible bump: a `/data/adb/service.d` script that
writes `scaling_max_freq` / `scaling_min_freq` / the devfreq `max_freq` at boot —
but the stock frequency HAL on this device **rejected** min_freq writes in testing,
so DT is the reliable path.
