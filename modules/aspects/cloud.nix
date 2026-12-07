{
  den,
  ...
}:
{
  dotfiles-modules.cloud = {
    includes = [
      (den.provides.unfree [ "ngrok" ])
    ];

    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          awscli2 # awscli (v1) is removed in nixpkgs 27.05
          awsebcli
          doctl
          s3cmd
          (pkgs.google-cloud-sdk.withExtraComponents (
            with pkgs.google-cloud-sdk.components;
            [
              gke-gcloud-auth-plugin
            ]
          ))
          rclone
          ngrok
          # Dropped from the dissolved legacy aspect; carried for parity.
          civo
          shopify-cli
        ];
      };
  };
}
