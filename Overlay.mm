
#import <UIKit/UIKit.h>

@interface AlterraOverlay : NSObject

@property (nonatomic, strong) UIWindow *window;
@property (nonatomic, strong) UIView *panel;
@property (nonatomic, strong) UITextView *editor;
@property (nonatomic, strong) UITextView *console;
@property (nonatomic, strong) UIColor *accent;

@end

@implementation AlterraOverlay

+ (instancetype)shared {
    static AlterraOverlay *instance;
    static dispatch_once_t onceToken;

    dispatch_once(&onceToken, ^{
        instance = [[AlterraOverlay alloc] init];
    });

    return instance;
}

- (UIColor *)purple {
    return [UIColor colorWithRed:0.49
                           green:0.34
                            blue:0.94
                           alpha:1.0];
}

- (UIColor *)blue {
    return [UIColor colorWithRed:0.24
                           green:0.48
                            blue:0.94
                           alpha:1.0];
}

- (void)initialize {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.window) return;

        self.accent = [self purple];

        self.window = [[UIWindow alloc]
            initWithFrame:UIScreen.mainScreen.bounds];

        self.window.windowLevel = UIWindowLevelAlert - 1;
        self.window.backgroundColor = UIColor.clearColor;

        UIViewController *controller =
            [[UIViewController alloc] init];

        controller.view.backgroundColor = UIColor.clearColor;

        self.window.rootViewController = controller;

        [self buildInterface];

        self.window.hidden = NO;
    });
}

- (UILabel *)makeLabel:(NSString *)text
                  size:(CGFloat)size {

    UILabel *label = [[UILabel alloc] init];

    label.text = text;
    label.textColor = UIColor.whiteColor;
    label.font = [UIFont systemFontOfSize:size
                                   weight:UIFontWeightMedium];

    return label;
}

- (UIButton *)makeButton:(NSString *)title
                  action:(SEL)action {

    UIButton *button =
        [UIButton buttonWithType:UIButtonTypeSystem];

    [button setTitle:title forState:UIControlStateNormal];

    [button setTitleColor:UIColor.whiteColor
                 forState:UIControlStateNormal];

    button.titleLabel.font =
        [UIFont systemFontOfSize:12
                          weight:UIFontWeightMedium];

    button.backgroundColor =
        [UIColor colorWithWhite:1.0 alpha:0.09];

    button.layer.cornerRadius = 7;
    button.layer.borderWidth = 1;

    button.layer.borderColor =
        [self.accent colorWithAlphaComponent:0.35].CGColor;

    [button addTarget:self
               action:action
     forControlEvents:UIControlEventTouchUpInside];

    return button;
}

- (void)buildInterface {
    UIView *root = self.window.rootViewController.view;

    CGFloat screenWidth =
        UIScreen.mainScreen.bounds.size.width;

    CGFloat panelWidth = MIN(screenWidth - 32, 420);

    self.panel = [[UIView alloc]
        initWithFrame:CGRectMake(
            (screenWidth - panelWidth) / 2,
            100,
            panelWidth,
            400
        )];

    self.panel.backgroundColor =
        [UIColor colorWithRed:0.065
                        green:0.065
                         blue:0.105
                        alpha:0.98];

    self.panel.layer.cornerRadius = 11;
    self.panel.layer.borderWidth = 1;

    self.panel.layer.borderColor =
        [self.accent colorWithAlphaComponent:0.55].CGColor;

    [root addSubview:self.panel];

    CGFloat width = panelWidth;

    UILabel *title = [self makeLabel:@"alterra" size:17];

    title.frame = CGRectMake(14, 10, 150, 25);

    [self.panel addSubview:title];

    UILabel *version = [self makeLabel:@"1.0.0" size:10];

    version.textColor =
        [UIColor colorWithWhite:0.55 alpha:1];

    version.textAlignment = NSTextAlignmentRight;

    version.frame = CGRectMake(width - 65, 10, 50, 25);

    [self.panel addSubview:version];

    UIView *separator = [[UIView alloc]
        initWithFrame:CGRectMake(0, 43, width, 1)];

    separator.backgroundColor =
        [UIColor colorWithWhite:1 alpha:0.10];

    [self.panel addSubview:separator];

    self.editor = [[UITextView alloc]
        initWithFrame:CGRectMake(12, 54, width - 24, 205)];

    self.editor.backgroundColor =
        [UIColor colorWithRed:0.035
                        green:0.035
                         blue:0.065
                        alpha:1];

    self.editor.textColor =
        [UIColor colorWithRed:0.77
                        green:0.73
                         blue:1
                        alpha:1];

    self.editor.font =
        [UIFont monospacedSystemFontOfSize:12
                                   weight:UIFontWeightRegular];

    self.editor.layer.cornerRadius = 7;
    self.editor.text = "-- ALTER﻿RA\n-- Luau editor\n";

    [self.panel addSubview:self.editor];

    UIButton *run = [self makeButton:@"Run"
                              action:@selector(run)];

    run.frame = CGRectMake(12, 269, 65, 31);
    run.backgroundColor = self.accent;

    [self.panel addSubview:run];

    UIButton *clear = [self makeButton:@"Clear"
                                action:@selector(clear)];

    clear.frame = CGRectMake(84, 269, 65, 31);

    [self.panel addSubview:clear];

    UIButton *configs = [self makeButton:@"Configs"
                                   action:@selector(configs)];

    configs.frame = CGRectMake(156, 269, 75, 31);

    [self.panel addSubview:configs];

    UIButton *hide = [self makeButton:@"Hide"
                               action:@selector(hide)];

    hide.frame = CGRectMake(width - 77, 269, 65, 31);

    [self.panel addSubview:hide];

    self.console = [[UITextView alloc]
        initWithFrame:CGRectMake(12, 310, width - 24, 76)];

    self.console.backgroundColor =
        [UIColor colorWithRed:0.035
                        green:0.035
                         blue:0.065
                        alpha:1];

    self.console.textColor =
        [UIColor colorWithWhite:0.72 alpha:1];

    self.console.font =
        [UIFont monospacedSystemFontOfSize:10
                                   weight:UIFontWeightRegular];

    self.console.editable = NO;
    self.console.layer.cornerRadius = 7;
    self.console.text = @"[alterra] interface initialized";

    [self.panel addSubview:self.console];

    UIPanGestureRecognizer *pan =
        [[UIPanGestureRecognizer alloc]
            initWithTarget:self
                    action:@selector(drag:)];

    [self.panel addGestureRecognizer:pan];
}

