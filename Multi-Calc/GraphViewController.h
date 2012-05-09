//
//  GraphViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 3/17/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "MultiCalcProtocol.h"
#import "GraphView.h"

@interface GraphViewController : UIViewController
@property (weak, nonatomic) IBOutlet GraphView *graphView;
- (IBAction)backToMenu:(id)sender;
- (IBAction)refresh:(id)sender;

@property (nonatomic) double fractionVertical;
@property (nonatomic) double fractionHorizontal;

@end
