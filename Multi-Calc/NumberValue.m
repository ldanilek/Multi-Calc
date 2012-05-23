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
#import "NSDecimalNumber+AdvancedMath.h"
#import "NSNumberFormatter+DecimalNumber.h"

@implementation NumberValue

- (NSString *)description {
    return [self display];
}

- (NumberValue *)averageWithNumber:(NumberValue *)other {
    return [[self add:other] divideBy:[NumberValue value:2]];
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
    NSDecimalNumber *number= [NSDecimalNumber decimalNumberWithString:[NSString stringWithFormat:@"%g", value]];
    self.real=number;
}

- (void)setImaginaryPart:(double)imaginaryPart {
    NSDecimalNumber *number = [NSDecimalNumber decimalNumberWithString:[NSString stringWithFormat:@"%g", imaginaryPart]];
    number.imaginary=YES;
    self.imaginary=number;
}

+ (NumberValue *)value:(double)value {
    NumberValue *output = [[NumberValue alloc] init];
    output.imaginary=[NSDecimalNumber imaginaryNumber:0];
    output.real=[NSDecimalNumber number:value];
    output.error=NoError;
    return output;
}

+ (NumberValue *)error:(ErrorType)error {
    NumberValue *output = [NumberValue value:NIL_VALUE];
    if (error==BlankInput) {
        output.real=[NSDecimalNumber number:0];
    }
    output.error=error;
    return output;
}

- (BOOL)goodNumber {
    if (self.error==BlankInput) {
        return YES;
    }
    if (self.value==NIL_VALUE) {
        return NO;
    }
    if (self.error!=NoError) {
        return NO;
    }
    return YES;
}

- (BOOL)goodAndNotBlank {
    if (self.error==NoError) {
        return YES;
    } else {
        return NO;
    }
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
    answer.real=[[self.real decimalNumberByMultiplyingBy:number.real] decimalNumberBySubtracting:[self.imaginary decimalNumberByMultiplyingBy:number.imaginary]];
    answer.imaginary=[[self.real decimalNumberByMultiplyingBy:number.imaginary] decimalNumberByAdding:[self.imaginary decimalNumberByMultiplyingBy:number.real]];
    return answer;
}

- (NumberValue *)divideBy:(NumberValue *)number {
    NumberValue *answer = [self prepareForBasicOperationWith:number];
    NumberValue *complexConjugate=[number copy];
    complexConjugate.imaginary=[complexConjugate.imaginary decimalNumberByMultiplyingBy:[NSDecimalNumber number:-1]];
    NumberValue *numerator = [self multiplyBy:complexConjugate];
    NSDecimalNumber * denominator = [number multiplyBy:complexConjugate].real;
    if (!denominator) {
        return [NumberValue error:DivideByZero];
    }
    answer.real=[numerator.real decimalNumberByDividingBy:denominator];
    answer.imaginary=[numerator.imaginary decimalNumberByDividingBy:denominator];
    return answer;
}

- (NumberValue *)add:(NumberValue *)number {
    NumberValue *answer = [self prepareForBasicOperationWith:number];
    answer.real=[self.real decimalNumberByAdding:number.real];
    answer.imaginary=[self.imaginary decimalNumberByAdding:number.imaginary];
    return answer;
}

- (NumberValue *)subtract:(NumberValue *)number {
    NumberValue *answer = [self prepareForBasicOperationWith:number];
    answer.real=[self.real decimalNumberBySubtracting:number.real];
    answer.imaginary=[self.imaginary decimalNumberBySubtracting:number.imaginary];
    return answer;
}

- (NumberValue *)toPower:(NumberValue *)exponent {
    NumberValue *answer = [self prepareForBasicOperationWith:exponent];
    answer.real=self.real;
    if (exponent.imaginaryPart) {//actually not complex error, try and figure out
        return [NumberValue error:ComplexError];
    }
    if (exponent.value==floor(exponent.value)) {//whole number exponent
        if (exponent.value<0) {
            exponent.real=[exponent.real decimalNumberByMultiplyingBy:[NSDecimalNumber number:-1]];
            answer=[[NumberValue value:1] divideBy:self];
        }
        NumberValue *baseNumber= [answer copy];
        if (exponent.value==0) {
            return [NumberValue value:1];
        }
        for (int n=2; n<=exponent.value; n++) {
            answer=[answer multiplyBy:baseNumber];
        }
    } else {
        double test = pow(self.value, exponent.value);
        //double otherTest = pow(-10,(1/3));//return 1
        if (![[NSString stringWithFormat:@"%g", test] doubleValue] && self.value<0) {
            return [NumberValue error:ComplexError];
        }
        answer.value = pow(answer.value,exponent.value);
    }
    return answer;
}

- (NumberValue *)prepareForUnaryOperation {
    NumberValue *answer = [NumberValue value:0];
    answer.error=self.error;
    return answer;
}

