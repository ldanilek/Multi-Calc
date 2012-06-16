//
//  Expression.m
//  Multi-Calc
//
//  Created by Lee Danilek on 5/10/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "Expression.h"
#import "NSArray+Convenience.h"
#import "NSString+FuntionAnalyzation.h"
#import "NSSet+Expression.h"
#import "NSDecimalNumber+AdvancedMath.h"
#import "NSString+MathematicAnalyzation.h"
#import "NSObject+Convenience.h"

@interface Expression ()

@property (nonatomic, readonly, strong) RootImplicit storedRoot;

@end

@implementation Expression

- (id <MathExpressionProtocol>)replaceAllVariablesWithY {
    Expression * copy = [self copy];
    copy.operands = [self.operands replaceObjectsWith:^id(id <MathExpressionProtocol> operand) {
        id replacement = [operand copy];
        if (![replacement isConstant]) {
            Expression *expression = replacement;
            if (expression.variable) {
                expression.variable=@"y";
            } else {
                expression = [expression replaceAllVariablesWithY];
            }
            replacement=expression;
        }
        return replacement;
    }];
    return copy;
}

- (RootOneVariable)xRoot {
    id <MathExpressionProtocol> replaced = [self replaceAllVariablesWithY];
    RootImplicit implicitRoot = [replaced root];
    RootOneVariable root = ^double(double guess, int precision) {
        return implicitRoot(0,guess,precision);
    };
    return root;
}

@synthesize storedRoot=_storedRoot;

static double factorial(double x) {
    return factorial(x-1)*x;
}

- (Function2Inputs)function {
    if ([self isConstant]) {
        NumberValue *myNumberValue = [self numberValue];
        double real= myNumberValue.value;
        return ^(double x, double y) {
            return real;
        };
    } else {
        Operation myOperation = self.operation;
        Function2Inputs myFunction = ^(double x,double y) {
            return 0.0;
        };
        if (myOperation==OperationAdd) {
            for (id <MathExpressionProtocol> operand in self.operands) {
                Function2Inputs operandsFunction = [operand function];
                Function2Inputs previousFunction = [myFunction copy];
                myFunction= ^(double x, double y) {
                    double first = previousFunction(x,y);
                    double second = operandsFunction(x,y);
                    return first+second;
                };
            }
        } else if (myOperation==OperationSubtract) {
            BOOL first = YES;
            for (id <MathExpressionProtocol> operand in self.operands) {
                Function2Inputs operandsFunction = [operand function];
                Function2Inputs previousFunction = myFunction;
                if (first) {
                    myFunction = ^(double x, double y) {
                        return operandsFunction(x,y);
                    };
                } else {
                    myFunction = ^(double x,double y) {
                        return previousFunction(x,y)-operandsFunction(x,y);
                    };
                }
                first=NO;
            }
        } else if (myOperation==OperationMultiply) {
            myFunction = ^(double x,double y) {
                return 1.0;
            };
            for (id <MathExpressionProtocol> operand in self.operands) {
                Function2Inputs operandsFunction = [operand function];
                Function2Inputs previousFunction = myFunction;
                myFunction = ^(double x, double y) {
                    return previousFunction(x,y)*operandsFunction(x,y);
                };
            }
        } else if (myOperation==OperationDivide) {
            BOOL first = YES;
            for (id <MathExpressionProtocol> operand in self.operands) {
                Function2Inputs operandsFunction = [operand function];
                Function2Inputs previousFunction = myFunction;
                if (first) {
                    myFunction=^(double x,double y) {
                        return operandsFunction(x,y);
                    };
                } else {
                    myFunction = ^(double x,double y) {
                        return previousFunction(x,y) / operandsFunction(x,y);
                    };
                }
                first=NO;
            }
        } else if (myOperation==OperationPower) {
            BOOL first=YES;
            for (id <MathExpressionProtocol> operand in self.operands) {
                Function2Inputs operandFunction = operand.function;
                Function2Inputs previousFunction = myFunction;
                if (first) {
                    myFunction=^(double x, double y) {
                        return operandFunction(x,y);
                    };
                } else {
                    myFunction = ^(double x,double y) {
                        double base = previousFunction(x,y);
                        double power = operandFunction(x,y);
                        if (power==floor(power)) {//int exponent, do multiplication
                            BOOL inverse=NO;
                            if (power<0) {
                                inverse=YES;
                                power*=-1;
                            } else if (!power) {
                                return 0.0;
                            }
                            double answer = base;
                            for (int n=2; n<=power; n++) {
                                answer *= base;
                            }
                            return answer;
                        }
                        return pow(base,power);
                    };
                }
                first=NO;
            }
        } else if (myOperation==OperationVariable) {
            NSString *myVariable = [self variable];
            if ([myVariable equals:@"x"]) {
                myFunction=^(double x,double y) {
                    return x;
                };
            } else if ([myVariable equals:@"y"]) {
                myFunction=^(double x,double y) {
                    return y;
                };
            }
        } else {
            id <MathExpressionProtocol> myOperand = [self.operands lastObject];
            Function2Inputs operandFunction = [myOperand function];
            if (myOperation==OperationAbs) {
                myFunction=^(double x, double y) {
                    double answer = operandFunction(x,y);
                    if (answer<0) {
                        answer*=-1;
                    }
                    return answer;
                };
            } else if (myOperation==OperationLog) {
                myFunction=^(double x,double y) {
                    return log10(operandFunction(x,y));
                };
            } else if (myOperation==OperationLn) {
                myFunction=^(double x,double y) {
                    return log(operandFunction(x,y));
                };
            } else if (myOperation==OperationSquareRoot) {
                myFunction=^(double x,double y) {
                    double value = operandFunction(x,y);
                    if (value<0) {
                        return NIL_VALUE;
                    }
                    return sqrt(value);
                };
            } else if (myOperation==OperationSine) {
                myFunction=^(double x,double y) {
                    return sin(operandFunction(x,y));
                };
            } else if (myOperation==OperationCosine) {
                myFunction=^(double x,double y) {
                    return cos(operandFunction(x,y));
                };
            } else if (myOperation==OperationTangent) {
                myFunction=^(double x,double y) {
                    return tan(operandFunction(x,y));
                };
            } else if (myOperation==OperationSecant) {
                myFunction=^(double x,double y) {
                    return 1/cos(operandFunction(x,y));
                };
            } else if (myOperation==OperationCosecant) {
                myFunction=^(double x,double y) {
                    return 1/sin(operandFunction(x,y));
                };
            } else if (myOperation==OperationCotangent) {
                myFunction=^(double x,double y) {
                    return 1/tan(operandFunction(x,y));
                };
            } else if (myOperation==OperationArcSine) {
                myFunction=^(double x,double y) {
                    return asin(operandFunction(x,y));
                };
            } else if (myOperation==OperationArcCosine) {
                myFunction=^(double x,double y) {
                    return acos(operandFunction(x,y));
                };
            } else if (myOperation==OperationArcTangent) {
                myFunction=^(double x,double y) {
                    return atan(operandFunction(x,y));
                };
            } else if (myOperation==OperationArcCosecant) {
                myFunction=^(double x,double y) {
                    return asin(1/operandFunction(x,y));
                };
            } else if (myOperation==OperationArcSecant) {
                myFunction=^(double x,double y) {
                    return acos(1/operandFunction(x,y));
                };
            } else if (myOperation==OperationArcCotangent) {
                myFunction=^(double x,double y) {
                    return atan(1/operandFunction(x,y));
                };
            } else if (myOperation==OperationFactorial) {
                myFunction=^(double x,double y) {
                    return factorial(operandFunction(x,y));
                };
            } else if (myOperation==OperationInt) {
                myFunction=^(double x,double y) {
                    return floor(operandFunction(x,y));
                };
            }
        }
        return myFunction;
    }
}

