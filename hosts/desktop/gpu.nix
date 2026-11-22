{ pkgsUnstable, ... }:
{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgsUnstable; [
      libvdpau-va-gl
      rocmPackages.clr
      rocmPackages.clr.icd
      rocmPackages.hipblas
      rocmPackages.rocblas
      rocmPackages.rocm-smi
    ];
  };

  nixpkgs.config.rocmSupport = true;
}


