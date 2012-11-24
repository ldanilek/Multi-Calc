//
//  NumberValue.m
//  Multi-Calc
//
//  Created by Lee Danilek on 5/14/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "NumberValue.h"
#import "Setting.h"
#import "NSString+MathematicAnalyzation.h"
#import "DecimalNumber.h"
#import "NSNumberFormatter+DecimalNumber.h"

@implementation NumberValue

+ (NumberValue *)pi {
    return [self number:[DecimalNumber pi]];
}

+ (NumberValue *)two {
    return [self number:[DecimalNumber two]];
}

- (BOOL)isEqualToNumber:(NumberValue *)number {
    BOOL realSame = [self.real isEqualTo:number.real];
    BOOL imagSame = [self.imaginary isEqualTo:number.imaginary];
    BOOL errorSame = [self.error isEqualToString:number.error];
    BOOL noError = !(self.error||number.error);
    return realSame&&imagSame&&(errorSame||noError);
}

#define NUMBER_REAL @"Real number"
#define NUMBER_IMAGINARY @"Imaginary number"
#define NUMBER_ERROR @"Number error"

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeObject:self.real forKey:NUMBER_REAL];
    [aCoder encodeObject:self.imaginary forKey:NUMBER_IMAGINARY];//will not encode imaginary bool
    [aCoder encodeObject:self.error forKey:NUMBER_ERROR];
}