- (Function2Inputs)slope {
    return [[self derivative] function];
}

- (Function2Inputs)slopeWithXConstant {
    id <MathExpressionProtocol> derivative = [self derivativeWithXConstant];
    return [derivative function];
}

- (id <MathExpressionProtocol>)derivativeWithXConstant {
    return [self derivativeWithXConstant:YES];
}

- (id <MathExpressionProtocol>)derivativeWithXConstant:(BOOL)xConstant {
    id <MathExpressionProtocol> derivative;
    
    id <MathExpressionProtocol> operand = [self.operands lastObject];
    if (self.operation==OperationVariable) {
        if ([self.variable equals:@"x"]&&xConstant) {
            return [NSDecimalNumber zero];
        }
        derivative = [NSDecimalNumber one];
    } else if ([self isConstant]) {
        derivative = [NSDecimalNumber zero];
    } else if (self.operation==OperationMultiply) {
        NSArray *constants = [self.operands filter:^(id <MathExpressionProtocol> object){
            return [object  isConstant];
        }];
        NSArray *notConstants = [self.operands filter:^(id <MathExpressionProtocol> object){
            return (BOOL)![object isConstant];
        }];
        if ([constants count]) {
            if (notConstants.count>1) {
                id <MathExpressionProtocol> notConstantDerivative = [[Expression expressionType:OperationMultiply operands:notConstants] derivativeWithXConstant:xConstant];
                derivative = [Expression expressionType:OperationMultiply operands:[constants arrayByAddingObject:notConstantDerivative]];
            } else {
                derivative = [Expression expressionType:OperationMultiply operands:[constants arrayByAddingObject:[[notConstants lastObject] derivativeWithXConstant:xConstant]]];
            }
        } else {
            if (self.operands.count>2) {//need to operate on only 2 at a time
                //expressionsToCompile = self.operands.count-1;
                derivative = [[self dividedIntoOperationsOfTwoOperands] derivativeWithXConstant:xConstant];
            } else {//only two operands
                //derivative of fg is f'g+fg'
                id <MathExpressionProtocol> firstValue = [Expression expressionType:OperationMultiply operands:[NSArray arrayWithObjects:[[self.operands objectAtIndex:0] derivativeWithXConstant:xConstant], [self.operands objectAtIndex:1], nil]];
                id <MathExpressionProtocol> secondValue = [Expression expressionType:OperationMultiply operands:[NSArray arrayWithObjects:[self.operands objectAtIndex:0], [[self.operands objectAtIndex:1] derivativeWithXConstant:xConstant], nil]];
                derivative = [Expression expressionType:OperationAdd operands:[NSArray arrayWithObjects:firstValue, secondValue, nil]];
            }
        }
    } else if (self.operation==OperationAdd||self.operation==OperationSubtract) {
        Expression *copy = [self copy];
        copy.operands=[self.operands replaceObjectsWith:^id(id <MathExpressionProtocol> object) {
            return [object derivativeWithXConstant:xConstant];
        }];
        derivative = copy;
    } else if (self.operation==OperationPower) {
        if (self.operands.count>2) {
            derivative = [[self dividedIntoOperationsOfTwoOperands] derivativeWithXConstant:xConstant];
        } else if ([[self.operands objectAtIndex:1] isConstant]) {
            NSObject  <MathExpressionProtocol> * base = [self.operands objectAtIndex:0];
            NumberValue *exponent = [[self.operands objectAtIndex:1] numberValue];
            id <MathExpressionProtocol> powerDecreased = [Expression expressionForValue:[exponent subtract:[NumberValue number:[NSDecimalNumber one]]]];
            id <MathExpressionProtocol> toTheDecreasedPower = [Expression expressionType:OperationPower operands:[base arrayWithObject:powerDecreased]];
            id <MathExpressionProtocol> exponentExpression = [Expression expressionForValue:exponent];
            id <MathExpressionProtocol> baseDerivative = [base derivativeWithXConstant:xConstant];
            NSArray *operands = [NSArray arrayWithObjects:exponentExpression, toTheDecreasedPower, baseDerivative, nil];
            derivative = [[Expression expressionType:OperationMultiply operands:operands] simplified];
        }
    } else if (self.operation==OperationDivide) {
        if (self.operands.count>2) {
            derivative=[[self dividedIntoOperationsOfTwoOperands] derivativeWithXConstant:xConstant];
        } else {
            id <MathExpressionProtocol> firstValue = [Expression expressionType:OperationMultiply operands:[NSArray arrayWithObjects:[[self.operands objectAtIndex:0] derivativeWithXConstant:xConstant], [self.operands objectAtIndex:1], nil]];
            id <MathExpressionProtocol> secondValue = [Expression expressionType:OperationMultiply operands:[NSArray arrayWithObjects:[self.operands objectAtIndex:0], [[self.operands objectAtIndex:1] derivativeWithXConstant:xConstant], nil]];
            id numerator = [Expression expressionType:OperationSubtract operands:[NSArray arrayWithObjects:firstValue, secondValue, nil]];
            id denominator = [Expression expressionType:OperationMultiply operands:[[self.operands objectAtIndex:1] arrayWithObject:[self.operands objectAtIndex:1]]];
            derivative = [Expression expressionType:OperationDivide operands:[numerator arrayWithObject:denominator]];
        }
    } else if (self.operation == OperationSquareRoot) {
        NSArray *newOperands = [[self.operands lastObject] arrayWithObject:[NSDecimalNumber decimalNumberWithString:@".5"]];
        derivative = [[Expression expressionType:OperationPower operands:newOperands] derivativeWithXConstant:xConstant];
    } else if (self.operation==OperationLog) {//log g -> g'/(ln10*g)
        NSDecimalNumber *naturalLogOfTen = [[NSDecimalNumber decimalNumberWithString:@"10"] naturalLog];
        Expression *denominator = [Expression expressionType:OperationMultiply operands:[naturalLogOfTen arrayWithObject:operand]];
        Expression *numerator = [operand derivative];
        derivative = [Expression expressionType:OperationDivide operands:[numerator arrayWithObject:denominator]];
    } else if (self.operation==OperationLn) {
        derivative = [Expression expressionType:OperationDivide operands:[(NSObject *)[operand derivative] arrayWithObject:operand]];
    } else if (self.operation==OperationSine) {
        derivative = [Expression expressionType:OperationMultiply operands:[(NSObject *)[operand derivative] arrayWithObject:[Expression expressionType:OperationCosine operands:[NSArray arrayWithObject:operand]]]];
    } else {
        NSLog(@"Derivative not supported yet for this type %@", self);
    }
    NSLog(@"Derivative %@", [derivative simplified]);
    return [derivative simplified];
}

