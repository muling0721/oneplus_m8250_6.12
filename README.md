# oneplus_m8250_6.12

Cloud build (GitHub Actions) of a **mainline Linux 6.12 LTS kernel** for the
**OnePlus 9R (lemonades / LE2100, Snapdragon 865 / SM8250)** running **Android**
(LineageOS 24.0 `me-cafebabe-aosp-mainline`).

- Kernel: Linux 6.12.123 (longterm) + ported OnePlus 9R device patches
  (`patches/lemonades-6.12.patch`: DTS, Samsung AMB655X panel, Synaptics S3908
  touchscreen, Adreno 650 (a650) support, LPASS/WSA/VA macros, TFA9874 audio,
  MP2650 charger, SDX55 MHI Sahara/EFS).
- Config: LineageOS / me-cafebabe Android 6.12 fragments + lemonades hardware
  config + bring-up fixups (see `configs/`, merge order in `scripts/build.sh`).
- Toolchain: LLVM/clang (Ubuntu 24.04 runner).

## Build

Push to `main`, open a PR, or run **Actions → Build OnePlus 9R mainline 6.12
kernel → Run workflow** (can override the 6.12.x version). Artifacts:
`Image.gz`, `sm8250-oneplus-lemonades.dtb`, `kernel.config`.

Push a tag `v*` to also publish a GitHub Release with those files.

Local build:

```bash
./scripts/build.sh
# out/Image.gz, out/sm8250-oneplus-lemonades.dtb, out/kernel.config
```

## Use in Android

The device tree and platform changes (mainline Android framework,
`device/oneplus/lemonades_mainline`, `device/mainline/qcom-common` sm8250
overlay, firmware packaging) follow the companion
`device_oneplus_lemonades_mainline` / `qcom_common_overlay` files from the
previous delivery. Put `out/Image.gz` / the built kernel into
`kernel/oneplus/sm8250-mainline` or use `prebuilt kernel` path in the device
tree.

## Notes

- Patches not ported yet to 6.12: SoundWire port override (0006), LPASS macro regcache defaults (0008), FastRPC
  client-id revert (0012), DRM HDMI audio hw_params (0014), DPU upper-LMS preference (0013), MHI SDX55M modem
  profile (0017), PCIe2 MSI IOMMU map (0018). These affect audio/modem/PCIe
  features after basic boot.
- Tested on hardware: **no** (first automated build pending).