- initWithCoder:(NSCoder *)aDecoder {
    if (self=[self init]) {
        self.real=[aDecoder decodeObjectForKey:NUMBER_REAL];
        DecimalNumber *imag = [aDecoder decodeObjectForKey:NUMBER_IMAGINARY];
        if (![imag isKindOfClass:[DecimalNumber class]]) {
            imag=[DecimalNumber nsDecimalNumber:(NSDecimalNumber *)imag];
        }
        imag.imaginary=YES;
        self.imaginary=imag;
        self.error = [aDecoder decodeObjectForKey:NUMBER_ERROR];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    NumberValue *copy = [self copy];
    return copy;
}

- (id)forwardingTargetForSelector:(SEL)aSelector {
    NumberAngle *angle = [[NumberAngle alloc] init];
    angle.numberValue=self;
    if ([angle respondsToSelector:aSelector]) {
        return angle;
    }
    return self.real;
}

- (NSString *)description {
    return [self display];
}

- (BOOL)isZero {
    return [self.real isZero]&&[self.imaginary isZero];
}

- (DecimalNumber *)theta {//need to check quadrants
    DecimalNumber *ratio = [[self.imaginary absoluteValue] decimalNumberByDividingByDecimalNumber:[self.real absoluteValue]];
    ratio.imaginary=NO;
    NumberAngle *angle = [[NumberValue number:ratio] arctangent];
    if ([self.imaginary doubleValue]<0) {
        if ([self.real doubleValue]<0) {
            [angle moveToQuadrant:3];
        } else {
            [angle moveToQuadrant:4];
        }
    } else if ([self.real doubleValue]<0) {
        [angle moveToQuadrant:2];
    }
    return [[angle numberValue] real];
}

- (DecimalNumber *)radius {
    return [self absoluteValue].real;
}

- (NumberValue *)averageWithNumber:(NumberValue *)other {
    return [[self add:other] divideBy:[NumberValue value:2]];
}

- (id)initWithRadius:(DecimalNumber *)radius angle:(DecimalNumber *)angle {
    if (self=[super init]) {
        DecimalNumber *cosine = [(id)angle cosine].real;
        self.real = [radius decimalNumberByMultiplyingByDecimalNumber:cosine];
        DecimalNumber *sine = [(NumberAngle *)angle sine].real;
        DecimalNumber *imaginary = [radius decimalNumberByMultiplyingByDecimalNumber:sine];//this works because decimalnumber forwards to its numbervalue which forwards to its numberangle
        imaginary.imaginary=YES;
        self.imaginary = imaginary;
    }
    return self;
}

- (NumberValue *)principalRoot:(DecimalNumber *)root {
    if ([root intValue]!=[root doubleValue]) {
        NSLog(@"Principal root only supports Integers");
        return [NumberValue zero];
    }
    DecimalNumber *currentRadius = self.radius;
    DecimalNumber *rootRadius = [currentRadius integerRoot:root];
    DecimalNumber *currentTheta = self.theta;
    DecimalNumber *rootTheta = [currentTheta decimalNumberByDividingBy:root];
    return [[NumberValue alloc] initWithRadius:rootRadius angle:rootTheta];
}

- (NumberValue *)numberByRotatingAngle:(DecimalNumber *)angle {
    DecimalNumber *currentAngle = self.theta;
    DecimalNumber *newAngle = [currentAngle decimalNumberByAdding:angle];
    return [[NumberValue alloc] initWithRadius:self.radius angle:newAngle];
}

+ (NumberValue *)zero {
    return [self number:[DecimalNumber zero]];
}

+ (NumberValue *)one {
    return [self number:[DecimalNumber one]];
}

+ (NumberValue *)arithmeticMeanOfNumbers:(NumberValue *)numbersToAverage, ... NS_REQUIRES_NIL_TERMINATION {
    NumberValue *sum = [NumberValue zero];
    va_list numbers;
    va_start(numbers, numbersToAverage);
    NumberValue *numberCount = [NumberValue zero];
    for (NumberValue *number = numbersToAverage; number!=nil; number=va_arg(numbers, NumberValue *)) {
        sum = [sum add:number];
        numberCount = [numberCount add:[NumberValue one]];
    }
    va_end(numbers);
    NumberValue *average = [sum divideBy:numberCount];
    return average;
}

@synthesize real=_real;
@synthesize imaginary=_imaginary;
@synthesize error=_error;

- (double)value {
    return [[self real] doubleValue];
}

- (double)imaginaryPart {
    return [[self imaginary] doubleValue];
}

- (void)setValue:(double)value {
    DecimalNumber *number= [DecimalNumber decimalNumberWithString:[NSString stringWithFormat:@"%g", value]];
    self.real=number;
}

- (void)setImaginaryPart:(double)imaginaryPart {
    DecimalNumber *number = [[DecimalNumber alloc] initWithDouble:imaginaryPart];
    number.imaginary=YES;
    self.imaginary=number;
}

- (void)setImaginary:(DecimalNumber *)imaginary {
    BOOL isImaginary = imaginary.imaginary;
    if (!isImaginary) {
        NSLog(@"Setting imaginary to real number");
        imaginary.imaginary=YES;
    }
    _imaginary=imaginary;
}

+ (NumberValue *)value:(double)value {
    NumberValue *output = [[NumberValue alloc] init];
    DecimalNumber *imaginary = [DecimalNumber zero];
    imaginary.imaginary=YES;
    output.imaginary=imaginary;
    output.real=[[DecimalNumber alloc] initWithDouble:value];
    return output;
}

+ (NumberValue *)error:(NSString *)error {
    NumberValue *output = [NumberValue value:NIL_VALUE];
    if ([error isEqual:ERROR_BLANKINPUT]) {
        output.real=[DecimalNumber zero];
    }
    output.error=error;
    return output;
}

+ (NumberValue *)number:(DecimalNumber *)real {
    if ([real isKindOfClass:[DecimalNumber class]]) {
        NumberValue *output = [[NumberValue alloc] init];
        output.imaginary=[DecimalNumber imaginaryZero];
        output.real=real;
        return output;
    } else {
        NSLog(@"Bad real number setting");
        abort();
    }
}

- (BOOL)goodNumber {
    if (self.error) {
        if (![self.error isEqualToString:ERROR_BLANKINPUT]) {//if not blank, not good
            return NO;
        }
    }
    if (self.value==NIL_VALUE) {
        return NO;
    }
    return YES;
}

- (BOOL)goodAndNotBlank {
    return !self.error;
}

- (NumberValue *)prepareForBasicOperationWith:(NumberValue *)other {
    NumberValue *number=[NumberValue value:0];
    if (![self goodAndNotBlank]) {
        number.error=self.error;
    } else if (![other goodAndNotBlank]) {
        number.error=other.error;
    }
    return number;
}

- (NumberValue *)multiplyBy:(NumberValue *)number {
    NumberValue *answer = [self prepareForBasicOperationWith:number];
    if (!answer.error) {
        answer.real=[[self.real decimalNumberByMultiplyingBy:number.real] decimalNumberBySubtracting:[self.imaginary decimalNumberByMultiplyingBy:number.imaginary]];
        DecimalNumber *imaginary  =[[self.real decimalNumberByMultiplyingBy:number.imaginary] decimalNumberByAdding:[self.imaginary decimalNumberByMultiplyingBy:number.real]];
        imaginary.imaginary=YES;
        answer.imaginary=imaginary;
    }
    
    return answer;
}

- (NumberValue *)divideBy:(NumberValue *)number {
    
    NumberValue *answer = [self prepareForBasicOperationWith:number];
    if (![number.imaginary isZero]) {
        NumberValue *complexConjugate=[number copy];
        DecimalNumber *imaginaryConjugate = [complexConjugate.imaginary decimalNumberByMultiplyingBy:[DecimalNumber negativeOne]];
        complexConjugate.imaginary=imaginaryConjugate;
        NumberValue *numerator = [self multiplyBy:complexConjugate];
        DecimalNumber * denominator = [number multiplyBy:complexConjugate].real;
        if ([denominator isZero]) {
            return [NumberValue error:ERROR_DIVIDEBYZERO];
        }
        answer.real=[numerator.real decimalNumberByDividingBy:denominator];
        answer.imaginary = [numerator.imaginary decimalNumberByDividingBy:denominator];
    } else {//imaginary part of denominator is zero
        if ([number.real isZero]) {
            return [NumberValue error:ERROR_DIVIDEBYZERO];
        }
        answer.real = [self.real decimalNumberByDividingBy:number.real];
        answer.imaginary=[self.imaginary decimalNumberByDividingBy:number.real];
    }
    
    return answer;
}

- (NumberValue *)add:(NumberValue *)number {
    NumberValue *answer = [self prepareForBasicOperationWith:number];
    answer.real=[self.real decimalNumberByAdding:number.real];
    DecimalNumber *imaginary = [self.imaginary decimalNumberByAdding:number.imaginary];
    imaginary.imaginary=YES;
    answer.imaginary=imaginary;
    return answer;
}

- (NumberValue *)subtract:(NumberValue *)number {
    NumberValue *answer = [self prepareForBasicOperationWith:number];
    answer.real=[self.real decimalNumberBySubtracting:number.real];
    DecimalNumber *imaginary =[self.imaginary decimalNumberBySubtracting:number.imaginary];
    imaginary.imaginary=YES;
    answer.imaginary=imaginary;
    return answer;
}

+ (NumberValue *)integer:(NSInteger)integer {
    return [self number:[[DecimalNumber alloc] initWithInt:integer]];
}

- (NumberValue *)toPower:(NumberValue *)exponent {
    if ([exponent.real isZero]) {
        return [NumberValue value:1];
    }
    NumberValue *answer = [self prepareForBasicOperationWith:exponent];
    answer.real=self.real;
    answer.imaginary=self.imaginary;
    if (exponent.imaginaryPart) {//actually not complex error, try and figure out
        return [NumberValue error:ERROR_COMPLEX];
    }
    if ([exponent.real isInteger]) {//whole number exponent
        if (exponent.real.negative) {
            answer=[[NumberValue integer:1] divideBy:self];
        }
        NumberValue *baseNumber= [answer copy];
        
        long long exponentInt = [exponent.real intValue];
        
        for (int n=2; n<=exponentInt; n++) {
            answer=[answer multiplyBy:baseNumber];
        }
        
    } else {
        answer=[NumberValue number:[self.real toPower:exponent.real]];
    }
    return answer;
}

- (NumberValue *)prepareForUnaryOperation {
    NumberValue *answer = [NumberValue value:0];
    answer.error=self.error;
    return answer;
}

- (NumberValue *)absoluteValue {//untested
    NumberValue *answer = [self prepareForUnaryOperation];
    answer.real=[[[self.real decimalNumberByMultiplyingBy:self.real] decimalNumberByAdding:[self.imaginary decimalNumberByMultiplyingBy:self.imaginary]] squareRoot];
    return answer;
}

- (NumberValue *)squareRoot {
    NumberValue *answer = [self prepareForUnaryOperation];
    if (self.imaginaryPart) {
        return [NumberValue error:ERROR_COMPLEX];//!deal with sqrt(i) here!
    } else {
        if (self.value<0) {
            answer.imaginary=[self.real squareRoot];
        } else if (self.value>0) {
            answer.real=[self.real squareRoot];
        }
    }
    return answer;
}

- (NumberValue *)square {
    return [self multiplyBy:self];
}

- (NumberAngle *)inverseCosine {
    NumberAngle *angle = [[NumberAngle alloc] init];
    angle.value=acos(self.value);
    return angle;
}

- (NumberAngle *)arcsine {
    return [[NumberAngle alloc] initWithValue:asin(self.value)];
}
- (NumberAngle *)arccosine {
    return [[NumberAngle alloc] initWithValue:acos(self.value)];
}
- (NumberAngle *)arctangent {
    return [[NumberAngle alloc] initWithValue:atan(self.value)];
}
- (NumberAngle *)arccosecant {
    NumberAngle *angle = [[NumberAngle alloc] initWithValue:asin(1/self.value)];
    if (!self.value) {
        angle.numberValue.error=@"Divide By Zero";
    }
    return angle;
}
- (NumberAngle *)arcsecant {
    NumberAngle *angle = [[NumberAngle alloc] initWithValue:acos(1/self.value)];
    if (!self.value) {
        angle.numberValue.error=@"Divide By Zero";
    }
    return angle;
}
- (NumberAngle *)arccotangent {
    NumberAngle *angle = [[NumberAngle alloc] initWithValue:atan(1/self.value)];
    if (!self.value) {
        angle.numberValue.error=@"Divide By Zero";
    }
    return angle;
}

- (NumberValue *)logBase10 {
    return [NumberValue number:[self.real logBase10]];//[NumberValue value:log10(self.value)];
}
- (NumberValue *)logNatural {
    return [NumberValue number:[self.real naturalLog]];//[NumberValue value:log(self.value)];
}
- (NumberValue *)integer {
    NumberValue *floored = [NumberValue value:floor(self.value)];
    floored.imaginaryPart=floor(self.imaginaryPart);
    return floored;
}

- (id)copy {
    NumberValue *answer = [NumberValue value:self.value];
    answer.real=self.real;
    answer.imaginary=self.imaginary;
    answer.error=self.error;
    return answer;
}

- (NumberValue *)otherValueWithAverage:(NumberValue *)average {
    NumberValue *difference = [self subtract:average];
    return [average subtract:difference];
}

- (NSString *)display {
    if (self.error) {
        return self.error;
    }
    BOOL(^substantialDouble)(double) = ^(double value) {
        double minimum=-1*pow(10,-50);
        double maximum=pow(10, -50);
        BOOL big = !((minimum<value)&&(value<maximum));
        return big;
    };
    NSString *(^realimagDisplay)(DecimalNumber *, DecimalNumber *) = ^NSString *(DecimalNumber * realDecimal, DecimalNumber * imagDecimal) {
        NSString *displayString;
        double imag = [imagDecimal doubleValue];
        double real=[realDecimal doubleValue];
        if (substantialDouble(imag)) {
            BOOL imaginaryPartIsNegative = imag<0;
            if (imaginaryPartIsNegative) {
                imagDecimal = [imagDecimal decimalNumberByMultiplyingBy:[DecimalNumber number:-1]];
                imag*=-1;
            }
            NSString *imagDisplay=[NSNumberFormatter stringFromDecimal:imagDecimal];
            if (imag==1) imagDisplay=@"i";
            if (substantialDouble(real)) {
                NSString *realDisplay = [NSNumberFormatter stringFromDecimal:realDecimal];
                if (imaginaryPartIsNegative) {
                    displayString = [NSString stringWithFormat:@"%@-%@", realDisplay, imagDisplay];
                } else {
                    displayString = [NSString stringWithFormat:@"%@+%@", realDisplay, imagDisplay];
                }
            } else {
                if (imaginaryPartIsNegative) {
                    return [NSString stringWithFormat:@"-%@", imagDisplay];
                }
                displayString = [NSString stringWithFormat:@"%@", imagDisplay];
            }
        } else {
            NSString *display = [NSNumberFormatter stringFromDecimal:realDecimal];
            displayString = display;
        }
        return displayString;
    };
    return realimagDisplay(self.real, self.imaginary);
}

- (void)setReal:(DecimalNumber *)real {
    if ([real isKindOfClass:[DecimalNumber class]]) {
        real.imaginary=NO;
        _real=real;
    } else if ([real isKindOfClass:[NSDecimalNumber class]]) {
        _real = [DecimalNumber nsDecimalNumber:(NSDecimalNumber *)real];
        } else {
        NSLog(@"Bad real setting");
    }
}

@end

@implementation NumberAngle//angle stored in radians

#define RADIANS_KEY @"Key for storing radians of numberangle"

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[self initWithRadians:[aDecoder decodeObjectForKey:RADIANS_KEY]]) {
        
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeObject:self.numberValue forKey:RADIANS_KEY];
}