- (RootImplicit)root {
    if (!_storedRoot) {
        double reallyBig = pow(10, 15);
        double reallyLow = -1*reallyBig;
        double reallySmall = 1/reallyBig;
        double reallySmallNegative = -1*reallySmall;
        BOOL(^tooBigOrTooSmall)(double value) = ^(double value) {
            BOOL toReturn = NO;
            if (value>reallyBig) {
                toReturn=YES;
            } else if ((value<reallySmall)&&(value>reallySmallNegative)) {
                toReturn=YES;
            } else if (value<reallyLow) {
                toReturn=YES;
            }
            return toReturn;
        };
        reallySmall= pow(10, -1.5);
        reallySmallNegative= -1*reallySmall;
        BOOL(^notCloseToZero)(double value) = ^(double value) {
            BOOL toReturn = NO;
            if (value>reallySmall) {
                toReturn=YES;
            } else if (value<reallySmallNegative) {
                toReturn=YES;
            }
            return toReturn;
        };
        Function2Inputs myFunction = self.function;
        Function2Inputs mySlope = [self slopeWithXConstant];//actually derivative
        RootImplicit root = ^ (double x, double guess, int precision) {//newton's method
            //x(n+1) = xn - f(xn)/f'(xn)
            for (int n=0; n<precision; n++) {
                double slope = mySlope(x,guess);
                double function = myFunction(x,guess);
                if (tooBigOrTooSmall(slope)) {
                    if (!(slope||function)) {//if slope and function are zero, root at 0.
                        guess = 0;
                        break;
                    }
                    if ((!tooBigOrTooSmall(function))||!slope) {
                        guess=NIL_VALUE;
                        break;
                    }
                }
                guess= guess - function/slope;
            }
            //at this point domain restrictions (like in x-y^2=0) may mean that guess is not actually a root
            //check here
            double rootApprox = guess;
            double checkAnswer = myFunction(x,guess);//should be 0
            if (notCloseToZero(checkAnswer)) {
                rootApprox=NIL_VALUE;
            }
            return rootApprox;
        };
        _storedRoot=root;
    }
    return _storedRoot;
}

- (BOOL)isPowerOf10 {
    return NO;
}

- (BOOL)niceNumber {
    BOOL(^simpleValue)(NumberValue *) = ^(NumberValue *number) {
        if ([number isKindOfClass:[NumberAngle class]]) {
            BOOL realIsSimple = floor([(NumberAngle *)number numberValue].value)==[(NumberAngle *)number numberValue].value;
            BOOL imaginaryIsSimple = floor([(NumberAngle *)number numberValue].imaginaryPart)==[(NumberAngle *)number numberValue].imaginaryPart;
            BOOL both = realIsSimple&&imaginaryIsSimple;
            return both;
        }
        BOOL realIsSimple = floor(number.value)==number.value;
        BOOL imaginaryIsSimple = floor(number.imaginaryPart)==number.imaginaryPart;
        BOOL both = realIsSimple&&imaginaryIsSimple;
        return both;
    };
    return simpleValue([self numberValue]);
}

- (BOOL)operandIsAngle {
    return self.operation==OperationSine||self.operation==OperationCosine||self.operation==OperationTangent||self.operation==OperationCosecant||self.operation==OperationSecant||self.operation==OperationCotangent;
}

- (NumberValue *)numberValue {
    if (![self isConstant]) {//has variable, return equation
        return [NumberValue error:@"Inconstant Expression"];
    }
    NumberValue *numberValue=[NumberValue value:0];
    if (self.operation==OperationAdd) {
        for (id <MathExpressionProtocol> toAdd in self.operands) {
            numberValue=[numberValue add:[toAdd numberValue]];
        }
    } else if (self.operation==OperationMultiply) {
        numberValue=[NumberValue value:1];
        for (id <MathExpressionProtocol> toMultiply in self.operands) {
            numberValue=[numberValue multiplyBy:[toMultiply numberValue]];
        }
    } else if (self.operation==OperationSubtract) {
        BOOL first=YES;
        for (id <MathExpressionProtocol> toSubtract in self.operands) {
            if (first) {
                numberValue=[toSubtract numberValue];
            } else {
                numberValue=[numberValue subtract:[toSubtract numberValue]];
            }
            first=NO;
        }
    } else if (self.operation==OperationDivide) {
        BOOL first=YES;
        for (id <MathExpressionProtocol> toDivide in self.operands) {
            if (first) {
                numberValue=[toDivide numberValue];
            } else {
                numberValue=[numberValue divideBy:[toDivide numberValue]];
            }
            first=NO;
        }
    } else if (self.operation==OperationPower) {
        BOOL first=YES;
        for (id <MathExpressionProtocol> toPower in self.operands) {
            if (first) {
                numberValue=[toPower numberValue];
            } else {
                numberValue=[numberValue toPower:[toPower numberValue]];
            }
            first=NO;
        }
    } else if (self.operation==OperationVariable) {
        NSLog(@"Variables not supported");
        abort();
    } else if (self.operation==OperationFactorial) {
        numberValue=[[[self.operands lastObject] numberValue] factorial];
    } else {//unary operation
        id <MathExpressionProtocol> operand=[self.operands lastObject];
        numberValue=[operand numberValue];
        if ([self operandIsAngle]) {
            numberValue=(NumberValue *)[[NumberAngle alloc] initWithNumberValue:numberValue];
        }
        if (self.operation==OperationSquareRoot) {
            numberValue=[numberValue squareRoot];
        } else if (self.operation==OperationSine) {
            numberValue=[(NumberAngle *)numberValue sine];
        } else if (self.operation==OperationCosine) {
            numberValue=[(NumberAngle *)numberValue cosine];
        } else if (self.operation==OperationTangent) {
            numberValue=[(NumberAngle *)numberValue tangent];
        } else if (self.operation==OperationCosecant) {
            numberValue=[(NumberAngle *)numberValue cosecant];
        } else if (self.operation==OperationSecant) {
            numberValue=[(NumberAngle *)numberValue secant];
        } else if (self.operation==OperationCotangent) {
            numberValue=[(NumberAngle *)numberValue cotangent];
        } else if (self.operation==OperationArcSine) {
            numberValue=(NumberValue *)[numberValue arcsine];
        } else if (self.operation==OperationArcCosine) {
            numberValue=(NumberValue *)[numberValue arccosine];
        } else if (self.operation==OperationArcTangent) {
            numberValue=(NumberValue *)[numberValue arctangent];
        } else if (self.operation==OperationArcCosecant) {
            numberValue=(NumberValue *)[numberValue arccosecant];
        } else if (self.operation==OperationArcSecant) {
            numberValue=(NumberValue *)[numberValue arcsecant];
        } else if (self.operation==OperationArcCotangent) {
            numberValue=(NumberValue *)[numberValue arccotangent];
        } else if (self.operation==OperationLog) {
            numberValue=[numberValue logBase10];
        } else if (self.operation==OperationLn) {
            numberValue=[numberValue logNatural];
        } else if (self.operation==OperationInt) {
            numberValue=[numberValue integer];
        } else if (self.operation=OperationAbs) {
            numberValue=[numberValue absoluteValue];
        } else {
            NSLog(@"Operation not implemented yet");
            abort();
        }
    }
    return numberValue;
}

