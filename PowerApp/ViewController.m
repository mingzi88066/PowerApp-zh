//
//  ViewController.m
//  PowerApp
//
//  Modified by David Teddy, II on 11/19/2023.
//  Copyright © Since 2014 David Teddy, II (Dave1482). All rights reserved.
//

#import "ViewController.h"
#include <stdio.h>
#include <stdlib.h>
#include <spawn.h>
#include <dlfcn.h>

@interface ViewController ()

@end

@implementation ViewController
@synthesize navBar;
@synthesize rightButton;
@synthesize rebootButton;
@synthesize shutdownButton;
@synthesize softRebootButton;
@synthesize respringButton;
@synthesize safeButton;
@synthesize nonButton;
@synthesize uicButton;
@synthesize exitButton;

NSString *cydiaPath = @"/Applications/Cydia.app/Cydia";
NSString *sileoPath = @"/Applications/Sileo.app/Info.plist";
NSString *zebraPath = @"/Applications/Zebra.app/Info.plist";
NSString *installerPath = @"/Applications/Installer.app/Info.plist";

#define _POSIX_SPAWN_DISABLE_ASLR 0x0100
#define _POSIX_SPAWN_ALLOW_DATA_EXEC 0x2000

extern char **environ;
char *rebootChar;
char *shutdownChar;
char *ldRunChar;
- (UIBarPosition)positionForBar:(id<UIBarPositioning>)bar {
  return UIBarPositionTopAttached;
}

- (void)viewDidLoad {
  [super viewDidLoad];
  
  
  customRedBorderColor = [UIColor colorWithRed:1.0 green:0.0 blue:0.0 alpha:1];
  customGreenBorderColor = [UIColor colorWithRed:0.0 green:1.0 blue:0.0 alpha:1];
  customBlueBorderColor = [UIColor colorWithRed:0.0 green:123.0/256.0 blue:1.0 alpha:1];
  
  [self colorMe];
  
  rebootButton.layer.cornerRadius = 15;
  shutdownButton.layer.cornerRadius = 15;
  softRebootButton.layer.cornerRadius = 15;
  respringButton.layer.cornerRadius = 15;
  safeButton.layer.cornerRadius = 15;
  nonButton.layer.cornerRadius = 15;
  uicButton.layer.cornerRadius = 15;
  exitButton.layer.cornerRadius = 15;
  respringButton.titleLabel.textAlignment = NSTextAlignmentCenter;
  safeButton.titleLabel.textAlignment = NSTextAlignmentCenter;
  nonButton.titleLabel.textAlignment = NSTextAlignmentCenter;
  uicButton.titleLabel.textAlignment = NSTextAlignmentCenter;
  softRebootButton.titleLabel.textAlignment = NSTextAlignmentCenter;
  exitButton.titleLabel.textAlignment = NSTextAlignmentCenter;
  NSArray *jbCheck = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:@"/etc" error:nil];
  NSString *etcItem;
  NSString *jbItem;
  for (etcItem in jbCheck)
  {
      if ([etcItem containsString:@".installed-chimera"]) {
        jbItem = etcItem;
        break;
      } else {
        jbItem = @"noChimera";
      }
  }
  if ([[NSFileManager defaultManager] fileExistsAtPath:@"/odyssey/jailbreakd.plist"] ||
      [[NSFileManager defaultManager] fileExistsAtPath:@"/taurine/jailbreakd.plist"] ||
      [[NSFileManager defaultManager] fileExistsAtPath:@"/chimera/jailbreakd.plist"]
      ){
    [softRebootButton setTitle:@"软重启" forState:UIControlStateNormal];
  } else {
    if ([[NSFileManager defaultManager] fileExistsAtPath:@"/.installed_odyssey"] ||
        [[NSFileManager defaultManager] fileExistsAtPath:[NSString stringWithFormat:@"/etc/%@", jbItem]] ||
        [[NSFileManager defaultManager] fileExistsAtPath:@"/.bootstrapped_electra"]
        ){
          [softRebootButton setTitle:@"ldRun" forState:UIControlStateNormal];
        } else {
          [softRebootButton setTitle:@"软重启" forState:UIControlStateNormal];
        }
  }
  
  [nonButton setTitle:@"非\nSubstrate 模式" forState:UIControlStateNormal];
  [uicButton setTitle:@"刷新\n缓存" forState:UIControlStateNormal];
  [exitButton setTitle:@"退出\nPowerApp" forState:UIControlStateNormal];
  if ([[NSFileManager defaultManager] fileExistsAtPath:@"/usr/lib/libsubstitute.dylib"]){
    [safeButton setTitle:@"Substrate\n安全模式" forState:UIControlStateNormal];
    [nonButton setTitle:@"Substitute\n安全模式" forState:UIControlStateNormal];
  }
  [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(colorMe) name:NSUserDefaultsDidChangeNotification object:nil];
}