- (void)moveToQuadrant:(int)quadrant {//only call on first-quadrant angle
    DecimalNumber *degrees180 = [DecimalNumber pi];
    //actually everything in radians
    DecimalNumber *newDegrees = [(id)[[self numberValue] real] copy];
    DecimalNumber *currentDegrees = [(id)[[self numberValue] real] copy];
    switch (quadrant) {
        case 3:
            newDegrees = [currentDegrees decimalNumberByAdding:degrees180];
            break;
            
        case 2:
            newDegrees = [degrees180 decimalNumberBySubtracting:currentDegrees];
            break;
            
        case 4:
            newDegrees = [[degrees180 decimalNumberByAdding:degrees180] decimalNumberBySubtracting:currentDegrees];
            break;
            
        default:
            break;
    }
    [[self numberValue] setReal:newDegrees];
    NSLog(@"Moved to quadrant %d angle %@ changed to %@", quadrant, currentDegrees, newDegrees);
}

@dynamic value;

- forwardingTargetForSelector:(SEL)aSelector {
    if ([self.numberValue respondsToSelector:aSelector]) {
        return [self defaultSettingNumberValue];//for example 3*30° uses degrees not radians
    }
    return nil;
}

- (double)radianValue {
    return self.numberValue.value;
}

- (NumberValue *)defaultSettingNumberValue {
    NumberValue *value = [self.numberValue copy];
    if (![self settingRadians]) {
        DecimalNumber *pi = [DecimalNumber pi];
        DecimalNumber *conversionRadiansToDegrees = [[DecimalNumber decimalNumberWithString:@"180"] decimalNumberByDividingBy:pi];
        
        value.real = [self.numberValue.real decimalNumberByMultiplyingBy:conversionRadiansToDegrees];
        value.imaginary = [self.numberValue.imaginary decimalNumberByMultiplyingBy:conversionRadiansToDegrees];
    }
    return value;
}

