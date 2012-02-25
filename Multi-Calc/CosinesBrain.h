//
//  CosinesBrain.h
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface CosinesBrain : ProgramBrain {
    double a2;
    double angleA2;
    double b2;
    double angleB2;
    double c2;
    double angleC2;
    NumberValue anumber;
    NumberValue angleAnumber;
    NumberValue bnumber;
    NumberValue angleBnumber;
    NumberValue cnumber;
    NumberValue angleCnumber;
    int possibleTriangles;
}
/*
@property (retain) IBOutlet UITextField *input1;
@property (retain) IBOutlet UITextField *input2;
@property (retain) IBOutlet UITextField *input3;
@property (retain) IBOutlet UITextField *input4;
@property (retain) IBOutlet UITextField *input5;
@property (retain) IBOutlet UITextField *input6;

@property (retain) IBOutlet UILabel *inputTitle1;
@property (retain) IBOutlet UILabel *inputTitle2;
@property (retain) IBOutlet UILabel *inputTitle3;
@property (retain) IBOutlet UILabel *inputTitle4;
@property (retain) IBOutlet UILabel *inputTitle5;
@property (retain) IBOutlet UILabel *inputTitle6;


@property (retain) IBOutlet UILabel *output1;
@property (retain) IBOutlet UILabel *output2;
@property (retain) IBOutlet UILabel *output3;
@property (retain) IBOutlet UILabel *output4;
@property (retain) IBOutlet UILabel *output5;
@property (retain) IBOutlet UILabel *output6;
@property (retain) IBOutlet UILabel *output7;

@property (retain) IBOutlet UILabel *outputTitle1;
@property (retain) IBOutlet UILabel *outputTitle2;
@property (retain) IBOutlet UILabel *outputTitle3;
@property (retain) IBOutlet UILabel *outputTitle4;
@property (retain) IBOutlet UILabel *outputTitle5;
@property (retain) IBOutlet UILabel *outputTitle6;
@property (retain) IBOutlet UILabel *outputTitle7;

@property (retain, nonatomic) UIView *customView;
*/
@property (retain, nonatomic) NSMutableArray *inputs;
@property (retain, nonatomic) NSMutableArray *outputs;
@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;
- (void)compute;
@property double a;
@property double b;
@property double c;
@property double angleA;
@property double angleB;
@property double angleC;
@property double area;

@end