void run_cmd(char *cmd)
{
  rebootChar = "kill 1";
  shutdownChar = "halt";
  ldRunChar = "ldRun";
  
  // UNTESTED BEGIN
  if (strcmp(cmd, rebootChar) || strcmp(cmd, shutdownChar) || strcmp(cmd, ldRunChar)) {
    setgid(0);
    setuid(0);
  } else {
    setgid(501);
    setuid(501);
  }
  // UNTESTED END
  /* ORIGINAL BEGIN
  if (cmd != rebootChar && cmd != shutdownChar && cmd != ldRunChar) {
    setgid(501);
    setuid(501);
  }
     ORIGINAL END */
  pid_t pid;
  char *argv[] = {"sh", "-c", cmd, NULL};
  int status;
  status = posix_spawn(&pid, "/bin/sh", NULL, NULL, (char* const*)argv, environ);
  if (status == 0) {
    printf("Child pid: %i\n", pid);
    if (waitpid(pid, &status, 0) != -1) {
      printf("Child exited with status %i\n", status);
    } else {
      perror("waitpid");
    }
  } else {
    printf("posix_spawn: %s\n", strerror(status));
  }
}

- (IBAction)changelogButtonPressed {
  if (self.changelogViewController) {
    [self presentViewController:self.changelogViewController animated:YES completion:nil];
  }
}

- (IBAction)settingsButtonPressed {
  if (self.settingsViewController) {
    [self presentViewController:self.settingsViewController animated:YES completion:nil];
  }
}

- (IBAction)rebootButtonPressed {
  if([[NSUserDefaults standardUserDefaults] boolForKey:@"alertSwitch.enabled"] == YES){
    UIAlertController *alertRebootBtn1 = [UIAlertController alertControllerWithTitle:@"确定吗？" message:@"即将重启设备。\n\n继续？" preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *noRebootBtn1 = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {}];
    UIAlertAction *yesRebootBtn1 = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
      setuid(0);
      setgid(0);
      run_cmd("kill 1");
    }];
    [alertRebootBtn1 addAction:noRebootBtn1];
    [alertRebootBtn1 addAction:yesRebootBtn1];
    [self presentViewController:alertRebootBtn1 animated:YES completion:nil];
  } else {
    setuid(0);
    setgid(0);
    run_cmd("kill 1");
    
  }

}

- (IBAction)shutdownButtonPressed {
  if([[NSUserDefaults standardUserDefaults] boolForKey:@"alertSwitch.enabled"] == YES){
    UIAlertController *alertShutdownBtn1 = [UIAlertController alertControllerWithTitle:@"确定吗？" message:@"即将关机。\n\n继续？" preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *noShutdownBtn1 = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {}];
    UIAlertAction *yesShutdownBtn1 = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
      setuid(0);
      setgid(0);
      run_cmd("halt");
    }];
    [alertShutdownBtn1 addAction:noShutdownBtn1];
    [alertShutdownBtn1 addAction:yesShutdownBtn1];
    [self presentViewController:alertShutdownBtn1 animated:YES completion:nil];
  } else {
    setuid(0);
    setgid(0);
    run_cmd("halt");
  }

}

