{
  services.crowdsec = {
    hub.collections = [
      "crowdsecurity/appsec-virtual-patching"
      "crowdsecurity/appsec-generic-rules"
    ];

    settings.acquisitions = [
      {
        source = "appsec";
        name = "appsec";
        listen_addr = "127.0.0.1:7422";
        appsec_config = "crowdsecurity/appsec-default";
        labels.type = "appsec";
      }
    ];
  };
}
