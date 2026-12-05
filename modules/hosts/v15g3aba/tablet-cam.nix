let
  tabletCamVars = {
    TABLET_CAM_IP = "192.168.1.4";
    TABLET_CAM_SINK = "/dev/video10";
    TABLET_CAM_FACING = "front";
  };
in
{
  hosts.v15g3aba.home = {
    home.sessionVariables = tabletCamVars;
    systemd.user.sessionVariables = tabletCamVars;
  };
}