+ (id <MathExpressionProtocol>)expressionForValue:(NumberValue *)number {
    if (number.imaginaryPart) {
        if (number.value) {
            Expression *expression = [[Expression alloc] init];
            if (number.imaginaryPart<0) {
                expression.operation=OperationSubtract;
                number.imaginary=(NSDecimalNumber *)[number.imaginary negative];
            }
            else {
                expression.operation=OperationAdd;
            }
            expression.operands=[NSArray arrayWithObjects:number.real, number.imaginary, nil];
            return expression;
        } else {
            return number.imaginary;
        }
    } else {
        return number.real;
    }
}

+ (Expression *)expressionType:(Operation)operation operands:(NSArray *)operands {
    Expression *expression = [[Expression alloc] init];
    expression.operation=operation;
    expression.operands=operands;
    return expression;
}

- (id <MathExpressionProtocol>)simplified {
    Expression *simplified = [self copy];
    
    //simplify operands
    NSMutableArray *simplifiedOperands=[NSMutableArray arrayWithCapacity:simplified.operands.count];
    for (id <MathExpressionProtocol> operand in self.operands) {
        [simplifiedOperands addObject:[operand simplified]];
    }
    simplified.operands=[simplifiedOperands copy];
    
    //check to see if overall value is an integer
    if ([simplified niceNumber]) {
        return [Expression expressionForValue:[simplified numberValue]];
    }
    
    //combine operands
    BOOL simplifiedFirst = YES;
    if (self.operands.count>1) {
        NSMutableArray *mutatingOperands = [NSMutableArray array];
        Expression *replacement = [Expression expressionType:simplified.operation operands:mutatingOperands];
        NSMutableArray *notNiceOperands = [NSMutableArray array];
        BOOL first = YES;
        for (id <MathExpressionProtocol> operand in simplified.operands) {
            //BOOL addOrSubtractZero = (self.operation==OperationAdd||self.operation==OperationSubtract)&&(![operand numberValue].value&&![operand numberValue].imaginaryPart);
            //if (!addOrSubtractZero) {
                [mutatingOperands addObject:operand];
                if (![replacement niceNumber]) {
                    [mutatingOperands removeLastObject];
                    [notNiceOperands addObject:operand];
                    if (first) {
                        if (simplified.operation==OperationDivide) {
                            simplifiedFirst=NO;
                            [mutatingOperands addObject:[NSDecimalNumber one]];
                        } else if (simplified.operation==OperationSubtract) {
                            simplifiedFirst=NO;
                            [mutatingOperands addObject:[NSDecimalNumber zero]];
                        } else if (simplified.operation==OperationPower) {
                            simplifiedFirst=NO;
                        }
                    }
                }
            //}
            
            first=NO;
        }
        if (replacement.operands.count>2) {
            NumberValue *replacementValue = [replacement numberValue];
            if (!simplifiedFirst&&self.operation==OperationSubtract) {
                replacementValue=[replacementValue multiplyBy:[NumberValue value:-1]];
            }
            id <MathExpressionProtocol> niceValue = [Expression expressionForValue:replacementValue];
            if (simplifiedFirst) {
                simplified=[Expression expressionType:simplified.operation operands:[[NSArray arrayWithObject:niceValue] arrayByAddingObjectsFromArray:notNiceOperands]];
            } else {
                simplified=[Expression expressionType:simplified.operation operands:[notNiceOperands arrayByAddingObject:niceValue]];
            }
        }
    }
    
    //check specific cases
    if ([self.factors containsExpression:[NSDecimalNumber zero]]) {
        return [NSDecimalNumber zero];
    }
    
    
    //find factors which cancel and remove them
    if (self.operation==OperationMultiply||self.operation==OperationDivide) {//factors multiply to 1
        NSSet *factors = [simplified.factors copy];//find factors which cancel
        for (id <MathExpressionProtocol> factor in factors) {
            for (id <MathExpressionProtocol> checkFactor in factors) {
                NumberValue *multiplied = [[factor numberValue] multiplyBy:[checkFactor numberValue]];
                if (multiplied.value==1&&multiplied.imaginaryPart==0) {
                    if ([simplified.factors containsExpression:factor]&&[simplified.factors containsExpression:checkFactor]) {//check to see if already has been factored out
                        NSLog(@"Factor:%@ and Factor:%@ cancel, changing %@", factor, checkFactor, simplified);
                        simplified=[simplified factorOut:factor];
                        simplified=[simplified factorOut:checkFactor];
                        NSLog(@"Into %@", simplified);
                    }
                }
            }
        }
    } else if (self.operation==OperationSquareRoot) {
        id <MathExpressionProtocol> operand = [simplified.operands lastObject];
        NSMutableArray *takenOut = [NSMutableArray array];
        for (id <MathExpressionProtocol> operandFactor in operand.factors) {
            if ([operandFactor isKindOfClass:[NSDecimalNumber class]]) {
                NSDecimalNumber *numberFactor = (NSDecimalNumber *)operandFactor;
                if ([numberFactor doubleValue]<0) {
                    NSNumber *i = [NSDecimalNumber imaginaryNumber:1];
                    Expression *positiveSquareRoot = [Expression expressionType:OperationSquareRoot operands:[NSArray arrayWithObject:[operand factorOut:[NSDecimalNumber decimalNumberWithString:@"-1"]]]];
                    simplified=[[Expression expressionType:OperationMultiply operands:[NSArray arrayWithObjects:positiveSquareRoot, i, nil]] simplified];
                }
            }
            
            if ([operandFactor isSquare]) {
                id <MathExpressionProtocol> squareRoot = [operandFactor squareRoot];
                Expression *simplifiedSquareRoot = [simplified factorOut:squareRoot];
                BOOL factorOutSucceeded = ![simplifiedSquareRoot isEqualTo:simplified];
                if (factorOutSucceeded) {
                    id <MathExpressionProtocol> factoredOutNumber = squareRoot;
                    [takenOut addObject:factoredOutNumber];
                    simplified=simplifiedSquareRoot;
                }
            }
        }
        if (takenOut.count) {
            simplified=[[Expression expressionType:OperationMultiply operands:[takenOut arrayByAddingObject:simplified]] simplified];
        }
    } else if (simplified.operation==OperationLog) {
        id <MathExpressionProtocol> operand = [self.operands lastObject];
        if ([operand isPowerOf10]) {
            NSDecimalNumber *log10 = [(NSDecimalNumber *)operand logBase10];
            simplified=(id <MathExpressionProtocol>) log10;
        } else {
            for (id <MathExpressionProtocol> factor in operand.factors) {
                if ([factor isPowerOf10]) {
                    ;
                }
            }
        }
        
    } else if (simplified.operation==OperationPower) {
        BOOL first = YES;
        NSMutableArray *newOperands = [simplified.operands mutableCopy];
        for (id <MathExpressionProtocol> operand in simplified.operands) {
            if ([operand isEqualTo:[NSDecimalNumber one]]) {
                if (first) {
                    return (id <MathExpressionProtocol>)[NSDecimalNumber one];
                }
                [newOperands removeObject:operand];
            }
            first=NO;
        }
        if (newOperands.count>1) {
            simplified = [Expression expressionType:OperationPower operands:[newOperands copy]];
        } else {
            simplified = [newOperands lastObject];
        }
    }
    
    
    
    
    return simplified;
}

