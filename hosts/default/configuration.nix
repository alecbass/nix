# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:
let
  # Include the results of the hardware scan.
  hardwareConfigurationImports = [ ./hardware-configuration.nix ];
in
{
  imports = [
    ../../modules/nvidia-drivers.nix
    ../../modules/nvidia-prime-drivers.nix
    ../../modules/base
    ../../modules/desktop
    ../../modules/gaming
    ../../modules/development
    # ../../modules/local-llm
  ]
  ++ hardwareConfigurationImports;

  # Bootloader.
  boot.loader.grub = {
    enable = true;
    device = "/dev/sda";
    useOSProber = true;
    efiSupport = false;
    configurationLimit = 5;
  };
  boot.loader.efi = { };
  boot.zfs.forceImportRoot = false;

  environment.sessionVariables.LLAMA_SERVER_FLASH_ATTN = "on";
  environment.systemPackages = [ pkgs.neovim ];

  #
  # Hardware
  #

  # Enable CUDA support for llama-cpp GPU usage
  hasCudaSupport = true;
  hasVulkanSupport = false;
  hasFlashAttention = true;

  # Enable Nvidia GPU drivers
  hardware = {
    nvidia = {
      open = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;
      modesetting = {
        enable = true;
      };
      nvidiaSettings = true;
      powerManagement = {
        enable = false;
        finegrained = false;
      };
    };
    graphics = {
      enable = true;
    };
  };
}
