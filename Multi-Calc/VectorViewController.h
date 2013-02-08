//
//  VectorViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 10/13/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
@class VectorBrain;

@interface VectorViewController : UIViewController

@property (weak) VectorBrain *brain;

@property (weak) IBOutlet UIScrollView *scrollView;

@property (weak) IBOutlet UITextField *fieldX;
@property (weak) IBOutlet UITextField *fieldY;
@property (weak) IBOutlet UITextField *fieldZ;
@property (weak) IBOutlet UITextField *fieldMagnitude;
@property (weak) IBOutlet UITextField *fieldElevation;
@property (weak) IBOutlet UITextField *fieldAzimuth;

@property (nonatomic) unsigned int vectorIndex;

@end
