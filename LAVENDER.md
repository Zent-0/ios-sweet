# Redmi Note 7 (lavender): where the port stands (31 Dec 2026)

- First PID 1 on the phone: `boot_xnu_irqfix5.img` (binary-patched lav-5 image, temporary).
- Source version of the same fixes: `xnu/patches/0082-lavender-cpu.patch` (not yet built or tested).
  1. SweetCPU matches `qcom,kryo260` instead of `qcom,kryo470`.
  2. Boot MPIDR may be 0x100 (xnu runs on a gold core).
  3. GIC SGI1 and timer are enabled again before the first SGI. GICR_ISENABLER0 read 0 on the phone; cause unknown.
- Test: flash to Boot only. Android backup: `boot_a17.img`. Keep OrangeFox untouched.
- Next: confirm PID 1 with a clean build, then an eMMC driver.
- Do not upload Apple's iOS files to this public repo.
