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
        NSNumber *xCoorNumber = [NSNumber numberWithInt:h];
        NSMutableDictionary *xCoorDictionary = [[NSMutableDictionary alloc] init];
        NSMutableDictionary *xCoorViewDictionary = [[NSMutableDictionary alloc] initWithCapacity:WIDTH_INITIAL];
        for (int k=0; k<=HEIGHT_INITIAL-1; k++) {
            int yCoor = height*k + SPACE_WIDTH*k + 1;
            NSNumber *yCoorNumber = [NSNumber numberWithInt:k];
            CGRect lifeUnitViewFrame = CGRectMake(xCoor, yCoor, width, height);
            LifeUnitView *unitView=nil;
            if (![self.delegate coveredByButtonRect:lifeUnitViewFrame]) {
               unitView = [[LifeUnitView alloc] initWithFrame:lifeUnitViewFrame];
            }
            BOOL on = rand()%2;
            unitView.alive=on;
            if (unitView) [xCoorViewDictionary setObject:unitView forKey:yCoorNumber];
            [xCoorDictionary setObject:[NSNumber numberWithBool:on] forKey:yCoorNumber];
            [self addSubview:unitView];
        }
        [currentValues setObject:xCoorDictionary forKey:xCoorNumber];
        [unitViewDictionary setObject:xCoorViewDictionary forKey:xCoorNumber];
    }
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

- (BOOL)isAliveX:(NSNumber *)x Y:(NSNumber *)y {
    int xintvalue=[x intValue];
    int yintvalue=[y intValue];
    if (xintvalue<-1*ABSOLUTEBOUNDRY) {
        return NO;
    }
    if (xintvalue>WIDTH_INITIAL+ABSOLUTEBOUNDRY) {
        return NO;
    }
    if (yintvalue<-1*ABSOLUTEBOUNDRY) {
        return NO;
    }
    if (yintvalue>HEIGHT_INITIAL+ABSOLUTEBOUNDRY) {
        return NO;
    }
    NSMutableDictionary *xCoorDictionary = [[NSMutableDictionary alloc] initWithDictionary:[currentValues objectForKey:x] copyItems:YES];
    if (!xCoorDictionary) {
        xCoorDictionary=[[NSMutableDictionary alloc] init];
    }
    NSNumber *value = [xCoorDictionary objectForKey:y];
    if (!value) {
        [xCoorDictionary setObject:[NSNumber numberWithBool:NO] forKey:y];
        [updatingValues setObject:xCoorDictionary forKey:x];
        return NO;
    }
    BOOL valueBOOL = [value boolValue];
    return valueBOOL;
}

- (BOOL)unitShouldBeAliveAtX:(int)x Y:(int)y {
    int surrounding = 0;
    NSNumber *top = [NSNumber numberWithInt:y-1];
    NSNumber *horizmiddle = [NSNumber numberWithInt:y];
    NSNumber *bottom = [NSNumber numberWithInt:y+1];
    NSNumber *left = [NSNumber numberWithInt:x-1];
    NSNumber *vertmiddle = [NSNumber numberWithInt:x];
    NSNumber *right = [NSNumber numberWithInt:x+1];
    
    BOOL topLeft = [self isAliveX:left Y:top];
    BOOL topMiddle = [self isAliveX:vertmiddle Y:top];
    BOOL topRight = [self isAliveX:right Y:top];
    BOOL middleLeft = [self isAliveX:left Y:horizmiddle];
    BOOL middleRight = [self isAliveX:right Y:horizmiddle];
    BOOL bottomLeft = [self isAliveX:left Y:bottom];
    BOOL bottomMiddle = [self isAliveX:vertmiddle Y:bottom];
    BOOL bottomRight = [self isAliveX:right Y:bottom];
    
    if (topLeft)surrounding++;
    if (topMiddle)surrounding++;
    if (topRight)surrounding++;
    if (middleLeft)surrounding++;
    if (middleRight)surrounding++;
    if (bottomLeft)surrounding++;
    if (bottomMiddle)surrounding++;
    if (bottomRight)surrounding++;
    
    BOOL currentUnitAlive = [self isAliveX:vertmiddle Y:horizmiddle];
    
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
    }
}

- (void)nextGeneration {
    dispatch_queue_t loadNewValues = dispatch_queue_create("To Reload For Next Generation", NULL);
    if (!calculatingNow) {
        NSLog(@"Starting Calculations");
        calculatingNow=YES;
        
        dispatch_async(loadNewValues, ^{
            do {
                for (NSNumber *xValue in currentValues) {
                    NSMutableDictionary *xCoorDictionary = [currentValues objectForKey:xValue];
                    if (!xCoorDictionary) {
                        xCoorDictionary = [[NSMutableDictionary alloc] init];
                    }
                    NSDictionary *xCoorLifeDictionary = [unitViewDictionary objectForKey:xValue];
                    NSMutableDictionary *newXCoorDictionary = [[NSMutableDictionary alloc] initWithDictionary:xCoorDictionary copyItems:YES];
                    for (NSNumber *yValue in xCoorDictionary) {
                        LifeUnitView *unit = [xCoorLifeDictionary objectForKey:yValue];
                        BOOL shouldBeAlive = [self unitShouldBeAliveAtX:[xValue intValue] Y:[yValue intValue]];
                        [newXCoorDictionary setObject:[NSNumber numberWithBool:shouldBeAlive] forKey:yValue];
                        [updatingValues setObject:newXCoorDictionary forKey:xValue];
                        if (unit) {
                            dispatch_async(dispatch_get_main_queue(), ^{
                                unit.alive = shouldBeAlive;
                            });
                        }
                    }
                }
                currentValues=[[NSMutableDictionary alloc] initWithDictionary:[updatingValues copy]];
                NSLog(@"Done Generation");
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

@end
