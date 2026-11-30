#import "WebViewController.h"
#import <WebKit/WebKit.h>

@interface WebViewController ()
@property (strong, nonatomic) WKWebView *webView;
@end

@implementation WebViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    WKWebViewConfiguration *configuration = [[WKWebViewConfiguration alloc] init];
    configuration.defaultWebpagePreferences.allowsContentJavaScript = NO;
    self.webView = [[WKWebView alloc] initWithFrame:CGRectZero configuration:configuration];
    self.webView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.webView];
    UILayoutGuide *safeArea = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [self.webView.topAnchor constraintEqualToAnchor:safeArea.topAnchor],
        [self.webView.bottomAnchor constraintEqualToAnchor:safeArea.bottomAnchor],
        [self.webView.leadingAnchor constraintEqualToAnchor:safeArea.leadingAnchor],
        [self.webView.trailingAnchor constraintEqualToAnchor:safeArea.trailingAnchor]
    ]];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (self.webView.URL || self.webView.loading) {
        return;
    }
    NSBundle *bundle = NSBundle.mainBundle;
    NSURL *file = self.fileName.length ? [bundle URLForResource:self.fileName withExtension:nil] : nil;
    NSData *document = file ? [NSData dataWithContentsOfURL:file] : nil;
    if (self.html.length) {
        [self.webView loadHTMLString:self.html baseURL:bundle.resourceURL];
    } else if (document) {
        [self.webView loadData:document MIMEType:@"text/html" characterEncodingName:@"UTF-8" baseURL:file.URLByDeletingLastPathComponent];
    } else {
        [self.webView loadHTMLString:@"<meta name='viewport' content='width=device-width'><p>Document unavailable.</p>" baseURL:nil];
    }
}

@end
