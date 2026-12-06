{ ... }:
{
  home.libreoffice =
    {
      lib,
      config,
      ...
    }:
    {
      programs.libreoffice.enable = true;

      programs.yazi.settings = lib.mkIf config.programs.yazi.enable {
        opener.open_office = [
          {
            run = "libreoffice %s";
            desc = "Open with LibreOffice";
            orphan = true;
          }
        ];

        open.prepend_rules = [
          {
            mime = "application/{vnd.openxmlformats-officedocument.*,openxmlformats-officedocument.*,vnd.oasis.opendocument.*,oasis.opendocument.*,msword,vnd.ms-*}";
            use = "open_office";
          }
          {
            url = "*.{docx,doc,odt,xlsx,xls,ods,pptx,ppt,odp,rtf}";
            use = "open_office";
          }
        ];
      };
    };
}
