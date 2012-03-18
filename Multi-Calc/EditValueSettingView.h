//
//  EditValueSettingView.h
//  Calculator
//
//  Created by Lee Danilek on 10/14/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "MultiCalcProtocol.h"

@protocol EditSettingViewDelegateProtocol <NSObject>

- (void)returnedWithValue:(double)value forIndexPath:(NSIndexPath *)indexPath;

@end

@interface EditValueSettingView : UIViewController <UITextFieldDelegate>

@property (nonatomic, weak) IBOutlet UITextField *field;
@property (nonatomic, weak) IBOutlet UILabel *label;
@property (assign) id <EditSettingViewDelegateProtocol> delegate;
@property (weak) id <MathematicAnalyzationDelegate> calculateDelegate;
@property double changing;
@property NSString *settingTitle;
@property (retain) NSIndexPath *edittingIndexPath;

@end
