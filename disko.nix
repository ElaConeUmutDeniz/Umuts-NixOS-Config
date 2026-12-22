{
  disko.enableConfig = false; # It will be true in the installation time otherwise non assertive
  disko.devices = {
    disk = {
      main = {
        type = "disk";
        device = "/dev/nvme0n1";

        content = {
          type = "gpt";

          partitions = {
            ESP = {
              priority = 1;
              uuid = "971aa9f3-5d20-4bb3-a84a-2ba0f1e0c4f9";
              start = "2M";
              size = "1G";
              type = "EF00";
              name = "ESP";

              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [
                  "fmask=0022"
                  "dmask=0022"
                ];
              };
            };

            root = {
              uuid = "536d0fe5-d54f-4569-97fe-de9e0f56ccfb";
              size = "100%";

              content = {
                type = "btrfs";

                extraArgs = [
                  "-f"
                  "-L"
                  "nixos"
                ];

                subvolumes = {
                  "/@root" = {
                    mountpoint = "/";
                    mountOptions = [
                      "compress=zstd:3"
                    ];
                  };

                  "/@home" = {
                    mountpoint = "/home";
                    mountOptions = [
                      "compress=zstd:3"
                    ];
                  };

                  "/@nix" = {
                    mountpoint = "/nix";
                    mountOptions = [
                      "compress=zstd:3"
                      "noatime"
                    ];
                  };

                  "/@log" = {
                    mountpoint = "/var/log";
                    mountOptions = [
                      "compress=zstd:3"
                    ];
                  };

                  "/@snapshots" = {
                    mountpoint = "/.snapshots";
                    mountOptions = [
                      "compress=zstd:3"
                    ];
                  };

                  # Nested subvolumes inside @root
                  "/@root/srv" = {};
                  "/@root/var/lib/portables" = {};
                  "/@root/var/lib/machines" = {};
                  "/@root/tmp" = {};
                  "/@root/var/tmp" = {};
                };
              };
            };
          };
        };
      };
    };
  };
}
