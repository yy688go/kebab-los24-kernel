# AnyKernel3 Ramdisk Mod Script for OnePlus 8T (kebab) - LineageOS 24.0
# osm0sis @ xda-developers

properties() { '
kernel.string=LineageOS 24.0 Schedutil (efficient_freq + up_delay) for OnePlus 8T (kebab)
do.devicecheck=0
do.modules=0
do.systemless=1
do.cleanup=1
do.cleanuponabort=0
device.name1=kebab
device.name2=OnePlus8T
device.name3=OnePlus8T_EEA
device.name4=OnePlus8T_IND
supported.versions=
supported.patchlevels=
'; }

block=boot;
is_slot_device=1;
ramdisk_compression=auto;
patch_vbmeta_flag=auto;

. tools/ak3-core.sh;

split_boot;
flash_boot;
