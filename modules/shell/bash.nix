{
  flake.modules.nixos.core'extras = {
    programs.bash = {
      enable = true;
      completion.enable = true;
      promptInit = ''
        PS1='\
        \[\e[92;1m\]\u@\h\[\e[0m\] \
        \[\e[94;1m\]\W\[\e[0m\] \
        \[\e[1;2m\]\$\[\e[0m\] \
        '
      '';
    };

    nixorcism.preserve.user.files = [".bash_history"];
  };
}
