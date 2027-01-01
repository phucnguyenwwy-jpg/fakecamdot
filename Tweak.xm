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
    // Bản Final 3.0: to hơn (19.5pt), cân đúng tâm dọc & mép phải viên thuốc Dynamic Pill
    CGFloat dotSize = 19.5;
    CGFloat posX = (screenWidth / 2.0) + 29.0;
    CGFloat posY = 16.2;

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

    // Lớp 1: Vòng ngoài cực mảnh, tối sâu tự nhiên
    UIView *bezel = [[UIView alloc] initWithFrame:CGRectMake(posX, posY, dotSize, dotSize)];
    bezel.layer.cornerRadius = dotSize / 2.0;
    bezel.backgroundColor = [UIColor colorWithRed:0.015 green:0.015 blue:0.025 alpha:1.0];
    bezel.layer.borderWidth = 0.5;
    bezel.layer.borderColor = [UIColor colorWithWhite:0.14 alpha:0.55].CGColor;

    // Lớp 2: Hốc đen sâu
    CGFloat innerSize = dotSize * 0.76;
    UIView *inner = [[UIView alloc] initWithFrame:CGRectMake((dotSize - innerSize)/2.0, (dotSize - innerSize)/2.0, innerSize, innerSize)];
    inner.layer.cornerRadius = innerSize / 2.0;
    inner.backgroundColor = [UIColor colorWithRed:0.005 green:0.005 blue:0.012 alpha:1.0];

    // Lớp 3: Thấu kính quang học xanh tím đậm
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
        (id)[UIColor colorWithRed:0.17 green:0.30 blue:0.66 alpha:0.92].CGColor,
        (id)[UIColor colorWithRed:0.05 green:0.09 blue:0.24 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.01 green:0.01 blue:0.02 alpha:1.0].CGColor
    ];
    [lens.layer addSublayer:grad];

    // Lớp 4: Phản quang quang học dịu nhẹ
    UIView *glare1 = [[UIView alloc] initWithFrame:CGRectMake(lensSize * 0.22, lensSize * 0.22, 2.1, 2.1)];
    glare1.layer.cornerRadius = 1.05;
    glare1.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.55];

    UIView *glare2 = [[UIView alloc] initWithFrame:CGRectMake(lensSize * 0.62, lensSize * 0.62, 1.3, 1.3)];
    glare2.layer.cornerRadius = 0.65;
    glare2.backgroundColor = [UIColor colorWithRed:0.35 green:0.62 blue:1.0 alpha:0.42];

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