- (IBAction)softRebootButtonPressed {
  if ([softRebootButton.titleLabel.text isEqualToString:@"ldRun"]){
    if([[NSUserDefaults standardUserDefaults] boolForKey:@"alertSwitch.enabled"] == YES){
      if ([[NSFileManager defaultManager] fileExistsAtPath:@"/usr/bin/ldRun"]){
        UIAlertController *alertRespringBtn1 = [UIAlertController alertControllerWithTitle:@"确定吗？" message:@"将运行 ldRun 执行 ldrestart。这会关闭所有应用！\n\n继续？" preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction *noRespringBtn1 = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {}];
        UIAlertAction *yesRespringBtn1 = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
          setuid(0);
          setgid(0);
          run_cmd("ldRun");
        }];
        [alertRespringBtn1 addAction:noRespringBtn1];
        [alertRespringBtn1 addAction:yesRespringBtn1];
        [self presentViewController:alertRespringBtn1 animated:YES completion:nil];
      } else {
        NSFileManager *fileManager = [NSFileManager defaultManager];
        UIAlertController *alertMissingLD = [UIAlertController alertControllerWithTitle:@"无法执行 ldrestart" message:@"设备缺少 \"ldRun\" 插件（com.midnightchips.ldrun），无法成功执行 \"ldrestart\"。\n\n要用 \"killall\" 注销，还是打开软件源应用？" preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction *yesCydiaPkgBtn = [UIAlertAction actionWithTitle:@"Cydia" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
          [[UIApplication sharedApplication] openURL:[NSURL URLWithString: @"cydia://url/https://cydia.saurik.com/api/share#?source=https://repo.packix.com/&package=com.midnightchips.ldrun"] options:@{} completionHandler:nil];
        }];
        UIAlertAction *yesSileoPkgBtn = [UIAlertAction actionWithTitle:@"Sileo" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
          [[UIApplication sharedApplication] openURL:[NSURL URLWithString: @"sileo://package/com.midnightchips.ldrun"] options:@{} completionHandler:nil];
        }];
        UIAlertAction *yesZebraPkgBtn = [UIAlertAction actionWithTitle:@"Zebra" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
          [[UIApplication sharedApplication] openURL:[NSURL URLWithString: @"zbra://packages/com.midnightchips.ldrun"] options:@{} completionHandler:nil];
        }];
        UIAlertAction *yesInstallerPkgBtn = [UIAlertAction actionWithTitle:@"Installer" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
          [[UIApplication sharedApplication] openURL:[NSURL URLWithString: @"installer://show/bundleid=com.midnightchips.ldrun"] options:@{} completionHandler:nil];
        }];
        UIAlertAction *yesLDBtn1 = [UIAlertAction actionWithTitle:@"注销" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
          run_cmd("killall -9 SpringBoard");
        }];
        UIAlertAction *noLDBtn1 = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {}];
        if ([fileManager fileExistsAtPath:cydiaPath]) {
          [alertMissingLD addAction:yesCydiaPkgBtn];
        }
        if ([fileManager fileExistsAtPath:sileoPath]) {
          [alertMissingLD addAction:yesSileoPkgBtn];
        }
        if ([fileManager fileExistsAtPath:zebraPath]) {
          [alertMissingLD addAction:yesZebraPkgBtn];
        }
        if ([fileManager fileExistsAtPath:installerPath]) {
          [alertMissingLD addAction:yesInstallerPkgBtn];
        }
        [alertMissingLD addAction:yesLDBtn1];
        [alertMissingLD addAction:noLDBtn1];
        [self presentViewController:alertMissingLD animated:YES completion:nil];
      }
    } else {
      [self ldRunButtonCheck];
    }
  } else {
    if([[NSUserDefaults standardUserDefaults] boolForKey:@"alertSwitch.enabled"] == YES){
      UIAlertController *alertSoftRebootButton1 = [UIAlertController alertControllerWithTitle:@"确定吗？" message:@"即将重启设备，但越狱通常会保留。\n\n继续？" preferredStyle:UIAlertControllerStyleAlert];
      UIAlertAction *noSoftRebootBtn1 = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {}];
      UIAlertAction *yesSoftRebootBtn1 = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
          run_cmd("launchctl reboot userspace");
      }];
      [alertSoftRebootButton1 addAction:noSoftRebootBtn1];
      [alertSoftRebootButton1 addAction:yesSoftRebootBtn1];
      [self presentViewController:alertSoftRebootButton1 animated:YES completion:nil];
    } else {
        run_cmd("launchctl reboot userspace");
    }
  }
}

