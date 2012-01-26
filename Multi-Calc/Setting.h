//
//  Setting.h
//  Calculator
//
//  Created by Lee Danilek on 10/7/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "MultiCalcProtocol.h"


@interface Setting : NSObject

@property EdittingType type;
@property double value;
@property (retain) NSString *name;

@end