- (id <MathExpressionProtocol>)negative {
    Expression *multiply = [[Expression alloc] init];
    multiply.operands=[NSArray arrayWithObjects:[NSNumber negativeOne], [self copy], nil];
    multiply.operation=OperationMultiply;
    return multiply;
}

- (id <MathExpressionProtocol>)square {
    return nil;
}

- (Expression *)copy {
    Expression *new = [[Expression alloc] init];
    new.operands=[self.operands copy];
    new.operation=self.operation;
    new.variable=[self.variable copy];
    return new;
}

- (BOOL)isSquare {
    return NO;
}

- (id <MathExpressionProtocol>)squareRoot {
    return nil;
}

@synthesize operands=_operands;
@synthesize operation=_operation;
@synthesize variable=_variable;

- (id <MathExpressionProtocol>)reciprocal {
    return [Expression expressionType:OperationDivide operands:[NSArray arrayWithObjects:[NSDecimalNumber one], [self copy], nil]];
}

- (BOOL)isConstant {
    BOOL isConstantSoFar = self.operation!=OperationVariable;
    for (id <MathExpressionProtocol> operand in self.operands) {
        isConstantSoFar=isConstantSoFar&&[operand isConstant];
    }
    return isConstantSoFar;
}

- (id <MathExpressionProtocol>)dividedIntoOperationsOfTwoOperands {
    id <MathExpressionProtocol> firstTwoMultiplications = [Expression expressionType:OperationMultiply operands:[NSArray arrayWithObjects:[self.operands objectAtIndex:0], [self.operands objectAtIndex:1], nil]];
    id <MathExpressionProtocol> compiledMultiplications = firstTwoMultiplications;
    for (int indexOfOperand = 2; indexOfOperand<self.operands.count; indexOfOperand++) {
        compiledMultiplications=[Expression expressionType:OperationMultiply operands:[NSArray arrayWithObjects:compiledMultiplications, [self.operands objectAtIndex:indexOfOperand], nil]];
    }
    return compiledMultiplications;
}

- (id <MathExpressionProtocol>)derivative {
    return [self derivativeWithXConstant:NO];
}
/*
- (id <MathExpressionProtocol>)derivative {
    id <MathExpressionProtocol> derivative;
    if (self.operation==OperationVariable) {
        derivative = [NSDecimalNumber one];
    } else if ([self isConstant]) {
        derivative = [NSDecimalNumber zero];
    } else if (self.operation==OperationMultiply) {
        NSArray *constants = [self.operands filter:^(id <MathExpressionProtocol> object){
            return [object  isConstant];
        }];
        NSArray *notConstants = [self.operands filter:^(id <MathExpressionProtocol> object){
            return (BOOL)![object isConstant];
        }];
        if ([constants count]) {
            if (notConstants.count>1) {
                id <MathExpressionProtocol> notConstantDerivative = [[Expression expressionType:OperationMultiply operands:notConstants] derivative];
                derivative = [Expression expressionType:OperationMultiply operands:[constants arrayByAddingObject:notConstantDerivative]];
            } else {
                derivative = [Expression expressionType:OperationMultiply operands:[constants arrayByAddingObject:[[notConstants lastObject] derivative]]];
            }
        } else {
            if (self.operands.count>2) {//need to operate on only 2 at a time
                //expressionsToCompile = self.operands.count-1;
                derivative = [[self dividedIntoOperationsOfTwoOperands] derivative];
            } else {//only two operands
                //derivative of fg is f'g+fg'
                id <MathExpressionProtocol> firstValue = [Expression expressionType:OperationMultiply operands:[NSArray arrayWithObjects:[[self.operands objectAtIndex:0] derivative], [self.operands objectAtIndex:1], nil]];
                id <MathExpressionProtocol> secondValue = [Expression expressionType:OperationMultiply operands:[NSArray arrayWithObjects:[self.operands objectAtIndex:0], [[self.operands objectAtIndex:1] derivative], nil]];
                derivative = [Expression expressionType:OperationAdd operands:[NSArray arrayWithObjects:firstValue, secondValue, nil]];
            }
        }
    } else if (self.operation==OperationAdd||self.operation==OperationSubtract) {
        Expression *copy = [self copy];
        copy.operands=[self.operands replaceObjectsWith:^id(id <MathExpressionProtocol> object) {
            return [object derivative];
        }];
        derivative = copy;
    } else if (self.operation==OperationPower) {
        if (self.operands.count>2) {
            derivative = [[self dividedIntoOperationsOfTwoOperands] derivative];
        } else {
            id <MathExpressionProtocol> oneLessPower = [Expression expressionType:OperationSubtract operands:[NSArray arrayWithObjects:[self.operands objectAtIndex:1], [NSDecimalNumber one], nil]];
            id <MathExpressionProtocol> broughtDownPower = [Expression expressionType:OperationPower operands:[NSArray arrayWithObjects:[self.operands objectAtIndex:0], oneLessPower, nil]];
            derivative = [Expression expressionType:OperationMultiply operands:[NSArray arrayWithObjects:[self.operands objectAtIndex:1], broughtDownPower, [[self.operands objectAtIndex:0] derivative], nil]];
        }
    } else if (self.operation==OperationDivide) {
        if (self.operands.count>2) {
            derivative=[[self dividedIntoOperationsOfTwoOperands] derivative];
        } else {
            id <MathExpressionProtocol> firstValue = [Expression expressionType:OperationMultiply operands:[NSArray arrayWithObjects:[[self.operands objectAtIndex:0] derivative], [self.operands objectAtIndex:1], nil]];
            id <MathExpressionProtocol> secondValue = [Expression expressionType:OperationMultiply operands:[NSArray arrayWithObjects:[self.operands objectAtIndex:0], [[self.operands objectAtIndex:1] derivative], nil]];
            id numerator = [Expression expressionType:OperationSubtract operands:[NSArray arrayWithObjects:firstValue, secondValue, nil]];
            id denominator = [Expression expressionType:OperationMultiply operands:[[self.operands objectAtIndex:1] arrayWithObject:[self.operands objectAtIndex:1]]];
            derivative = [Expression expressionType:OperationDivide operands:[numerator arrayWithObject:denominator]];
        }
    } else if (self.operation == OperationSquareRoot) {
        NSArray *newOperands = [[self.operands lastObject] arrayWithObject:[NSDecimalNumber decimalNumberWithString:@"1/2"]];
        derivative = [[Expression expressionType:OperationPower operands:newOperands] derivative];
    } else {
        NSLog(@"Derivative not supported yet for this type");
    }
    return [derivative simplified];
}*/

- (BOOL)needParenthesisAroundOperation:(Operation)operation insideOtherOperation:(Operation)otherOperation {
    if (otherOperation==OperationAdd) {
        return NO;
    } else if (otherOperation==OperationSubtract) {
        return operation==OperationAdd;
    } else if (otherOperation==OperationMultiply) {
        return operation==OperationAdd||operation==OperationSubtract;
    } else if (otherOperation==OperationDivide) {
        return operation==OperationAdd||operation==OperationSubtract||operation==OperationMultiply;
    } else if (otherOperation==OperationPower) {
        return operation==OperationAdd||operation==OperationSubtract||operation==OperationMultiply||operation==OperationDivide;
    } else {
        NSLog(@"Unrecognized operation in check parenthesis");
        return NO;
    }
}

