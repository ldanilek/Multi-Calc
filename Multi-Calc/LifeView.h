//
//  LifeView.h
//  Life Patterns
//
//  Created by Lee Danilek on 12/11/11.
//  Copyright (c) 2011 Hanover High School. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef struct {
    int x;
    int y;
    BOOL alive;
} LifeCoord;

static inline LifeCoord lifeCoordMake(int x, int y, BOOL alive) {//unused
    LifeCoord coord;
    coord.x=x;
    coord.y=y;
    coord.alive=alive;
    return coord;
}

#define WIDTH_INITIAL 45
#define HEIGHT_INITIAL 75
#define SPACE_WIDTH 2

@protocol Alerts <NSObject>

- (void)lifeDidStop;
- (BOOL)coveredByButtonRect:(CGRect)lifeUnitViewFrame;

@end

@interface LifeView : UIView {
    NSMutableDictionary *unitViewDictionary;
    //NSMutableDictionary *oldValues;
    NSMutableDictionary *currentValues;
    NSMutableDictionary *updatingValues;
    int minimumX;
    int maximumX;
    int minimumY;
    int maximumY;
    double width;
    double height;
    BOOL calculatingNow;
}

- (id)initWithFrame:(CGRect)frame delegate:(UIViewController <Alerts> *)delegate;

@property (assign, nonatomic) UIViewController  <Alerts> *delegate;

@property BOOL shouldRepeat;

- (void)nextGeneration;


@end
