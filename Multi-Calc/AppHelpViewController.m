#import "AppHelpViewController.h"

@implementation AppHelpViewController

@synthesize helpPage = _helpPage;

- (void)setHelpPage:(unsigned int)helpPage {
    _helpPage = helpPage;
    self.fileName = [NSString stringWithFormat:@"Help%u.html", helpPage + 1];
}

@end
