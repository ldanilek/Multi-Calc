#import "WebViewController.h"
#import <WebKit/WebKit.h>

static NSData *HTMLDataForDocument(NSURL *file) {
    NSData *document = file ? [NSData dataWithContentsOfURL:file] : nil;
    if (!document || ![file.pathExtension.lowercaseString isEqualToString:@"rtf"]) {
        return document;
    }
    NSAttributedString *text = [[NSAttributedString alloc] initWithData:document
                                                                options:@{NSDocumentTypeDocumentAttribute: NSRTFTextDocumentType}
                                                     documentAttributes:nil error:NULL];
    return [text dataFromRange:NSMakeRange(0, text.length)
            documentAttributes:@{NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType,
                                 NSCharacterEncodingDocumentAttribute: @(NSUTF8StringEncoding)}
                         error:NULL];
}

@interface WebViewController () <WKNavigationDelegate>
@property (strong, nonatomic) WKWebView *webView;
@end

@implementation WebViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    UINavigationBarAppearance *appearance = [[UINavigationBarAppearance alloc] init];
    [appearance configureWithOpaqueBackground];
    appearance.backgroundColor = UIColor.systemBackgroundColor;
    appearance.titleTextAttributes = @{NSForegroundColorAttributeName: UIColor.labelColor};
    self.navigationItem.standardAppearance = appearance;
    self.navigationItem.scrollEdgeAppearance = appearance;

    WKWebViewConfiguration *configuration = [[WKWebViewConfiguration alloc] init];
    configuration.defaultWebpagePreferences.allowsContentJavaScript = NO;
    self.webView = [[WKWebView alloc] initWithFrame:CGRectZero configuration:configuration];
    self.webView.navigationDelegate = self;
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
    NSData *document = HTMLDataForDocument(file);
    if (self.html.length) {
        [self.webView loadHTMLString:self.html baseURL:bundle.resourceURL];
    } else if (document) {
        [self.webView loadData:document MIMEType:@"text/html" characterEncodingName:@"UTF-8" baseURL:file.URLByDeletingLastPathComponent];
    } else {
        [self.webView loadHTMLString:@"<meta name='viewport' content='width=device-width'><p>Document unavailable.</p>" baseURL:nil];
    }
}

- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction:(WKNavigationAction *)action
 decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler {
    NSURL *URL = action.request.URL;
    if (![URL.scheme.lowercaseString isEqualToString:@"mailto"]) {
        decisionHandler(WKNavigationActionPolicyAllow);
        return;
    }
    decisionHandler(WKNavigationActionPolicyCancel);
    if (action.navigationType != WKNavigationTypeLinkActivated) {
        return;
    }

    [UIApplication.sharedApplication openURL:URL options:@{} completionHandler:^(BOOL opened) {
        if (!opened && self.viewIfLoaded.window) {
            UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Can't Open Email"
                                                                          message:@"This device doesn't have an app set up to open email links."
                                                                   preferredStyle:UIAlertControllerStyleAlert];
            [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
            [self presentViewController:alert animated:YES completion:nil];
        }
    }];
}

@end
