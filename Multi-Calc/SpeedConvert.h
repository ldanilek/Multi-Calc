//
//  SpeedConvert.h
//  Calculator
//
//  Created by Lee Danilek on 8/26/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface SpeedConvert : ProgramBrain {
    double mileperminute;
    double mach;
    double milepersecond;
    double light;
}

@property double knots;
@property double miperhour;
@property double kmperhour;
@property double mpersecond;
@property double ftpersecond;
@property (readonly, nonatomic) BOOL onlyOneInput;

@end