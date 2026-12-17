//
//  ChangelogViewController.m
//  PowerApp
//
//  Modified by David Teddy, II on 11/19/2023.
//  Copyright © Since 2014 David Teddy, II (Dave1482). All rights reserved.
//

#import "ChangelogViewController.h"

@interface ChangelogViewController ()

@end
@implementation ChangelogViewController
@synthesize changes;
@synthesize navBar;

- (UIBarPosition)positionForBar:(id<UIBarPositioning>)bar {
  return UIBarPositionTopAttached;
}

- (void)viewDidLoad {
  [super viewDidLoad];
  
  
  
  changes.font = [UIFont systemFontOfSize:16];
  
  cLog = [[NSBundle mainBundle] pathForResource:@"cLog" ofType:@"txt"];
  changes.text = [NSString stringWithContentsOfFile:cLog encoding:NSUTF8StringEncoding error:NULL];
  changes.textAlignment = NSTextAlignmentLeft;
  [self colorChanges];
  NSError *error = NULL;
  regex = [NSRegularExpression regularExpressionWithPattern:@"Version \\d?\\d?\\d\\.\\d\\.?\\d?:" options:0 error:&error];
  matches = [regex matchesInString:changes.text options:0 range:NSMakeRange(0, (changes.text).length)];
  matchCount = matches.count;
  if (matchCount) {
    for (NSUInteger matchIdx = 0; matchIdx < matchCount; matchIdx++) {
      match = matches[matchIdx];
      matchRange = match.range;
      version = [changes.text substringWithRange:matchRange];
      [changes boldSubstring: version ofSize:16.0 colorWithRed:0.0 green:123.0/256.0 blue:1.0 alpha:1.0];
    }
  }
  // Yay, no more updating this for each new version!
  changes.editable = NO;
  [changes setUserInteractionEnabled:YES];
  [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(colorChanges) name:NSUserDefaultsDidChangeNotification object:nil];
  
}
- (void)viewDidLayoutSubviews {
  [changes setContentOffset:CGPointZero animated:NO];
}

- (void)colorChanges {
  if (@available(iOS 13, *)){
    switch ([[NSUserDefaults standardUserDefaults] integerForKey:@"lightControl"]){
      case 0:
        self.overrideUserInterfaceStyle = UIUserInterfaceStyleLight;
        [self setNeedsStatusBarAppearanceUpdate];
        changes.backgroundColor = [UIColor whiteColor];
        changes.textColor = [UIColor blackColor];
        navBar.barTintColor = [UIColor whiteColor];
        self.view.backgroundColor = [UIColor whiteColor];
        navBar.titleTextAttributes = @{NSForegroundColorAttributeName : [UIColor blackColor]};
        break;
      case 1:
        self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
        [self setNeedsStatusBarAppearanceUpdate];
        changes.backgroundColor = [UIColor blackColor];
        changes.textColor = [UIColor whiteColor];
        navBar.barTintColor = [UIColor blackColor];
        self.view.backgroundColor = [UIColor blackColor];
        navBar.titleTextAttributes = @{NSForegroundColorAttributeName : [UIColor whiteColor]};
        break;
      case 2:
        self.overrideUserInterfaceStyle = UIUserInterfaceStyleUnspecified;
        if( self.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark ){
          [self setNeedsStatusBarAppearanceUpdate];
          changes.backgroundColor = [UIColor blackColor];
          changes.textColor = [UIColor whiteColor];
          navBar.barTintColor = [UIColor blackColor];
          self.view.backgroundColor = [UIColor blackColor];
          navBar.titleTextAttributes = @{NSForegroundColorAttributeName : [UIColor whiteColor]};
        } else {
          [self setNeedsStatusBarAppearanceUpdate];
          changes.backgroundColor = [UIColor whiteColor];
          changes.textColor = [UIColor blackColor];
          navBar.barTintColor = [UIColor whiteColor];
          self.view.backgroundColor = [UIColor whiteColor];
          navBar.titleTextAttributes = @{NSForegroundColorAttributeName : [UIColor blackColor]};
        }
        break;
      default:
        if([[NSUserDefaults standardUserDefaults] boolForKey:@"lightSwitch"] == YES){
          if (@available(iOS 13, *)) {
            self.overrideUserInterfaceStyle = UIUserInterfaceStyleLight;
          }
          [self setNeedsStatusBarAppearanceUpdate];
          changes.backgroundColor = [UIColor whiteColor];
          changes.textColor = [UIColor blackColor];
          navBar.barTintColor = [UIColor whiteColor];
          self.view.backgroundColor = [UIColor whiteColor];
          navBar.titleTextAttributes = @{NSForegroundColorAttributeName : [UIColor blackColor]};
        } else {
          if (@available(iOS 13, *)) {
            self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
          }
          [self setNeedsStatusBarAppearanceUpdate];
          changes.backgroundColor = [UIColor blackColor];
          changes.textColor = [UIColor whiteColor];
          navBar.barTintColor = [UIColor blackColor];
          self.view.backgroundColor = [UIColor blackColor];
          navBar.titleTextAttributes = @{NSForegroundColorAttributeName : [UIColor whiteColor]};
        }
        break;
    }
  } else {
    if([[NSUserDefaults standardUserDefaults] boolForKey:@"lightSwitch"] == YES){
      if (@available(iOS 13, *)) {
        self.overrideUserInterfaceStyle = UIUserInterfaceStyleLight;
      }
      [self setNeedsStatusBarAppearanceUpdate];
      changes.backgroundColor = [UIColor whiteColor];
      changes.textColor = [UIColor blackColor];
      navBar.barTintColor = [UIColor whiteColor];
      self.view.backgroundColor = [UIColor whiteColor];
      navBar.titleTextAttributes = @{NSForegroundColorAttributeName : [UIColor blackColor]};

    } else {
      if (@available(iOS 13, *)) {
        self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
      }
      [self setNeedsStatusBarAppearanceUpdate];
      changes.backgroundColor = [UIColor blackColor];
      changes.textColor = [UIColor whiteColor];
      navBar.barTintColor = [UIColor blackColor];
      self.view.backgroundColor = [UIColor blackColor];
      navBar.titleTextAttributes = @{NSForegroundColorAttributeName : [UIColor whiteColor]};
    }
  }
  if (matchCount) {
    for (NSUInteger matchIdx = 0; matchIdx < matchCount; matchIdx++) {
      match = matches[matchIdx];
      matchRange = match.range;
      version = [changes.text substringWithRange:matchRange];
      [changes boldSubstring: version ofSize:16.0 colorWithRed:0.0 green:123.0/256.0 blue:1.0 alpha:1.0];
    }
  }
}

