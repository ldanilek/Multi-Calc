//
//  ConstantsTableViewController.h
//  Calculator
//
//  Created by Lee Danilek on 10/7/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "MultiCalcProtocol.h"

@interface ConstantsTableViewController : UITableViewController {
    @private
    BOOL startedPasswordCorrectly;
}

@property (strong) NSArray *password;
@property (weak) id <VariablesProtocol> delegate;
@property (strong) NSDictionary *constants;
//@property (retain) UIFont *font;

@end