- (NSString *)operandsCombinedBy:(NSString *)combiner {
    NSMutableString *string = [NSMutableString string];
    BOOL first=YES;
    for (id <MathExpressionProtocol> operand in self.operands) {
        NSString *operandDisplay = operand.display;
        if ([operand isKindOfClass:[Expression class]]) {
            Expression *expressionOperand = (Expression *)operand;
            BOOL shouldAddParenthesis = [self needParenthesisAroundOperation:expressionOperand.operation insideOtherOperation:self.operation];
            if (shouldAddParenthesis) {
                operandDisplay=[NSString stringWithFormat:@"(%@)", operandDisplay];
            }
        }
        if (!first && [@"^" equals:combiner]) {//replace with squared
            if ([operandDisplay equals:@"2"]) {
                [string deleteCharactersInRange:NSMakeRange(string.length-combiner.length, combiner.length)];
                operandDisplay=@"²";
            } else if ([operandDisplay equals:@"3"]) {
                [string deleteCharactersInRange:NSMakeRange(string.length-combiner.length, combiner.length)];
                operandDisplay = @"³";
            } else if ([operandDisplay equals:@""]) {
                [string deleteCharactersInRange:NSMakeRange(string.length-combiner.length, combiner.length)];
                operandDisplay = @"";
            }
        }
        [string appendString:operandDisplay];
        [string appendString:combiner];
        first=NO;
    }
    [string deleteCharactersInRange:NSMakeRange(string.length-combiner.length, combiner.length)];
    return [string copy];
}

- (NSString *)unaryOperationDisplay:(NSString *)unary {
    return [NSString stringWithFormat:@"%@(%@)", unary, [[self.operands lastObject] display]];
}

- (NSString *)operandSuffixedBy:(NSString *)suffix {
    return [[[self.operands lastObject] display] stringByAppendingString:suffix];
}

- (NSString *)display {
    if (self.operation==OperationVariable) {
        return self.variable;
    } else if (self.operation==OperationAdd) {
        return [self operandsCombinedBy:@"+"];
    } else if (self.operation==OperationSubtract) {
        return [self operandsCombinedBy:@"-"];
    } else if (self.operation==OperationMultiply) {
        return [self operandsCombinedBy:@"*"];
    } else if (self.operation==OperationDivide) {
        return [self operandsCombinedBy:@"/"];
    } else if (self.operation==OperationFactorial) {
        return [self operandSuffixedBy:@"!"];
    } else if (self.operation==OperationSquareRoot) {
        return [self unaryOperationDisplay:@"√"];
    } else if (self.operation==OperationPower) {
        return [self operandsCombinedBy:@"^"];
    } else if (self.operation==OperationLn) {
        return [self unaryOperationDisplay:@"ln"];
    } else if (self.operation==OperationLog) {
        return [self unaryOperationDisplay:@"log"];
    } else if (self.operation==OperationInt) {
        return [self unaryOperationDisplay:@"int"];
    } else if (self.operation==OperationCotangent) {
        return [self unaryOperationDisplay:@"cot"];
    } else if (self.operation==OperationCosecant) {
        return [self unaryOperationDisplay:@"csc"];
    } else if (self.operation==OperationCosine) {
        return [self unaryOperationDisplay:@"cos"];
    } else if (self.operation==OperationSecant) {
        return [self unaryOperationDisplay:@"sec"];
    } else if (self.operation==OperationSine) {
        return [self unaryOperationDisplay:@"sin"];
    } else if (self.operation==OperationTangent) {
        return [self unaryOperationDisplay:@"tan"];
    } else if (self.operation==OperationAbs) {
        return [self unaryOperationDisplay:@"abs"];
    } else if (self.operation==OperationArcCosecant) {
        return [self unaryOperationDisplay:@"acsc"];
    } else if (self.operation==OperationArcCotangent) {
        return [self unaryOperationDisplay:@"acot"];
    } else if (self.operation==OperationArcCosine) {
        return [self unaryOperationDisplay:@"acos"];
    }
    NSLog(@"Display of operation %d not supported", self.operation);
    return nil;
}

- (void)setOperands:(NSArray *)operands {
    if ([operands allObjectsConformToProtocol:@protocol(MathExpressionProtocol)]) {
        _operands=operands;
    } else if (!operands) {
        _operands=nil;
    } else {
        _operands=[operands filter:^(id object) {
            return [object conformsToProtocol:@protocol(MathExpressionProtocol)];
        }];
    }
}

- (BOOL)isEqualTo:(Expression *)expression {
    if ([expression isKindOfClass:[self class]]) {
        BOOL sameOperands = self.operands.count==expression.operands.count;
        if (!sameOperands) {
            return sameOperands;
        }
        for (int n=0; n<self.operands.count; n++) {
            id <MathExpressionProtocol> myOperand=[self.operands objectAtIndex:n];
            id <MathExpressionProtocol> otherOperand=[expression.operands objectAtIndex:n];
            BOOL isSameOperand=[myOperand isEqualTo:otherOperand];
            sameOperands=sameOperands&&isSameOperand;
        }
        BOOL sameOperation=self.operation==expression.operation;
        BOOL sameVariable=[self.variable equals:expression.variable]||(!self.variable&&!expression.variable);
        return sameOperands&&sameOperation&&sameVariable;
    }
    else {
        return NO;
    }
}

- (NSString *)description {
    return self.display;
}

- (NSSet *)factors {
    NSMutableSet *factors = [NSMutableSet set];
    if (self.operation==OperationAdd||self.operation==OperationSubtract) {//common factors of operands
        id <MathExpressionProtocol> oneOperand = [self.operands lastObject];
        NSSet *factorsOfCompareOperand = oneOperand.factors;
        for (id <MathExpressionProtocol> compareFactor in factorsOfCompareOperand) {
            BOOL isSharedByAllOperands = YES;
            for (id <MathExpressionProtocol> operand in self.operands) {
                NSSet *factorsOfOperand = operand.factors;
                isSharedByAllOperands=isSharedByAllOperands&&[factorsOfOperand containsExpression:compareFactor];//so far it's shared and this next one is shared too
            }
            if (isSharedByAllOperands) {
                [factors addObject:compareFactor];
            }
        }
    } else if (self.operation==OperationMultiply) {//all factors of all operands
        for (id <MathExpressionProtocol> operand in self.operands) {
            for (id <MathExpressionProtocol> factorOfOperand in operand.factors) {
                [factors addObject:factorOfOperand];
            }
        }
    } else if (self.operation==OperationDivide) {//factors of first operand, inverse factors of all others
        BOOL first = YES;
        for (id <MathExpressionProtocol> operand in self.operands) {
            for (id <MathExpressionProtocol> operandFactor in operand.factors) {
                id <MathExpressionProtocol> factor = [operandFactor copy];
                if (!first) {
                    factor=[factor reciprocal];
                }
                [factors addObject:factor];
            }
            first=NO;
        }
    } else if (self.operation==OperationSquareRoot) {//only one operand
        id <MathExpressionProtocol> operand = [self.operands lastObject];
        for (id <MathExpressionProtocol> factor in operand.factors) {
            if ([factor isSquare]) {
                [factors addObject:[factor squareRoot]];
            }
        }
    }
    
    return [factors copy];
}

