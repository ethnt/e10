{ config, ... }: {
  sops.secrets.proxmox_hashed_password = {
    sopsFile = ./secrets.json;
    mode = "0700";
    neededForUsers = true;
  };

  users.groups.proxmox = {
    name = "proxmox";
    gid = 1002;
  };

  users.users.proxmox = {
    name = "proxmox";
    uid = 1002;
    group = config.users.groups.proxmox.name;
    hashedPasswordFile = config.sops.secrets.proxmox_hashed_password.path;
    isNormalUser = true;
  };
}
