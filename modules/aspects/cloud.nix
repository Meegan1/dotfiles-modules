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
          awscli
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
        ];
      };
  };
}
