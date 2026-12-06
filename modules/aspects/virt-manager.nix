{
  dotfiles-modules.virt-manager = {
    nixos =
      { pkgs, config, ... }:
      let
        looking-glass-wrapped = pkgs.writeShellScriptBin "looking-glass-client" ''
          __NV_DISABLE_EXPLICIT_SYNC=1 exec ${pkgs.looking-glass-client}/bin/looking-glass-client \
            input:rawMouse=yes input:captureOnly=yes \
            "$@"
        '';
      in
      {
        environment.systemPackages = with pkgs; [
          looking-glass-wrapped
          (pkgs.makeDesktopItem {
            name = "looking-glass-client";
            desktopName = "Looking Glass Client";
            comment = "Low latency KVM framebuffer relay";
            exec = "${looking-glass-wrapped}/bin/looking-glass-client";
            icon = "video-display";
            categories = [
              "System"
              "Emulator"
            ];
            terminal = false;
          })
        ];

        programs.virt-manager = {
          enable = true;
        };

        users.groups.libvirtd.members = [ "meegan1" ];
        virtualisation.libvirtd = {
          enable = true;
          qemu = {
            runAsRoot = false;
            swtpm.enable = true;
          };
        };
        virtualisation.spiceUSBRedirection.enable = true;

        boot.kernelParams = [
          "intel_iommu=on"
          "iommu=pt"
          # "pci=realloc,assign-busses,hpbussize=0x33" # - causing kernel not to boot
        ];

        boot.kernelModules = [
          "vfio_pci"
          "vfio"
          "vfio_iommu_type1"

          "kvmfr"
        ];

        boot.extraModulePackages = [
          config.boot.kernelPackages.kvmfr
        ];

        boot.extraModprobeConfig = ''
          options vfio-pci ids=8086:7d67
          softdep i915 pre: vfio-pci
          softdep xe pre: vfio-pci

          options kvmfr static_size_mb=64
        '';

        services.udev.extraRules = ''
          SUBSYSTEM=="kvmfr", OWNER="qemu-libvirtd", GROUP="libvirtd", MODE="0660"
        '';

        virtualisation.libvirtd.qemu.verbatimConfig = ''
          cgroup_device_acl = [
              "/dev/null", "/dev/full", "/dev/zero",
              "/dev/random", "/dev/urandom",
              "/dev/ptmx", "/dev/kvm",
              "/dev/kvmfr0"
          ]
        '';

        # environment.etc = {
        #   "ovmf/edk2-x86_64-secure-code.fd" = {
        #     source = config.virtualisation.libvirtd.qemu.package + "/share/qemu/edk2-x86_64-secure-code.fd";
        #   };
        #
        #   "ovmf/edk2-i386-vars.fd" = {
        #     source = config.virtualisation.libvirtd.qemu.package + "/share/qemu/edk2-i386-vars.fd";
        #   };
        # };
      };
  };
}
