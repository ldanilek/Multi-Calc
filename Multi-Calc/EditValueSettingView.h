//
//  EditValueSettingView.h
//  Calculator
//
//  Created by Lee Danilek on 10/14/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol EditSettingViewProtocol <NSObject>

- (void)returnedWithValue:(double)value forIndexPath:(NSIndexPath *)indexPath;

@end

@interface EditValueSettingView : UIViewController <UITextFieldDelegate>

@property (retain) UITextField *field;
@property (assign) id <EditSettingViewProtocol> delegate;
@property double changing;
@property (retain) NSIndexPath *edittingIndexPath;

@end
