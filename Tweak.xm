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
    // Kích cỡ chuẩn giống mắt camera Dynamic Island thật
    CGFloat dotSize = 15.5;
    CGFloat posX = (screenWidth / 2.0) + 40.0;
    CGFloat posY = 12.5;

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

    // Lớp 1: Vỏ viền kim loại tối màu
    UIView *bezel = [[UIView alloc] initWithFrame:CGRectMake(posX, posY, dotSize, dotSize)];
    bezel.layer.cornerRadius = dotSize / 2.0;
    bezel.backgroundColor = [UIColor colorWithRed:0.03 green:0.03 blue:0.05 alpha:1.0];
    bezel.layer.borderWidth = 0.8;
    bezel.layer.borderColor = [UIColor colorWithWhite:0.22 alpha:0.85].CGColor;
    bezel.layer.shadowColor = [UIColor blackColor].CGColor;
    bezel.layer.shadowOpacity = 0.6;
    bezel.layer.shadowRadius = 1.5;
    bezel.layer.shadowOffset = CGSizeZero;

    // Lớp 2: Lòng đen sâu bên trong
    CGFloat innerSize = dotSize * 0.72;
    UIView *inner = [[UIView alloc] initWithFrame:CGRectMake((dotSize - innerSize)/2.0, (dotSize - innerSize)/2.0, innerSize, innerSize)];
    inner.layer.cornerRadius = innerSize / 2.0;
    inner.backgroundColor = [UIColor colorWithRed:0.01 green:0.01 blue:0.03 alpha:1.0];

    // Lớp 3: Thấu kính quang học xanh tím (gradient chuyển sắc tạo chiều sâu)
    CGFloat lensSize = innerSize * 0.68;
    UIView *lens = [[UIView alloc] initWithFrame:CGRectMake((innerSize - lensSize)/2.0, (innerSize - lensSize)/2.0, lensSize, lensSize)];
    lens.layer.cornerRadius = lensSize / 2.0;
    lens.clipsToBounds = YES;

    CAGradientLayer *grad = [CAGradientLayer layer];
    grad.frame = lens.bounds;
    grad.type = kCAGradientLayerRadial;
    grad.startPoint = CGPointMake(0.35, 0.35);
    grad.endPoint = CGPointMake(1.0, 1.0);
    grad.colors = @[
        (id)[UIColor colorWithRed:0.22 green:0.38 blue:0.78 alpha:0.95].CGColor,
        (id)[UIColor colorWithRed:0.08 green:0.12 blue:0.30 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.02 green:0.02 blue:0.05 alpha:1.0].CGColor
    ];
    [lens.layer addSublayer:grad];

    // Lớp 4: 2 chấm phản quang đối xứng giống thấu kính thật
    UIView *glare1 = [[UIView alloc] initWithFrame:CGRectMake(lensSize * 0.20, lensSize * 0.20, 2.2, 2.2)];
    glare1.layer.cornerRadius = 1.1;
    glare1.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.75];

    UIView *glare2 = [[UIView alloc] initWithFrame:CGRectMake(lensSize * 0.62, lensSize * 0.60, 1.4, 1.4)];
    glare2.layer.cornerRadius = 0.7;
    glare2.backgroundColor = [UIColor colorWithRed:0.45 green:0.75 blue:1.0 alpha:0.55];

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
