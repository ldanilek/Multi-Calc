#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface SetBrain : ProgramBrain {//for analyzing data sets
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

@property (nonatomic) unsigned int dataSetSize;

@property (nonatomic, strong, readonly) NSMutableArray *inputTitles;

@end