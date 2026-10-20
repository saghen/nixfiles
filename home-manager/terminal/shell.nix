{
  config,
  pkgs,
  ...
}:
{
  # for krew
  home.sessionPath = [ "${config.home.sessionVariables.KREW_ROOT}/bin" ];

  programs = {
    # Fish enables this by default for autocomplete but it adds +4s to build
    man.generateCaches = false;
    fish = {
      enable = true;
      functions = {
        fish_greeting = "";
        starship_transient_prompt_func = "starship module directory && starship module character";

        l = "eza";
        n = "nvim";

        jcu = "journalctl --user -xeu";
        jc = "journalctl -xeu";
        hibernate = "systemctl hibernate";

        # kubectl
        k = "kubectl";
        kx = "kubectx";
        kn = "kubens";
        kg = "kubectl get";
        kd = "kubectl describe";
        kdel = "kubectl delete";

        kgp = "kubectl get pod";
        kgpw = "kubectl get pod -w";
        kgpy = "kubectl get pod -o yaml";
        kdp = "kubectl describe pod";
        kdelp = "kubectl delete pod";

        kgs = "kubectl get services";
        kgsy = "kubectl get services -o yaml";
        kds = "kubectl describe service";
        kdels = "kubectl delete service";

        kgr = "kubectl get replicaset";
        kgry = "kubectl get replicaset -o yaml";
        kdr = "kubectl describe replicaset";
        kdelr = "kubectl delete replicaset";

        kgd = "kubectl get deployment";
        kgdy = "kubectl get deployment -o yaml";
        kdd = "kubectl describe deployment";
        kdeld = "kubectl delete deployment";

        kgss = "kubectl get statefulset";
        kgssy = "kubectl get statefulset -o yaml";
        kdss = "kubectl describe statefulset";
        kdelss = "kubectl delete statefulset";

        kgcm = "kubectl get configmap";
        kgcmy = "kubectl get configmap -o yaml";
        kdcm = "kubectl describe configmap";
        kdelcm = "kubectl delete configmap";

        kl = "kubectl logs";
        klf = "kubectl logs -f";
        klc = "kubectl logs --container";
        klfc = "kubectl logs -f --container";

        kubectl = "kubecolor $argv";

        # nix
        nd = "nix develop";
        nos = "nh os switch";
        nob = "nh os boot";
        nr = "nix run nixpkgs#$argv[1] $argv[2..-1]";
        ns = "nix-shell --run fish $argv";
        nsp = "nix-shell --run fish -p $argv";
        nb = "nix build nixpkgs#$argv";
        nbp = "nix-build -E 'with import <nixpkgs> {}; callPackage ./default.nix {}' $argv";

        npr = "npm run --silent $argv";
        pnpr = "pnpm run --silent $argv";

        # `ai reset last commit` -> fills next prompt with command
        # `ai what is nix` -> outputs the answer
        # `cat err.log | ai why` -> pipe into it
        ai = ''
          if not set -q argv[1]
              echo "usage: ai <prompt>" >&2
              return 1
          end
          set -l prompt "$argv"

          # command substitutions don't receive the function's stdin, so read it here
          if not isatty stdin; and read -z piped
              set prompt "$prompt"\n\n"Piped input:"\n"$piped"
          end
          set -l out
          set -l errlog (mktemp)

          # model occasionally ends without any text, so retry once
          for attempt in 1 2
              set out (${pkgs.llm-agents.pi}/bin/pi -p --offline --no-session --no-extensions -e builtin:mcp \
                  -e $HOME/code/personal/pi-config/extensions/atuin.ts \
                  --tools 'read,grep,find,ls,mcp__atuin__*' \
                  --model openrouter/deepseek/deepseek-v4.1-flash --thinking low \
                  --system-prompt $HOME/code/personal/pi-config/ai.md \
                  -- $prompt </dev/null 2>$errlog | string collect)
              test -n "$out"; and break
          end

          # ouptut errors
          if test -z "$out"
              echo "ai: no response" >&2
              # skip pi's warning about an unmatched model pattern in its settings
              string match -v '*No models match*' <$errlog >&2
              rm $errlog
              return 1
          end
          rm $errlog

          # first code block is prefilled into next prompt, skip
          set -l block_regex '```[^\n]*\n([\s\S]*?)\n```'
          set -g __ai_next_cmd (string match -r $block_regex -- $out)[2]
          set -l text (string replace -r ":\s*\n$block_regex" . -- $out | string collect)
          set text (string replace -r $block_regex "" -- $text | string trim | string collect)

          test -n "$text"; and echo $text | ${pkgs.glow}/bin/glow -s ~/.config/glow/style.json -w (math "min($COLUMNS, 100)") -
        '';
      };
      shellAbbrs = {
        cd = "z";
        e = "exit";
      };
      interactiveShellInit = ''
        # Use backward-kill-bigword to act like W in vim
        bind \b backward-kill-word
        bind \t complete-and-search

        # prefill the command suggested by `ai` into the next prompt. Defined here since
        # autoloaded functions don't register event handlers until they're first called
        function _ai_prefill_next --on-event fish_prompt
            set -q __ai_next_cmd[1]; or return
            commandline -r -- $__ai_next_cmd
            set -e __ai_next_cmd
        end

        # use fish for nix shells
        ${pkgs.any-nix-shell}/bin/any-nix-shell fish | source
      '';
      plugins = with pkgs.fishPlugins; [
        {
          name = "autopair";
          src = autopair.src;
        }
        # text expansions such as .., !! and others
        {
          name = "puffer";
          src = puffer.src;
        }
      ];
    };

    # sqlite history
    atuin = {
      enable = true;
      flags = [ "--disable-up-arrow" ];
      daemon.enable = true;
      settings = {
        style = "compact";
        enter_accept = true;
        pty_proxy.enabled = true;
      };
    };

    # prompt
    starship = {
      enable = true;
      enableTransience = true;
      settings = {
        add_newline = true;

        format = "$username$hostname$directory$cmd_duration$nix_shell$python$line_break$character";
        character = {
          success_symbol = "[~>](green)";
          error_symbol = "[~>](blue)";
        };
        directory.style = "blue";
        cmd_duration = {
          format = "[$duration]($style) ";
          style = "yellow";
        };
        nix_shell.symbol = " ";
        python = {
          symbol = " ";
          format = "[$virtualenv]($style) ";
          style = "bright-black";
        };
      };
    };
  };
}