- (id)initWithNumberValue:(NumberValue *)value {//input default unit
    if (self=[super init]) {
        if (![self settingRadians]) {//convert to radians from degrees
            
            DecimalNumber *pi = [DecimalNumber pi];
            DecimalNumber *conversionDegreesToRadians = [pi decimalNumberByDividingBy:[DecimalNumber decimalNumberWithString:@"180"]];
            
            value=[value multiplyBy:[NumberValue number:conversionDegreesToRadians]];
        }
        self.numberValue=value;
    }
    return self;
}

- (id)initWithRadians:(NumberValue *)value {
    if (self=[super init]) {
        self.numberValue=value;
    }
    return self;
}

- (id)initWithValue:(double)value {
    if (self=[super init]) {
        self.numberValue=[NumberValue number:[DecimalNumber number:value]];
    }
    return self;
}

- (void)setNumberValue:(NumberValue *)numberValue {
    _numberValue=numberValue;
}

@synthesize numberValue=_numberValue;

- (NSString *)description {
    return self.display;
}

- (BOOL)settingRadians {
    return [Setting valueForSettingTitle:@"Radians"];
}

- (BOOL)good {
    return [self.numberValue goodNumber];
}

- (id)init {
    if (self=[super init]) {
        self.numberValue=[NumberValue value:0];
    }
    return self;
}

- (NSString *)display {
    if ([(id)self error]) {
        return (NSString *)[(id)self error];
    }
    if ([self settingRadians]) {
        return [self.numberValue display];
    } else {
        DecimalNumber *pi = [DecimalNumber pi];
        DecimalNumber *conversionRadiansToDegrees = [[DecimalNumber decimalNumberWithString:@"180"] decimalNumberByDividingBy:pi];
        
        NumberValue *degreesNumber = [[NumberValue alloc] init];
        degreesNumber.real = [self.numberValue.real decimalNumberByMultiplyingBy:conversionRadiansToDegrees];
        degreesNumber.imaginary = [self.numberValue.imaginary decimalNumberByMultiplyingBy:conversionRadiansToDegrees];
        NSString *degreesDisplay = [degreesNumber display];
        
        return [NSString stringWithFormat:@"%@°", degreesDisplay];
    }
}

- (NumberValue *)sine {
#warning USE_TAYLOR_SERIES
    double sine = sin(self.value);
    if ((sine>pow(10, -14))||(sine<-1*pow(10, -14))) {
        
        return [NumberValue value:sine];
    } else {
        return [NumberValue value:0];
    }
}

- (double)value {
    return [[self numberValue] value];
}

- (NumberValue *)cosine {
    return [NumberValue value:cos(self.value)];
}
- (NumberValue *)tangent {
    return [NumberValue value:tan(self.value)];
}
- (NumberValue *)cosecant {
    NumberValue *csc = [NumberValue value:1/sin(self.value)];
    if (!sin(self.value)) {
        csc.error=@"Divide By Zero";
    }
    return csc;
}
- (NumberValue *)secant {
    NumberValue *csc = [NumberValue value:1/cos(self.value)];
    if (!cos(self.value)) {
        csc.error=@"Divide By Zero";
    }
    return csc;
}
- (NumberValue *)cotangent {
    NumberValue *csc = [NumberValue value:1/tan(self.value)];
    if (!tan(self.value)) {
        csc.error=@"Divide By Zero";
    }
    return csc;
}

- (NumberValue *)cis {
    NumberValue *cis = [[NumberValue alloc] initWithRadius:[DecimalNumber one] angle:self.numberValue.real];
    return cis;
}

+ (NumberAngle *)value:(double)value {
    NumberAngle *output = [[NumberAngle alloc] init];
    output.numberValue.imaginary=[DecimalNumber imaginaryNumber:0];
    output.numberValue.real=[DecimalNumber number:value];
    return output;
}

+ (NumberAngle *)error:(NSString *)error {
    NumberAngle *output = [NumberAngle value:NIL_VALUE];
    if ([error isEqualToString:ERROR_BLANKINPUT]) {
        output.numberValue.real=[DecimalNumber number:0];
    }
    output.numberValue.error=error;
    return output;
}

@end

#define X_KEY @"Key for X Part of COORD or vector"
#define Y_KEY @"Key for Y Part of COORD or vector"
#define Z_KEY @"Key for Z Part of COORD or vector"

@implementation NumberCoordinate

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[super init]) {
        self.x=[aDecoder decodeObjectForKey:X_KEY];
        self.y=[aDecoder decodeObjectForKey:Y_KEY];
        self.z=[aDecoder decodeObjectForKey:Z_KEY];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeObject:self.x forKey:X_KEY];
    [aCoder encodeObject:self.y forKey:Y_KEY];
    [aCoder encodeObject:self.z forKey:Z_KEY];
}

- (NSString *)description {
    return self.display;
}

- (id)forwardingTargetForSelector:(SEL)aSelector {
    return self.x;
}

@synthesize dimensions=_dimensions;
@synthesize x=_x,y=_y,z=_z;

- (NumberCoordinate *)rotateRadians:(double)radians {//rotate around orgin counterclockwise
    return [[NumberCoordinate alloc] initWithX:[NumberValue value:(self.x.value*cos(radians) + self.y.value*sin(radians))] y:[NumberValue value:(self.y.value*cos(radians) - self.x.value*sin(radians))] z:[NumberValue error:ERROR_BLANKINPUT]];
}

- (NumberValue *)distanceToPoint:(NumberCoordinate *)point {
    NumberValue * xdifference = [self.x subtract:point.x];
    NumberValue * ydifference = [self.y subtract:point.y];
    NumberValue * zdifference = [self.z subtract:point.z];
    NumberValue *undersqrt;
    if ([zdifference goodAndNotBlank]) {
        undersqrt = [[[xdifference square] add:[ydifference square]] add:[zdifference square]];
    } else {
        undersqrt = [[xdifference square] add:[ydifference square]];
    }
    return [undersqrt squareRoot];
}

- (NumberVector *)vectorToPoint:(NumberCoordinate *)point {
    return [[NumberVector alloc] initWithX:[self.x subtract:point.x] y:[self.y subtract:point.y] z:[self.z subtract:point.z]];
}