- (IBAction)respringButtonPressed {
  long btnControlValue = [[NSUserDefaults standardUserDefaults] integerForKey:@"btnControl"];
  if([[NSUserDefaults standardUserDefaults] boolForKey:@"alertSwitch.enabled"] == YES){
    UIAlertController *alertRespringBtn1 = [UIAlertController alertControllerWithTitle:@"确定吗？" message:@"即将注销设备。这会关闭所有应用！\n\n继续？" preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *noRespringBtn1 = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {}];
    UIAlertAction *yesRespringBtn1 = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
      switch (btnControlValue)
      {
         case 0:
          run_cmd("killall -9 SpringBoard");
          break;
         case 1:
          [self sbreloadCheck];
          break;
        case 2:
          [self ldRunCheck];
          break;
         default:
          run_cmd("killall -9 SpringBoard");
         break;
      }
    }];
    [alertRespringBtn1 addAction:noRespringBtn1];
    [alertRespringBtn1 addAction:yesRespringBtn1];
    [self presentViewController:alertRespringBtn1 animated:YES completion:nil];
  } else {
    switch (btnControlValue)
    {
       case 0:
        run_cmd("killall -9 SpringBoard");
        break;
       case 1:
        [self sbreloadCheck];
        break;
       case 2:
        [self ldRunCheck];
        break;
       default:
        run_cmd("killall -9 SpringBoard");
       break;
    }
  }
}

- (IBAction)safeModeButtonPressed {
  if([[NSUserDefaults standardUserDefaults] boolForKey:@"alertSwitch.enabled"] == YES){
    UIAlertController *alertSafemodeBtn1;
    if ([[NSFileManager defaultManager] fileExistsAtPath:@"/usr/lib/libsubstitute.dylib"]){
      alertSafemodeBtn1 = [UIAlertController alertControllerWithTitle:@"确定吗？" message:@"你已安装 Substrate，此操作只会注销设备。这会关闭所有应用！\n\n继续？" preferredStyle:UIAlertControllerStyleAlert];
    } else {
      alertSafemodeBtn1 = [UIAlertController alertControllerWithTitle:@"确定吗？" message:@"即将把系统置入安全模式。这会关闭所有应用！\n\n继续？" preferredStyle:UIAlertControllerStyleAlert];
    }
    UIAlertAction *noSafeBtn1 = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {}];
    UIAlertAction *yesSafeBtn1 = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
      run_cmd("touch /var/mobile/Library/Preferences/com.saurik.mobilesubstrate.dat; killall SpringBoard");
    }];
    [alertSafemodeBtn1 addAction:noSafeBtn1];
    [alertSafemodeBtn1 addAction:yesSafeBtn1];
    [self presentViewController:alertSafemodeBtn1 animated:YES completion:nil];
  } else {
    run_cmd("touch /var/mobile/Library/Preferences/com.saurik.mobilesubstrate.dat; killall SpringBoard");
  }
}

- (IBAction)nonMobileSubstrateModeButtonPressed {
  if([[NSUserDefaults standardUserDefaults] boolForKey:@"alertSwitch.enabled"] == YES){
    UIAlertController *alertNonTweakBtn1;
    if ([[NSFileManager defaultManager] fileExistsAtPath:@"/usr/lib/libsubstitute.dylib"]){
      alertNonTweakBtn1 = [UIAlertController alertControllerWithTitle:@"确定吗？" message:@"此操作会将系统置入非 Substitute 模式（即安全模式）！\n\n继续？" preferredStyle:UIAlertControllerStyleAlert];
    } else {
      alertNonTweakBtn1 = [UIAlertController alertControllerWithTitle:@"确定吗？" message:@"在安全模式下使用会把系统置入非 MobileSubstrate 模式；在其他模式下则会进入安全模式。这会终止所有进程！\n\n继续？" preferredStyle:UIAlertControllerStyleAlert];
    }
    UIAlertAction *noTweakBtn1 = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {}];
    UIAlertAction *yesTweakBtn1 = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
      run_cmd("killall -SEGV SpringBoard");
    }];
    [alertNonTweakBtn1 addAction:noTweakBtn1];
    [alertNonTweakBtn1 addAction:yesTweakBtn1];
    [self presentViewController:alertNonTweakBtn1 animated:YES completion:nil];
  } else {
    run_cmd("killall -SEGV SpringBoard");
  }
}

