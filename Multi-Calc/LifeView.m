//
//  LifeView.m
//  Life Patterns
//
//  Created by Lee Danilek on 12/11/11.
//  Copyright (c) 2011 Hanover High School. All rights reserved.
//

#import "LifeView.h"
#import "LifeUnitView.h"

@implementation LifeView

@synthesize delegate=_delegate;


- (NSString *)coordinateX:(int)x Y:(int)y
{
    return [NSString stringWithFormat:@"%d,%d", x, y];
}


- (void)initializationInRect:(CGRect)frame {
    minimumX=0;
    maximumX=WIDTH_INITIAL;
    minimumY=0;
    maximumY=HEIGHT_INITIAL;
    unitViewDictionary = [[NSMutableDictionary alloc] init];
    currentValues = [[NSMutableDictionary alloc] init];
    width = frame.size.width/(WIDTH_INITIAL)-SPACE_WIDTH;
    height = frame.size.height/(HEIGHT_INITIAL)-SPACE_WIDTH;
    for (int h=0; h<=WIDTH_INITIAL; h++) {
        int xCoor = width*h + SPACE_WIDTH*h + 1;
        for (int k=0; k<=HEIGHT_INITIAL-1; k++) {
            int yCoor = height*k + SPACE_WIDTH*k + 1;
            CGRect lifeUnitViewFrame = CGRectMake(xCoor, yCoor, width, height);
            LifeUnitView *unitView=nil;
            if (![self.delegate coveredByButtonRect:lifeUnitViewFrame]) {
               unitView = [[LifeUnitView alloc] initWithFrame:lifeUnitViewFrame];
            }
            BOOL on = rand()%2;
            unitView.alive=on;
            NSString *coordinate = [self coordinateX:h Y:k];
            if (unitView) [unitViewDictionary setObject:unitView forKey:coordinate];
            [currentValues setObject:[NSNumber numberWithBool:on] forKey:coordinate];
            [self addSubview:unitView];
        }
    }
    //oldValues = [[NSMutableDictionary alloc] initWithDictionary:currentValues copyItems:YES];
    updatingValues = [[NSMutableDictionary alloc] initWithDictionary:currentValues copyItems:YES];
    
}


- (id)initWithFrame:(CGRect)frame delegate:(UIViewController <Alerts> *)delegate
{
    self = [super initWithFrame:frame];
    if (self) {
        self.delegate=delegate;
        [self initializationInRect:frame];
        calculatingNow = NO;
        
        // Initialization code
    }
    return self;
}

#define ABSOLUTEBOUNDRY 15

- (BOOL)isAliveX:(int)x Y:(int)y {
    if (x<-1*ABSOLUTEBOUNDRY) {
        return NO;
    }
    if (x>WIDTH_INITIAL+ABSOLUTEBOUNDRY) {
        return NO;
    }
    if (y<-1*ABSOLUTEBOUNDRY) {
        return NO;
    }
    if (y>HEIGHT_INITIAL+ABSOLUTEBOUNDRY) {
        return NO;
    }
    NSString *coord = [self coordinateX:x Y:y];
    NSNumber *value = [currentValues objectForKey:coord];
    if (!value) {
        //NSLog(@"Not in range %d, %d", x, y);
        //[currentValues setObject:[NSNumber numberWithBool:NO] forKey:[self coordinateX:x Y:y]];
        [updatingValues setObject:[NSNumber numberWithBool:NO] forKey:coord];
        return NO;
    }
    return [value boolValue];
}