- (BOOL)good {
    return [self.x goodNumber]&&[self.y goodNumber]&&[self.z goodNumber];
}

- (id)initWithX:(NumberValue *)x y:(NumberValue *)y z:(NumberValue *)z {
    if (self=[super init]) {
        self.x=x;
        self.y=y;
        self.z=z;
    }
    return self;
}

- (id)initWithX:(double)x y:(double)y {
    if (self=[super init]) {
        self.x=[NumberValue value:x];
        self.y=[NumberValue value:y];
        self.z=[NumberValue error:ERROR_BLANKINPUT];
    }
    return self;
}

- (NSString *)display {
    if ([self goodAndNotBlank]) {
        if ([self.z goodAndNotBlank]) {
            return [NSString stringWithFormat:@"(%@, %@, %@)", [self.x display], [self.y display], [self.z display]];
        } else {
            return [NSString stringWithFormat:@"(%@, %@)", [self.x display], [self.y display]];
        }
    } else {
        return @"";
    }
}

- (BOOL)goodAndNotBlank {
    return [self.x goodAndNotBlank]&&[self.y goodAndNotBlank];
}

+ (NumberCoordinate *)blankCoordinate {
    return [[NumberCoordinate alloc] initWithX:[NumberValue error:ERROR_BLANKINPUT] y:[NumberValue error:ERROR_BLANKINPUT] z:[NumberValue error:ERROR_BLANKINPUT]];
}

- (id)copy {
    return [[NumberCoordinate alloc] initWithX:[self.x copy] y:[self.y copy] z:[self.z copy]];
}

- (NumberCoordinate *)midpointWithPoint:(NumberCoordinate *)point {
    return [[NumberCoordinate alloc] initWithX:[self.x averageWithNumber:point.x] y:[self.y averageWithNumber:point.y] z:[self.z averageWithNumber:point.z]];
}

- (NumberCoordinate *)reflectOverPoint:(NumberCoordinate *)reflectionPoint {
    return [[NumberCoordinate alloc] initWithX:[self.x otherValueWithAverage:reflectionPoint.x] y:[self.y otherValueWithAverage:reflectionPoint.y] z:[self.z otherValueWithAverage:reflectionPoint.z]];
}

@end

@interface NumberVector ()

@property (nonatomic) NumberValue *xyMagnitude;
@property (nonatomic) NumberValue *xyzMagnitude;
@property (nonatomic) NumberAngle *azimuthAngle;
@property (nonatomic) NumberAngle *elevationAngle;

@end

@implementation NumberVector

#define VECTOR_NAME_KEY @"Vector Name Storage Key"

- (id)initWithCoder:(NSCoder *)aDecoder{
    if (self = [self initWithX:[aDecoder decodeObjectForKey:X_KEY] y:[aDecoder decodeObjectForKey:Y_KEY] z:[aDecoder decodeObjectForKey:Z_KEY]]) {
        self.name=[aDecoder decodeObjectForKey:VECTOR_NAME_KEY];
    }
    return self;
}

- (void)resetData {
    self.xyMagnitude=nil;
    self.xyzMagnitude=nil;
    self.azimuthAngle=nil;
    self.elevationAngle=nil;
}

- (void)setX:(NumberValue *)x {
    _x=x;
    [self resetData];
}

- (void)setY:(NumberValue *)y {
    _y=y;
    [self resetData];
}

- (void)setZ:(NumberValue *)z {
    _z=z;
    [self resetData];
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeObject:self.x forKey:X_KEY];
    [aCoder encodeObject:self.y forKey:Y_KEY];
    [aCoder encodeObject:self.z forKey:Z_KEY];
    [aCoder encodeObject:self.name forKey:VECTOR_NAME_KEY];
}

- (NumberAngle *)angleWithVector:(NumberVector *)vector {
    NumberValue *numerator = [self dotProduct:vector];
    NumberValue *magnitude1= [self magnitude];
    NumberValue *magnitude2= [vector magnitude];
    NumberValue *denominator=[magnitude1 multiplyBy:magnitude2];
    NumberValue *cosinetheta=[numerator divideBy:denominator];
    return [cosinetheta inverseCosine];
}

+ (NumberVector *)blankVector {
    return [[NumberVector alloc] initWithX:[NumberValue error:ERROR_BLANKINPUT] y:[NumberValue error:ERROR_BLANKINPUT] z:[NumberValue error:ERROR_BLANKINPUT]];
}

- (NumberVector *)sumWithVector:(NumberVector *)vector {
    return [[NumberVector alloc] initWithX:[self.x add:vector.x] y:[self.y add:vector.y] z:[self.z add:vector.z]];
}

- (NumberVector *)differenceWithVector:(NumberVector *)vector {
    return [[NumberVector alloc] initWithX:[self.x subtract:vector.x] y:[self.y subtract:vector.y] z:[self.z subtract:vector.z]];
}

- (void)setMagnitude:(NumberValue *)magnitude azimuth:(NumberAngle *)azimuth elevation:(NumberAngle *)elevation {
    _z = [[elevation sine] multiplyBy:magnitude];
    NumberValue *xyPlane = [[elevation cosine] multiplyBy:magnitude];
    _x = [[azimuth cosine] multiplyBy:xyPlane];
    _y = [[azimuth sine] multiplyBy:xyPlane];
    //don't reset data!
}

- (void)setMagnitude:(NumberValue *)magnitude {
    _xyzMagnitude=magnitude;
    _xyMagnitude=nil;
    [self setMagnitude:magnitude azimuth:self.azimuth elevation:self.elevation];
}

- (NumberValue *)magnitude {
    if (!_xyzMagnitude) {
        if ([[self.z display] isEqualToString:@"0"]) {
            return [self xyPlaneMagnitude];
        }
        NumberValue *(^square)(NumberValue *) = ^(NumberValue *tosquare) {
            return [tosquare multiplyBy:tosquare];
        };
        _xyzMagnitude = [[square(self.xyMagnitude) add:square(self.z)] squareRoot];
    }
    return _xyzMagnitude;
}