- (IBAction)refreshCacheButtonPressed {
  if([[NSUserDefaults standardUserDefaults] boolForKey:@"alertSwitch.enabled"] == YES){
    UIAlertController *alertRefreshButton1 = [UIAlertController alertControllerWithTitle:@"确定吗？" message:@"将刷新主屏幕，让新安装的应用立即显示，无需注销。这会短暂卡住主屏幕（完成后请退出本应用）！\n\n继续？" preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *noRefreshBtn1 = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {}];
    UIAlertAction *yesRefreshBtn1 = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
        run_cmd("uicache --all");
    }];
    [alertRefreshButton1 addAction:noRefreshBtn1];
    [alertRefreshButton1 addAction:yesRefreshBtn1];
    [self presentViewController:alertRefreshButton1 animated:YES completion:nil];
  } else {
      run_cmd("uicache --all");
  }
}

- (IBAction)exitButtonPressed {
  if([[NSUserDefaults standardUserDefaults] boolForKey:@"alertSwitch.enabled"] == YES){
    UIAlertController *alertExitButton1 = [UIAlertController alertControllerWithTitle:@"确定吗？" message:@"只会关闭 PowerApp，想省着点用 Home 键的话很有用。\n\n继续？" preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *noExitBtn1 = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {}];
    UIAlertAction *yesExitBtn1 = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
      exit(0);
    }];
    [alertExitButton1 addAction:noExitBtn1];
    [alertExitButton1 addAction:yesExitBtn1];
    [self presentViewController:alertExitButton1 animated:YES completion:nil];

  } else {
    exit(0);
  }
}

- (void)colorMe {
  // UNTESTED BEGIN
  long btnControlValue = [[NSUserDefaults standardUserDefaults] integerForKey:@"btnControl"];
  switch (btnControlValue)
    {
      case 0:
        [respringButton setTitle:@"注销\n(\"killall\")" forState:UIControlStateNormal];
        break;
      case 1:
        [respringButton setTitle:@"注销\n(\"sbreload\")" forState:UIControlStateNormal];
        break;
      case 2:
        [respringButton setTitle:@"注销\n(\"ldrestart\")" forState:UIControlStateNormal];
        break;
      default:
        [respringButton setTitle:@"注销" forState:UIControlStateNormal];
        break;
    }
  // UNTESTED END
  int borderW = (int)[[NSUserDefaults standardUserDefaults] integerForKey:@"borderControl"];
  if (borderW == 3){
    borderW = borderW * 3;
  } else if (borderW == 2){
    borderW = borderW + 1;
  }
  rebootButton.layer.borderWidth = borderW;
  shutdownButton.layer.borderWidth = borderW;
  softRebootButton.layer.borderWidth = borderW;
  respringButton.layer.borderWidth = borderW;
  safeButton.layer.borderWidth = borderW;
  nonButton.layer.borderWidth = borderW;
  uicButton.layer.borderWidth = borderW;
  exitButton.layer.borderWidth = borderW;
  if (borderW > 0) {
    rebootButton.layer.borderColor = customRedBorderColor.CGColor;
    shutdownButton.layer.borderColor = customRedBorderColor.CGColor;
    softRebootButton.layer.borderColor = customBlueBorderColor.CGColor;
    respringButton.layer.borderColor = customBlueBorderColor.CGColor;
    safeButton.layer.borderColor = customBlueBorderColor.CGColor;
    nonButton.layer.borderColor = customBlueBorderColor.CGColor;
    uicButton.layer.borderColor = customGreenBorderColor.CGColor;
    exitButton.layer.borderColor = customGreenBorderColor.CGColor;
  } else {
    rebootButton.layer.borderColor = nil;
    shutdownButton.layer.borderColor = nil;
    softRebootButton.layer.borderColor = nil;
    respringButton.layer.borderColor = nil;
    safeButton.layer.borderColor = nil;
    nonButton.layer.borderColor = nil;
    uicButton.layer.borderColor = nil;
    exitButton.layer.borderColor = nil;
  }
  if (@available(iOS 13, *)){
    switch ([[NSUserDefaults standardUserDefaults] integerForKey:@"lightControl"]){
      case 0:
        self.overrideUserInterfaceStyle = UIUserInterfaceStyleLight;
        self.view.backgroundColor = [UIColor whiteColor];
        navBar.barTintColor = [UIColor whiteColor];
        navBar.titleTextAttributes = @{NSForegroundColorAttributeName : [UIColor blackColor]};
        break;
      case 1:
        self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
        self.view.backgroundColor = [UIColor blackColor];
        navBar.barTintColor = [UIColor blackColor];
        navBar.titleTextAttributes = @{NSForegroundColorAttributeName : [UIColor whiteColor]};
        break;
      case 2:
        self.overrideUserInterfaceStyle = UIUserInterfaceStyleUnspecified;
        if( self.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark ){
          [self setNeedsStatusBarAppearanceUpdate];
          self.view.backgroundColor = [UIColor blackColor];
          navBar.barTintColor = [UIColor blackColor];
          navBar.titleTextAttributes = @{NSForegroundColorAttributeName : [UIColor whiteColor]};
        } else {
          self.view.backgroundColor = [UIColor whiteColor];
          navBar.barTintColor = [UIColor whiteColor];
          navBar.titleTextAttributes = @{NSForegroundColorAttributeName : [UIColor blackColor]};
        }
        break;
      default:
        if([[NSUserDefaults standardUserDefaults] boolForKey:@"lightSwitch"] == YES){
          self.view.backgroundColor = [UIColor whiteColor];
          navBar.barTintColor = [UIColor whiteColor];
          navBar.titleTextAttributes = @{NSForegroundColorAttributeName : [UIColor blackColor]};
        } else {
          self.view.backgroundColor = [UIColor blackColor];
          navBar.barTintColor = [UIColor blackColor];
          navBar.titleTextAttributes = @{NSForegroundColorAttributeName : [UIColor whiteColor]};
        }
        break;
    }
  } else {
    if([[NSUserDefaults standardUserDefaults] boolForKey:@"lightSwitch"] == YES){
      self.view.backgroundColor = [UIColor whiteColor];
      navBar.barTintColor = [UIColor whiteColor];
      navBar.titleTextAttributes = @{NSForegroundColorAttributeName : [UIColor blackColor]};
    } else {
      self.view.backgroundColor = [UIColor blackColor];
      navBar.barTintColor = [UIColor blackColor];
      navBar.titleTextAttributes = @{NSForegroundColorAttributeName : [UIColor whiteColor]};
    }
  }
}

