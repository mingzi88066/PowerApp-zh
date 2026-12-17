//
//  UIBuilder.m
//  PowerApp
//
//  设备上没有 actool/ibtool，用代码重建原 Main.storyboard 的三个界面（布局、
//  颜色、字号与 storyboard 一致），并把静态文本译成简体中文。
//

#import "UIBuilder.h"
#import "ViewController.h"
#import "SettingsViewController.h"
#import "ChangelogViewController.h"

static UIColor *PowerButtonBackground(void) {
  return [UIColor colorWithRed:0.74647049492385786 green:0.74647049492385786 blue:0.74647049492385786 alpha:0.1];
}

static UIButton *PowerButton(SEL action) {
  UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
  button.translatesAutoresizingMaskIntoConstraints = NO;
  button.clipsToBounds = YES;
  button.titleLabel.lineBreakMode = NSLineBreakByCharWrapping;
  button.titleLabel.textAlignment = NSTextAlignmentCenter;
  button.backgroundColor = PowerButtonBackground();
  button.titleLabel.font = [UIFont systemFontOfSize:24.0];
  [button setTitleColor:[UIColor colorWithRed:1.0 green:0.0 blue:0.0 alpha:1.0] forState:UIControlStateNormal];
  [button addTarget:nil action:action forControlEvents:UIControlEventTouchUpInside];
  return button;
}

static UINavigationBar *PowerNavBar(NSString *title, NSString *leftTitle, SEL leftAction, SEL rightAction, id target) {
  UINavigationBar *navBar = [[UINavigationBar alloc] init];
  navBar.translatesAutoresizingMaskIntoConstraints = NO;
  UINavigationItem *item = [[UINavigationItem alloc] initWithTitle:title];
  UIBarButtonItem *left = [[UIBarButtonItem alloc] initWithTitle:leftTitle style:UIBarButtonItemStylePlain target:target action:leftAction];
  item.leftBarButtonItem = left;
  if (rightAction) {
    UIImage *image = [UIImage imageNamed:@"infoDark"];
    if (!image) {
      image = [UIImage systemImageNamed:@"info.circle"];
    }
    UIBarButtonItem *right = [[UIBarButtonItem alloc] initWithImage:image style:UIBarButtonItemStylePlain target:target action:rightAction];
    item.rightBarButtonItem = right;
  }
  navBar.items = @[item];
  return navBar;
}

@implementation UIBuilder

