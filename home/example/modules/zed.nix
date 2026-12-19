{ pkgs, ... }:

{
  programs.zed-editor = {
    enable = true;
    # Keep ~/.config/zed/settings.json and tasks.json writable so UI changes
    # inside Zed persist cleanly without read-only Nix store symlink errors.
    mutableUserSettings = true;
    mutableUserTasks = true;

    # LSPs and debuggers on Zed's PATH so NixOS doesn't rely on dynamically
    # downloaded prebuilt binaries.
    extraPackages = with pkgs; [
      gopls
      delve
      nixd
      protols
      yaml-language-server
      basedpyright
      ruff
    ];

    extensions = [
      # Popular theme packs (with both dark and light variants)
      "catppuccin"
      "catppuccin-blur"
      "tokyo-night"
      "github-theme"
      "rose-pine-theme"
      "everforest"
      "kanagawa-themes"
      "zedokai"
      "nord"

      # Icon packs
      "catppuccin-icons"
      "vscode-icons"
      "material-icon-theme"

      # Languages matching the local dev stack
      "nix"
      "proto"
      "dockerfile"
      "sql"
      "toml"
      "make"
      "qml"
    ];

    userSettings = {
      session = {
        trust_all_worktrees = true;
      };
      minimap = {
        show = "always";
      };
      cursor_shape = "bar";
      cursor_blink = true;
      base_keymap = "VSCode";
      tab_size = 3;

      agent_servers = {
        codex-acp = {
          type = "registry";
        };
        github-copilot-cli = {
          type = "registry";
        };
      };
      edit_predictions = {
        provider = "copilot";
        mode = "eager";
      };

      # Follows the system light/dark mode toggled by theme-mode.sh
      # (Super+Shift+Space) via xdg-desktop-portal color-scheme.
      theme = {
        mode = "system";
        dark = "Catppuccin Espresso (Blur) [Heavy]";
        light = "Catppuccin Iced Latte (Blur) [Heavy]";
      };
      icon_theme = {
        mode = "system";
        dark = "Catppuccin Mocha";
        light = "Catppuccin Latte";
      };

      ui_font_family = "Inter";
      ui_font_size = 18;
      buffer_font_family = "JetBrains Mono";
      buffer_font_fallbacks = [ "Consolas" "Courier New" "monospace" ];
      buffer_font_size = 14;
      buffer_font_features = {
        calt = true;
      };

      autosave = {
        after_delay = {
          milliseconds = 1000;
        };
      };
      format_on_save = "on";

      git = {
        inline_blame = {
          enabled = true;
          delay_ms = 400;
        };
      };
      indent_guides = {
        enabled = true;
        coloring = "indent_aware";
        background_coloring = "disabled";
      };
      inlay_hints = {
        enabled = true;
        show_type_hints = true;
        show_parameter_hints = true;
        show_other_hints = true;
      };

      languages = {
        Go = {
          tab_size = 4;
          hard_tabs = true;
          format_on_save = "on";
          code_actions_on_format = {
            "source.organizeImports" = true;
          };
        };
        Python = {
          format_on_save = "on";
          formatter = [
            { code_action = "source.fixAll.ruff"; }
            { code_action = "source.organizeImports.ruff"; }
            { language_server = { name = "ruff"; }; }
          ];
        };
      };

      lsp = {
        gopls = {
          initialization_options = {
            staticcheck = true;
            gofumpt = true;
            usePlaceholders = true;
            completeUnimported = true;
            semanticTokens = true;
            analyses = {
              unusedparams = true;
              nilness = true;
              shadow = true;
              unusedwrite = true;
              useany = true;
            };
            hints = {
              assignVariableTypes = true;
              compositeLiteralFields = true;
              compositeLiteralTypes = true;
              constantValues = true;
              functionTypeParameters = true;
              parameterNames = true;
              rangeVariableTypes = true;
            };
          };
        };
      };

      project_panel = {
        dock = "left";
      };
      tabs = {
        file_icons = true;
        git_status = true;
      };
      terminal = {
        font_family = "JetBrainsMono Nerd Font Mono";
        blinking = "on";
        cursor_shape = "underline";
      };
      telemetry = {
        diagnostics = false;
        metrics = false;
      };
    };

    userTasks = [
      {
        label = "Go: Test all (-v -race)";
        command = "go";
        args = [ "test" "-v" "-race" "./..." ];
        cwd = "$ZED_WORKTREE_ROOT";
        use_new_terminal = false;
        allow_concurrent_runs = false;
        reveal = "always";
      }
      {
        label = "Go: Test current package (-v -race)";
        command = "go";
        args = [ "test" "-v" "-race" "." ];
        cwd = "$ZED_DIRNAME";
        use_new_terminal = false;
        allow_concurrent_runs = false;
        reveal = "always";
      }
      {
        label = "Go: Test current function (-v -race)";
        command = "go";
        args = [ "test" "-v" "-race" "-run" "^$ZED_SYMBOL$" "." ];
        cwd = "$ZED_DIRNAME";
        use_new_terminal = false;
        allow_concurrent_runs = false;
        reveal = "always";
      }
      {
        label = "Go: Benchmark current package";
        command = "go";
        args = [ "test" "-bench=." "-benchmem" "." ];
        cwd = "$ZED_DIRNAME";
        use_new_terminal = false;
        allow_concurrent_runs = false;
        reveal = "always";
      }
      {
        label = "Go: golangci-lint run";
        command = "golangci-lint";
        args = [ "run" "./..." ];
        cwd = "$ZED_WORKTREE_ROOT";
        use_new_terminal = false;
        allow_concurrent_runs = false;
        reveal = "always";
      }
      {
        label = "Go: mod tidy";
        command = "go";
        args = [ "mod" "tidy" ];
        cwd = "$ZED_WORKTREE_ROOT";
        use_new_terminal = false;
        allow_concurrent_runs = false;
        reveal = "always";
      }
      {
        label = "Docker: lazydocker";
        command = "lazydocker";
        use_new_terminal = true;
        allow_concurrent_runs = false;
        reveal = "always";
      }
      {
        label = "Postgres: pgcli";
        command = "pgcli";
        use_new_terminal = true;
        allow_concurrent_runs = false;
        reveal = "always";
      }
    ];
  };
}
