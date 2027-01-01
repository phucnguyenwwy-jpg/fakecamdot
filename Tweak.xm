#import <UIKit/UIKit.h>

@interface FakeCamWindow : UIWindow
@end

@implementation FakeCamWindow
- (BOOL)pointInside:(CGPoint)point withEvent:(UIEvent *)event {
    return NO;
}
@end

static FakeCamWindow *camWindow = nil;

static void showFakeCam(void) {
    if (camWindow) return;

    CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
    // Đã căn lại đúng tâm dọc (giữa viên thuốc) và lùi vào trong mép phải
    CGFloat dotSize = 16.5;
    CGFloat posX = (screenWidth / 2.0) + 31.0;
    CGFloat posY = 17.5;

    camWindow = [[FakeCamWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    if (@available(iOS 13.0, *)) {
        for (UIScene *s in [UIApplication sharedApplication].connectedScenes) {
            if ([s isKindOfClass:[UIWindowScene class]]) {
                camWindow.windowScene = (UIWindowScene *)s;
                break;
            }
        }
    }

    camWindow.windowLevel = 9999999.0;
    camWindow.backgroundColor = [UIColor clearColor];
    camWindow.userInteractionEnabled = NO;

    // Lớp 1: Viền vòng ngoài rất mảnh, tối tự nhiên giống iPhone 15 Pro
    UIView *bezel = [[UIView alloc] initWithFrame:CGRectMake(posX, posY, dotSize, dotSize)];
    bezel.layer.cornerRadius = dotSize / 2.0;
    bezel.backgroundColor = [UIColor colorWithRed:0.02 green:0.02 blue:0.04 alpha:1.0];
    bezel.layer.borderWidth = 0.5;
    bezel.layer.borderColor = [UIColor colorWithWhite:0.16 alpha:0.65].CGColor;

    // Lớp 2: Lòng đen sâu hun hút
    CGFloat innerSize = dotSize * 0.74;
    UIView *inner = [[UIView alloc] initWithFrame:CGRectMake((dotSize - innerSize)/2.0, (dotSize - innerSize)/2.0, innerSize, innerSize)];
    inner.layer.cornerRadius = innerSize / 2.0;
    inner.backgroundColor = [UIColor colorWithRed:0.005 green:0.005 blue:0.015 alpha:1.0];

    // Lớp 3: Thấu kính quang học xanh tím đậm dịu, có chiều sâu
    CGFloat lensSize = innerSize * 0.66;
    UIView *lens = [[UIView alloc] initWithFrame:CGRectMake((innerSize - lensSize)/2.0, (innerSize - lensSize)/2.0, lensSize, lensSize)];
    lens.layer.cornerRadius = lensSize / 2.0;
    lens.clipsToBounds = YES;

    CAGradientLayer *grad = [CAGradientLayer layer];
    grad.frame = lens.bounds;
    grad.type = kCAGradientLayerRadial;
    grad.startPoint = CGPointMake(0.35, 0.35);
    grad.endPoint = CGPointMake(1.0, 1.0);
    grad.colors = @[
        (id)[UIColor colorWithRed:0.16 green:0.28 blue:0.62 alpha:0.90].CGColor,
        (id)[UIColor colorWithRed:0.05 green:0.08 blue:0.22 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.01 green:0.01 blue:0.02 alpha:1.0].CGColor
    ];
    [lens.layer addSublayer:grad];

    // Lớp 4: Phản quang nhẹ tinh tế (không bị chói giả)
    UIView *glare1 = [[UIView alloc] initWithFrame:CGRectMake(lensSize * 0.22, lensSize * 0.22, 1.8, 1.8)];
    glare1.layer.cornerRadius = 0.9;
    glare1.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.50];

    UIView *glare2 = [[UIView alloc] initWithFrame:CGRectMake(lensSize * 0.62, lensSize * 0.62, 1.2, 1.2)];
    glare2.layer.cornerRadius = 0.6;
    glare2.backgroundColor = [UIColor colorWithRed:0.35 green:0.60 blue:1.0 alpha:0.40];

    [lens addSubview:glare1];
    [lens addSubview:glare2];
    [inner addSubview:lens];
    [bezel addSubview:inner];
    [camWindow addSubview:bezel];

    camWindow.hidden = NO;
}

%hook SpringBoard
- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        showFakeCam();
    });
}
%end
