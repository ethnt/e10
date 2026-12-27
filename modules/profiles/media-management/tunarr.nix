{ pkgs, multiverse, ... }: {
  services.tunarr = {
    enable = true;
    package = pkgs.tunarr.override {
      meilisearch = multiverse.version "meilisearch" "1.60.1";
    };
    bindAddress = "0.0.0.0";
    openFirewall = true;
  };
}
