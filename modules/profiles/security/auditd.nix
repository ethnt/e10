{ lib, ... }:
{
  security.auditd.enable = true;

  security.audit = {
    enable = true;
    rules = [
      "-a always,exit -F arch=b64 -S execve,execveat -k exec"
      "-a always,exit -F arch=b32 -S execve,execveat -k exec"
    ];
  };

  systemd.sockets.systemd-journald-audit.wantedBy = lib.mkForce [ ];
}
