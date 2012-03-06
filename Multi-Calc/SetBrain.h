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
@property (readonly, nonatomic) BOOL onlyOneInput;

@end