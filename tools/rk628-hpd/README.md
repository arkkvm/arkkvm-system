# ArkKVM issue 8 — experimental one-shot HPD recovery

Target Rockchip Linux develop-5.10, commit 95a3ad83f7f90e0e672b9c99b0858b4964318667, drivers/media/i2c/rk628/rk628_csi_v4l2.c. ArkKVM's public system tree does not contain the shipping kernel. Confirm the vendor tree uses this CSI driver and compare the hotplug worker, EDID state, suspend handling and class device lifetime before porting.

From the kernel root run `git apply --check /path/to/rk628-hpd.patch` and then `git apply /path/to/rk628-hpd.patch`. Build the matching kernel or module with the vendor SDK and board config. Keep the original image and independent recovery access. Do not install an unrelated generic kernel. Restore the original module or firmware to roll back.

The new root-only write control accepts 1. It checks source power and EDID presence, requests HPD low for 200 ms, checks power again and requests high if still connected. It queues the normal hotplug worker. No EDID writes are added. Avoid concurrent EDID changes, suspend or other recovery actions. The driver's HPD helper returns void, so success cannot confirm electrical behavior.

After installing the patched build, reproduce the failure and run `sh recover.sh` as root on ArkKVM. The script requires the ArkKVM 3-0050 paths and 10 seconds of plugin with zero timing. It requests one pulse and prints the resulting status. It does not run persistently. A pulse interrupts the display link. If timing is already valid, investigate capture restart instead. If plugout is reported, check adapter power and detection. Compare video and timing before and after on repeated warm boots. Check the physical HPD line if possible. A DP adapter may suppress the event.

On stock firmware, run `sh recover.sh --status` before and after a warm reboot to collect receiver diagnostics without requesting a pulse.
