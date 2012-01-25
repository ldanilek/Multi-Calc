//
//  Setting.m
//  Calculator
//
//  Created by Lee Danilek on 10/7/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "Setting.h"

@implementation Setting

@synthesize type;
@synthesize name;
@synthesize value;

- (id)init
{
    self = [super init];
    if (self) {
        self.type=YesNO;
        self.value=YES;
        self.name=@"Untitled";
        // Initialization code here.
    }
    
    return self;
}

@end
