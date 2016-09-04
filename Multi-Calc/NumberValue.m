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
#import "NSArray+Convenience.h"
#import "ProgramBrain.h"

static long long factorial(int x) {
    long long multiplied = 1;
    for (int n=2; n<=x; n++) {
        multiplied*=n;
    }
    return multiplied;
}

@implementation NumberValue

- (id)init {
    if (self=[super init]) {
        self.real=[DecimalNumber zero];
        self.imaginary = [DecimalNumber imaginaryZero];
    }
    return self;
}

+ (NumberValue *)pi {
    static NumberValue *pi;
    if (!pi) {
        pi = [self number:[DecimalNumber pi]];
    }
    return pi;
}

+ (NumberValue *)e {
    static NumberValue *e;
    if (!e) {
        e = [self number:[DecimalNumber e]];
    }
    return e;
}

+ (NumberValue *)two {
    static NumberValue *two; //two will always be constant
    //two is never equal to three. not even for very large values of two.
    if (!two) {
        two = [self number:[DecimalNumber two]];
    }
    return two;
}

+ (NumberValue *)negativeOne {
    static NumberValue *negativeOne;
    if (!negativeOne) {
        negativeOne = [self number:[DecimalNumber negativeOne]];
    }
    return negativeOne;
}

- (NumberValue *)roundedToZeroIfClose {
    double absolute = ABS([[self absoluteValue] value]);
    if (absolute < pow(10, -30)) {
        return [NumberValue zero];
    } else {
        return self;
    }
}

- (BOOL)isEqualToNumber:(NumberValue *)number {
    BOOL realSame = [self.real isEqualTo:(ExpressionType)number.real];
    BOOL imagSame = [self.imaginary isEqualTo:(ExpressionType)number.imaginary];
    BOOL errorSame = [self.error isEqualToString:number.error];
    BOOL noError = !(self.error||number.error);
    return realSame&&imagSame&&(errorSame||noError);
}

- (BOOL)isEqual:(id)object {
    return [self isEqualToNumber:object];
}
- (BOOL)isEqualTo:(id)object {
    return [self isEqualToNumber:object];
}

- (NSUInteger)numberHash {
    return [self.real hash]^[self.imaginary hash]^[self.error hash];
}

- (NSUInteger)hash {
    return [self numberHash];
}

