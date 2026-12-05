{
  lib,
  config,
  ...
}:
let
  openers = config.programs.yazi.settings.opener or { };
  existingOpeners = builtins.filter (name: openers ? ${name});

  imageOpeners = existingOpeners [
    "open_img"
    "open_gimp"
  ];
  pdfOpeners = existingOpeners [
    "open_document"
    "open_handwriting_rnote"
  ];
  csvOpeners = [
    "edit"
  ]
  ++ existingOpeners [
    "open_office"
    "open_tw"
  ];

  richPreview = ''piper -- rich -a none -L "$1"'';
in
{
  # Manager & Preview {{{
  mgr = {
    ratio = [
      1
      4
      3
    ];
    sort_by = "alphabetical";
    sort_reverse = false;
    sort_translit = true;
    linemode = "size";
  };

  preview = {
    max_width = 1920;
    max_height = 1080;
  };

  tasks = {
    preload_workers = 5;
    image_alloc = 536870912;
    image_bound = [
      0
      0
    ];
  };
  # }}}

  # Open Rules {{{
  open = {
    prepend_rules = lib.mkAfter (
      [
        {
          mime = "{trash/**,folder/trash}";
          use = [
            "open"
            "trash"
          ];
        }
        {
          mime = "application/wine-extension-ini";
          use = "edit";
        }
        {
          mime = "text/csv";
          use = csvOpeners;
        }
      ]
      ++ lib.optionals (imageOpeners != [ ]) [
        {
          mime = "image/*";
          use = imageOpeners;
        }
      ]
      ++ lib.optionals (pdfOpeners != [ ]) [
        {
          mime = "application/pdf";
          use = pdfOpeners;
        }
      ]
    );
  };
  # }}}

  # Previewers {{{
  plugin = {
    prepend_previewers = lib.mkAfter [
      {
        url = "*.rnote";
        run = "rnote";
      }
      {
        url = "*.svgz";
        run = "svgz";
      }
      {
        mime = "application/{openxmlformats-officedocument.*,oasis.opendocument.*,ms-*,msword}";
        run = "office";
      }
      {
        url = "*.docx";
        run = "office";
      }
      {
        mime = "image/djvu";
        run = "djvu";
      }
      {
        url = "*.{csv,md,rst,ipynb}";
        run = richPreview;
      }
      {
        mime = "application/json";
        run = richPreview;
      }
    ];
  };
  # }}}
}

# -- vim: fdm=marker fdl=0