- (void) ldRunCheck {
  if ([[NSFileManager defaultManager] fileExistsAtPath:@"/usr/bin/ldRun"]){
    setuid(0);
    setgid(0);
    run_cmd("ldRun");
  } else {
    UIAlertController *alertMissingLD = [UIAlertController alertControllerWithTitle:@"无法执行 ldrestart" message:@"设备缺少 \"ldRun\" 插件（com.midnightchips.ldrun），无法成功执行 \"ldrestart\"。\n\n要把注销方式改为 \"killall\" 并立即注销吗？" preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *noLDBtn1 = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {}];
    UIAlertAction *yesLDBtn1 = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
      NSUserDefaults *preferences = [NSUserDefaults standardUserDefaults];
      [preferences setInteger:0 forKey:@"btnControl"];
      [preferences synchronize];
      run_cmd("killall -9 SpringBoard");
    }];
    [alertMissingLD addAction:noLDBtn1];
    [alertMissingLD addAction:yesLDBtn1];
    [self presentViewController:alertMissingLD animated:YES completion:nil];
  }

}

- (void) ldRunButtonCheck {
  if ([[NSFileManager defaultManager] fileExistsAtPath:@"/usr/bin/ldRun"]){
    setuid(0);
    setgid(0);
    run_cmd("ldRun");
  } else {
    NSFileManager *fileManager = [NSFileManager defaultManager];
    UIAlertController *alertMissingLD = [UIAlertController alertControllerWithTitle:@"无法执行 ldrestart" message:@"设备缺少 \"ldRun\" 插件（com.midnightchips.ldrun），无法成功执行 \"ldrestart\"。\n\n要用 \"killall\" 注销，还是打开软件源应用？" preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *yesCydiaPkgBtn = [UIAlertAction actionWithTitle:@"Cydia" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
      [[UIApplication sharedApplication] openURL:[NSURL URLWithString: @"cydia://url/https://cydia.saurik.com/api/share#?source=https://repo.packix.com/&package=com.midnightchips.ldrun"] options:@{} completionHandler:nil];
    }];
    UIAlertAction *yesSileoPkgBtn = [UIAlertAction actionWithTitle:@"Sileo" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
      [[UIApplication sharedApplication] openURL:[NSURL URLWithString: @"sileo://package/com.midnightchips.ldrun"] options:@{} completionHandler:nil];
    }];
    UIAlertAction *yesZebraPkgBtn = [UIAlertAction actionWithTitle:@"Zebra" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
      [[UIApplication sharedApplication] openURL:[NSURL URLWithString: @"zbra://packages/com.midnightchips.ldrun"] options:@{} completionHandler:nil];
    }];
    UIAlertAction *yesInstallerPkgBtn = [UIAlertAction actionWithTitle:@"Installer" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
      [[UIApplication sharedApplication] openURL:[NSURL URLWithString: @"installer://show/bundleid=com.midnightchips.ldrun"] options:@{} completionHandler:nil];
    }];
    UIAlertAction *yesLDBtn1 = [UIAlertAction actionWithTitle:@"注销" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
      run_cmd("killall -9 SpringBoard");
    }];
    UIAlertAction *noLDBtn1 = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {}];
    if ([fileManager fileExistsAtPath:cydiaPath]) {
      [alertMissingLD addAction:yesCydiaPkgBtn];
    }
    if ([fileManager fileExistsAtPath:sileoPath]) {
      [alertMissingLD addAction:yesSileoPkgBtn];
    }
    if ([fileManager fileExistsAtPath:zebraPath]) {
      [alertMissingLD addAction:yesZebraPkgBtn];
    }
    if ([fileManager fileExistsAtPath:installerPath]) {
      [alertMissingLD addAction:yesInstallerPkgBtn];
    }
    [alertMissingLD addAction:yesLDBtn1];
    [alertMissingLD addAction:noLDBtn1];
    [self presentViewController:alertMissingLD animated:YES completion:nil];
  }

}