- (BOOL)looksLikeNumber:(NumberValue *)number {
    return [self.display isEqualToString:number.display];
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

- (BOOL)respondsToSelector:(SEL)aSelector {
    return [super respondsToSelector:aSelector]||[[[NumberAngle alloc] init] respondsToSelector:aSelector];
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

- (BOOL)nonZero {//useful, for example, when calling [number nonZero]: tells if number exists and is nonzero
    return ![self isZero];
}

- (DecimalNumber *)theta {//need to check quadrants
    if ([self.real isZero]) {//arc tan won't work, since there's a divide by 0 error
        static DecimalNumber *piOverTwo;
        if (!piOverTwo) piOverTwo = [[DecimalNumber pi] decimalNumberByDividingBy:[DecimalNumber two]];
        if (self.imaginary.negative) {
            return [piOverTwo decimalNumberByMultiplyingBy:[DecimalNumber negativeOne]];
        }
        return piOverTwo;
    }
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
    return [[self add:other] divideBy:[NumberValue two]];
}

- (id)initWithRadius:(DecimalNumber *)radius angle:(DecimalNumber *)angle {
    if (self=[self init]) {
        DecimalNumber *cosine = [angle cosine];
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

+ (NumberValue *)zero {//static storage does not work here
    static NumberValue *zero;
    if (!zero) {
        zero = [self number:[[DecimalNumber alloc] init]];
    }
    return zero;
}

+ (NumberValue *)one {
    static NumberValue *one;
    if (!one) {
        one = [self number:[DecimalNumber one]];
    }
    return one;
}

+ (NumberValue *)i {
    static NumberValue *i;
    if (!i) {
        i = [[NumberValue alloc] init];
        i.imaginary = [DecimalNumber i];
    }
    return i;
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
/*
- (NSUInteger)hash {
    return [self.real numberHash]^[self.imaginary numberHash]^[self.error hash]
}
*/
- (double)value {
    return [[self real] doubleValue];
}

- (double)imaginaryPart {
    return [[self imaginary] doubleValue];
}

- (void)setValue:(double)value {
    DecimalNumber *number= [DecimalNumber number:value];
    self.real=number;
}

- (void)setImaginaryPart:(double)imaginaryPart {
    DecimalNumber *number = [[DecimalNumber alloc] initWithDouble:imaginaryPart];
    number.imaginary=YES;
    self.imaginary=number;
}

- (void)setImaginary:(DecimalNumber *)imaginary {
    BOOL isImaginary = imaginary.isImaginary;
    if (!isImaginary) {
        NSLog(@"Setting imaginary to real number");
        imaginary.imaginary=YES;
    }
    _imaginary=imaginary;
}

+ (NumberValue *)value:(double)value {
    NumberValue *output = [[NumberValue alloc] init];
    DecimalNumber *imaginary = [DecimalNumber imaginaryZero];
    output.imaginary=imaginary;
    output.real=[[DecimalNumber alloc] initWithDouble:value];
    return output;
}

+ (NumberValue *)error:(NSString *)error {
    NumberValue *output = [NumberValue value:nan([error cStringUsingEncoding:NSUTF8StringEncoding])];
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
    if (![self goodAndNotBlank]) {
        if (![self.error isEqualToString:ERROR_BLANKINPUT]) {//if not blank, not good
            return NO;
        }
    }
    if (isnan(self.value)) {
        return NO;
    }
    return YES;
}

- (BOOL)goodAndNotBlank {
    return !self.error && !self.real.isNotANumber && !self.imaginary.isNotANumber;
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
        answer.real=[[self.real decimalNumberByMultiplyingBy:number.real] decimalNumberByAdding:[self.imaginary decimalNumberByMultiplyingBy:number.imaginary]];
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
    answer.imaginary=[self.imaginary decimalNumberByAdding:number.imaginary];//will be imaginary;
    return answer;
}

- (NumberValue *)subtract:(NumberValue *)number {
    NumberValue *answer = [self prepareForBasicOperationWith:number];
    answer.real=[self.real decimalNumberBySubtracting:number.real];
    answer.imaginary=[self.imaginary decimalNumberBySubtracting:number.imaginary];//will be imaginary
    return answer;
}

+ (NumberValue *)integer:(NSInteger)integer {
    return [self number:[[DecimalNumber alloc] initWithInt:integer]];
}

//raise a complex number to the power of i
- (NumberValue *)toTheIthPower {
    //(a+bi)^i = (cis ln r) / e^theta
    DecimalNumber *r = [self radius];
    DecimalNumber *theta = [self theta];
    DecimalNumber *lnR = [r naturalLog];
    DecimalNumber *oneOverEToTheta = [[theta eToPower] decimalReciprocal];
    NumberValue *exponential = [[NumberValue alloc] initWithRadius:oneOverEToTheta angle:lnR];
    exponential.error=self.error;
    [exponential setSigFigsFromNumber:self];
    return exponential;
}

- (void)setSigFigsFromNumber:(NumberValue *)number{
    #warning SIG_FIGS_COMPLEX//look up how to actually do this
    self.real.significantFigures=MAX(number.real.significantFigures, number.imaginary.significantFigures);
    self.imaginary.significantFigures=MAX(number.real.significantFigures, number.imaginary.significantFigures);
}


//raise a complex number to any real power. including zero and negatives
- (NumberValue *)toRealPower:(DecimalNumber *)realPower {
    //(a+bi)^x=r^x * e^(theta i x)
    //raise radius to power and multiply angle by power
    //works with realPower = 0 because radius = 1 and angle = 0
    NumberValue *exponential = [[NumberValue alloc] initWithRadius:[self.radius toPower:realPower] angle:[self.theta decimalNumberByMultiplyingByDecimalNumber:realPower]];
    exponential.error=self.error;
    [exponential setSigFigsFromNumber:self];
    return exponential;
}

- (NumberValue *)eToPower {
    //e^(a+bi) = e^a * e^bi
    NumberValue *exponential = [[NumberValue number:[self.real eToPower]] multiplyBy:[[NumberValue alloc] initWithRadius:[DecimalNumber one] angle:[self.imaginary madeReal]]];
    [exponential setSigFigsFromNumber:self];
    return exponential;
}

- (NumberValue *)toPower:(NumberValue *)exponent {
    //self^(c+di) = self^c * (self^d)^i
    if (![self goodAndNotBlank]) return self;
    if (![exponent goodAndNotBlank]) return exponent;
    NumberValue *exponential = [[self toRealPower:exponent.real] multiplyBy:[[self toRealPower:[exponent.imaginary madeReal]] toTheIthPower]];
    [exponential setSigFigsFromNumber:self];
    return exponential;
}

//returns a zero, with the same error as the receiver
- (NumberValue *)prepareForUnaryOperation {
    NumberValue *answer = [[NumberValue zero] copy];
    answer.error=self.error;
    [answer setSigFigsFromNumber:self];
    return answer;
}

- (NumberValue *)absoluteValue {//distance from zero on complex plane
    NumberValue *answer = [self prepareForUnaryOperation];
    if ([self.imaginary isZero]||!self.imaginary) {
        answer.real = [self.real absoluteValue];
    } else {
        answer.real=[[[self.real decimalNumberByMultiplyingBy:self.real] decimalNumberBySubtracting:[self.imaginary decimalNumberByMultiplyingBy:self.imaginary]] squareRoot];
    }
    return answer;
}

- (NumberValue *)negate {
    return [self multiplyBy:[NumberValue negativeOne]];
}

- (NumberValue *)reciprocal {
    return [[NumberValue one] divideBy:self];
}

- (NumberValue *)squareRoot {
    NumberValue *answer = [self prepareForUnaryOperation];
    if (![self.imaginary isZero]) { //imaginary is nonzero! Untested
        //deal with sqrt(i) here
        if (![self.real isZero]) { //real is nonzero!. We are now doing the sqrt of a complex number
            //sqrt(a+bi)
            //equation from http://www.physicsforums.com/showthread.php?t=303777
            DecimalNumber *abs = [self absoluteValue].real; //sqrt(a^2+b^2)
            DecimalNumber *half = [DecimalNumber oneHalf];
            DecimalNumber *real = [[half decimalNumberByMultiplyingBy:[abs decimalNumberByAdding:self.real]] squareRoot];
            DecimalNumber *imaginary = [[half decimalNumberByMultiplyingBy:[abs decimalNumberBySubtracting:self.real]] squareRoot];
            imaginary.imaginary=YES;
            
            answer.real = real;
            answer.imaginary=imaginary;
            
        } else { //real is zero
            //sqrt(bi)
            NumberValue *sqrti = [[[NumberValue one] add:[NumberValue i]] divideBy:[NumberValue number:[[DecimalNumber two] squareRoot]]]; //from http://www.wolframalpha.com/input/?i=sqrt(i)&incTime=true, sqrt(i) = (1+i)/sqrt(2)
            NumberValue *negativeMultiplier = [NumberValue one]; //multiply by 1 if nonnegative, i if negative
            if (self.imaginary.negative) {
                negativeMultiplier = [NumberValue i];
            }
            DecimalNumber *absoluteValue = [self.imaginary absoluteValue]; //real, positive number
            NumberValue *sqrtAbsoluteValue = [NumberValue number:[absoluteValue squareRoot]];
            NumberValue *sqrt = [[sqrti multiplyBy:negativeMultiplier] multiplyBy:sqrtAbsoluteValue];
            
            answer.real = sqrt.real;
            answer.imaginary=sqrt.imaginary;
        }
        
    } else {
        if ([self.real negative]) {
            answer.imaginary=[self.real squareRoot];
        } else { //positive
            answer.real=[self.real squareRoot];
        }
    }
    [answer setSigFigsFromNumber:self];
    return answer;
}

- (NumberValue *)square {
    return [self multiplyBy:self];
}

#warning TEST_INVERSE_TRIG //including complex
- (NumberAngle *)arcsine {
    //http://functions.wolfram.com/ElementaryFunctions/ArcSin/27/ShowAll.html
    NumberValue *i = [NumberValue i];
    NumberValue *inLog = [[self multiplyBy:i] add:[[[NumberValue one] subtract:[self square]] squareRoot]];
    NumberValue *value = [[i negate] multiplyBy:[inLog naturalLog]];
    NumberAngle *angle = [[NumberAngle alloc] initWithRadians:value];
    angle.numberValue.error = self.error;
    [angle.numberValue setSigFigsFromNumber:self];
    return angle;
}
- (NumberAngle *)arccosine {
    NumberValue *i = [NumberValue i];
    NumberValue *inLog = [[self multiplyBy:i] add:[[[NumberValue one] subtract:[self square]] squareRoot]];
    NumberValue *value = [[[NumberValue pi] divideBy:[NumberValue two]] add:[[NumberValue i] multiplyBy:[inLog naturalLog]]];
    NumberAngle *angle = [[NumberAngle alloc] initWithRadians:value];
    angle.numberValue.error = self.error;
    [angle.numberValue setSigFigsFromNumber:self];
    return angle;
}
- (NumberAngle *)arctangent {
    //is there a way to do this in terms of asin and acos?
    //this way uses two logarithms
    //http://functions.wolfram.com/ElementaryFunctions/ArcTan/27/ShowAll.html
    NumberValue *value;
    //if real, treat separately, without calling natural log to avoid looping
    if ([self.imaginary isZero]) {
        //use taylor series
        value = [NumberValue number:[self.real arctan]];
    } else {
        NumberValue *i = [NumberValue i];
        NumberValue *iz = [i multiplyBy:self];
        value = [[i divideBy:[NumberValue two]] multiplyBy:[[[[NumberValue one] subtract:iz] naturalLog] subtract:[[[NumberValue one] add:iz] naturalLog]]];
    }
    
    NumberAngle *angle = [[NumberAngle alloc] initWithRadians:value];
    angle.numberValue.error = self.error;
    [angle.numberValue setSigFigsFromNumber:self];
    return angle;
}
- (NumberAngle *)arccosecant {
    NumberAngle *angle = [[self reciprocal] arcsine];
    [angle.numberValue setSigFigsFromNumber:self];
    return angle;
}
- (NumberAngle *)arcsecant {
    NumberAngle *angle = [[self reciprocal] arccosine];
    [angle.numberValue setSigFigsFromNumber:self];
    return angle;
}
- (NumberAngle *)arccotangent {
    NumberAngle *angle = [[self reciprocal] arctangent];
    [angle.numberValue setSigFigsFromNumber:self];
    return angle;
}

//inverse hyperbolic trig!
- (NumberAngle *)hyperbolicArcsine {
    NumberValue *value = [[self add:[[[self square] add:[NumberValue one]] squareRoot]] naturalLog];
    NumberAngle *angle = [[NumberAngle alloc] initWithRadians:value];
    angle.numberValue.error = self.error;
    [angle.numberValue setSigFigsFromNumber:self];
    return angle;
}
- (NumberAngle *)hyperbolicArccosine {
    NumberValue *value = [[self add:[[[self square] subtract:[NumberValue one]] squareRoot]] naturalLog];
    NumberAngle *angle = [[NumberAngle alloc] initWithRadians:value];
    angle.numberValue.error = self.error;
    [angle.numberValue setSigFigsFromNumber:self];
    return angle;
}
- (NumberAngle *)hyperbolicArctangent {
    NumberValue *one = [NumberValue one];
    NumberValue *addOne = [one add:self];
    NumberValue *subOne = [one subtract:self];
    NumberValue *value = [[[addOne naturalLog] subtract:[subOne naturalLog]] divideBy:[NumberValue two]];
    NumberAngle *angle = [[NumberAngle alloc] initWithRadians:value];
    angle.numberValue.error = self.error;
    [angle.numberValue setSigFigsFromNumber:self];
    return angle;
}
- (NumberAngle *)hyperbolicArccosecant {
    NumberAngle *angle = [[self reciprocal] hyperbolicArcsine];
    [angle.numberValue setSigFigsFromNumber:self];
    return angle;
}
- (NumberAngle *)hyperbolicArcsecant {
    NumberAngle *angle = [[self reciprocal] hyperbolicArccosine];
    [angle.numberValue setSigFigsFromNumber:self];
    return angle;
}
- (NumberAngle *)hyperbolicArccotangent {
    NumberAngle *angle = [[self reciprocal] hyperbolicArctangent];
    [angle.numberValue setSigFigsFromNumber:self];
    return angle;
}

//change of base formula
- (NumberValue *)logBase:(NumberValue *)base {
    //log b of x is ln x / ln b
    //use ln because it's faster (I think)
    return [[self naturalLog] divideBy:[base naturalLog]];
}
- (NumberValue *)logBase10 {
    return [self logBase:[NumberValue integer:10]];
}

//with this rule, all negatives and imaginary numbers are accounted for
- (NumberValue *)naturalLog {
    //ln(re^itheta) = ln(r) + itheta due to the rules of logarithms
    //can't just plug this in because this causes a loop naturallog -> theta -> arctan -> naturallog
    NumberValue *naturalLog = [[NumberValue number:[self.radius naturalLog]] add:[[NumberValue i] multiplyBy:[NumberValue number:self.theta]]];
    [naturalLog setSigFigsFromNumber:self];
    return naturalLog;
}
- (NumberValue *)ln {
    return [self naturalLog];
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
    BOOL(^substantialDouble)(double) = ^BOOL(double value) {
        double maximum=pow(10, -50);
        BOOL small = ABS(value)<maximum;
        return !small;
    };
    NSString *(^realimagDisplay)(DecimalNumber *, DecimalNumber *) = ^NSString *(DecimalNumber * realDecimal, DecimalNumber * imagDecimal) {
        NSString *displayString;
        //get double values, but only use them to determine whether to display real or imag parts
        double imag = [imagDecimal doubleValue];
        double real = [realDecimal doubleValue];
        if (substantialDouble(imag)) {
            BOOL imaginaryPartIsNegative = imag<0;
            if (imaginaryPartIsNegative) {
                imagDecimal = [imagDecimal decimalNumberByMultiplyingBy:[DecimalNumber negativeOne]];
                //imag*=-1; (not necessary because it will never be read)
            }
            NSString *imagDisplay=[NSNumberFormatter stringFromDecimal:imagDecimal]; //display of decimal number
            if ([imagDisplay isEqualToString:@"1i"]) imagDisplay=@"i"; //if the imaginary is 1i, display i
            if (substantialDouble(real)) {
                NSString *realDisplay = [NSNumberFormatter stringFromDecimal:realDecimal];//display of decimal number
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
    NSString *display = realimagDisplay(self.real, self.imaginary);
    if (self.units) {
        display = [display stringByAppendingString:[@" " stringByAppendingString:[self.units display]]];
    }
    return display;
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
    return [self initWithRadians:[aDecoder decodeObjectForKey:RADIANS_KEY]];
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
        if (![self.numberValue goodAndNotBlank]) { //invalid number, don't bother converting
            return self.numberValue;
        } else {
            return [self defaultSettingNumberValue];//for example 3*30° uses degrees not radians
        }
    }
    return nil;
}

- (double)radianValue {
    return self.numberValue.value;
}

//this class method return a static object, so don't change it
+ (DecimalNumber *)conversionRadiansToDegrees {
    static DecimalNumber *conversionRadiansToDegrees = nil;
    if (!conversionRadiansToDegrees) {
        DecimalNumber *pi = [DecimalNumber pi];
        conversionRadiansToDegrees = [[DecimalNumber decimalNumberWithString:@"180"] decimalNumberByDividingBy:pi];
    }
    return conversionRadiansToDegrees;
}

//this class method returns a static object. cannot be changed
+ (DecimalNumber *)conversionDegreesToRadians {
    static DecimalNumber *conversionDegreesToRadians = nil;
    if (!conversionDegreesToRadians) {
        DecimalNumber *pi = [DecimalNumber pi];
        conversionDegreesToRadians = [pi decimalNumberByDividingBy:[DecimalNumber decimalNumberWithString:@"180"]];
    }
    return conversionDegreesToRadians;
}

- (NumberValue *)defaultSettingNumberValue {
    NumberValue *value = [self.numberValue copy];
    if (![self settingRadians]) {
        DecimalNumber *conversionRadiansToDegrees = [self.class conversionRadiansToDegrees];
        value.real = [self.numberValue.real decimalNumberByMultiplyingBy:conversionRadiansToDegrees];
        value.imaginary = [self.numberValue.imaginary decimalNumberByMultiplyingBy:conversionRadiansToDegrees];
    }
    return value;
}

- (id)initWithNumberValue:(NumberValue *)value {//input default unit
    if (self=[super init]) {
        if (![self settingRadians]) {//convert to radians from degrees
            
            DecimalNumber *conversionDegreesToRadians = [self.class conversionDegreesToRadians];
            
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
        self.numberValue=[[NumberValue alloc] init];
    }
    return self;
}

- (NSString *)display {
    if ([self.numberValue error]) {
        return [self.numberValue error];
    }
    if (self.numberValue.real.isNotANumber||self.numberValue.imaginary.isNotANumber) {
        return self.numberValue.display;
    }
    if ([self settingRadians]) {
        return [self.numberValue display];
    } else {
        DecimalNumber *conversionRadiansToDegrees = [self.class conversionRadiansToDegrees];
        
        NumberValue *degreesNumber = [[NumberValue alloc] init];
        degreesNumber.real = [self.numberValue.real decimalNumberByMultiplyingBy:conversionRadiansToDegrees];
        degreesNumber.imaginary = [self.numberValue.imaginary decimalNumberByMultiplyingBy:conversionRadiansToDegrees];
        NSString *degreesDisplay = [degreesNumber display];
        
        return [NSString stringWithFormat:@"%@°", degreesDisplay];
    }
}

- (id)copy {
    NumberAngle *angle = [[NumberAngle alloc] initWithNumberValue:[self.numberValue copy]];
    return angle;
}

- (id)copyWithZone:(NSZone *)zone {
    return [self copy];
}

//from 0 to 2π
//returns a copy. the receiver does not change
- (NumberAngle *)simplified {
    NumberValue *number = [self.numberValue copy];
    NumberValue *twoPi = [NumberValue number:[DecimalNumber twoPi]];
    while (number.value>2*M_PI) {
        number = [number subtract:twoPi];
    }
    while (number.value<0) {
        number = [number add:twoPi];
    }
    return [[NumberAngle alloc] initWithRadians:number];
}

- (double)value {
    return [[self numberValue] value];
}

//could use property for complex numbers described at http://www.wolframalpha.com/input/?i=properties+of+sine
- (NumberValue *)sine {
    //could also use taylor series
    //x-x^3/6+x^5/120...
    NumberValue *z = [self simplified].numberValue;
    NumberValue *exponential = [[z multiplyBy:[NumberValue i]] eToPower];
    NumberValue *halfI = [[NumberValue i] divideBy:[NumberValue two]];
    NumberValue *answer = [halfI multiplyBy:[[exponential reciprocal] subtract:exponential]];
    [answer setSigFigsFromNumber:self.numberValue];
    return answer;
}

//from http://functions.wolfram.com/ElementaryFunctions/Cos/27/ShowAll.html
- (NumberValue *)cosine {
    //could also use taylor series
    //1-x^2/2+x^4/24...
    //must avoid infinite loop radius:angle: -> cosine -> eToPower -> radius:angle:
    //in this loop, the input of cosine is real.
    //use taylor series in this case.
    if ([self.numberValue.imaginary isZero]) {
        NumberValue *answer = [NumberValue number:[self.numberValue.real cosine]];
        [answer setSigFigsFromNumber:self.numberValue];
        return answer;
    } else {
        NumberValue *z = [self simplified].numberValue;
        NumberValue *exponential = [[z multiplyBy:[NumberValue i]] eToPower];
        NumberValue *answer = [[exponential add:[exponential reciprocal]] divideBy:[NumberValue two]];
        [answer setSigFigsFromNumber:self.numberValue];
        return answer;
    }
}
- (NumberValue *)tangent {
    //divides sin/cos
    
    return [[self sine] divideBy:[self cosine]];
}
- (NumberValue *)cosecant {
    // reciprocal of sine
    return [[self sine] reciprocal];
}
- (NumberValue *)secant {
    // reciprocal of cosine
    return [[self cosine] reciprocal];
}
- (NumberValue *)cotangent {
    // reciprocal of tangent
    return [[self cosine] divideBy:[self sine]];
}

- (NumberValue *)hyperbolicSine {
    //sinhx = (e^x-e^-x)/2
    NumberAngle *simplified = [self simplified];
    NumberValue *x = simplified.numberValue;
    NumberValue *eToThe = [x eToPower]; //need to make this always work, even for imaginary x
    NumberValue *eToTheNegative = [eToThe reciprocal];//e^-x = 1/e^x
    NumberValue *result = [[eToThe subtract:eToTheNegative] divideBy:[NumberValue two]];
    [result setSigFigsFromNumber:self.numberValue];
    return result;
}

- (NumberValue *)hyperbolicCosine {
    //coshx = (e^x+e^-x)/2
    NumberAngle *simplified = [self simplified];
    NumberValue *x = simplified.numberValue;
    NumberValue *eToThe = [x eToPower]; //need to make this always work, even for imaginary x
    NumberValue *eToTheNegative = [eToThe reciprocal];//e^-x = 1/e^x
    NumberValue *result = [[eToThe add:eToTheNegative] divideBy:[NumberValue two]];
    [result setSigFigsFromNumber:self.numberValue];
    return result;
}

- (NumberValue *)hyperbolicTangent {
    return [[self hyperbolicSine] divideBy:[self hyperbolicCosine]];
}

- (NumberValue *)hyperbolicCotangent {
    return [[self hyperbolicCosine] divideBy:[self hyperbolicSine]];
}

- (NumberValue *)hyperbolicSecant {
    return [[self hyperbolicCosine] reciprocal];
}

- (NumberValue *)hyperbolicCosecant {
    return [[self hyperbolicSine] reciprocal];
}

- (NumberValue *)cis {
    NumberValue *cis = [[NumberValue alloc] initWithRadius:[DecimalNumber one] angle:self.numberValue.real];
    [cis setSigFigsFromNumber:self.numberValue];
    return cis;
}

+ (NumberAngle *)value:(double)value {
    NumberAngle *output = [[NumberAngle alloc] init];
    output.numberValue.imaginary=[DecimalNumber imaginaryZero];
    output.numberValue.real=[DecimalNumber number:value];
    return output;
}

+ (NumberAngle *)error:(NSString *)error {
    NumberAngle *output = [NumberAngle value:nan([error cStringUsingEncoding:NSUTF8StringEncoding])];
    if ([error isEqualToString:ERROR_BLANKINPUT]) {
        output.numberValue.real=[DecimalNumber zero];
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
    static NumberCoordinate *blankCoordinate;
    if (!blankCoordinate) {
        blankCoordinate = [[NumberCoordinate alloc] initWithX:[NumberValue error:ERROR_BLANKINPUT] y:[NumberValue error:ERROR_BLANKINPUT] z:[NumberValue error:ERROR_BLANKINPUT]];
    }
    return blankCoordinate;
}

- (id)copy {
    return [[NumberCoordinate alloc] initWithX:[self.x copy] y:[self.y copy] z:[self.z copy]];
}

- (id)copyWithZone:(NSZone *)zone {
    return [self copy];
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
    return [cosinetheta arccosine];
}

+ (NumberVector *)blankVector {
    static NumberVector *vector;
    if (!vector) {
        vector = [[NumberVector alloc] initWithX:[NumberValue error:ERROR_BLANKINPUT] y:[NumberValue error:ERROR_BLANKINPUT] z:[NumberValue error:ERROR_BLANKINPUT]];
    }
    return vector;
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

- (id)copyWithZone:(NSZone *)zone {
    return self;
}

- (NSString *)display {
    return @"Number Polar Coordinates not supported";
}

@synthesize r=_r, theta=_theta;

@end

#pragma mark - Matrices

@interface NumberMatrix ()

@property (nonatomic, strong) NSMutableArray *values;//array of numbervalues read like a book

@end

@implementation NumberMatrix

+ (NumberMatrix *)identityWithSize:(unsigned int)matrixSize {
    NumberMatrix *identity = [[NumberMatrix alloc] initWithColumns:matrixSize rows:matrixSize]; //will raise exception if size is 0
    NumberValue *one = [NumberValue one];
    for (int diagonalIndex=1; diagonalIndex<=matrixSize; diagonalIndex++) {
        [identity setValue:one atColumn:diagonalIndex row:diagonalIndex];
    }
    return identity;
}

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
    for (int row = self.rows; row>=1; row--) {//must go backward to keep the ordering straight
        int indexToDelete = [self indexOfColumn:column row:row];
        [self.values removeObjectAtIndex:indexToDelete];
    }
    self.columns--;
}

//function returns the size of a matrix, like 3 for a 3x3, or 0 if matrix is not square
- (unsigned int)squareSize {
    if (self.rows==self.columns) {
        return self.rows;
    }
    return 0;
}

+ (NumberValue *)defaultValue {
    static NumberValue *defaultValue;
    if (!defaultValue) {
        defaultValue = [[NumberValue alloc] init];
    }
    return defaultValue;
}

@synthesize values=_values;

//lazy instantiation creates matrix of zeros
- (NSMutableArray *)values {
    if (!_values) {
        _values=[NSMutableArray arrayWithCapacity:self.columns*self.rows];
        for (int n=1; n<=self.rows*self.columns; n++) {
            [_values addObject:[self.class defaultValue]];
        }
    }
    return _values;
}

- (int)indexOfColumn:(int)column row:(int)row {//column and row start at 1 and go to [matrix].columns and [matrix].rows
    return (row-1)*self.columns+(column-1);//reads like book
}

//column and row start at 1 and go to [matrix].columns and [matrix].rows
- (NumberValue *)valueAtColumn:(int)column row:(int)row {
    int index = [self indexOfColumn:column row:row];
    return [self.values objectAtIndex:index];
}

//column and row start at 1 and go to [matrix].columns and [matrix].rows
- (void)setValue:(NumberValue *)value atColumn:(int)column row:(int)row {
    int index = [self indexOfColumn:column row:row];
    [self.values replaceObjectAtIndex:index withObject:value];
}

- (void)setValues:(NSArray *)values {
    if ([values allObjectsAreOfClass:[NumberValue class]]) {
        if (values.count==self.rows*self.columns) {
            _values=[values mutableCopy];
        }
    }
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

- (NSString *)description { //for logging
    return [NSString stringWithFormat:@"%dx%d Matrix with values:%@", self.rows, self.columns, self.values];
}

+ (void)invalidCreationWithColumns:(int)columns rows:(int)rows {
    [NSException raise:@"NumberMatrix Creation Exception" format:@"NumberMatrix must be created with positive row and column counts. Rows:%d and Columns:%d are invalid", rows, columns];
}

- (id)initWithColumns:(int)columns rows:(int)rows {
    if (columns<1 || rows<1) {
        [self.class invalidCreationWithColumns:columns rows:rows];
        return nil;
    }
    
    if (self=[super init]) {
        self.rows=rows;
        self.columns=columns;
    }
    return self;
}

- (id)init {
    [self.class invalidCreationWithColumns:0 rows:0];
    return nil;
}

- (NumberMatrix *)copy {
    NumberMatrix *copy = [[NumberMatrix alloc] initWithColumns:self.columns rows:self.rows];
    copy.values=[self.values mutableCopy];
    copy.name=self.name;
    return copy;
}

- (id)copyWithZone:(NSZone *)zone {
    return [self copy];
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
        
        for (int column = 1; column<=self.columns; column++) {
            int row = 1; // go across the top
            BOOL subtract = (column+row)%2;//negative if column+row is odd
            NumberValue *coefficient = [self valueAtColumn:column row:row];
            
            NumberMatrix *minorMatrix = [self copy];
            [minorMatrix deleteRow:row];
            [minorMatrix deleteColumn:column];
            NumberValue *minorDeterminant = [minorMatrix determinant];
            NumberValue *term = [coefficient multiplyBy:minorDeterminant];
            //go along top with + and -
            if (subtract) {
                sum = [sum subtract:term];
            } else {//add
                sum = [sum add:term];
            }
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

- (NumberValue *)sumOfRow:(int)row {
    NumberValue *sum = [NumberValue zero];
    for (int column=1; column<=self.columns; column++) {
        sum = [sum add:[self valueAtColumn:column row:row]];
    }
    return sum;
}

- (NumberValue *)sumOfColumn:(int)column {
    NumberValue *sum = [NumberValue zero];
    for (int row=1; row<=self.rows; row++) {
        sum = [sum add:[self valueAtColumn:column row:row]];
    }
    return sum;
}

- (NumberValue *)sumOfAllValues {
    NumberValue *sum = [NumberValue zero];
    for (int row=1; row<=self.rows; row++) {
        sum = [sum add:[self sumOfRow:row]];
    }
    return sum;
}

- (NumberMatrix *)chiSquaredMatrix {
    NumberMatrix *expectedValue = [[NumberMatrix alloc] initWithColumns:self.columns rows:self.rows];
    NumberValue *total = [self sumOfAllValues];
    for (int row=1; row<=self.rows; row++) {
        for (int column=1; column<=self.columns; column++) {
            [expectedValue setValue:[[[self sumOfColumn:column] multiplyBy:[self sumOfRow:row]] divideBy:total] atColumn:column row:row];
        }
    }
    return expectedValue;
}

- (NumberValue *)chiSquaredValue {
    NumberMatrix *matrix = [self chiSquaredMatrix];
    NumberValue *sum = [NumberValue zero];
    for (int column=1; column<=self.columns; column++) {
        for (int row=1; row<=self.rows; row++) {
            sum = [sum add:[[[matrix valueAtColumn:column row:row] subtract:[self valueAtColumn:column row:row]] square]];
        }
    }
    return sum;
}

//creates the cofactor matrix. returns nil if reciever is not square
- (NumberMatrix *)cofactorMatrix {
    unsigned int matrixSize = [self squareSize];
    NumberMatrix *cofactorMatrix;
    if (matrixSize==1) {
        //cofactor matrix of 1x1 matrix is the 1x1 identity matrix
        cofactorMatrix = [NumberMatrix identityWithSize:matrixSize];
    } else if (matrixSize) {
        cofactorMatrix = [[NumberMatrix alloc] initWithColumns:matrixSize rows:matrixSize];
        
        for (int column = 1; column<=self.columns; column++) {
            for (int row = 1; row<=self.rows; row++) {
                NumberMatrix *cofactorElementMatrix = [self copy];//cofactor element matrix is the original matrix with the row and column of the element deleted
                [cofactorElementMatrix deleteColumn:column];
                [cofactorElementMatrix deleteRow:row];
                NumberValue *cofactorElement = [cofactorElementMatrix determinant];
                BOOL negativeInSignMatrix = (row+column)%2; //if row+column is odd, sign matrix is negative
                if (negativeInSignMatrix) {
                    cofactorElement = [cofactorElement negate];
                }
                
                [cofactorMatrix setValue:cofactorElement atColumn:column row:row];
            }
        }
    }
    cofactorMatrix.name=[NSString stringWithFormat:@"Cofactor(%@)", self.name];
    return cofactorMatrix;
}

//flips rows and columns
- (NumberMatrix *)transpose {
    NumberMatrix *transpose = [[NumberMatrix alloc] initWithColumns:self.rows rows:self.columns];//flipped intentionally
    
    for (int row=1; row<=self.rows; row++) {
        for (int column=1; column<=self.columns; column++) {
            NumberValue *element = [[self valueAtColumn:column row:row] copy];
            [transpose setValue:element atColumn:row row:column];//this are flipped
        }
    }
    transpose.name=[NSString stringWithFormat:@"T(%@)", self.name];
    return transpose;
}

//transpose of cofactor matrix
- (NumberMatrix *)adjoint {
    NumberMatrix *adjoint = [[self cofactorMatrix] transpose];
    adjoint.name = [NSString stringWithFormat:@"Adjoint(%@)", self.name];
    return adjoint;
}

#define INVERSE_BY_ADJOINT_METHOD 1 //either 1 or 0 work, I don't know which is faster. 1 seems more exact.

//inverse of a matrix! the return value, multiplied by the reciever, should yield the identity matrix
- (NumberMatrix *)inverse {
    NumberMatrix *inverse;
    NumberValue *determinant = [self determinant]; //for self to be invertible, determinant must exist and be nonzero
    if ([determinant nonZero]) {//determinant exists (square matrix) and is nonzero (invertible)
#if INVERSE_BY_ADJOINT_METHOD
         if ([self squareSize]==1) {
             //inverse of 1x1 matrix is 1/value because inverse*value=1
             inverse = [[NumberMatrix alloc] initWithColumns:1 rows:1];
             inverse.topLeft=[self.topLeft reciprocal];
         } else {
             //inverse of A is 1/|A| * adjoint(A)
             NumberMatrix *adjoint = [self adjoint];
             NumberValue *reciprocalOfDeterminant = [determinant reciprocal];
             inverse = [adjoint scalarMultiply:reciprocalOfDeterminant];
         }
#else
        
        NumberMatrix *augmentedMatrix = [self copy];
        for (int column = 1; column<=self.columns; column++) {
            [augmentedMatrix appendColumn];
            [augmentedMatrix setValue:[NumberValue one] atColumn:column+self.columns row:column];
        }
        NumberMatrix *solved = [augmentedMatrix solvedAugmentedMatrix];
        for (int column = 1; column<=self.columns; column++) {
            [solved deleteColumn:1];
        }
        inverse = solved;
#endif
    }
    inverse.name = [NSString stringWithFormat:@"1/(%@)", self.name];
    return inverse;
}

- (NumberMatrix *)pseudoInverse {
    //Xdagger = (XtX)^-1*Xt
    NumberMatrix *transpose = [self transpose];
    NumberMatrix *XtX = [transpose multiplyBy:self];
    NumberMatrix *XtXInverse = [XtX inverse];
    return [XtXInverse multiplyBy:transpose];
}

- (BOOL)diagonalIsNonZero {
    BOOL nonZero = YES;
    for (int column = 1; column<self.rows; column++) {
        nonZero = nonZero && [[self valueAtColumn:column row:column] nonZero];
    }
    return nonZero;
}

- (int)randomRowIndexWhereColumnIsNonZero:(int)column { //if there is not one, returns 0
    NSArray *randomRows = [ProgramBrain randomlyOrderedNumbersBetweenMin:1 andMax:self.rows];
    for (NSNumber *rowNumber in randomRows) {
        int row = [rowNumber intValue];
        if ([[self valueAtColumn:column row:row] nonZero]) {
            return row;
        }
    }
    return 0;
}

- (NSMutableArray *)rowsWhereColumnIsNonZero:(int)column {
    NSMutableArray *rows = [NSMutableArray arrayWithCapacity:self.rows];
    for (int row = 1; row<=self.rows; row++) {
        if ([[self valueAtColumn:column row:row] nonZero]) {
            [rows addObject:[NSNumber numberWithInt:row]];
        }
    }
    return rows;
}

- (void)makeDiagonalNonZero { //untested
    int index = 0;//don't let index get above 30 (making diagonal not zero would be impossible)
    while (![self diagonalIsNonZero] && index<30) {
        
        /*
        NSMutableDictionary *possibleRowsForColumns = [NSMutableDictionary dictionaryWithCapacity:self.rows];
        NSMutableDictionary *rowForColumn = [NSMutableDictionary dictionaryWithCapacity:self.rows];
        for (int column = 1; column<=self.rows; column++) {
            NSMutableArray *possibleRows = [self rowsWhereColumnIsNonZero:column];
            [possibleRowsForColumns setObject:possibleRows forKey:[NSNumber numberWithInt:column]];
        }
        for (int iteration = 0; iteration<10; iteration++) {//do this a few times
            
            for (int column = 1; column<=self.rows; column++) {
                NSNumber *columnNumber = [NSNumber numberWithInt:column];
                NSMutableArray *possibleRows = [possibleRowsForColumns objectForKey:columnNumber];
                if (![possibleRows count]) return; //impossible, no possible rows
                if ([possibleRows count]==1) {
                    [rowForColumn setObject:[possibleRows objectAtIndex:0] forKey:columnNumber];
                }
            }
        }
        NSLog(@"Taken Rows");
         */
        
        for (int column = 1; column<=self.rows; column++) {
            int rowToSwap = [self randomRowIndexWhereColumnIsNonZero:column];
            if (rowToSwap) { //otherwise, will not work, because there is not row where the column has any value
                [self swapRow:column withRow:rowToSwap];
            } else {
                return;
            }
        }
        
        
        index++;
    }
}

//solves an augmented matrix. The left partition of an augmented matrix is a square.
- (NumberMatrix *)solvedAugmentedMatrix {
    NumberMatrix *augmented;
    if (self.rows<self.columns) {//rows must be fewer than columns
        augmented = [self copy];//work with copy
        [augmented makeDiagonalNonZero];
        for (int column = 1; column<=self.rows; column++) {//go through every column in the left partition
            
            //first make a 1 where row==column, on diagonal
            NumberValue *currentValue = [augmented valueAtColumn:column row:column];
            [augmented multiplyRow:column byScalar:[currentValue reciprocal]];
            
            for (int row=1; row<=self.rows; row++) {//go through rows, skipping the diagonal
                if (row!=column) {//skip the diagonal
                    
                    currentValue = [augmented valueAtColumn:column row:row]; //must become 0
                    //not on diagonal, value should be zero
                    NumberValue *multiplier = [currentValue negate]; // x add to 1 multiplied by negative x to get 0
                    //multiply row on diagonal by negative of currentvalue, then add to current value and store in current row
                    [augmented multiplyRow:column byScalar:multiplier thenAddToAndStoreInRow:row];
                }
            }
        }
    
    }
    augmented.name = [NSString stringWithFormat:@"Solve(%@)", self.name];
    return augmented;
}

//row operations
- (void)multiplyRow:(int)row byScalar:(NumberValue *)scalar {
    for (int column = 1; column<=self.columns; column++) {
        NumberValue *currentValue = [self valueAtColumn:column row:row];
        NumberValue *multiplied = [currentValue multiplyBy:scalar];
        [self setValue:multiplied atColumn:column row:row];
    }
}

- (void)multiplyRow:(int)row byScalar:(NumberValue *)scalar thenAddToAndStoreInRow:(int)destinationRow { //probably trying to get a zero
    for (int column = 1; column<=self.columns; column++) {
        NumberValue *valueInMultipliedRow = [self valueAtColumn:column row:row];
        NumberValue *multiplied = [valueInMultipliedRow multiplyBy:scalar];
        NumberValue *valueInDestinationRow = [self valueAtColumn:column row:destinationRow];
        NumberValue *added = [valueInDestinationRow add:multiplied];
        
        added = [added roundedToZeroIfClose];//if really close to zero, become zero
        
        [self setValue:added atColumn:column row:destinationRow];
    }
}

- (void)swapRow:(int)row1 withRow:(int)row2 {
    for (int column = 1; column<=self.columns; column++) {
        NumberValue *in1 = [self valueAtColumn:column row:row1];
        NumberValue *in2 = [self valueAtColumn:column row:row2];
        [self setValue:in1 atColumn:column row:row2];
        [self setValue:in2 atColumn:column row:row1];
    }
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

- (NSUInteger)numberHash {
    return [self.values hash]^self.rows^self.columns^[self.name hash];
}

- (NSUInteger)hash {
    return [self numberHash];
}

- (BOOL)isEqualTo:(NumberMatrix *)object {
    return self==object||(self.class==object.class && self.rows==object.rows && self.columns==object.columns && [self.values isEqual:object.values] && [self.name isEqualToString:object.name]);
}

@end


#pragma mark - Lists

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
    self.listValues=[self.listValues arrayByAddingObject:[NumberValue zero]];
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

+ (NumberValue *)arithmeticMeanOfList:(NSArray *)list {
    NumberValue *sum = [self sumOfList:list];
    NumberValue *dividedByCount = [sum divideBy:[NumberValue integer:list.count]];
    return dividedByCount;
}

- (NumberValue *)arithmeticMean {
    return [self.class arithmeticMeanOfList:self.listValues];
}

- (NSString *)description {
    return [self display];
}

- (NumberValue *)geometricMean {
    //geometric mean of a list is the length's root of the product of all values
    //for example, geometric mean of three numbers is cube root of the product of the three numbers
    //described here: http://en.wikipedia.org/wiki/Geometric_mean
    //can also be calculated by taking the product of the length's root of each number
    
    DecimalNumber *root = [[DecimalNumber alloc] initWithInt:self.length];
    
    DecimalNumber *product = [DecimalNumber one];//start at one and multiply from here
    for (NumberValue *value in self.listValues) {//for every list value
        DecimalNumber *realNumber = value.real;//this decreases functionality, for example, geometric mean of i*i*i*i will no longer work
        DecimalNumber *rootedNumber = [realNumber integerRoot:root];//take the root
        NSLog(@"%@ root of %@ is %@", root, realNumber, rootedNumber);
        product=[product decimalNumberByMultiplyingBy:rootedNumber];
    }
    NumberValue *geoMean = [NumberValue number:product];
    return geoMean;
}

- (BOOL)containsZero {
    return [self.listValues containsObjectWhichPasses:^BOOL(NumberValue *value) {
        return [value isZero];
    }];
}

- (NumberValue *)harmonicMean {
    //explained at http://www.wolframalpha.com/input/?i=harmonic+mean
    //1/H = sum from i=1 to i=count of 1/object at count
    if ([self containsZero]) {
        return [NumberValue zero];
    }
    NumberValue *sumOfReciprocals = [self sumOfReciprocals];
    NumberValue *mean = [[NumberValue integer:self.length] divideBy:sumOfReciprocals];
    return mean;
}

//returns modes of list. Modes of 5,4,3 are 5,4,3. Modes of 5,4,4 are (is) 4. Modes of 5, 5, 4, 4, 3 are 5, 4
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

//number in the middle, when sorted
//if the count is 
- (NumberValue *)median {
    NSArray *sorted = [self sortedValues];
    int length = self.length;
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
    if (self.listValues.count<2) {
        return [NumberValue zero];
    }
    
    NumberValue *mean = [self arithmeticMean];
    
    //standardDeviation
    NumberValue *sum = [NumberValue zero];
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

+ (NumberValue *)sampleSSDOfList:(NSArray *)list {
    if (list.count<2) {//list values does not exist, or it has 0 or one items
        return [NumberValue zero];
    }
    
    NumberValue *mean = [self arithmeticMeanOfList:list];
    
    //standardDeviation
    NumberValue *sum = [NumberValue zero];
    for (NumberValue *value in list) {
        NumberValue *valueMinusMean = [value subtract:mean];
        NumberValue *valueMinusMeanSquared = [valueMinusMean square];
        sum = [sum add:valueMinusMeanSquared];
    }
    NumberValue *oneLessThanAmount = [NumberValue integer:list.count-1];
    sum = [sum divideBy:oneLessThanAmount];
    NumberValue *sample = [sum squareRoot];
    return sample;
}

- (NumberValue *)sampleStandardDeviation {
    return [self.class sampleSSDOfList:self.listValues];
}

- (id)forwardingTargetForSelector:(SEL)aSelector {
    if ([self.listValues respondsToSelector:aSelector]) {
        return self.listValues;
    }
    NumberValue *sum = [self sum];
    if ([sum respondsToSelector:aSelector]) {
        return sum;
    }
    return nil;
}

+ (NumberValue *)sumOfList:(NSArray *)list {
    NumberValue *sum = [NumberValue zero];
    for (NumberValue *value in list) {
        sum = [sum add:value];
    }
    return sum;
}

- (NumberValue *)sum {
    return [self.class sumOfList:self.listValues];
}

//sum of 1/x for every value x in list
- (NumberValue *)sumOfReciprocals {
    NumberValue *sum = [NumberValue zero];
    for (NumberValue *value in self.listValues) {
        sum = [sum add:[value reciprocal]];
    }
    return sum;
}

@end

#pragma mark - Double List

@interface NumberDoubleList ()

@property (strong, nonatomic) NSArray *list1;
@property (strong, nonatomic) NSArray *list2;

@end

@implementation NumberDoubleList

- (int)count {
    return self.length;
}

- (NumberValue *)firstValueAtIndex:(unsigned int)index secondValue:(NumberValue *__autoreleasing *)second {
    if (second) *second=self.list2[index];
    return self.list1[index];
}

- (NumberValue *)sumOfList1 {
    NumberValue *sum = [NumberValue zero];
    for (NumberValue *value in self.list1) {
        sum = [sum add:value];
    }
    return sum;
}

- (NumberValue *)sumOfList2 {
    NumberValue *sum = [NumberValue zero];
    for (NumberValue *value in self.list2) {
        sum = [sum add:value];
    }
    return sum;
}

- (NumberValue *)goodnessOfFit {
    NumberValue *sumOfExpected = [self sumOfList1];
    NumberValue *sumOfExperimental = [self sumOfList2];
    NumberValue *sum = [NumberValue zero];
    for (int index=0; index<self.length; index++) {
        //expected value in list 1 might be a percentage. in this case (and in all others, it should work then too), take the value in list 1, multiply by the sum of experimental, and divide by the sum of list 1.
        NumberValue *expected = [[self.list1[index] multiplyBy:sumOfExperimental] divideBy:sumOfExpected];
        sum = [sum add:[[[expected subtract:self.list2[index]] square] divideBy:expected]];
    }
    return sum;
}

- (double)probAssumingNullHypothesisGOF {
    int degreesOfFreedom = self.length-1;
    double chiSquared = [self goodnessOfFit].value;
    return chisqr(degreesOfFreedom, chiSquared);
}

- (NumberValue *)correlation {
    //http://statistics.about.com/od/Descriptive-Statistics/a/How-To-Calculate-The-Correlation-Coefficient.htm
    //http://www.stattrek.com/regression/linear-regression.aspx
    NumberValue *xBar = [NumberList arithmeticMeanOfList:self.list1];
    NumberValue *yBar = [NumberList arithmeticMeanOfList:self.list2];
    NumberValue *sx = [NumberList sampleSSDOfList:self.list1];
    NumberValue *sy = [NumberList sampleSSDOfList:self.list2];
    NumberValue *sum = [NumberValue zero];
    for (int i=0; i<self.length; i++) {
        NumberValue *zxi = [[self.list1[i] subtract:xBar] divideBy:sx];
        NumberValue *zyi = [[self.list2[i] subtract:yBar] divideBy:sy];
        sum = [sum add:[zxi multiplyBy:zyi]];
    }
    return [sum divideBy:[NumberValue integer:self.length-1]];
}

- (NumberValue *)slope {
    //http://www.easycalculation.com/analytical/learn-least-square-regression.php
    return [[[self correlation] multiplyBy:[NumberList sampleSSDOfList:self.list2]] divideBy:[NumberList sampleSSDOfList:self.list1]];
}

- (NumberValue *)intercept {
    //http://www.easycalculation.com/analytical/learn-least-square-regression.php
    return [[NumberList arithmeticMeanOfList:self.list2] subtract:[self.slope multiplyBy:[NumberList arithmeticMeanOfList:self.list1]]];
}

- (void)deleteIndex:(unsigned int)index {
    NSMutableArray *values1 = [self.list1 mutableCopy];
    [values1 removeObjectAtIndex:index];
    self.list1=[values1 copy];
    NSMutableArray *values2 = [self.list2 mutableCopy];
    [values2 removeObjectAtIndex:index];
    self.list2=[values2 copy];
}

- (void)appendObjects {
    self.length++;
}

- (NSString *)display {
    return [NSString stringWithFormat:@"Double list with first:%@ second%@", self.list1, self.list2];
}

- (NSString *)description {
    return self.display;
}

- (id)copyWithZone:(NSZone *)zone {
    NumberDoubleList *copy = [[self.class alloc] init];
    copy.list1=self.list1;
    copy.list2=self.list2;
    return copy;
}

- (NSUInteger)hash {
    return self.numberHash;
}

- (NSUInteger)numberHash {
    return self.list1.hash^self.list2.hash;
}

- (BOOL)isEqualTo:(NumberDoubleList *)object {
    return self==object || ([self isMemberOfClass:object.class]&&[self.list1 isEqual:object.list1]&&[self.list2 isEqual:object.list2]);
}

- (BOOL)isEqual:(id)object {
    return [self isEqualTo:object];
}

#define LIST1_KEY @"List1 key in double list"
#define LIST2_KEY @"List2 key in double list"
- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeObject:self.list1 forKey:LIST1_KEY];
    [aCoder encodeObject:self.list2 forKey:LIST2_KEY];
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[self init]) {
        self.list1=[aDecoder decodeObjectForKey:LIST1_KEY];
        self.list2=[aDecoder decodeObjectForKey:LIST2_KEY];
    }
    return self;
}

- (NSArray *)list1 {
    if (!_list1) {
        _list1=[NSArray array];
    }
    return _list1;
}

- (NSArray *)list2 {
    if (!_list2) {
        _list2 = [NSArray array];
    }
    return _list2;
}

- (unsigned int)length {
    return self.list1.count;
}

- (void)setValues:(NumberValue *)value1 :(NumberValue *)value2 atIndex:(unsigned int)index {
    NSMutableArray *mutable1 = [self.list1 mutableCopy];
    NSMutableArray *mutable2 = [self.list2 mutableCopy];
    mutable1[index]=value1;
    mutable2[index]=value2;
    self.list1=[mutable1 copy];
    self.list2=[mutable2 copy];
}

- (void)setLength:(unsigned int)length {
    while (length>self.list1.count) {
        self.list1=[self.list1 arrayByAddingObject:[NumberValue zero]];
    }
    while (length>self.list2.count) {
        self.list2=[self.list2 arrayByAddingObject:[NumberValue zero]];
    }
    if (length<self.list1.count) {
        self.list1=[self.list1 subarrayWithRange:NSMakeRange(0, length)];
    }
    if (length<self.list2.count) {
        self.list2=[self.list2 subarrayWithRange:NSMakeRange(0, length)];
    }
}

- (id)initWithLength:(unsigned int)length {
    if (self=[self init]) {
        self.length=length;
    }
    return self;
}

@end

#pragma mark - N-Dimensional Vectors

@interface NumberNVector ()

@property (nonatomic, strong) NSMutableArray *vectorValues;//mutable array of numbervalues

@end

@implementation NumberNVector

- (NumberValue *)dotMultiply:(NumberNVector *)vector {
    NumberValue *sum = [NumberValue zero];
    for (int n=0; n<self.dimensions; n++) {
        sum = [sum add:[[self valueAtDimension:n] multiplyBy:[vector valueAtDimension:n]]];
    }
    return sum;
}

- (double)simpleDotMultiply:(NumberNVector *)vector {
    double sum=0;
    for (int n=0; n<self.dimensions; n++) {
        sum+=[self valueAtDimension:n].value*[vector valueAtDimension:n].value;
    }
    return sum;
}

- (void)insertArtificialCoord {
    [self.vectorValues insertObject:[NumberValue one] atIndex:0];
}

- (NumberNVector *)minus:(NumberNVector *)vector {
    NumberNVector *difference = [[self.class alloc] initWithDimensions:self.dimensions];
    for (int n=0; n<self.dimensions; n++) {
        [difference setValue:[[self valueAtDimension:n] subtract:[vector valueAtDimension:n]] atDimension:n];
    }
    return difference;
}

- (NumberNVector *)add:(NumberNVector *)vector {
    NumberNVector *sum = [[self.class alloc] initWithDimensions:self.dimensions];
    for (int n=0; n<self.dimensions; n++) {
        [sum setValue:[[self valueAtDimension:n] add:[vector valueAtDimension:n]] atDimension:n];
    }
    return sum;
}

- (NumberNVector *)timesScalar:(NumberValue *)scalar {
    NumberNVector *times = [[self.class alloc] initWithDimensions:self.dimensions];
    for (int n=0; n<self.dimensions; n++) {
        [times setValue:[[self valueAtDimension:n] multiplyBy:scalar] atDimension:n];
    }
    return times;
}

#define VECTOR_VALUES_KEY @"key for storing n vector values"

- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)state objects:(__unsafe_unretained id [])buffer count:(NSUInteger)len {
    return [self.vectorValues countByEnumeratingWithState:state objects:buffer count:len];
}

- (id)initWithDimensions:(int)dimensions {
    if (self=[self init]) {
        self.vectorValues = [NSMutableArray arrayWithCapacity:dimensions];
        for (int dimension=0; dimension<dimensions; dimension++) {
            [self.vectorValues addObject:[NumberValue value:uniform(1, 10)]];
        }
    }
    return self;
}

- (int)dimensions {
    return self.vectorValues.count;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeObject:self.vectorValues forKey:VECTOR_VALUES_KEY];
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[self init]) {
        self.vectorValues = [NSMutableArray arrayWithArray:[aDecoder decodeObjectForKey:VECTOR_VALUES_KEY]];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    NumberNVector *copy = [[self.class alloc] initWithDimensions:self.dimensions];
    for (int dimension=0; dimension<self.dimensions; dimension++) {
        [copy setValue:[self valueAtDimension:dimension] atDimension:dimension];
    }
    return copy;
}

- (NumberValue *)valueAtDimension:(int)dimension {
    return self.vectorValues[dimension];
}

- (void)setValue:(NumberValue *)value atDimension:(int)dimension {
    self.vectorValues[dimension]=value;
}

- (NSArray *)valueDisplays {
    NSMutableArray *valueDisplays = [NSMutableArray arrayWithCapacity:self.dimensions];
    for (id <NumberWrapper> value in self) {
        [valueDisplays addObject:[value display]];
    }
    return [valueDisplays copy];
}

- (NSString *)display {
    return [NSString stringWithFormat:@"<%@>", [[self valueDisplays] componentsJoinedByString:@", "]];
}

- (NSString *)description {
    return self.display;
}

- (NSUInteger)numberHash {
    return [self.vectorValues hash];
}

- (NSUInteger)hash {
    return [self numberHash];
}

- (BOOL)isEqualTo:(NumberNVector *)object {
    return self==object||(self.class==object.class&&[self.vectorValues isEqual:object.vectorValues]);
}

- (BOOL)isEqual:(id)object {
    return [self isEqualTo:object];
}

@end

#pragma mark - Hyperplane

@interface NumberHyperplane ()

@end

@implementation NumberHyperplane
#define HYPERPLANE_MODEL_KEY @"hyperplane model key"

- (void)standardize {
    self.model=[self.model timesScalar:[[NumberValue one] divideBy:[self.model valueAtDimension:0]]];
}

- (NumberValue *)resultForInput:(NumberNVector *)input {
    return [input dotMultiply:self.model];
}

- (double)simpleResultForInput:(NumberNVector *)input {
    return [input simpleDotMultiply:self.model];
}

- (NSString *)display {
    return [NSString stringWithFormat:@"Hyperplane (%@)", self.model];
}

- (NSString *)description {
    return self.display;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeObject:self.model forKey:HYPERPLANE_MODEL_KEY];
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[self init]) {
        self.model=[aDecoder decodeObjectForKey:HYPERPLANE_MODEL_KEY];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    NumberHyperplane *copy = [[self.class alloc] init];
    copy.model = self.model;
    return copy;
}

- (BOOL)isEqualTo:(id)object {
    return self==object||(self.class==object && [self.model isEqualTo:[object model]]);
}

- (BOOL)isEqual:(id)object {
    return [self isEqualTo:object];
}

- (NSUInteger)numberHash {
    return [self.model numberHash];
}

- (NSUInteger)hash {
    return [self numberHash];
}

@end


#pragma mark - Data Set

@interface NumberDataSet ()

@property (nonatomic, strong) NSArray *results;
@property (nonatomic, strong) NSArray *inputs;
@property int inputDimensions;

@end

@implementation NumberDataSet

#define RESULTS_KEY @"Key for results"
#define INPUTS_KEY @"Key for inputs"
#define BINARY_KEY @"Key for binary"
- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeObject:self.results forKey:RESULTS_KEY];
    [aCoder encodeObject:self.inputs forKey:INPUTS_KEY];
    [aCoder encodeBool:self.binary forKey:BINARY_KEY];
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[self init]) {
        self.results=[aDecoder decodeObjectForKey:RESULTS_KEY];
        self.inputs=[aDecoder decodeObjectForKey:INPUTS_KEY];
        self.binary = [aDecoder decodeBoolForKey:BINARY_KEY];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    NumberDataSet *copy = [[self.class alloc] init];
    copy.results = self.results;
    copy.inputs = self.inputs;
    copy.binary = self.binary;
    return copy;
}

- (NSUInteger)numberHash {
    return [self.results hash]^[self.inputs hash]^self.binary;
}

- (NSUInteger)hash {
    return [self numberHash];
}

- (BOOL)isEqualTo:(NumberDataSet *)object {
    return self==object||(self.class==object.class&&[self.results isEqual:object.results]&&[self.inputs isEqual:object.inputs]&&self.binary==object.binary);
}
- (BOOL)isEqual:(id)object {
    return [self isEqualTo:object];
}

- (NSString *)display {
    return [NSString stringWithFormat:@"Data Set binary:%d inputs:(%@) with results:(%@)", self.binary, self.inputs, self.results];
}

- (NSString *)description {
    return self.display;
}

- (void)setResult:(NumberValue *)result forInput:(NumberNVector *)input {
    [input insertArtificialCoord];
    self.results = [self.results arrayByAddingObject:result];
    self.inputs = [self.inputs arrayByAddingObject:input];
    self.inputDimensions = input.dimensions;
}

- (NSArray *)results {
    if (!_results) {
        _results = [NSArray array];
    }
    return _results;
}

@synthesize inputs=_inputs;
- (NSArray *)inputs {
    if (!_inputs) {
        _inputs = [NSArray array];
    }
    return _inputs;
}

- (void)setInputs:(NSArray *)inputs {
    _inputs=inputs;
    self.inputDimensions=[inputs[0] dimensions];
}

- (NumberNVector *)inputForN:(int)n {
    return self.inputs[n];
}

- (NumberValue *)resultForN:(int)n {
    return self.results[n];
}

- (NumberMatrix *)XMatrix {
    NumberMatrix *matrix = [[NumberMatrix alloc] initWithColumns:[self inputForN:0].dimensions rows:self.results.count];
    for (int n=0; n<self.inputs.count; n++) {
        NumberNVector *x = [self inputForN:n];
        for (int i=0; i<x.dimensions; i++) {
            [matrix setValue:[x valueAtDimension:i] atColumn:i+1 row:n+1];
        }
    }
    return matrix;
}

- (NumberMatrix *)YMatrix {
    NumberMatrix *matrix = [[NumberMatrix alloc] initWithColumns:1 rows:self.results.count];
    for (int n=0; n<self.results.count; n++) {
        [matrix setValue:[self resultForN:n] atColumn:1 row:n+1];
    }
    return matrix;
}

- (double)inSampleError:(NumberHyperplane *)hypothesis {
    int incorrectCount = 0;
    for (int n=0; n<self.results.count; n++) {
        double result = [(NumberValue *)self.results[n] value];
        NumberNVector *input = self.inputs[n];
        double resultFromHypothesis = [hypothesis simpleResultForInput:input];
        if (self.binary) {
            resultFromHypothesis = resultFromHypothesis>0 ? 1 : -1;
        }
        if (ABS(resultFromHypothesis-result)>1e-5) {
            incorrectCount++;
        }
    }
    return 1.*incorrectCount/self.results.count;
}

- (int)indexOfMisclassifiedPoint:(NumberHyperplane *)hypothesis {
    int counter = 0;
    int n = 0;//first random, then sequential
    while (YES) {
        int guess = randint(0, self.results.count-1);
        if (counter>15) {
            guess=n;
            n++;
            if (n>self.results.count) {
                return -1;
            }
        }
        double result = [(NumberValue *)self.results[guess] value];
        NumberNVector *input = self.inputs[guess];
        double resultFromHypothesis = [hypothesis simpleResultForInput:input];
        if (self.binary) {
            resultFromHypothesis = resultFromHypothesis>0 ? 1 : -1;
        }
        if (ABS(resultFromHypothesis-result)>1e-8) {
            return guess;
        }
        counter++;
    }
}

- (NumberHyperplane *)perceptron {
    return [self perceptron:[[NumberHyperplane alloc] init] pocket:NO];
}

#define PERCEPTRON_LIMIT 1000//maximum iterations
//pocket makes it much slower
- (NumberHyperplane *)perceptron:(NumberHyperplane *)initial pocket:(BOOL)pocket {
    NumberHyperplane *h = initial;
    h.model=[[NumberNVector alloc] initWithDimensions:self.inputDimensions];
    int counter = 0;
    NumberHyperplane *inPocket = initial;
    double errorInPocket = 0;
    if (pocket) {
        errorInPocket = [self inSampleError:inPocket];
    }
    while (counter<PERCEPTRON_LIMIT) {
        @autoreleasepool {
            int misclassified = [self indexOfMisclassifiedPoint:h];
            if (misclassified==-1) break;
            NumberValue *yn = [self resultForN:misclassified];
            NumberNVector *xn = [self inputForN:misclassified];
            h.model = [h.model add:[xn timesScalar:yn]];
            if (pocket) {
                double error = [self inSampleError:h];
                if (errorInPocket>error) {
                    errorInPocket=error;
                    inPocket=h;
                }
            }
            counter++;
        }
        if (counter%10==0) {
            //NSLog(@"counter:%d", counter);
        }
    }
    
    NSLog(@"error:%g", [self inSampleError:h]);
    if (pocket) {
        NSLog(@"error in pocket:%g", errorInPocket);
        return inPocket;
    }
    return h;
}

- (NumberHyperplane *)smartPerceptron {
    return [self perceptron:[self linearRegression] pocket:YES];
}

- (NumberHyperplane *)pocket {
    return [self perceptron:[[NumberHyperplane alloc] init] pocket:YES];
}

- (NumberHyperplane *)linearRegression {
    NumberMatrix *w = [[[self XMatrix] pseudoInverse] multiplyBy:[self YMatrix]];
    NumberNVector *model = [[NumberNVector alloc] initWithDimensions:self.inputDimensions];
    for (int i=0; i<self.inputDimensions; i++) {
        [model setValue:[w valueAtColumn:i+1 row:1] atDimension:i];
    }
    NumberHyperplane *plane = [[NumberHyperplane alloc] init];
    plane.model=model;
    NSLog(@"error:%g", [self inSampleError:plane]);
    return plane;
}

@end