- (id <MathExpressionProtocol>)factorOut:(id <MathExpressionProtocol>)factor {
    if (![self.factors containsExpression:factor]) {
        return self;
    }
    Expression * factored=[self copy];
    if (self.operation==OperationMultiply||self.operation==OperationDivide) {
        if ([factor isEqualTo:[NSNumber negativeOne]]) {
            NSArray *operandsWithFactorNegativeOne=[self.operands filter:^(id <MathExpressionProtocol> operand) {
                return [operand.factors containsExpression:[NSDecimalNumber negativeOne]];
            }];
            if (operandsWithFactorNegativeOne.count<=1) {
                return self;
            }
        }
        BOOL haveTakenOutFactor = NO;
        int index=0;//need index to keep track of which operand you're canceling
        id <MathExpressionProtocol> maybeReciprocalOfFactor = factor;//for division need reciprocal to cancel
        for (id <MathExpressionProtocol> operand in self.operands) {
            if (!haveTakenOutFactor) {
                if (index&&self.operation==OperationDivide) {//if not the first one in division, reciprocal
                    maybeReciprocalOfFactor=[factor reciprocal];
                }
                NSSet *operandFactors = operand.factors;//find operand's factors
                BOOL operandFactorsHasFactor= [operandFactors containsExpression:maybeReciprocalOfFactor];
                if (operandFactorsHasFactor) {
                    haveTakenOutFactor=YES;
                    id <MathExpressionProtocol> replacementOperand=[operand factorOut:maybeReciprocalOfFactor];
                    Expression *oneExpression=[Expression expressionForString:@"1"];
                    BOOL replacementIsOne=[replacementOperand isEqualTo:oneExpression];
                    if (replacementIsOne) {
                        NSMutableArray *newOperands = [NSMutableArray arrayWithArray:[self.operands copy]];
                        [newOperands removeObjectAtIndex:index];
                        if (newOperands.count<=1) {
                            if (!index&&self.operation==OperationDivide) {
                                return [Expression expressionType:OperationDivide operands:[NSArray arrayWithObjects:[NSDecimalNumber one], [newOperands lastObject], nil]];
                            }
                            return [newOperands lastObject];
                        } else {
                            factored.operands=[newOperands copy];
                        }
                    } else {
                        NSMutableArray *newOperands= [NSMutableArray arrayWithArray:[self.operands copy]];
                        [newOperands replaceObjectAtIndex:index withObject:replacementOperand];
                        factored.operands=[newOperands copy];
                    }
                }
            }
            index++;
        }
        if (!haveTakenOutFactor) {
            NSLog(@"Factoring %@ from %@ Failed",factor,self);
        }
    } else if (self.operation==OperationAdd||self.operation==OperationSubtract) {
        NSMutableArray *newOperands = [[NSMutableArray alloc] initWithCapacity:self.operands.count];
        int index=0;
        for (id <MathExpressionProtocol> operand in self.operands) {
            id <MathExpressionProtocol> operandReplacement = [operand factorOut:factor];
            Expression *zeroExpression = [Expression expressionForString:@"0"];
            if ([operandReplacement isEqualTo:zeroExpression]&&index) {
                
            } else {
                [newOperands addObject:operandReplacement];
            }
            index++;
        }
        factored.operands=[newOperands copy];
    } else if (self.operation==OperationSquareRoot) {
        id <MathExpressionProtocol> operand = [self.operands lastObject];
        id <MathExpressionProtocol> squareFactor = [factor square];
        id <MathExpressionProtocol> replacementOfFactor = [operand factorOut:squareFactor];
        factored.operands=[NSArray arrayWithObject:replacementOfFactor];
        Expression *oneExpression = [Expression expressionForString:@"1"];
        if ([replacementOfFactor isEqualTo:oneExpression]) {
            return oneExpression;
        }
    } else if (self.operation==OperationDivide) {
        BOOL haveTakenOutFactor = NO;
        int index=0;
        for (id <MathExpressionProtocol> operand in self.operands) {
            id <MathExpressionProtocol> maybeReciprocalOfFactor = factor;
            if (!haveTakenOutFactor) {
                if (index) {
                    maybeReciprocalOfFactor=[factor reciprocal];
                }
                NSSet *operandFactors = operand.factors;
                BOOL operandFactorsHasFactor= [operandFactors containsExpression:maybeReciprocalOfFactor];
                if (operandFactorsHasFactor) {
                    haveTakenOutFactor=YES;//don't factor out more than once
                    id <MathExpressionProtocol> replacementOperand=[operand factorOut:maybeReciprocalOfFactor];
                    Expression *oneExpression=[Expression expressionForString:@"1"];
                    BOOL replacementIsOne=[replacementOperand isEqualTo:oneExpression];
                    if (replacementIsOne) {
                        NSMutableArray *newOperands = [NSMutableArray arrayWithArray:[self.operands copy]];
                        [newOperands removeObjectAtIndex:index];
                        if (newOperands.count<=1) {
                            return [newOperands lastObject];
                        } else {
                            factored.operands=[newOperands copy];
                        }
                    } else {
                        NSMutableArray *newOperands= [NSMutableArray arrayWithArray:[self.operands copy]];
                        [newOperands replaceObjectAtIndex:index withObject:replacementOperand];
                        factored.operands=[newOperands copy];
                    }
                }
            }
            index++;
        }
    } else {
        NSLog(@"Operation unsupported");
    }
    return factored;
}

+ (Expression *)expressionWithUnaryOperation:(NSString *)operation operand:(NSString *)operand {
    Expression *expressionForInParenthesis = [self expressionForString:operand];
    Expression *unaryOperationExpression = [[Expression alloc] init];
    unaryOperationExpression.operands=[NSArray arrayWithObject:expressionForInParenthesis];
    if ([operation equals:@"sqrt"]) {
        unaryOperationExpression.operation=OperationSquareRoot;
    } else if ([operation equals:@"acos"]) {//domain -1 to 1
        unaryOperationExpression.operation=OperationArcCosine;
    } else if ([operation equals:@"atan"]) {
        unaryOperationExpression.operation=OperationArcTangent;
    } else if ([operation equals:@"asin"]) {
        unaryOperationExpression.operation=OperationArcSine;
    } else if ([operation equals:@"csc"]) {
        unaryOperationExpression.operation=OperationCosecant;
    } else if ([operation equals:@"sec"]) {
        unaryOperationExpression.operation=OperationSecant;
    } else if ([operation equals:@"cot"]) {
        unaryOperationExpression.operation=OperationCotangent;
    } else if ([operation equals:@"acsc"]) {
        unaryOperationExpression.operation=OperationCosecant;
    } else if ([operation equals:@"asec"]) {
        unaryOperationExpression.operation=OperationArcSecant;
    } else if ([operation equals:@"acot"]) {
        unaryOperationExpression.operation=OperationArcCotangent;
    } else if ([operation equals:@"tan"]) {
        unaryOperationExpression.operation=OperationTangent;
    } else if ([operation equals:@"sin"]) {
        unaryOperationExpression.operation=OperationSine;
    } else if ([operation equals:@"cos"]) {
        unaryOperationExpression.operation=OperationCosine;
    } else if ([operation equals:@"log"]) {
        unaryOperationExpression.operation=OperationLog;
    } else if ([operation equals:@"ln"]) {
        unaryOperationExpression.operation=OperationLn;
    } else if ([operation equals:@"abs"]) {
        unaryOperationExpression.operation=OperationAbs;
    } else if ([operation equals:@"int"]) {
        unaryOperationExpression.operation=OperationInt;
    } else if ([operation equals:NEGATIVE_FUNCTION]) {
        unaryOperationExpression.operation=OperationSubtract;
        unaryOperationExpression.operands=[NSArray arrayWithObjects:[NSDecimalNumber zero], expressionForInParenthesis, nil];
    } else {
        NSLog(@"Unrecognized operation");
        abort();
    }
    return unaryOperationExpression;
}

