# XNU on the Redmi Note 7 (lavender, Snapdragon 660)

An experimental port of Apple's open-source XNU kernel (xnu-8796) to an ARMv8.0 phone,
based on [ios-sweet](https://github.com/OtVaL228/ios-sweet). **This is not iOS on the Note 7.**
It boots the kernel and a tiny test program from a RAM disk.

## Status

| Step | State |
| --- | --- |
| Kernel boot, framebuffer log (one gold core, 16K pages) | works |
| PID 1 from the RAM disk | works |
| Fixes built from source (release `xnu-lav-6`) | **confirmed on the phone** (2 Jan 2027) |
| eMMC, touch, iOS userland, GPU | not done |

iOS 16 for iPhone targets A11 or newer, so its userland is not expected to run on this CPU.

## What was needed for PID 1

1. `SweetCPU` must match `qcom,kryo260`.
2. The boot CPU's MPIDR is 0x100 (XNU starts on a gold core).
3. SGI1 and the virtual timer had to be enabled again: `GICR_ISENABLER0` read 0 on the phone (cause unknown).
4. No LSE atomics: build for `cortex-a53`, and replace `casa` in the commpage.

Source: `xnu/patches/0082-lavender-cpu.patch` and `xnu/patches/zz-lavender-lse-commpage.sh`.

## Try it (at your own risk)

Needs an unlocked bootloader and a custom recovery. Back up your boot partition first.
Flash `boot_xnu.img` from the release to **Boot** only; restore the backup to return to Android.
Do not upload Apple's firmware files to this repository.
