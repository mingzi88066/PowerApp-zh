//
//  UIBuilder.h
//  PowerApp
//
//  代码构建界面（替代 storyboard）。
//

#import <UIKit/UIKit.h>

@interface UIBuilder : NSObject

+ (UINavigationController *)mainViewController;
+ (UINavigationController *)settingsViewController;
+ (UINavigationController *)changelogViewController;

@end