+ (id <MathExpressionProtocol>)expressionForString:(NSString *)expressionString {
    if (!expressionString.length) {
        return [NSDecimalNumber zero];
    }
    if ([expressionString isEqualToString:@"()"]) {
        return [NSDecimalNumber zero];
    }
    NSString *functionString = [expressionString stringByReplacingOccurrencesOfString:@"x" withString:[NSString stringWithFormat:@"(%@)", @"x"]];
    functionString=[functionString stringByReplacingOccurrencesOfString:@"y" withString:[NSString stringWithFormat:@"(%@)", @"y"]];
    functionString = [functionString stringByReplacingOccurrencesOfString:@"√" withString:@"sqrt"];
    functionString = [functionString stringByReplacingOccurrencesOfString:@"×" withString:@"*"];
    functionString = [functionString stringByReplacingOccurrencesOfString:@"÷" withString:@"/"];
    functionString = [functionString stringByReplacingOccurrencesOfString:@"²" withString:@"^2"];
    functionString = [functionString insideParenthesis];//strips of parenthesis on both ends which are redundant
    functionString = [functionString stringByReplacingOccurrencesOfString:@"%" withString:@"/100"];
    Expression *expression = [[Expression alloc] init];
    expression.operands=[NSArray array];
    
    functionString=[functionString stringByReplacingOccurrencesOfString:@"²" withString:@"^2"];
    
    if ([functionString containsString:@"("]) {
        int farthestToGo=4;
        if (functionString.length-3<farthestToGo) {
            farthestToGo=functionString.length-3;
        }
        for (int index=1; index<=farthestToGo; index++) {
            NSString *prefix = [functionString substringToIndex:index];
            if ([[NSString parenthesisPrefixes] containsObject:prefix]) {
                NSString *notPrefix = [functionString substringFromIndex:index];
                NSString *maybeInParenthesis = [notPrefix insideParenthesis];
                if (![notPrefix equals:maybeInParenthesis]) {//rest of equation besides prefix was enclosed in parenthesis
                    return [Expression expressionWithUnaryOperation:prefix operand:maybeInParenthesis];
                }
            }
        }
    }
    functionString = [functionString phantomMultiplication];
    functionString = [functionString replaceNegative];
    functionString = [functionString replaceOperationsInParenthesis];
    
    if ([functionString containsString:@"+"]) {
        expression.operation=OperationAdd;
        NSArray *stringsToAdd=[functionString componentsSeparatedByString:@"+"];
        for (NSString *toAdd in stringsToAdd) {
            Expression *subExpressionToAdd=[Expression expressionForString:toAdd];
            expression.operands=[expression.operands arrayByAddingObject:subExpressionToAdd];
        }
        return expression;
    }
    else if ([functionString hasPrefix:@"-"]) {
        if ([functionString occurancesOfString:@"-"]==1) {
            BOOL justNumber = [[[[[[[[[[[[[functionString deleteSubstring:@"-"] deleteSubstring:@"0"] deleteSubstring:@"1"] deleteSubstring:@"2"] deleteSubstring:@"3"] deleteSubstring:@"4"] deleteSubstring:@"5"] deleteSubstring:@"6"] deleteSubstring:@"7"] deleteSubstring:@"8"] deleteSubstring:@"9"] deleteSubstring:@"."] equals:@""];
            if (justNumber) {
                return [NSDecimalNumber decimalNumberWithString:functionString];
            }
        }
        functionString=[@"0" stringByAppendingString:functionString];
    }
    if ([functionString containsString:@"-"]) {
        
        NSArray *stringsToSubtract = [functionString componentsSeparatedByString:@"-"];
        expression.operation=OperationSubtract;
        for (NSString *toSubtract in stringsToSubtract) {
            Expression *subExpressionToSubtract=[Expression expressionForString:toSubtract];
            expression.operands=[expression.operands arrayByAddingObject:subExpressionToSubtract];
        }
        return expression;
    }
    
    if ([functionString containsString:@"*"]) {
        NSArray *stringsToMultiply = [functionString componentsSeparatedByString:@"*"];
        expression.operation=OperationMultiply;
        for (NSString *toMultiply in stringsToMultiply) {
            Expression *subExpressionToMultiply = [Expression expressionForString:toMultiply];
            expression.operands=[expression.operands arrayByAddingObject:subExpressionToMultiply];
        }
        return expression;
    }
    
    if ([functionString containsString:@"/"]) {
        NSArray *stringsToDivide = [functionString componentsSeparatedByString:@"/"];
        expression.operation=OperationDivide;
        for (NSString *toDivide in stringsToDivide) {
            Expression *subExpressionToDivide = [Expression expressionForString:toDivide];
            expression.operands=[expression.operands arrayByAddingObject:subExpressionToDivide];
        }
        return expression;
    }
    
    if ([functionString containsString:@"^"]) {
        NSArray *stringsToExponent = [functionString componentsSeparatedByString:@"^"];
        expression.operation=OperationPower;
        for (NSString *toExponent in stringsToExponent) {
            Expression *subExpressionToExponent = [Expression expressionForString:toExponent];
            expression.operands=[expression.operands arrayByAddingObject:subExpressionToExponent];
        }
        return expression;
    }
    
    if ([functionString hasSuffix:@"!"]) {
        expression.operation=OperationFactorial;
        expression.operands=[NSArray arrayWithObject:[Expression expressionForString:[functionString deleteLastCharacter]]];
        return expression;
    }
    //check special cases
    if ([@"x" equals:functionString]) {
        expression.operation=OperationVariable;
        expression.variable=@"x";
        return expression;
    } else if ([@"y" equals:functionString]) {
        expression.operation=OperationVariable;
        expression.variable=@"y";
        return expression;
    }
    if ([functionString equals:@"i"]) {
        NSDecimalNumber *number = [NSDecimalNumber one];
        number.imaginary=YES;
        return number;
    } else if ([functionString equals:@"-i"]) {
        NSDecimalNumber *number = [NSDecimalNumber decimalNumberWithMantissa:1 exponent:0 isNegative:YES];
        number.imaginary=YES;
        return number;
    } else if ([functionString equals:@"e"]) {
        return [Expression expressionForString:[functionString preRenderForCalculation]];
    }
    functionString=[functionString stringByReplacingOccurrencesOfString:NEGATIVE_FUNCTION withString:@"-"];
    functionString=[functionString stringByReplacingOccurrencesOfString:NEGATIVE withString:@"-"];
    NSDecimalNumber *doubleNumber = [NSDecimalNumber decimalNumberWithString:functionString];
    BOOL shouldBeImaginary = [functionString hasSuffix:@"i"];
    doubleNumber.imaginary=shouldBeImaginary;
    
    return doubleNumber;
}

@end