- (BOOL)unitShouldBeAliveAtX:(int)x Y:(int)y {
    
    int surrounding = 0;
    
    if ([self isAliveX:x-1 Y:y-1])surrounding++;
    if ([self isAliveX:x Y:y-1])surrounding++;
    if ([self isAliveX:x+1 Y:y-1])surrounding++;
    if ([self isAliveX:x-1 Y:y])surrounding++;
    if (surrounding==4) return NO;
    if ([self isAliveX:x+1 Y:y])surrounding++;
    if (surrounding==4) return NO;
    if ([self isAliveX:x-1 Y:y+1])surrounding++;
    if (surrounding==4) return NO;
    
    BOOL currentUnitAlive = [self isAliveX:x Y:y];
    
    if (currentUnitAlive) {
        if ([self isAliveX:x Y:y+1])surrounding++;
        if (surrounding==0) return NO;
        if (surrounding==4) return NO;
        if ([self isAliveX:x+1 Y:y+1])surrounding++;
        if (surrounding==1) return NO;
        if (surrounding==4) return NO;
        return YES;
    } else {
        if (surrounding==0) return NO;
        if ([self isAliveX:x Y:y+1])surrounding++;
        if (surrounding==1) return NO;
        if (surrounding==4) return NO;
        if ([self isAliveX:x+1 Y:y+1])surrounding++;
        if (surrounding==3) return YES;
        return NO;
    }
    NSLog(@"Something went wrong");
    abort();
    //NSLog(@"Calculating coordinate %d %d", x, y);
    /*BOOL topLeft = [self isAliveX:x-1 Y:y-1];
     BOOL topMiddle = [self isAliveX:x Y:y-1];
     BOOL topRight = [self isAliveX:x+1 Y:y-1];
     BOOL middleLeft = [self isAliveX:x-1 Y:y];
     BOOL middleRight = [self isAliveX:x+1 Y:y];
     BOOL bottomLeft = [self isAliveX:x-1 Y:y+1];
     BOOL bottomMiddle = [self isAliveX:x Y:y+1];
     BOOL bottomRight = [self isAliveX:x+1 Y:y+1];*/
    /*
    if ([self isAliveX:x-1 Y:y-1])surrounding++;
    if ([self isAliveX:x Y:y-1])surrounding++;
    if ([self isAliveX:x+1 Y:y-1])surrounding++;
    if ([self isAliveX:x-1 Y:y])surrounding++;
    if ([self isAliveX:x+1 Y:y])surrounding++;
    if ([self isAliveX:x-1 Y:y+1])surrounding++;
    if ([self isAliveX:x Y:y+1])surrounding++;
    if ([self isAliveX:x+1 Y:y+1])surrounding++;
    
    
    
    if (currentUnitAlive) {
        if (surrounding<2) {//underpopulation
            return NO;
        } else if (surrounding>3) {//overpopulation
            return NO;
        } else {
            return YES;
        }
    } else {
        if (surrounding==3) {//reproduction
            return YES;
        } else {
            return NO;
        }
    }*/
}
/*
- (void)pad
{
    BOOL shouldPadTop = NO;
    BOOL shouldPadBottom = NO;
    BOOL shouldPadLeft = NO;
    BOOL shouldPadRight = NO;
    
    for (int x=minimumX; x<=maximumX; x++) {
        if ([[currentValues objectForKey:[self coordinateX:x Y:minimumY]] boolValue]) {//top
            shouldPadTop=YES;
        }
        if ([[currentValues objectForKey:[self coordinateX:x Y:maximumY]] boolValue]) {//bottom
            shouldPadBottom=YES;
        }
    }
    for (int y=minimumY; y<=maximumY; y++) {
        if ([[currentValues objectForKey:[self coordinateX:minimumX Y:y]] boolValue]) {//left
            shouldPadLeft=YES;
        }
        if ([[currentValues objectForKey:[self coordinateX:maximumX Y:y]] boolValue]) {//right
            shouldPadRight=YES;
        }
    }
    
    if (shouldPadBottom) {
        maximumY++;
        for (int x=minimumX; x<=maximumX; x++) {
            int xCoor = width*x + SPACE_WIDTH*x + 1;
            int yCoor = height*maximumY + SPACE_WIDTH*maximumY + 1;
            LifeUnitView *unitView = [[LifeUnitView alloc] initWithFrame:CGRectMake(xCoor, yCoor, width, height)];
            unitView.alive=NO;
            NSString *coordinate = [self coordinateX:x Y:maximumY];
            [unitViewDictionary setObject:unitView forKey:coordinate];
            [currentValues setObject:[NSNumber numberWithBool:NO] forKey:coordinate];
            [self addSubview:unitView];
        }
        self.frame=CGRectMake(self.frame.origin.x, self.frame.origin.y, self.frame.size.width, self.frame.size.height+height+SPACE_WIDTH);
    }
    
    if (shouldPadTop) {
        for (int x=minimumX; x<=maximumX; x++) {
            int xCoor = width*x + SPACE_WIDTH*x + 1;
            int yCoor = height*minimumY + SPACE_WIDTH*minimumY + 1;
            LifeUnitView *unitView = [[LifeUnitView alloc] initWithFrame:CGRectMake(xCoor, yCoor, width, height)];
            unitView.alive=NO;
            NSString *coordinate = [self coordinateX:x Y:maximumY];
            [unitViewDictionary setObject:unitView forKey:coordinate];
            [currentValues setObject:[NSNumber numberWithBool:NO] forKey:coordinate];
            [self addSubview:unitView];
        }
        self.frame=CGRectMake(self.frame.origin.x, self.frame.origin.y, self.frame.size.width, self.frame.size.height+height+SPACE_WIDTH);
    }
}*/

- (int)xCoor:(NSString *)coor
{
    return [[[coor componentsSeparatedByString:@","] objectAtIndex:0] intValue];
}
- (int)yCoor:(NSString *)coor
{
    return [[[coor componentsSeparatedByString:@","] objectAtIndex:1] intValue];
}


- (void)nextGeneration {
    dispatch_queue_t loadNewValues = dispatch_queue_create("To Reload For Next Generation", NULL);
    if (!calculatingNow) {
        NSLog(@"Starting Calculations");
        calculatingNow=YES;
        
        dispatch_async(loadNewValues, ^{
            do {
                /*dispatch_async(dispatch_get_main_queue(), ^{
                    [self.delegate totalCalculations:currentValues.count];
                });*/
                
                for (NSString *coordinate in currentValues) {
                    
                    LifeUnitView *unit = [unitViewDictionary objectForKey:coordinate];
                    BOOL shouldBeAlive = [self unitShouldBeAliveAtX:(int)[self xCoor:coordinate] Y:(int)[self yCoor:coordinate]];
                    //NSLog(@"Coordinate %@ should be %d", coordinate, (int)shouldBeAlive);
                    [updatingValues setObject:[NSNumber numberWithBool:shouldBeAlive] forKey:coordinate];
                    if (unit) {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            unit.alive = shouldBeAlive;
                        });
                    }
                    /*dispatch_async(dispatch_get_main_queue(), ^{
                        [self.delegate nextCalculation];
                    });*/
                    
                }
                currentValues=[[NSMutableDictionary alloc] initWithDictionary:[updatingValues copy]];
                NSLog(@"Done Generation");
                /*dispatch_async(dispatch_get_main_queue(), ^{
                    [self.delegate generationComplete];
                });*/
                
            } while (self.shouldRepeat);
            dispatch_async(dispatch_get_current_queue(), ^{
                [self.delegate lifeDidStop];
            });
        });
        
    }
    calculatingNow=NO;
    dispatch_release(loadNewValues);
    
}


@synthesize shouldRepeat;


// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
/*
- (void)drawRect:(CGRect)rect
{
    //self.shouldRepeat=NO;
    //[self initializationInRect:rect];
    // Drawing code
}*/


@end