// 主界面：2x4 按钮网格（原 storyboard 的约束布局），顶部导航栏。
+ (UINavigationController *)mainViewController {
  ViewController *main = [[ViewController alloc] init];
  main.title = @"PowerApp";

  UIButton *rebootButton = PowerButton(@selector(rebootButtonPressed));
  [rebootButton setTitle:@"重启" forState:UIControlStateNormal];

  UIButton *shutdownButton = PowerButton(@selector(shutdownButtonPressed));
  [shutdownButton setTitle:@"关机" forState:UIControlStateNormal];

  UIButton *softRebootButton = PowerButton(@selector(softRebootButtonPressed));
  [softRebootButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];

  UIButton *respringButton = PowerButton(@selector(respringButtonPressed));
  [respringButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];

  UIButton *safeButton = PowerButton(@selector(safeModeButtonPressed));
  [safeButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];

  UIButton *nonButton = PowerButton(@selector(nonMobileSubstrateModeButtonPressed));
  nonButton.titleLabel.font = [UIFont systemFontOfSize:22.0];
  [nonButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];

  UIButton *uicButton = PowerButton(@selector(refreshCacheButtonPressed));
  [uicButton setTitleColor:[UIColor colorWithRed:0.0 green:1.0 blue:0.0 alpha:1.0] forState:UIControlStateNormal];
  [uicButton setTitle:@"刷新\n缓存" forState:UIControlStateNormal];

  UIButton *exitButton = PowerButton(@selector(exitButtonPressed));
  [exitButton setTitleColor:[UIColor colorWithRed:0.0 green:1.0 blue:0.0 alpha:1.0] forState:UIControlStateNormal];
  [exitButton setTitle:@"退出\nPowerApp" forState:UIControlStateNormal];

  UINavigationBar *navBar = PowerNavBar(@"PowerApp", @"更新日志", @selector(changelogButtonPressed), @selector(settingsButtonPressed), main);
  main.navBar = navBar;

  main.rebootButton = rebootButton;
  main.shutdownButton = shutdownButton;
  main.softRebootButton = softRebootButton;
  main.respringButton = respringButton;
  main.safeButton = safeButton;
  main.nonButton = nonButton;
  main.uicButton = uicButton;
  main.exitButton = exitButton;

  UIView *content = main.view;
  content.backgroundColor = [UIColor blackColor];
  NSDictionary *views = @{@"navBar": navBar, @"reboot": rebootButton, @"shutdown": shutdownButton,
                          @"softReboot": softRebootButton, @"respring": respringButton, @"safe": safeButton,
                          @"non": nonButton, @"uic": uicButton, @"exit": exitButton};
  // 顶栏贴住顶部安全区，宽度撑满。
  [content addSubview:navBar];
  [content addConstraint:[NSLayoutConstraint constraintWithItem:navBar attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:content attribute:NSLayoutAttributeTop multiplier:1.0 constant:0.0]];
  [content addConstraint:[NSLayoutConstraint constraintWithItem:navBar attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:content attribute:NSLayoutAttributeLeading multiplier:1.0 constant:0.0]];
  [content addConstraint:[NSLayoutConstraint constraintWithItem:navBar attribute:NSLayoutAttributeTrailing relatedBy:NSLayoutRelationEqual toItem:content attribute:NSLayoutAttributeTrailing multiplier:1.0 constant:0.0]];
  [content addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:[navBar]-10-[reboot(==softReboot)]-10-[softReboot]-10-[safe(==softReboot)]-10-[non(==softReboot)]-10-[uic(==softReboot)]-10-[exit(==softReboot)]" options:0 metrics:nil views:views]];
  [content addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-10-[reboot(==shutdown)]-10-[shutdown]-10-|" options:0 metrics:nil views:views]];
  [content addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-10-[softReboot(==respring)]-10-[respring]-10-|" options:0 metrics:nil views:views]];
  [content addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-10-[safe(==non)]-10-[non]-10-|" options:0 metrics:nil views:views]];
  [content addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-10-[uic(==exit)]-10-[exit]-10-|" options:0 metrics:nil views:views]];

  UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:main];
  nav.navigationBarHidden = YES;
  return nav;
}

// 设置页：分组表格，各分区与行号与原版 SettingsViewController 一致。
+ (UINavigationController *)settingsViewController {
  SettingsViewController *settings = [[SettingsViewController alloc] init];
  settings.title = @"设置";

  UITableView *table = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleGrouped];
  table.translatesAutoresizingMaskIntoConstraints = NO;
  table.dataSource = settings;
  table.delegate = settings;
  table.rowHeight = UITableViewAutomaticDimension;
  table.estimatedRowHeight = UITableViewAutomaticDimension;
  table.sectionHeaderHeight = 18.0;
  table.sectionFooterHeight = 18.0;
  table.backgroundColor = [UIColor groupTableViewBackgroundColor];

  UINavigationBar *navBar = PowerNavBar(@"设置", @"返回", @selector(dismissSettingsViewController), @selector(showDevInfo), settings);
  settings.navBar = navBar;
  settings.settingsTable = table;

  UIView *content = settings.view;
  content.backgroundColor = [UIColor blackColor];
  [content addSubview:navBar];
  [content addSubview:table];
  [content addConstraint:[NSLayoutConstraint constraintWithItem:navBar attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:content attribute:NSLayoutAttributeTop multiplier:1.0 constant:0.0]];
  [content addConstraint:[NSLayoutConstraint constraintWithItem:navBar attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:content attribute:NSLayoutAttributeLeading multiplier:1.0 constant:0.0]];
  [content addConstraint:[NSLayoutConstraint constraintWithItem:navBar attribute:NSLayoutAttributeTrailing relatedBy:NSLayoutRelationEqual toItem:content attribute:NSLayoutAttributeTrailing multiplier:1.0 constant:0.0]];
  [content addConstraint:[NSLayoutConstraint constraintWithItem:table attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:navBar attribute:NSLayoutAttributeBottom multiplier:1.0 constant:1.0]];
  [content addConstraint:[NSLayoutConstraint constraintWithItem:table attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:content attribute:NSLayoutAttributeLeading multiplier:1.0 constant:0.0]];
  [content addConstraint:[NSLayoutConstraint constraintWithItem:table attribute:NSLayoutAttributeTrailing relatedBy:NSLayoutRelationEqual toItem:content attribute:NSLayoutAttributeTrailing multiplier:1.0 constant:0.0]];
  [content addConstraint:[NSLayoutConstraint constraintWithItem:content attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:table attribute:NSLayoutAttributeBottom multiplier:1.0 constant:0.0]];

  UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:settings];
  nav.navigationBarHidden = YES;
  return nav;
}

// 更新日志页：顶部导航栏 + 全屏文本视图（原版为 DTCustomTextView）。
+ (UINavigationController *)changelogViewController {
  ChangelogViewController *changelog = [[ChangelogViewController alloc] init];
  changelog.title = @"更新日志";

  UITextView *changes = [[DTCustomTextView alloc] init];
  changes.translatesAutoresizingMaskIntoConstraints = NO;
  changes.editable = NO;
  changes.backgroundColor = [UIColor clearColor];
  changes.textColor = [UIColor whiteColor];
  changes.font = [UIFont systemFontOfSize:17.0];
  changes.dataDetectorTypes = UIDataDetectorTypeLink;

  UINavigationBar *navBar = PowerNavBar(@"更新日志", @"返回", @selector(dismissChangelogViewController), @selector(showDevInfo), changelog);
  changelog.navBar = navBar;
  changelog.changes = changes;

  UIView *content = changelog.view;
  content.backgroundColor = [UIColor blackColor];
  [content addSubview:navBar];
  [content addSubview:changes];
  [content addConstraint:[NSLayoutConstraint constraintWithItem:navBar attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:content attribute:NSLayoutAttributeTop multiplier:1.0 constant:0.0]];
  [content addConstraint:[NSLayoutConstraint constraintWithItem:navBar attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:content attribute:NSLayoutAttributeLeading multiplier:1.0 constant:0.0]];
  [content addConstraint:[NSLayoutConstraint constraintWithItem:navBar attribute:NSLayoutAttributeTrailing relatedBy:NSLayoutRelationEqual toItem:content attribute:NSLayoutAttributeTrailing multiplier:1.0 constant:0.0]];
  [content addConstraint:[NSLayoutConstraint constraintWithItem:changes attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:navBar attribute:NSLayoutAttributeBottom multiplier:1.0 constant:10.0]];
  [content addConstraint:[NSLayoutConstraint constraintWithItem:changes attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:content attribute:NSLayoutAttributeLeadingMargin multiplier:1.0 constant:0.0]];
  [content addConstraint:[NSLayoutConstraint constraintWithItem:changes attribute:NSLayoutAttributeTrailing relatedBy:NSLayoutRelationEqual toItem:content attribute:NSLayoutAttributeTrailingMargin multiplier:1.0 constant:0.0]];
  [content addConstraint:[NSLayoutConstraint constraintWithItem:content attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:changes attribute:NSLayoutAttributeBottom multiplier:1.0 constant:0.0]];

  UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:changelog];
  nav.navigationBarHidden = YES;
  return nav;
}

@end
