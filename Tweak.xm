#import <UIKit/UIKit.h>

@interface FakeCamWindow : UIWindow
@end

@implementation FakeCamWindow
- (BOOL)pointInside:(CGPoint)point withEvent:(UIEvent *)event {
    return NO;
}
@end

static FakeCamWindow *camWindow = nil;

%hook SpringBoard
- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (camWindow) return;

        CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
        // Chỉnh lại 3 số này nếu muốn dịch trái/phải, lên/xuống hoặc to/nhỏ:
        CGFloat dotSize = 11.5;
        CGFloat posX = (screenWidth / 2.0) + 33.0;
        CGFloat posY = 12.0;

        if (@available(iOS 13.0, *)) {
            UIWindowScene *scene = nil;
            for (UIScene *s in [UIApplication sharedApplication].connectedScenes) {
                if (s.activationState == UISceneActivationStateForegroundActive && [s isKindOfClass:[UIWindowScene class]]) {
                    scene = (UIWindowScene *)s;
                    break;
                }
            }
            camWindow = scene ? [[FakeCamWindow alloc] initWithWindowScene:scene]
                              : [[FakeCamWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
        } else {
            camWindow = [[FakeCamWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
        }

        camWindow.windowLevel = UIWindowLevelStatusBar + 9999.0;
        camWindow.backgroundColor = [UIColor clearColor];
        camWindow.userInteractionEnabled = NO;

        UIView *outer = [[UIView alloc] initWithFrame:CGRectMake(posX, posY, dotSize, dotSize)];
        outer.layer.cornerRadius = dotSize / 2.0;
        outer.backgroundColor = [UIColor colorWithRed:0.05 green:0.06 blue:0.10 alpha:1.0];
        outer.layer.borderWidth = 0.6;
        outer.layer.borderColor = [UIColor colorWithWhite:0.28 alpha:0.65].CGColor;

        CGFloat lensSize = dotSize * 0.54;
        UIView *lens = [[UIView alloc] initWithFrame:CGRectMake((dotSize - lensSize)/2.0, (dotSize - lensSize)/2.0, lensSize, lensSize)];
        lens.layer.cornerRadius = lensSize / 2.0;
        lens.backgroundColor = [UIColor colorWithRed:0.12 green:0.20 blue:0.42 alpha:0.95];

        CGFloat glareSize = 2.0;
        UIView *glare = [[UIView alloc] initWithFrame:CGRectMake(1.4, 1.4, glareSize, glareSize)];
        glare.layer.cornerRadius = glareSize / 2.0;
        glare.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.6];

        [lens addSubview:glare];
        [outer addSubview:lens];
        [camWindow addSubview:outer];
        camWindow.hidden = NO;
    });
}
%end
