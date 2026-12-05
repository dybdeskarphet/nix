{ ... }:
{
  home.avizo =
    { colors, rgba, ... }:
    {
      services.avizo = {
        enable = true;

        settings.default = {
          time = 1.5;
          y-offset = 0.5;
          x-offset = 0.5;
          border-radius = 10;
          border-width = 0;
          fade-in = 0.2;
          fade-out = 0.3;

          background = rgba 0.8 colors.primary;
          border-color = rgba 0.8 colors.outline;
          bar-fg-color = rgba 0.8 colors.background;
        };
      };
    };
}