- (NumberAngle *)azimuth {
    if (!_azimuthAngle) {
        NumberAngle *azimuth;
        
        if ([self.x isZero]) {
            if ([self.y isZero]) {
                azimuth = [[NumberAngle alloc] initWithNumberValue:[NumberValue zero]];
            } else if (self.y.real.negative) {
                azimuth = [[NumberAngle alloc] initWithRadians:[[NumberValue pi] multiplyBy:[NumberValue value:3.0/2.0]]];//pi*2/3
            } else {//y is positive, pi/2
                azimuth = [[NumberAngle alloc] initWithRadians:[[NumberValue pi] divideBy:[NumberValue two]]];//pi/2
            }
        } else {
            NumberValue *ratio = [self.y divideBy:self.x];
            azimuth =[ratio arctangent];
        }
        if (self.y.imaginaryPart||self.x.imaginaryPart) {
            azimuth.numberValue.error=ERROR_COMPLEX;
        }
        _azimuthAngle = azimuth;
    }
    
    return _azimuthAngle;
}

- (void)setAzimuthAngle:(NumberAngle *)azimuthAngle {
    _azimuthAngle=azimuthAngle;
}

- (void)setAzimuth:(NumberAngle *)azimuth {
    _azimuthAngle=azimuth;
    [self setMagnitude:self.magnitude azimuth:azimuth elevation:self.elevation];
}

- (NumberValue *)xyPlaneMagnitude {
    if (!_xyMagnitude) {
        NumberValue *(^square)(NumberValue *) = ^(NumberValue *tosquare) {
            return [tosquare multiplyBy:tosquare];
        };
        NumberValue *(^distance)(NumberValue *, NumberValue *) = ^(NumberValue *one, NumberValue *two) {
            NumberValue *thevalue= [[square(one) add:square(two)] squareRoot];
            return thevalue;
        };
        _xyMagnitude = distance(self.x, self.y);
    }
    
    return _xyMagnitude;
}

- (NumberAngle *)elevation {
    if (!_elevationAngle) {
        NumberAngle *elevation;
        NumberValue *xy = [self xyPlaneMagnitude];
        if ([xy isZero]) {
            if ([self.z isZero]) {
                elevation = [[NumberAngle alloc] initWithNumberValue:[NumberValue zero]];
            } else if (self.z.real.negative) {
                elevation = [[NumberAngle alloc] initWithRadians:[[NumberValue pi] multiplyBy:[NumberValue value:3.0/2.0]]];//pi*2/3
            } else {//z is positive, pi/2
                elevation = [[NumberAngle alloc] initWithRadians:[[NumberValue pi] divideBy:[NumberValue two]]];//pi/2
            }
        } else {
            NumberValue *ratio = [self.z divideBy:[self xyPlaneMagnitude]];
            elevation =[ratio arctangent];
        }
        if (self.y.imaginaryPart||self.x.imaginaryPart) {
            elevation.numberValue.error=ERROR_COMPLEX;
        }
        _elevationAngle = elevation;
    }
    
    return _elevationAngle;
}

- (void)setElevation:(NumberAngle *)elevation {
    _elevationAngle=elevation;
    [self setMagnitude:self.magnitude azimuth:self.azimuth elevation:elevation];
}

- (NSString *)display {
    if ([self good]) {
        if ([self.z goodAndNotBlank]) {
            return [NSString stringWithFormat:@"<%@, %@, %@>", [self.x display], [self.y display], [self.z display]];
        } else {
            return [NSString stringWithFormat:@"<%@, %@>", [self.x display], [self.y display]];
        }
    }
    else {
        return @"<Bad Vector>";
    }
}

@synthesize dimensions=_dimensions;
@synthesize x=_x,y=_y,z=_z;

- (id)initWithX:(NumberValue *)x y:(NumberValue *)y z:(NumberValue *)z {
    if (self=[super init]) {
        self.x=x;
        self.y=y;
        self.z=z;
    }
    return self;
}

- (BOOL)good {
    return [self.x goodNumber]&&[self.y goodNumber]&&[self.z goodNumber];
}

- (NumberValue *)dotProduct:(NumberVector *)other {
    NumberValue *answer =[[[self.x multiplyBy:other.x] add:[self.y multiplyBy:other.y]] add:[self.z multiplyBy:other.z]];
    answer.error=nil;
    return answer;
}

- (BOOL)goodAndNotBlank {
    return [self.x goodAndNotBlank]&&[self.y goodAndNotBlank];
}

- (NumberVector *)crossProduct:(NumberVector *)other {
    NumberValue *icoefficient = [[self.y multiplyBy:other.z] subtract:[self.z multiplyBy:other.y]];
    NumberValue *jcoefficient = [[self.x multiplyBy:other.z] subtract:[self.z multiplyBy:other.x]];
    jcoefficient.value*=-1;
    jcoefficient.imaginaryPart*=-1;
    NumberValue *kcoefficient = [[self.x multiplyBy:other.y] subtract:[self.y multiplyBy:other.x]];
    return [[NumberVector alloc] initWithX:icoefficient y:jcoefficient z:kcoefficient];
}

@end

@implementation NumberPolarCoordinate

- (id)initWithCoder:(NSCoder *)aDecoder {
    return self;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    
}

- (NSString *)display {
    return @"Number Polar Coordinates not supported";
}

@synthesize r=_r, theta=_theta;

@end

@interface NumberMatrix ()

@property (nonatomic, strong) NSMutableArray *values;//array of numbervalues read like a book

@end

@implementation NumberMatrix

- (NSString *)display {
    return [NSString stringWithFormat:@"Matrix (%d rows, %d columns) : %@", self.rows, self.columns, self.values];
}

- (void)appendColumn {
    self.columns++;
    for (int row=1; row<=self.rows; row++) {
        [self.values insertObject:[self.class defaultValue] atIndex:[self indexOfColumn:self.columns row:row]];
    }
}

- (void)appendRow {
    for (int column = 1; column<=self.columns; column++) {
        [self.values addObject:[self.class defaultValue]];
    }
    self.rows++;
}

- (void)deleteRow:(unsigned int)row {
    int indexToDelete = [self indexOfColumn:1 row:row];
    for (int column = 1; column<=self.columns; column++) {
        [self.values removeObjectAtIndex:indexToDelete];
    }
    self.rows--;
}

- (void)deleteColumn:(unsigned int)column {
    for (int row = self.rows; row>=1; row--) {
        int indexToDelete = [self indexOfColumn:column row:row];
        [self.values removeObjectAtIndex:indexToDelete];
    }
    self.columns--;
}

- (unsigned int)squareSize {
    if (self.rows==self.columns) {
        return self.rows;
    }
    return 0;
}

+ (NumberValue *)defaultValue {
    return [NumberValue value:0];
}

