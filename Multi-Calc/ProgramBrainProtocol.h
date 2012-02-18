//
//  ProgramBrainProtocol.h
//  Multi-Calc
//
//  Created by Lee Danilek on 2/3/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import <Foundation/Foundation.h>

#import "PythagoreanBrain.h"
#import "QuadraticFormulaBrain.h"
#import "CosinesBrain.h"
#import "LogBaseChangeBrain.h"
#import "RootsBrain.h"
#import "DistanceBrain.h"
#import "FactorBrain.h"
#import "RandomBrain.h"
#import "System3EquationsBrain.h"
#import "System2EquationsBrain.h"
#import "RootsToFunctionBrain.h"
#import "TemperatureConvert.h"
#import "SpeedConvert.h"
#import "LengthConvert.h"
#import "TimeConvert.h"
#import "GravityBrain.h"
#import "RateBrain.h"
#import "BaseConvert.h"
#import "PermutComboBrain.h"
#import "SetBrain.h"
#import "CodeBrain.h"
#import "WeightConvert.h"
#import "PressureConvert.h"
#import "VectorBrain.h"
#import "PolygonAreaBrain.h"
#import "PlaneBrain.h"

@protocol ProgramBrainProtocol <NSObject>

@required
@property (retain, nonatomic) NSMutableArray *inputs;//strings
@property (retain, nonatomic) NSMutableArray *outputs;//strings
@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;//Must be short (navigation controller)

- (void)compute;


@optional
@property (readonly, nonatomic) BOOL onlyOneInput;//only in convert
@property (retain, nonatomic) UIView *customView;
- (NSArray *)inputBoxes;
- (NSArray *)outputBoxes;
- (NSArray *)inputTitleBoxes;
- (NSArray *)outputTitleBoxes;

@end
