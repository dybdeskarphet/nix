{ colors, ... }:
{
  mgr = {
    cwd = {
      fg = colors.primary;
      bold = true;
    };
    border_symbol = " ";

    find_keyword = {
      fg = colors.error;
      bold = true;
      italic = true;
      underline = true;
    };
    find_position = {
      fg = colors.error;
      bold = true;
      italic = true;
    };

    marker_copied = {
      fg = colors.tertiary_container;
      bg = colors.tertiary_container;
    };
    marker_cut = {
      fg = colors.error;
      bg = colors.error;
    };
    marker_marked = {
      fg = colors.error;
      bg = colors.error;
    };
    marker_selected = {
      fg = colors.tertiary;
      bg = colors.tertiary;
    };

    count_copied = {
      fg = colors.on_tertiary_container;
      bg = colors.tertiary_container;
    };
    count_cut = {
      fg = colors.on_error;
      bg = colors.error;
    };
    count_selected = {
      fg = colors.on_primary;
      bg = colors.tertiary;
    };
  };

  indicator = {
    parent = {
      reversed = true;
    };
    current = {
      bold = true;
      reversed = true;
    };
    preview = {
      bold = true;
      reversed = true;
    };
    padding = {
      open = "";
      close = "";
    };
  };

  mode = {
    normal_main = {
      bg = "reset";
      fg = colors.primary;
      bold = true;
    };
    normal_alt = {
      bg = "reset";
      fg = colors.primary;
    };

    select_main = {
      bg = colors.secondary;
      fg = colors.on_secondary;
      bold = true;
    };
    select_alt = {
      bg = colors.surface_variant;
      fg = colors.on_surface_variant;
    };

    unset_main = {
      bg = colors.tertiary;
      fg = colors.on_tertiary;
      bold = true;
    };
    unset_alt = {
      bg = colors.surface_variant;
      fg = colors.on_surface_variant;
    };
  };

  pick = {
    border = {
      fg = colors.primary;
    };
    active = {
      fg = colors.tertiary;
      bold = true;
    };
    inactive = { };
  };

  input = {
    border = {
      fg = colors.primary;
    };
    value = {
      fg = colors.on_surface;
    };
  };

  cmp = {
    border = {
      fg = colors.primary;
      bg = colors.on_primary;
    };
  };

  tasks = {
    border = {
      fg = colors.primary;
    };
    title = { };
    hovered = {
      fg = colors.tertiary_fixed;
      underline = true;
    };
  };

  which = {
    cols = 3;
    mask = {
      bg = colors.surface_bright;
    };
    cand = {
      fg = colors.primary;
    };
    rest = {
      fg = colors.on_primary;
    };
    desc = {
      fg = colors.on_surface;
    };
    separator = " ▶ ";
    separator_style = {
      fg = colors.on_surface;
    };
  };

  help = {
    on = {
      fg = colors.on_surface;
    };
    run = {
      fg = colors.on_surface;
    };
    footer = {
      fg = colors.on_secondary;
      bg = colors.secondary;
    };
  };

  tabs = {
    active = {
      fg = colors.on_primary;
      bg = colors.primary;
      bold = true;
    };
    inactive = {
      fg = colors.primary_fixed;
      bg = colors.on_primary_fixed;
    };
    sep_inner = {
      open = "";
      close = "";
    };
    sep_outer = {
      open = "";
      close = "";
    };
  };

  status = {
    overall = { };
    sep_left = {
      open = "";
      close = "";
    };
    sep_right = {
      open = "";
      close = "";
    };

    progress_label = {
      bold = true;
    };
    progress_normal = {
      fg = colors.primary;
      bg = colors.surface_bright;
    };
    progress_error = {
      fg = colors.error;
      bg = colors.surface_bright;
    };

    perm_type = {
      fg = colors.outline;
    };
    perm_write = {
      fg = colors.tertiary_container;
    };
    perm_exec = {
      fg = colors.error;
    };
    perm_read = {
      fg = colors.tertiary_fixed_dim;
    };
    perm_sep = {
      fg = colors.primary_fixed_dim;
    };
  };

  filetype.rules = [
    {
      mime = "image/*";
      fg = colors.cyan;
    }
    {
      mime = "{audio,video}/*";
      fg = colors.yellow;
    }
    {
      mime = "application/{zip,rar,7z*,tar,gzip,xz,zstd,bzip*,lzma,compress,archive,cpio,arj,xar,ms-cab*}";
      fg = colors.red;
    }
    {
      mime = "application/{pdf,doc,rtf}";
      fg = colors.green;
    }
    {
      url = "*";
      is = "orphan";
      bg = colors.red;
    }
    {
      url = "*";
      is = "exec";
      fg = colors.on_error_container;
    }
    {
      url = "*";
      is = "dummy";
      bg = colors.red;
    }
    {
      url = "*/";
      is = "dummy";
      bg = colors.red;
    }
    {
      mime = "inode/{,x-}empty";
      fg = colors.red;
    }
    {
      url = "*";
      fg = colors.on_surface;
    }
    {
      url = "*/";
      fg = colors.surface_tint;
    }
  ];
}