- (NSMutableArray *)values {
    if (!_values) {
        _values=[NSMutableArray arrayWithCapacity:self.columns*self.rows];
        for (int n=1; n<=self.rows*self.columns; n++) {
            [_values addObject:[self.class defaultValue]];
        }
    }
    return _values;
}

- (int)indexOfColumn:(int)column row:(int)row {
    return (row-1)*self.columns+(column-1);//reads like book
}

- (NumberValue *)valueAtColumn:(int)column row:(int)row {
    int index = [self indexOfColumn:column row:row];
    return [self.values objectAtIndex:index];
}

- (void)setValue:(NumberValue *)value atColumn:(int)column row:(int)row {
    int index = [self indexOfColumn:column row:row];
    [self.values replaceObjectAtIndex:index withObject:value];
}

- (NumberValue *)topLeft {
    return [self valueAtColumn:1 row:1];
}

- (NumberValue *)topRight {
    return [self valueAtColumn:self.columns row:1];
}

- (NumberValue *)bottomLeft {
    return [self valueAtColumn:1 row:self.rows];
}

- (NumberValue *)bottomRight {
    return [self valueAtColumn:self.columns row:self.rows];
}

- (void)setTopLeft:(NumberValue *)topLeft {
    [self setValue:topLeft atColumn:1 row:1];
}

- (void)setTopRight:(NumberValue *)topRight {
    [self setValue:topRight atColumn:self.columns row:1];
}

- (void)setBottomLeft:(NumberValue *)bottomLeft {
    [self setValue:bottomLeft atColumn:1 row:self.rows];
}

- (void)setBottomRight:(NumberValue *)bottomRight {
    [self setValue:bottomRight atColumn:self.columns row:self.rows];
}

- (id)initWithColumns:(int)columns rows:(int)rows {
    if (self=[super init]) {
        self.rows=rows;
        self.columns=columns;
    }
    return self;
}

- (NumberMatrix *)copy {
    NumberMatrix *copy = [[NumberMatrix alloc] initWithColumns:self.columns rows:self.rows];
    copy.values=[self.values mutableCopy];
    copy.name=self.name;
    return copy;
}

- (NumberValue *)determinant {
    NumberValue *determinant;
    
    if ([self squareSize]==2) {
        determinant=[[self.topLeft multiplyBy:self.bottomRight] subtract:[self.topRight multiplyBy:self.bottomLeft]];
    } else if ([self squareSize]==1) {
        determinant = self.topLeft;//only one thing in matrix, that is determinant
    } else if ([self squareSize]>0) {
        //minors
        //alternate + - + along top row
        NumberValue *sum = [NumberValue value:0];
        
        BOOL positive = YES;
        for (int column = 1; column<=self.columns; column++) {
            int positiveOrNegative = (((int)positive)*2)-1;
            NumberValue *multiplier = [NumberValue value:positiveOrNegative];//1 or -1
            NumberValue *coefficient = [[self valueAtColumn:column row:1] multiplyBy:multiplier];//go along top with + and -
            
            NumberMatrix *minorMatrix = [self copy];
            [minorMatrix deleteRow:1];
            [minorMatrix deleteColumn:column];
            NumberValue *minorDeterminant = [minorMatrix determinant];
            NumberValue *term = [coefficient multiplyBy:minorDeterminant];
            sum = [sum add:term];
            
            positive=!positive;//alternate
        }
        
        determinant=sum;
    }
    
    return determinant;
}

- (NumberMatrix *)scalarMultiply:(NumberValue *)scalar {
    NumberMatrix *matrix=[[NumberMatrix alloc] initWithColumns:self.columns rows:self.rows];
    for (int column = 1; column<=self.columns; column++) {
        for (int row = 1; row<=self.rows; row++) {
            NumberValue *newValue = [self valueAtColumn:column row:row];
            NumberValue *multiplied = [newValue multiplyBy:scalar];
            
            [matrix setValue:multiplied atColumn:column row:row];
        }
    }
    
    NSString *myName=self.name;
    if (myName.length>1) {
        myName=[NSString stringWithFormat:@"(%@)", myName];
    }
    NSString *scalarName = [scalar display];
    if ([scalarName containsString:@"+"]||[scalarName containsString:@"-"]) {
        scalarName = [NSString stringWithFormat:@"(%@)", scalarName];
    }
    NSString *newName = [NSString stringWithFormat:@"%@%@", scalarName, myName];
    matrix.name = newName;
    return matrix;
}

- (NumberMatrix *)multiplyBy:(NumberMatrix *)matrix {
    NumberMatrix *product;
    if (self.columns==matrix.rows) {
        product=[[NumberMatrix alloc] initWithColumns:matrix.columns rows:self.rows];
        for (int column = 1; column<=matrix.columns; column++) {
            for (int row = 1; row<=self.rows; row++) {
                NumberValue *newValue = [NumberValue value:0];
                
                for (int index = 1; index<=self.columns; index++) {
                    NumberValue *valueInSelf = [self valueAtColumn:index row:row];
                    NumberValue *valueInOther = [matrix valueAtColumn:column row:index];
                    NumberValue *multiplied = [valueInSelf multiplyBy:valueInOther];
                    newValue = [newValue add:multiplied];
                }
                
                [product setValue:newValue atColumn:column row:row];
            }
        }
    }
    NSString *myName=self.name;
    if (myName.length>1) {
        myName=[NSString stringWithFormat:@"(%@)", myName];
    }
    NSString *otherName = matrix.name;
    if (otherName.length>1) {
        otherName=[NSString stringWithFormat:@"(%@)", otherName];
    }
    NSString *newName = [NSString stringWithFormat:@"%@ x %@", myName, otherName];
    product.name = newName;
    return product;
}

- (NumberMatrix *)addMatrix:(NumberMatrix *)matrix {
    NumberMatrix *sum;
    if (self.rows==matrix.rows&&self.columns==matrix.columns) {
        sum = [[NumberMatrix alloc] initWithColumns:self.columns rows:self.rows];
        for (int column = 1; column<=self.columns; column++) {
            for (int row=1; row<=self.rows; row++) {
                NumberValue *myValue = [self valueAtColumn:column row:row];
                NumberValue *otherValue = [matrix valueAtColumn:column row:row];
                NumberValue *valueSum = [myValue add:otherValue];
                [sum setValue:valueSum atColumn:column row:row];
            }
        }
    }
    sum.name=[NSString stringWithFormat:@"%@ + %@", self.name, matrix.name];
    return sum;
}