- (void) sbreloadCheck {
  UIAlertController *alertMissingSBRELOAD;
  if ([[NSFileManager defaultManager] fileExistsAtPath:@"/usr/bin/sbreload"]){
    run_cmd("sbreload");
  } else {
    alertMissingSBRELOAD = [UIAlertController alertControllerWithTitle:@"无法执行 sbreload" message:@"设备缺少 \"sbreload\" 命令，无法成功执行。\n\n要把注销方式改为 \"killall\" 并立即注销吗？" preferredStyle:UIAlertControllerStyleAlert];
  }
  UIAlertAction *noSBBtn1 = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {}];
  UIAlertAction *yesSBBtn1 = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
    NSUserDefaults *preferences = [NSUserDefaults standardUserDefaults];
    [preferences setInteger:0 forKey:@"btnControl"];
    [preferences synchronize];
    run_cmd("killall -9 SpringBoard");
  }];
  [alertMissingSBRELOAD addAction:noSBBtn1];
  [alertMissingSBRELOAD addAction:yesSBBtn1];
  [self presentViewController:alertMissingSBRELOAD animated:YES completion:nil];
  return;
}

- (UIStatusBarStyle)preferredStatusBarStyle
{
  if(@available (iOS 13, *)){
    switch ([[NSUserDefaults standardUserDefaults] integerForKey:@"lightControl"]) {
      case 0:
        return UIStatusBarStyleDefault;
        break;
      case 1:
        return UIStatusBarStyleLightContent;
        break;
      case 2:
        self.overrideUserInterfaceStyle = UIUserInterfaceStyleUnspecified;
        if( self.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark ){
          return UIStatusBarStyleLightContent;
        } else {
          return UIStatusBarStyleDefault;
        }
        break;
      default:
        if([[NSUserDefaults standardUserDefaults] integerForKey:@"lightSwitch"] == YES){
          return UIStatusBarStyleDefault;
        } else {
          return UIStatusBarStyleLightContent;
        }
        break;
    }
    
  } else {
    if([[NSUserDefaults standardUserDefaults] boolForKey:@"lightSwitch"] == YES){
      return UIStatusBarStyleDefault;
    } else {
      return UIStatusBarStyleLightContent;
    }
  }
}

- (void)didReceiveMemoryWarning {
  [super didReceiveMemoryWarning];
}
@end