- (void)run {
    self.console.text =
        @"[runtime] Luau runtime is not connected.";
}

- (void)clear {
    self.editor.text = @"";
    self.console.text = @"[editor] cleared";
}

- (void)hide {
    self.window.hidden = YES;
}

- (void)configs {
    UIAlertController *alert =
        [UIAlertController
            alertControllerWithTitle:@"Configuration"
                             message:@"Select accent color"
                      preferredStyle:UIAlertControllerStyleActionSheet];

    UIAlertAction *purple =
        [UIAlertAction actionWithTitle:@"Purple"
                                 style:UIAlertActionStyleDefault
                               handler:^(UIAlertAction *action) {
        self.accent = [self purple];
        [self refreshAccent];
    }];

    UIAlertAction *blue =
        [UIAlertAction actionWithTitle:@"Blue"
                                 style:UIAlertActionStyleDefault
                               handler:^(UIAlertAction *action) {
        self.accent = [self blue];
        [self refreshAccent];
    }];

    UIAlertAction *save =
        [UIAlertAction actionWithTitle:@"Save configuration"
                                 style:UIAlertActionStyleDefault
                               handler:^(UIAlertAction *action) {
        NSData *colorData =
            [NSKeyedArchiver archivedDataWithRootObject:self.accent
                                requiringSecureCoding:NO
                                                error:nil];

        if (colorData) {
            [[NSUserDefaults standardUserDefaults]
                setObject:colorData forKey:@"alterra.accent"];
        }

        self.console.text = @"[config] saved";
    }];

    [alert addAction:purple];
    [alert addAction:blue];
    [alert addAction:save];

    [alert addAction:
        [UIAlertAction actionWithTitle:@"Cancel"
                                 style:UIAlertActionStyleCancel
                               handler:nil]];

    UIPopoverPresentationController *popover =
        alert.popoverPresentationController;

    if (popover) {
        popover.sourceView = self.panel;
        popover.sourceRect = CGRectMake(
            self.panel.bounds.size.width / 2,
            self.panel.bounds.size.height / 2,
            1, 1
        );
    }

    [self.window.rootViewController
        presentViewController:alert
                     animated:YES
                   completion:nil];
}

- (void)refreshAccent {
    self.panel.layer.borderColor =
        [self.accent colorWithAlphaComponent:0.55].CGColor;

    for (UIView *view in self.panel.subviews) {
        if (![view isKindOfClass:[UIButton class]]) continue;

        UIButton *button = (UIButton *)view;

        button.layer.borderColor =
            [self.accent colorWithAlphaComponent:0.35].CGColor;

        if ([[button titleForState:UIControlStateNormal]
                isEqualToString:@"Run"]) {
            button.backgroundColor = self.accent;
        }
    }
}

- (void)drag:(UIPanGestureRecognizer *)gesture {
    CGPoint translation =
        [gesture translationInView:self.window.rootViewController.view];

    self.panel.center = CGPointMake(
        self.panel.center.x + translation.x,
        self.panel.center.y + translation.y
    );

    [gesture setTranslation:CGPointZero
                   inView:self.window.rootViewController.view];
}

@end

__attribute__((constructor))
static void AlterraEntry(void) {
    @autoreleasepool {
        dispatch_async(dispatch_get_main_queue(), ^{
            [[AlterraOverlay shared] initialize];
        });
    }
}