- (NumberValue *)absoluteValue {
    NumberValue *answer = [self prepareForUnaryOperation];
    answer.value=sqrt(self.value*self.value+self.imaginaryPart*self.imaginaryPart);
    return answer;
}

- (NumberValue *)squareRoot {
    NumberValue *answer = [self prepareForUnaryOperation];
    if (self.imaginaryPart) {
        return [NumberValue error:ComplexError];//!deal with sqrt(i) here!
    } else {
        if (self.value<0) {
            answer.imaginary=[self.real squareRoot];
        } else {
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
    angle.radians=YES;
    return angle;
}

- (NumberAngle *)arcsine {
    return [[NumberAngle alloc] initWithValue:asin(self.value) radians:YES];
}
- (NumberAngle *)arccosine {
    return [[NumberAngle alloc] initWithValue:acos(self.value) radians:YES];
}
- (NumberAngle *)arctangent {
    return [[NumberAngle alloc] initWithValue:atan(self.value) radians:YES];
}
- (NumberAngle *)arccosecant {
    NumberAngle *angle = [[NumberAngle alloc] initWithValue:asin(1/self.value) radians:YES];
    if (!self.value) {
        angle.numberValue.error=DivideByZero;
    }
    return angle;
}
- (NumberAngle *)arcsecant {
    NumberAngle *angle = [[NumberAngle alloc] initWithValue:acos(1/self.value) radians:YES];
    if (!self.value) {
        angle.numberValue.error=DivideByZero;
    }
    return angle;
}
- (NumberAngle *)arccotangent {
    NumberAngle *angle = [[NumberAngle alloc] initWithValue:atan(1/self.value) radians:YES];
    if (!self.value) {
        angle.numberValue.error=DivideByZero;
    }
    return angle;
}

- (NumberValue *)logBase10 {
    return [NumberValue value:log10(self.value)];
}
- (NumberValue *)logNatural {
    return [NumberValue value:log(self.value)];
}
- (NumberValue *)integer {
    NumberValue *floored = [NumberValue value:floor(self.value)];
    floored.imaginaryPart=floor(self.value);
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
    if (self.error==Overflow) {
        return OVERFLOWERROR;
    }
    if (self.error==BlankInput) {
        return BLANKINPUTERROR;
    }
    if (self.error==DivideByZero) {
        return DIVIDEBYZEROERROR;
    }
    if (self.error==ComplexError) {
        return COMPLEXERROR;
    }
    if (self.error==DomainError) {
        return DOMAINERROR;
    }
    BOOL(^substantialDouble)(double) = ^(double value) {
        double minimum=-1*pow(10,-50);
        double maximum=pow(10, -50);
        BOOL big = !((minimum<value)&&(value<maximum));
        return big;
    };
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    formatter.generatesDecimalNumbers=YES;
    formatter.maximumFractionDigits=[Setting valueForSettingTitle:@"Decimal Place Value"];//get from code
    NSString *(^realimagDisplay)(NSDecimalNumber *, NSDecimalNumber *) = ^(NSDecimalNumber * realDecimal, NSDecimalNumber * imagDecimal) {
        double imag = [imagDecimal doubleValue];
        double real=[realDecimal doubleValue];
        if (substantialDouble(imag)) {
            BOOL imaginaryPartIsNegative = imag<0;
            if (imaginaryPartIsNegative) {
                imagDecimal = [imagDecimal decimalNumberByMultiplyingBy:[NSDecimalNumber number:-1]];
            }
            NSString *imagDisplay=[formatter stringFromDecimal:imagDecimal];
            if (imag==1) imagDisplay=@"";
            if (substantialDouble(real)) {
                NSString *realDisplay = [formatter stringFromDecimal:imagDecimal];
                if (imaginaryPartIsNegative) {
                    return [NSString stringWithFormat:@"%@-%@i", realDisplay, imagDisplay];
                } else {
                    return [NSString stringWithFormat:@"%@+%@i", realDisplay, imagDisplay];
                }
            } else {
                return [NSString stringWithFormat:@"%@i", imagDisplay];
            }
        } else {
            NSString *display = [formatter stringFromDecimal:realDecimal];
            return display;
        } 
    };
    return realimagDisplay(self.real, self.imaginary);
}

@end

@implementation NumberAngle

- (id)initWithNumberValue:(NumberValue *)value {
    if (self=[super init]) {
        self.numberValue=value;
        self.radians=[Setting valueForSettingTitle:@"Radians"];
    }
    return self;
}

- (id)initWithValue:(double)value radians:(BOOL)radians {
    if (self=[super init]) {
        self.value=value;
        self.radians=radians;
    }
    return self;
}

@synthesize radians=_radians;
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

- (BOOL)goodAndNotBlank {
    return [self.numberValue goodAndNotBlank];
}

- (id)init {
    if (self=[super init]) {
        self.radians=YES;
        self.numberValue=[NumberValue value:0];
    }
    return self;
}

- (double)value {
    return self.numberValue.value;
}

- (void)setValue:(double)value {
    self.numberValue.value=value;
}

- (NSString *)display {
    if (self.numberValue.error==Overflow) {
        return OVERFLOWERROR;
    }
    if (self.numberValue.error==BlankInput) {
        return BLANKINPUTERROR;
    }
    if (self.numberValue.error==DivideByZero) {
        return DIVIDEBYZEROERROR;
    }
    if (self.numberValue.error==ComplexError) {
        return COMPLEXERROR;
    }
    if (self.numberValue.error==DomainError) {
        return DOMAINERROR;
    }
    BOOL(^substantialDouble)(double) = ^(double value) {
        double minimum=-1*pow(10,-50);
        double maximum=pow(10, -50);
        BOOL big = !((minimum<value)&&(value<maximum));
        return big;
    };
    NSString *(^realimagDisplay)(double, double) = ^(double real, double imag) {
        if (substantialDouble(imag)) {
            BOOL imaginaryPartIsNegative = imag<0;
            if (imaginaryPartIsNegative) {
                imag*=-1;
            }
            NSString *imagDisplay=[NSString displayOfDouble:imag];
            if (imag==1) imagDisplay=@"";
            if (substantialDouble(real)) {
                NSString *realDisplay = [NSString displayOfDouble:real];
                if (imaginaryPartIsNegative) {
                    return [NSString stringWithFormat:@"%@-%@i", realDisplay, imagDisplay];
                } else {
                    return [NSString stringWithFormat:@"%@+%@i", realDisplay, imagDisplay];
                }
            } else {
                return [NSString stringWithFormat:@"%@i", imagDisplay];
            }
        } else {
            return [NSString displayOfDouble:real];
        } 
    };
    if (self.radians) {
        if ([self settingRadians]) {
            return realimagDisplay(self.numberValue.value, self.numberValue.imaginaryPart);
        } else {
            return [NSString stringWithFormat:@"%@°", realimagDisplay((self.numberValue.value*180/M_PI),(self.numberValue.imaginaryPart*180/M_PI))];
        }
    } else {
        if ([self settingRadians]) {
            return realimagDisplay((self.numberValue.value/180*M_PI),(self.numberValue.imaginaryPart/180*M_PI));
        } else {
            return [NSString stringWithFormat:@"%@°", realimagDisplay(self.numberValue.value, self.numberValue.imaginaryPart)];
        }
    }
}

- (double)radiansValue {
    if (self.radians) {
        return self.value;
    } else {
        return self.value/180*M_PI;
    }
}

- (NumberValue *)sine {
    return [NumberValue value:sin(self.radiansValue)];
}
- (NumberValue *)cosine {
    return [NumberValue value:cos(self.radiansValue)];
}
- (NumberValue *)tangent {
    return [NumberValue value:tan(self.radiansValue)];
}
- (NumberValue *)cosecant {
    NumberValue *csc = [NumberValue value:1/sin(self.radiansValue)];
    if (!sin(self.value)) {
        csc.error=DivideByZero;
    }
    return csc;
}
- (NumberValue *)secant {
    NumberValue *csc = [NumberValue value:1/cos(self.radiansValue)];
    if (!cos(self.value)) {
        csc.error=DivideByZero;
    }
    return csc;
}
- (NumberValue *)cotangent {
    NumberValue *csc = [NumberValue value:1/tan(self.radiansValue)];
    if (!tan(self.value)) {
        csc.error=DivideByZero;
    }
    return csc;
}

+ (NumberAngle *)value:(double)value {
    NumberAngle *output = [[NumberAngle alloc] init];
    output.numberValue.imaginary=[NSDecimalNumber imaginaryNumber:0];
    output.numberValue.real=[NSDecimalNumber number:value];
    output.numberValue.error=NoError;
    output.radians=NO;
    return output;
}

+ (NumberAngle *)error:(ErrorType)error {
    NumberAngle *output = [NumberAngle value:NIL_VALUE];
    if (error==BlankInput) {
        output.numberValue.real=[NSDecimalNumber number:0];
    }
    output.numberValue.error=error;
    return output;
}

@end

@implementation NumberCoordinate

@synthesize dimensions=_dimensions;
@synthesize x=_x,y=_y,z=_z;

- (NumberCoordinate *)rotateRadians:(double)radians {//rotate around orgin counterclockwise
    return [[NumberCoordinate alloc] initWithX:[NumberValue value:(self.x.value*cos(radians) + self.y.value*sin(radians))] y:[NumberValue value:(self.y.value*cos(radians) - self.x.value*sin(radians))] z:[NumberValue error:BlankInput]];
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
    return [[NumberCoordinate alloc] initWithX:[NumberValue error:BlankInput] y:[NumberValue error:BlankInput] z:[NumberValue error:BlankInput]];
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

@implementation NumberVector

- (NumberAngle *)angleWithVector:(NumberVector *)vector {
    NumberValue *numerator = [self dotProduct:vector];
    NumberValue *magnitude1= [self magnitude];
    NumberValue *magnitude2= [vector magnitude];
    NumberValue *denominator=[magnitude1 multiplyBy:magnitude2];
    NumberValue *cosinetheta=[numerator divideBy:denominator];
    return [cosinetheta inverseCosine];
}

+ (NumberVector *)blankVector {
    return [[NumberVector alloc] initWithX:[NumberValue error:BlankInput] y:[NumberValue error:BlankInput] z:[NumberValue error:BlankInput]];
}

- (NumberVector *)sumWithVector:(NumberVector *)vector {
    return [[NumberVector alloc] initWithX:[self.x add:vector.x] y:[self.y add:vector.y] z:[self.z add:vector.z]];
}

- (NumberValue *)magnitude {
    NumberValue *(^square)(NumberValue *) = ^(NumberValue *tosquare) {
        return [tosquare multiplyBy:tosquare];
    };
    NumberValue *(^distance)(NumberValue *, NumberValue *, NumberValue *) = ^(NumberValue *one, NumberValue *two, NumberValue *three) {
        NumberValue *thevalue= [[[square(one) add:square(two)] add:square(three)] squareRoot];
        return thevalue;
    };
    return distance(self.x, self.y, self.z);
}

- (NumberAngle *)direction {
    double inversetan=atan(self.y.value/self.x.value);
    NumberAngle * direction= [[NumberAngle alloc] init];
    direction.value = inversetan;
    if (self.y.imaginaryPart||self.x.imaginaryPart) {
        direction.numberValue.error=ComplexError;
    }
    direction.radians=YES;
    return direction;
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
        return @"Bad Vector";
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
    answer.error=NoError;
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

@synthesize r=_r, theta=_theta;

@end

@interface NumberMatrix ()

@property (nonatomic, strong) NSMutableArray *values;//array of numbervalues read like a book

@end

@implementation NumberMatrix

@synthesize values=_values;
@synthesize columns=_columns;
@synthesize rows=_rows;

- (BOOL)square {
    return self.rows==self.columns;
}

- (NSMutableArray *)values {
    if (!_values) {
        _values=[NSMutableArray arrayWithCapacity:self.columns*self.rows];
        for (int n=1; n<=self.rows*self.columns; n++) {
            [_values addObject:[NumberValue value:n]];
        }
    }
    return _values;
}

- (int)indexOfColumn:(int)column row:(int)row {
    return row*self.columns+column;
}

- (NumberValue *)valueAtColumn:(int)column row:(int)row {
    int index = [self indexOfColumn:column row:row];
    return [self.values objectAtIndex:index];
}

- (void)setValue:(NumberValue *)value atColumn:(int)column row:(int)row {
    int index = [self indexOfColumn:column row:row];
    [self.values replaceObjectAtIndex:index withObject:value];
}

- (double)topLeft {
    return [self valueAtColumn:0 row:0].value;
}

- (double)topRight {
    return [self valueAtColumn:self.columns-1 row:0].value;
}

- (double)bottomLeft {
    return [self valueAtColumn:0 row:self.rows-1].value;
}

- (double)bottomRight {
    return [self valueAtColumn:self.columns-1 row:self.rows-1].value;
}

- (void)setTopLeft:(double)topLeft {
    [self setValue:[NumberValue value:topLeft] atColumn:0 row:0];
}

- (void)setTopRight:(double)topRight {
    [self setValue:[NumberValue value:topRight] atColumn:self.columns-1 row:0];
}

- (void)setBottomLeft:(double)bottomLeft {
    [self setValue:[NumberValue value:bottomLeft] atColumn:0 row:self.rows-1];
}

- (void)setBottomRight:(double)bottomRight {
    [self setValue:[NumberValue value:bottomRight] atColumn:self.columns-1 row:self.rows-1];
}

- (id)initWithColumns:(int)columns rows:(int)rows {
    if (self=[super init]) {
        self.rows=rows;
        self.columns=columns;
    }
    return self;
}

- (NumberValue *)determinant {
    double (^determinant)(NumberMatrix *) = ^(NumberMatrix *matrix) {
        return (matrix.topLeft*matrix.bottomRight-matrix.topRight*matrix.bottomLeft);
    };
    if (self.rows==2&&self.columns==2) {
        return [NumberValue value:determinant(self)];
    } else {
        NSLog(@"Matrix determinant not done yet");
        abort();
    }
}

@end