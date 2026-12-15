# Disco de laptop (Toshiba 1TB). Cada host tiene el suyo en
# hosts/<host>/disk-config.nix, porque el device es hardware fisico.
# Example to create a bios compatible gpt partition
{ lib, ... }:
{
  disko.devices = {
    disk.disk1 = {
      # /dev/sda en este host es el Toshiba de 1TB (ver hosts/laptop/facter.json).
      # by-id en vez de /dev/sda para que no dependa del orden de deteccion.
      device = lib.mkDefault "/dev/disk/by-id/ata-TOSHIBA_MQ04ABF100_88NLS4T2S";
      type = "disk";
      content = {
        type = "gpt";
        partitions = {
          boot = {
            name = "boot";
            size = "1M";
            type = "EF02";
          };
          esp = {
            name = "ESP";
            size = "500M";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
            };
          };
          root = {
            name = "root";
            size = "100%";
            content = {
              type = "lvm_pv";
              vg = "pool";
            };
          };
        };
      };
    };
    lvm_vg = {
      pool = {
        type = "lvm_vg";
        lvs = {
          root = {
            size = "100%FREE";
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/";
              mountOptions = [
                "defaults"
              ];
            };
          };
        };
      };
    };
  };
}
