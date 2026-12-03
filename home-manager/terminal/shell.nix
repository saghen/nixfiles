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

        l = "eza $argv";
        n = "nvim $argv";

        jcu = "journalctl --user -xeu $argv";
        jc = "journalctl -xeu $argv";
        hibernate = "systemctl hibernate";

        # kubectl
        k = "kubectl $argv";
        kx = "kubectx $argv";
        kn = "kubens $argv";
        kg = "kubectl get $argv";
        kd = "kubectl describe $argv";
        kdel = "kubectl delete $argv";

        kgp = "kubectl get pod $argv";
        kgpw = "kubectl get pod -w $argv";
        kgpy = "kubectl get pod -o yaml $argv";
        kdp = "kubectl describe pod $argv";
        kdelp = "kubectl delete pod $argv";

        kgs = "kubectl get services $argv";
        kgsy = "kubectl get services -o yaml $argv";
        kds = "kubectl describe service $argv";
        kdels = "kubectl delete service $argv";

        kgr = "kubectl get replicaset $argv";
        kgry = "kubectl get replicaset -o yaml $argv";
        kdr = "kubectl describe replicaset $argv";
        kdelr = "kubectl delete replicaset $argv";

        kgd = "kubectl get deployment $argv";
        kgdy = "kubectl get deployment -o yaml $argv";
        kdd = "kubectl describe deployment $argv";
        kdeld = "kubectl delete deployment $argv";

        kgss = "kubectl get statefulset $argv";
        kgssy = "kubectl get statefulset -o yaml $argv";
        kdss = "kubectl describe statefulset $argv";
        kdelss = "kubectl delete statefulset $argv";

        kgcm = "kubectl get configmap $argv";
        kgcmy = "kubectl get configmap -o yaml $argv";
        kdcm = "kubectl describe configmap $argv";
        kdelcm = "kubectl delete configmap $argv";

        kl = "kubectl logs $argv";
        klf = "kubectl logs -f $argv";
        klc = "kubectl logs --container $argv";
        klfc = "kubectl logs -f --container $argv";

        kubectl = "kubecolor $argv";

        # nix
        nd = "nix develop $argv";
        nos = "nh os switch $argv";
        nob = "nh os boot $argv";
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
                  --thinking low \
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

          test -n "$text"; and echo $text | ${pkgs.bat}/bin/bat -l markdown -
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
