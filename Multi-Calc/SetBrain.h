#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface SetBrain : ProgramBrain {
	//NSMutableArray *set;
	double mean;
	double standardDeviation;
	double mode;
    double range;
    double geometricmean;
    double sample;
    double median;
}

@property (retain, nonatomic) NSMutableArray *inputs;
@property (retain, nonatomic) NSMutableArray *outputs;
@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;
- (void)compute;
@property (readonly, nonatomic) BOOL onlyOneInput;
- (void)setOutputsToNil;

@end