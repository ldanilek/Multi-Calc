//
//  ListViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 8/31/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
@class ListBrain;

@interface ListViewController : UIViewController

@property (nonatomic) unsigned int listIndex;
@property (nonatomic, strong) NSArray *textFields;
@property (nonatomic, strong) NSArray *deleteButtons;
@property (nonatomic, weak) IBOutlet UIScrollView *scrollView;
@property (nonatomic, weak) IBOutlet UILabel *medianLabel;
@property (nonatomic, weak) IBOutlet UILabel *modeLabel;
@property (nonatomic, weak) IBOutlet UILabel *arithmeticMeanLabel;
@property (nonatomic, weak) IBOutlet UILabel *geometricMeanLabel;
@property (nonatomic, weak) IBOutlet UILabel *harmonicMeanLabel;
@property (nonatomic, weak) IBOutlet UILabel *popStandardDeviationLabel;
@property (nonatomic, weak) IBOutlet UILabel *sampleStandardDeviationLabel;
@property (nonatomic, weak) IBOutlet UILabel *sumLabel;
@property (nonatomic, strong) ListBrain *brain;

@end
