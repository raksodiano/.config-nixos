{
  # Unnamed exact-path Firefox profile (AppArmor complain).
  flake.nixosModules.security = {
    config,
    pkgs,
    lib,
    ...
  }: {
    security.apparmor = {
      enable = true;
      killUnconfinedConfinables = true;
      policies.firefox = {
        state = "complain";
        profile = ''
          #include <tunables/global>
          "${config.programs.firefox.package}/bin/firefox" flags=(complain) {
            #include <abstractions/base>
          }
        '';
      };
    };

    services.usbguard = {
      enable = true;
      dbus.enable = true;
      IPCAllowedUsers = ["root" config.preferences.user.name];
      presentDevicePolicy = "allow";
      presentControllerPolicy = "keep";
      implicitPolicyTarget = "block";
    };

    environment.systemPackages = with pkgs; [
      usbguard
      lynis
      vulnix
    ];

    boot.kernel.sysctl = {
      # Kernel information exposure restrictions
      "kernel.kptr_restrict" = 2;
      "kernel.dmesg_restrict" = 1;

      # ptrace restrictions
      "kernel.yama.ptrace_scope" = 1;

      # Filesystem hardening
      "fs.protected_fifos" = 2;
      "fs.protected_hardlinks" = 1;
      "fs.protected_regular" = 2;
      "fs.protected_symlinks" = 1;

      # BPF hardening
      "kernel.unprivileged_bpf_disabled" = 1;
      "net.core.bpf_jit_harden" = 1;

      # Network hardening (IPv4)
      "net.ipv4.conf.all.accept_redirects" = 0;
      "net.ipv4.conf.default.accept_redirects" = 0;
      "net.ipv4.conf.all.secure_redirects" = 0;
      "net.ipv4.conf.default.secure_redirects" = 0;
      "net.ipv4.conf.all.send_redirects" = 0;
      "net.ipv4.conf.default.send_redirects" = 0;
      "net.ipv4.conf.all.accept_source_route" = 0;
      "net.ipv4.conf.default.accept_source_route" = 0;
      "net.ipv4.conf.all.log_martians" = 1;
      "net.ipv4.conf.default.log_martians" = 1;
      "net.ipv4.icmp_echo_ignore_broadcasts" = 1;
      "net.ipv4.icmp_ignore_bogus_error_responses" = 1;
      "net.ipv4.tcp_syncookies" = 1;
      "net.ipv4.tcp_rfc1337" = 1;

      # Network hardening (IPv6)
      "net.ipv6.conf.all.accept_redirects" = 0;
      "net.ipv6.conf.default.accept_redirects" = 0;
      "net.ipv6.conf.all.accept_source_route" = 0;
      "net.ipv6.conf.default.accept_source_route" = 0;
    };
  };
}
