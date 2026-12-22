{
  flake.modules.nixos.programs'keepassxc = {
    hm.programs.keepassxc = {
      enable = true;

      settings = {
        General = {
          ConfigVersion = 2;
          AutoReloadOnChange = true;
          AutoSaveAfterEveryChange = true;
          AutoSaveOnExit = true;
          BackupBeforeSave = true;
          SingleInstance = true;
        };

        GUI = {
          ColorPasswords = true;
          MinimizeToTray = true;
          MonospaceNotes = true;
          ShowTrayIcon = true;
          TrayIconAppearance = "colorful";
        };

        Security = {
          ClearClipboard = true;
          ClearClipboardTimeout = 30;
          LockDatabaseIdle = true;
          LockDatabaseIdleSeconds = 300;
          LockDatabaseMinimize = false;
        };
      };
    };

    nixorcism.preserve.user.directories = [".keepass"];
  };
}