- (IBAction)showDevInfo{
  UIAlertController *devAlert;
  NSString *info;
  if ([[NSFileManager defaultManager] fileExistsAtPath:@"/odyssey/jailbreakd.plist"] ||
      [[NSFileManager defaultManager] fileExistsAtPath:@"/taurine/jailbreakd.plist"] ||
      [[NSFileManager defaultManager] fileExistsAtPath:@"/chimera/jailbreakd.plist"]
      ){
        info = @"\n请仔细阅读！\n\n要再次查看本信息，请按设置页或更新日志页右上角的按钮。\n\n重启：\n完全重启设备\n\n关机：\n完全关闭设备电源\n\n软重启（旧版 Chimera 或 Odyssey 上不可用）：\n重启内核以外的所有内容，通常能保留越狱\n\nldRun（仅旧版 Chimera 和 Odyssey）：\n以 \"ldrestart\" 方式注销\n\n安全模式：\n如果装有 MobileSubstrate，则以安全模式注销\n\n非 Substrate 模式（仅限 MobileSubstrate）：\n若当前不在安全模式，设备将以安全模式注销；若已在安全模式，则注销进入非 MobileSubstrate 模式。\n\n刷新缓存：\n用 \"uicache\" 重新加载主屏幕\n\n更多信息见设置页的\"开发者\"分区";
  } else {
    if ([[NSFileManager defaultManager] fileExistsAtPath:@"/usr/lib/libsubstitute.dylib"]){
      info = @"\n请仔细阅读！\n\n要再次查看本信息，请按设置页或更新日志页右上角的按钮。\n\n重启：\n完全重启设备\n\n关机：\n完全关闭设备电源\n\n软重启（旧版 Chimera 或 Odyssey 上不可用）：\n重启内核以外的所有内容，通常能保留越狱\n\nldRun（仅旧版 Chimera 和 Odyssey）：\n以 \"ldrestart\" 方式注销\n\n安全模式：\n如果装有 MobileSubstrate，则以安全模式注销\n\n非 Substrate 模式（仅限 MobileSubstrate）：\n若当前不在安全模式，设备将以安全模式注销；若已在安全模式，则注销进入非 MobileSubstrate 模式。\n\n刷新缓存：\n用 \"uicache\" 重新加载主屏幕\n\n更多信息见设置页的\"开发者\"分区";
    } else {
      info = @"\n请仔细阅读！\n\n要再次查看本信息，请按设置页或更新日志页右上角的按钮。\n\n重启：\n完全重启设备\n\n关机：\n完全关闭设备电源\n\n软重启（旧版 Chimera 或 Odyssey 上不可用）：\n重启内核以外的所有内容，通常能保留越狱\n\nldRun（仅限 Chimera 和 Odyssey）：\n以 \"ldrestart\" 方式注销\n\nSubstrate 安全模式：\n如果装有 MobileSubstrate，则以安全模式注销，否则只是普通注销。\n\nSubstitute 安全模式：以安全模式注销\n\n刷新缓存：\n用 \"uicache\" 重新加载主屏幕\n\n退出 PowerApp：\n关闭 PowerApp\n\n更多信息见设置页的\"开发者\"分区";
    }
  }
  devAlert = [UIAlertController alertControllerWithTitle:@"应用信息" message:info preferredStyle:UIAlertControllerStyleAlert];
  UIAlertAction *doneDevBtn = [UIAlertAction actionWithTitle:@"完成" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {}];
  [devAlert addAction:doneDevBtn];
  [self presentViewController:devAlert animated:YES completion:nil];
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

- (IBAction)dismissChangelogViewController {
  [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

- (void)didReceiveMemoryWarning {
  [super didReceiveMemoryWarning];
}
@end