#pragma mark - Archiving

#define MATRIX_VALUES @"Matrix Values"
#define ROWS @"Rows"
#define COLUMNS @"Columns"
#define NAME @"Name"

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeObject:self.values forKey:MATRIX_VALUES];
    [aCoder encodeInt:self.rows forKey:ROWS];
    [aCoder encodeInt:self.columns forKey:COLUMNS];
    [aCoder encodeObject:self.name forKey:NAME];
}

- initWithCoder:(NSCoder *)aDecoder {
    int columns = [aDecoder decodeIntForKey:COLUMNS];
    int rows = [aDecoder decodeIntForKey:ROWS];
    if (self=[self initWithColumns:columns rows:rows]) {
        self.values=[aDecoder decodeObjectForKey:MATRIX_VALUES];
        self.name=[aDecoder decodeObjectForKey:NAME];
    }
    return self;
}

@end

@interface NumberList ()

@property (nonatomic, strong) NSArray *listValues;

@end

@implementation NumberList

- (NSString *)display {
    return [NSString stringWithFormat:@"List (length %d): [%@]", self.length, [self.listValues componentsJoinedByString:@", "]];
}

#define LIST_VALUES @"List Values"
#define NAME_VALUES @"Name of list"

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeObject:self.listValues forKey:LIST_VALUES];
    [aCoder encodeObject:self.name forKey:NAME_VALUES];
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[super init]) {
        self.listValues=[aDecoder decodeObjectForKey:LIST_VALUES];
        self.name = [aDecoder decodeObjectForKey:NAME_VALUES];
    }
    return self;
}

- (NSArray *)listValues {
    if (!_listValues) {
        _listValues=[NSArray array];
    }
    return _listValues;
}

- (unsigned int)length {
    return self.listValues.count;
}

- (void)appendObject {
    self.listValues=[self.listValues arrayByAddingObject:[NumberValue value:0]];
}

- (NumberValue *)valueAtIndex:(unsigned int)index {
    return [self.listValues objectAtIndex:index];
}

- (void)setValue:(NumberValue *)value atIndex:(unsigned int)index {
    NSMutableArray *values = [self.listValues mutableCopy];
    [values replaceObjectAtIndex:index withObject:value];
    self.listValues=[values copy];
}

- (id)initWithLength:(unsigned int)length {
    if (self=[super init]) {
        for (int n=0; n<length; n++) {
            [self appendObject];
        }
    }
    return self;
}

- (void)deleteIndex:(unsigned int)index {
    NSMutableArray *values = [self.listValues mutableCopy];
    [values removeObjectAtIndex:index];
    self.listValues=[values copy];
}

- (NumberValue *)mean {
    NumberValue *sum = [NumberValue value:0];
    for (NumberValue *value in self.listValues) {
        sum = [sum add:value];
    }
    NumberValue *divideByCount = [sum divideBy:[NumberValue value:self.length]];
    return divideByCount;
}

- (NSString *)description {
    return [NSString stringWithFormat:@"List with values: %@", self.listValues];
}

- (NumberValue *)geometricMean {
    NumberValue *product = [NumberValue value:1];
    for (NumberValue *value in self.listValues) {
        product=[product multiplyBy:value];
    }
    DecimalNumber *number = product.real;
    DecimalNumber *root = [DecimalNumber number:self.length];
    DecimalNumber *geometric = [number integerRoot:root];
    NumberValue *geoMean = [NumberValue number:geometric];
    return geoMean;
}

- (NSSet *)modes {
    NSMutableSet *modes = [NSMutableSet setWithCapacity:self.length];
    NSArray *sorted = [self sortedValues];
    int maxOccurance = 0;
    int occurance = 1;
    NumberValue *previousValue;
    for (NumberValue *value in sorted) {
        if ([previousValue isEqualToNumber:value]) {
            occurance++;
        } else {
            occurance=1;
        }
        if (occurance>maxOccurance) {
            modes = [NSMutableSet setWithObject:value];
            maxOccurance=occurance;
        } else if (occurance==maxOccurance) {
            [modes addObject:value];
        }
        previousValue=value;
    }
    return [modes copy];
}

- (NSArray *)sortedValues {
    return [self.listValues sortedArrayUsingComparator:^NSComparisonResult(NumberValue *value1, NumberValue *value2) {
        double abs1 = [value1 absoluteValue].value;
        double abs2 = [value2 absoluteValue].value;
        NSComparisonResult result = NSOrderedSame;
        if (abs1>abs2) {
            result = NSOrderedDescending;
        } else if (abs2>abs1) {
            result = NSOrderedAscending;
        }
        return result;
    }];
}

- (NumberValue *)median {
    NSArray *sorted = [self sortedValues];
    int length = sorted.count;
    NumberValue *median;
    int index = length/2;
    if (length%2) {//odd, find middle
        median = [sorted objectAtIndex:index];
    } else {
        int firstIndex = index-1;
        NumberValue *second = [sorted objectAtIndex:index];
        NumberValue *first = [sorted objectAtIndex:firstIndex];
        median = [[first add:second] divideBy:[NumberValue value:2]];
    }
    return median;
}

- (NumberValue *)populationStandardDeviation {
    
    NumberValue *mean = [self mean];
    
    //standardDeviation
    NumberValue *sum = [NumberValue value:0];
    for (NumberValue *value in self.listValues) {
        NumberValue *valueMinusMean = [value subtract:mean];
        NumberValue *valueMinusMeanSquared = [valueMinusMean square];
        sum = [sum add:valueMinusMeanSquared];
    }
    NumberValue *amount = [NumberValue value:self.listValues.count];
    sum = [sum divideBy:amount];
    NumberValue *sample = [sum squareRoot];
    return sample;
}

- (NumberValue *)sampleStandardDeviation {
    NumberValue *mean = [self mean];
    
    //standardDeviation
    NumberValue *sum = [NumberValue value:0];
    for (NumberValue *value in self.listValues) {
        NumberValue *valueMinusMean = [value subtract:mean];
        NumberValue *valueMinusMeanSquared = [valueMinusMean square];
        sum = [sum add:valueMinusMeanSquared];
    }
    NumberValue *oneLessThanAmount = [NumberValue value:self.listValues.count-1];
    sum = [sum divideBy:oneLessThanAmount];
    NumberValue *sample = [sum squareRoot];
    return sample;
}

@end


