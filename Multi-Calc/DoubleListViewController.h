//
//  DoubleListViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 4/26/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "DoubleListProgramBrain.h"

@interface DoubleListViewController : UIViewController

@property (nonatomic, strong) DoubleListProgramBrain *brain;
@property (nonatomic) unsigned int listIndex;
@property (nonatomic, strong) NSArray *textFields;
@property (nonatomic, strong) NSArray *textFields2;//for second column
@property (nonatomic, strong) NSArray *deleteButtons;
@property (nonatomic, weak) IBOutlet UIScrollView *scrollView;

@property (nonatomic, weak) IBOutlet UILabel *slopeLabel;
@property (nonatomic, weak) IBOutlet UILabel *interceptLabel;
@property (nonatomic, weak) IBOutlet UILabel *correlationLabel;
@property (nonatomic, weak) IBOutlet UILabel *chiSquareGOFLabel;
@property (nonatomic, weak) IBOutlet UILabel *probGOFLabel;

@end
