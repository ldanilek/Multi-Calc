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
#import "Equation.h"

#import "PermutComboBrain.h"

@interface Expression ()

@property (nonatomic, readonly, strong) RootImplicit storedRoot;

@property (nonatomic, readonly, strong) NSMutableDictionary *partialDerivatives;//key variable
@property (nonatomic, readonly, strong) NSMutableDictionary *derivatives;//key variable

@end

@implementation Expression

#define OPERAND_KEY @"Key for storing first operand"
#define OPERANDS_KEY @"Key for storing expression operands"
#define OPERATION_KEY @"Key for storing expression operation"

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeObject:self.additionalOperands forKey:OPERANDS_KEY];
    [aCoder encodeInt64:self.operation forKey:OPERATION_KEY];
    [aCoder encodeObject:self.operand forKey:OPERAND_KEY];
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[super init]) {
        self.operand = [aDecoder decodeObjectForKey:OPERAND_KEY];
        self.additionalOperands =[aDecoder decodeObjectForKey:OPERANDS_KEY];
        self.operation=[aDecoder decodeInt64ForKey:OPERATION_KEY];
    }
    return self;
}

@synthesize partialDerivatives=_partialDerivatives;
@synthesize derivatives=_derivatives;

- (NSMutableDictionary *)partialDerivatives {
    if (!_partialDerivatives) {
        _partialDerivatives=[NSMutableDictionary dictionary];
    }
    return _partialDerivatives;
}

- (NSMutableDictionary *)derivatives {
    if (!_derivatives) {
        _derivatives=[NSMutableDictionary dictionary];
    }
    return _derivatives;
}

- (void)derivativesChanged {
    _derivatives=nil;
}
- (void)partialDerivativesChanged {
    _partialDerivatives=nil;
}

- (BOOL)isConstantWithRespectToVariables:(NSString *)firstVar :(va_list)variables {
    
    if (self.operation==OperationVariable) {
        
        BOOL amVariableInInput = NO;
        for (NSString *variable = firstVar; variable!=nil; variable=va_arg(variables, NSString *)) {//for every input
            //notice it!
            BOOL isVariable = [self.variable isEqualToString:variable];//if variable (self) is in input, not constant
            if (isVariable) {
                amVariableInInput=YES;
            }
        }
        return !amVariableInInput;
    }
    
    BOOL isConstantSoFar = YES;
    for (id <MathExpressionProtocol> operand in self.additionalOperands) {
        isConstantSoFar=isConstantSoFar&&[operand isConstantWithRespectToVariables:firstVar :variables];
    }
    if (self.operand) {
        isConstantSoFar = isConstantSoFar&&[self.operand isConstantWithRespectToVariables:firstVar :variables];
    }
    
    return isConstantSoFar;
}

- (BOOL)isConstantWithRespectTo:(NSString *)firstVariable, ... NS_REQUIRES_NIL_TERMINATION {
    va_list variables;
    va_start(variables, firstVariable);
    
    BOOL constant = [self isConstantWithRespectToVariables:firstVariable :variables];
    
    va_end(variables);
    
    return constant;
}

- (Equation *)equationColored:(id)color {
    Equation *equation;
    if ([self.independentVariable isEqualToString:THETA]) {
        equation = [[PolarEquation alloc] initWithExpression:self];
    } else if ([self.independentVariable isEqualToString:@"t"]) {
        equation = [[ParametricEquation alloc] initWithExpression:self];
    } else {
        equation = [[FunctionEquation alloc] initWithExpression:self];
    }
    equation.color=color;
    return equation;
}

- (id <MathExpressionProtocol>)polynomialEstimateAtX:(double)x maxDegree:(unsigned int)degree withVariable:(NSString *)variableString {
    Expression *polynomial;
    NSMutableArray *additionalOperands = [NSMutableArray arrayWithCapacity:degree];
    polynomial=[Expression expressionType:OperationAdd operand:[[Expression alloc] init] additionalOperands:additionalOperands];
    id <MathExpressionProtocol> currentDerivative = self;
    Expression *variableMinusX = [[Expression alloc] init];
    if (x) {
        variableMinusX.operand=[Expression variable:variableString];
        variableMinusX.operation=OperationAdd;
        NSDecimalNumber *xNumber = [[NSDecimalNumber alloc] initWithDouble:(-1.0*x)];//negative for subtraction
        variableMinusX.additionalOperands=@[xNumber];
    } else {
        variableMinusX=[Expression variable:variableString];
    }
    for (int power=0; power<=degree; power++) {
        Function derivativeFunction = [currentDerivative functionWithVariable:variableString];
        double derivativeAtX = derivativeFunction(x);
        NSDecimalNumber *coefficient = [[NSDecimalNumber alloc] initWithDouble:derivativeAtX];
        if (derivativeAtX && power) {//don't do it if 0
            Expression *variableToPower;
            if (power==1) {
                variableToPower = variableMinusX;
            } else {
                NSDecimalNumber *exponent = [NSDecimalNumber decimalNumberWithMantissa:power exponent:0 isNegative:NO];
                NSDecimalNumber *divide = [exponent factorial];
                variableToPower = [Expression expressionType:OperationMultiply operand:[Expression expressionType:OperationPower operand:variableMinusX additionalOperands:@[exponent]] additionalOperands:@[[divide reciprocal]]];
            }
            Expression *multipliedByCoefficient =[Expression expressionType:OperationMultiply operand:coefficient additionalOperands:@[variableToPower]];
            
            if (derivativeAtX==1) {
                multipliedByCoefficient=variableToPower;
            }
            [additionalOperands addObject:multipliedByCoefficient];
            [polynomial hasChanged];
            
        }
        
        if (!power) {
            polynomial.operand=coefficient;
        }
        currentDerivative = [currentDerivative derivativeWithRespectTo:variableString];
    }
    [polynomial reverseAllOperands];
    
    return polynomial;
}

- (void)arrangeOperandsByDegree {
    if (self.operation==OperationAdd) {
        NSString *variable = [self independentVariable];
        NSArray *newOperands = [[self allOperands] sortedArrayUsingComparator:^NSComparisonResult(id <MathExpressionProtocol> obj1, id <MathExpressionProtocol> obj2) {
            NSDecimalNumber *degreeOfFirst = [obj1 monomialDegreeOfVariable:variable];
            NSDecimalNumber *degreeOfSecond = [obj2 monomialDegreeOfVariable:variable];
            return [degreeOfSecond compare:degreeOfFirst];
        }];
        self.operand=[newOperands objectAtIndex:0];
        self.additionalOperands=[newOperands subarrayWithRange:NSMakeRange(1, newOperands.count-1)];
    }
}

- (id <MathExpressionProtocol>)monomialCoefficient {
    if ([self isMonomial]) {
        if ([self isConstant]) {
            return [self copy];
        } else if (self.operation==OperationMultiply) {
            NSArray *additional = [[self replacedAllOperandsWith:^id(id<MathExpressionProtocol> operand) {
                return [operand monomialCoefficient];
            }] additionalOperands];
            Expression *coefficient = [Expression expressionType:OperationMultiply operand:[self.operand monomialCoefficient] additionalOperands:additional];
            return [coefficient simplified];
        } else if (self.operation==OperationPower) {
            NSArray *additional = [[self replacedAllOperandsWith:^id(id<MathExpressionProtocol> operand) {
                return [operand monomialCoefficient];
            }] additionalOperands];
            Expression *coefficient = [Expression expressionType:OperationPower operand:[self.operand monomialCoefficient] additionalOperands:additional];
            return [coefficient simplified];
        } else if (self.operation==OperationVariable) {//coefficient of x is 1
            return [NSDecimalNumber one];
        } else {
            abort();//huh?
        }
    } else {//shouldn't be here
        return [NSDecimalNumber zero];
    }
}

- (NSDecimalNumber *)monomialDegreeOfVariable:(NSString *)variable {
    if ([self isMonomial]) {
        if ([self isConstant]) {
            return [NSDecimalNumber zero];
        } else if (self.operation==OperationMultiply) {
            NSDecimalNumber *sum = [NSDecimalNumber zero];
            for (id <MathExpressionProtocol> operand in [self allOperands]) {
                NSDecimalNumber *operandDegree = [operand monomialDegreeOfVariable:variable];
                sum = [sum decimalNumberByAdding:operandDegree];
            }
            return sum;
        } else if (self.operation==OperationPower) {
            NSDecimalNumber *degree = [self.operand monomialDegreeOfVariable:variable];//for base x*x, start at 2 and multiply from there
            for (id <MathExpressionProtocol> operand in self.additionalOperands) {
                //operand is constant
                NSDecimalNumber *power = [operand numberValue].real;//only real (complex exponents are messy!)
                degree = [degree decimalNumberByMultiplyingBy:power];
            }
            return degree;
        } else if (self.operation==OperationVariable) {//degree of x is 1
            if ([self.variable isEqualToString:variable]) {
                return [NSDecimalNumber one];
            } else {
                return [NSDecimalNumber zero];
            }
        } else {
            abort();
        }
    } else {//shouldn't be here
        return [NSDecimalNumber zero];
    }
}

- (id <MathExpressionProtocol>)monomialSimplify {
    if ([self isMonomial]) {
        NSSet *variables = [self variables];
        NSMutableDictionary *variableDegrees = [NSMutableDictionary dictionaryWithCapacity:variables.count];
        for (NSString *variable in variables) {
            NSDecimalNumber *degree = [self monomialDegreeOfVariable:variable];
            [variableDegrees setObject:degree forKey:variable];
        }
        id <MathExpressionProtocol> coefficent = [self monomialCoefficient];
        return [Expression monomialWithCoefficient:coefficent andVariableDegrees:[variableDegrees copy]];
    } else {
        return self;
    }
}

+ (id <MathExpressionProtocol>)monomialWithCoefficient:(id <MathExpressionProtocol>)coefficient andVariableDegrees:(NSDictionary *)variableDegrees {
    
    NSMutableArray *variablesToPowers = [NSMutableArray arrayWithCapacity:variableDegrees.count];
    for (NSString *variable in variableDegrees) {
        NSDecimalNumber *degree = [variableDegrees objectForKey:variable];
        if ([degree doubleValue]) {//if degree is zero, no variable
            Expression *variableExpression = [Expression variable:variable];
            if ([degree doubleValue]==1) {//just variable, no power
                [variablesToPowers addObject:variableExpression];
            } else {
                Expression *toPower = [Expression expressionType:OperationPower operand:variableExpression additionalOperands:@[degree]];
                [variablesToPowers addObject:toPower];
            }
        }
    }
    id <MathExpressionProtocol> coefficientExpression = [Expression expressionType:OperationMultiply operand:coefficient additionalOperands:[variablesToPowers copy]];
    if (!variablesToPowers.count) {
        coefficientExpression = coefficient;
    }
    
    return coefficientExpression;
}

- (BOOL)isLikeTermsWith:(id<MathExpressionProtocol>)other {
    if (![self isMonomial]) {
        return NO;
    } else if (![other isMonomial]) {
        return NO;
    }
    BOOL sameDegreeForAllVariables = YES;
    for (NSString *variable in [[self variables] setByAddingObjectsFromSet:[other variables]]) {//all possible variables
        NSDecimalNumber *myDegree = [self monomialDegreeOfVariable:variable];
        NSDecimalNumber *otherDegree = [other monomialDegreeOfVariable:variable];
        BOOL sameDegree = [myDegree isEqualTo:otherDegree];
        sameDegreeForAllVariables=sameDegreeForAllVariables&&sameDegree;
    }
    return sameDegreeForAllVariables;
}

- (BOOL)isMonomial {
    if ([self isConstant]) {
        return YES;//3, sin(3), etc.
    } else if (self.operation==OperationMultiply) {
        return [[self filterOperands:^BOOL(id<MathExpressionProtocol> operand) {
            return [operand isMonomial];
        }] count]==[[self allOperands] count];//all operands are polynomial units
    } else if (self.operation==OperationPower) {
        if ([self.additionalOperands allObjectsPass:^BOOL(id <MathExpressionProtocol> operand) {
            return [operand isConstant];//all exponents are constant
        }]) {
            return [self.operand isMonomial];//operand is a polynomial unit
        }
    } else if (self.operation==OperationVariable) {
        return YES;
    }
    return NO;
}

- (void)setOperation:(Operation)operation {
    _operation=operation;//for debugging, for example setting operation to Divide or Subtract
    [self hasChanged];
}

- (id)archiveCopy {
    NSMutableDictionary *archiveDict = [NSMutableDictionary dictionary];
    NSMutableArray *operands = [NSMutableArray arrayWithCapacity:self.additionalOperands.count+1];
    for (id <MathExpressionProtocol> operand in [self allOperands]) {
        id archive = [operand archiveCopy];
        [operands addObject:archive];
    }
    [archiveDict setObject:[operands copy] forKey:@"Operands"];
    NSNumber *operation = [NSNumber numberWithInt:self.operation];
    [archiveDict setObject:operation forKey:@"Operation"];
    if (self.variable) {
        [archiveDict setObject:self.variable forKey:@"Variable"];
    }
    return [archiveDict copy];
}

+ (id <MathExpressionProtocol>)objectForArchive:(id)archive {
    if ([archive respondsToSelector:@selector(objectForKey:)]) {//is expression
        
        Expression *expression = [[Expression alloc] init];
        NSMutableArray *operands = [NSMutableArray array];
        for (id operandArchive in [archive objectForKey:@"Operands"]) {
            id <MathExpressionProtocol> operand = [self objectForArchive:operandArchive];
            [operands addObject:operand];
        }
        if (operands.count)expression.operand=[operands objectAtIndex:0];
        if (operands.count)expression.additionalOperands=[operands subarrayWithRange:NSMakeRange(1, operands.count-1)];
        expression.operation=[[archive objectForKey:@"Operation"] intValue];
        expression.variable=[archive objectForKey:@"Variable"];
        return expression;
    } else {
        return [NSDecimalNumber objectForArchive:archive];
    }
}

+ (Expression *)variable:(NSString *)variable {
    Expression *toReturn = [[Expression alloc] init];
    toReturn.variable=variable;
    toReturn.operation=OperationVariable;
    return toReturn;
}

- (void)setOperand:(id<MathExpressionProtocol>)operand {
    _operand=operand;
    [self hasChanged];
    if (!operand) {
        NSLog(@"Setting operand to nil");
    }
}

- (Expression *)replacedAllOperandsWith:(id(^)(id <MathExpressionProtocol>))replacement {
    Expression * copy = [self copy];
    copy.operand = replacement(self.operand);
    copy.additionalOperands = [self.additionalOperands replaceObjectsWith:replacement];
    return copy;
}

- (NSArray *)filterOperands:(BOOL(^)(id <MathExpressionProtocol>))filter {
    NSMutableArray *mutableOperands = [[self.additionalOperands filter:filter] mutableCopy];
    if (filter(self.operand)) [mutableOperands insertObject:self.operand atIndex:0];
    return [mutableOperands copy];
}

- (RootOneVariable)rootWithVariable:(NSString *)variable {
    RootImplicit implicitRoot = [self rootWithInput:nil andGuess:variable];
    RootOneVariable root = ^double(double guess, int precision) {
        return implicitRoot(0,guess,precision);
    };
    return root;
}

@synthesize storedRoot=_storedRoot;

- (double)value {
    NumberValue *number = [self numberValue];
    if ([number.error isEqualToString:ERROR_INCONSTANT]) {
        return 0;
    }
    return number.value;
}

- (Function2Inputs)functionWithVariables:(NSString *)var1 :(NSString *)var2 {
    //takes x, y
    BOOL constant = [self isConstantWithRespectTo:var1, var2, nil];
    if (!var1) {
        constant = [self isConstantWithRespectTo:var2, nil];
    }
    if (constant) {
        double real = self.value;
        return ^(double x, double y) {
            return real;
        };
    } else {
        Operation myOperation = self.operation;
        id <MathExpressionProtocol> firstOperand = self.operand;
        //BOOL firstOperandIsConstant = [firstOperand isConstantWithRespectTo:var1, var2, nil];
        //double firstOperandValue = firstOperand.value;
        Function2Inputs myFunction = [firstOperand functionWithVariables:(NSString *)var1 :(NSString *)var2];
        if (myOperation==OperationAdd) {
            for (id <MathExpressionProtocol> operand in self.additionalOperands) {

                Function2Inputs operandsFunction = [operand functionWithVariables:(NSString *)var1 :(NSString *)var2];
                
                Function2Inputs previousFunction = [myFunction copy];
                
                myFunction = ^(double x, double y) {
                    double first = previousFunction(x,y);
                    if (first==NIL_VALUE){ return NIL_VALUE;}
                    
                    double second = operandsFunction(x,y);
                    if (second==NIL_VALUE){ return NIL_VALUE;}
                    
                    return first+second;
                };
            }
        } else if (myOperation==OperationSubtract) {
            for (id <MathExpressionProtocol> operand in self.additionalOperands) {
                Function2Inputs operandsFunction = [operand functionWithVariables:(NSString *)var1 :(NSString *)var2];
                Function2Inputs previousFunction = myFunction;
                myFunction = ^(double x,double y) {
                    double first = previousFunction(x,y);
                    double second = operandsFunction(x,y);
                    if (first==NIL_VALUE||second==NIL_VALUE) {
                        return NIL_VALUE;
                    }
                    return first-second;
                };
            }
        } else if (myOperation==OperationMultiply) {
            for (id <MathExpressionProtocol> operand in self.additionalOperands) {
                Function2Inputs operandsFunction = [operand functionWithVariables:(NSString *)var1 :(NSString *)var2];
                Function2Inputs previousFunction = myFunction;
                myFunction = ^(double x, double y) {
                    double first = previousFunction(x,y);
                    double second = operandsFunction(x,y);
                    if (first==NIL_VALUE||second==NIL_VALUE) {
                        return NIL_VALUE;
                    }
                    return first*second;
                };
            }
        } else if (myOperation==OperationDivide) {
            for (id <MathExpressionProtocol> operand in self.additionalOperands) {
                Function2Inputs operandsFunction = [operand functionWithVariables:(NSString *)var1 :(NSString *)var2];
                Function2Inputs previousFunction = myFunction;
                myFunction = ^(double x,double y) {
                    double first = previousFunction(x,y);
                    double second = operandsFunction(x,y);
                    if (first==NIL_VALUE||second==NIL_VALUE) {
                        return NIL_VALUE;
                    }
                    return first / second;
                };
            }
        } else if (myOperation==OperationPower) {
            for (id <MathExpressionProtocol> operand in self.additionalOperands) {
                Function2Inputs operandFunction = [operand functionWithVariables:(NSString *)var1 :(NSString *)var2];
                Function2Inputs previousFunction = myFunction;
                myFunction = ^(double x,double y) {
                    double base = previousFunction(x,y);
                    double power = operandFunction(x,y);
                    if (base==NIL_VALUE) {
                        return NIL_VALUE;
                    }
                    if (power==NIL_VALUE) {
                        return NIL_VALUE;
                    }
                    if (power==floor(power)) {//int exponent, do multiplication
                        BOOL inverse=NO;
                        if (power<0) {
                            inverse=YES;
                            power*=-1;
                        } else if (!power) {
                            return 1.0;//a^0 = 1 (not 0)
                        }
                        double answer = base;
                        for (int n=2; n<=power; n++) {
                            answer *= base;
                        }
                        if (inverse) {
                            answer=1/answer;
                        }
                        return answer;
                    }
                    return pow(base,power);
                };
            }
        } else if (myOperation==OperationPermutation) {
            Function2Inputs secondOperandFunction = (Function2Inputs)[[self.additionalOperands lastObject] function];
            Function2Inputs previousFunction = myFunction;
            myFunction=^(double x, double y) {
                double first = previousFunction(x,y);
                double second = secondOperandFunction(x,y);
                if (first==NIL_VALUE||second==NIL_VALUE) {
                    return NIL_VALUE;
                }
                return permutation(first, second);
            };
        } else if (myOperation==OperationCombination) {
            Function2Inputs secondOperandFunction = (Function2Inputs)[[self.additionalOperands lastObject] function];
            Function2Inputs previousFunction = myFunction;
            myFunction=^(double x, double y) {
                double first = previousFunction(x,y);
                double second = secondOperandFunction(x,y);
                if (first==NIL_VALUE||second==NIL_VALUE) {
                    return NIL_VALUE;
                }
                return combination(first, second);
            };
        } else if (myOperation==OperationVariable) {
            NSString *myVariable = [self variable];
            if ([var1 equals:myVariable]) {
                myFunction=^(double x,double y) {
                    return x;
                };
            } else if ([var2 equals:myVariable]) {
                myFunction=^(double x,double y) {
                    return y;
                };
            } else {
                myFunction=^(double x, double y) {
                    return 0.0;
                };
            }
        } else {
#warning DOMAIN_RESTRICTIONS
            Function2Inputs operandFunction = myFunction;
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
                    double value = operandFunction(x,y);
                    if (value<=0) {
                        return NIL_VALUE;
                    }
                    return log10(value);
                };
            } else if (myOperation==OperationLn) {
                myFunction=^(double x,double y) {
                    double value = operandFunction(x,y);
                    if (value<=0) {
                        return NIL_VALUE;
                    }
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
            } else if (myOperation==OperationReciprocal) {
                myFunction=^(double x, double y) {
                    double value = operandFunction(x,y);
                    if (!value) {
                        return NIL_VALUE;
                    }
                    return 1.0/value;
                };
            } else if (myOperation==OperationNegative) {
                myFunction = ^(double x, double y) {
                    double value = operandFunction(x,y);
                    return -1.0*value;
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
                    double value = operandFunction(x,y);
                    return tan(value);
                };
            } else if (myOperation==OperationSecant) {
                myFunction=^(double x,double y) {
                    double cosine = cos(operandFunction(x,y));
                    if (!cosine) {
                        return NIL_VALUE;
                    }
                    return 1/cosine;
                };
            } else if (myOperation==OperationCosecant) {
                myFunction=^(double x,double y) {
                    double sine = sin(operandFunction(x,y));
                    if (!sine) {
                        return NIL_VALUE;
                    }
                    return 1/sine;
                };
            } else if (myOperation==OperationCotangent) {
                myFunction=^(double x,double y) {
                    double value = operandFunction(x,y);
                    double tangent = tan(value);
                    if (!tangent) {
                        return NIL_VALUE;
                    }
                    return 1/tangent;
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
            } else if (myOperation==OperationCis) {
                myFunction=^(double x, double y) {
                    return cos(operandFunction(x,y));
                };
            }
        }
        return myFunction;
    }
}

- (Function)functionWithVariable:(NSString *)variable {
    Function2Inputs myFunction = [self functionWithVariables:variable :nil];
    return ^(double x) {
        return myFunction(x,0);
    };
}

- (Function)slopeWithRespectTo:(NSString *)variable {
    Function2Inputs twoInputs = [self slopeWithIndependentVariable:variable andOtherVariable:nil];
    return ^(double x) {
        return twoInputs(x, 0);
    };
}

- (Function2Inputs)slopeWithIndependentVariable:(NSString *)var1 andOtherVariable:(NSString *)var2 {
    id <MathExpressionProtocol> derivative = [self partialDerivativeWithRespectTo:var1];
    return [derivative functionWithVariables:var1 :var2];
}

- (RootOneVariable)maximaAndMinimaWithIndependentVariable:(NSString *)variable {
    id <MathExpressionProtocol> derivative = [self derivativeWithRespectTo:variable];
    RootOneVariable rootsOfDerivative = [derivative rootWithVariable:variable];
    return rootsOfDerivative;
}

- (id <MathExpressionProtocol>)secondDerivativeWithRespectTo:(NSString *)variable {
    return [[self derivativeWithRespectTo:variable] derivativeWithRespectTo:variable];
}

- (MaxMinType)typeOfPoint:(double)x forVariable:(NSString *)variable {
    id <MathExpressionProtocol> secondDerivative = [self secondDerivativeWithRespectTo:variable];
    Function secondDerivativeFunction = [secondDerivative functionWithVariable:variable];
    double value = secondDerivativeFunction(x);
    BOOL(^small)(double) = ^(double theValue) {
        double positive = theValue;
        if (theValue<0) positive*=-1;
        BOOL isSmall = positive<.01;
        return isSmall;
    };
    if (small(value)) {
        return TypeInflection;
    }
    if (value>0) {
        return TypeMinumum;
    } else {
        return TypeMaximum;
    }
}

- (id <MathExpressionProtocol>)antiderivativeWithRespectTo:(NSString *)variable {
    id <MathExpressionProtocol> antiderivative;
#warning ANTIDIFFERENTIATE
    if ([self isConstant]) {
        antiderivative=[Expression expressionType:OperationMultiply operand:[self copy] additionalOperands:@[[Expression variable:variable]]];
    } else if (self.operation==OperationVariable) {
        if ([self.variable equals:variable]) {
            antiderivative=[Expression expressionType:OperationMultiply operand:[NSDecimalNumber decimalNumberWithMantissa:5 exponent:-1 isNegative:NO] additionalOperands:@[[self square]]];//f'(x^2/2)=x; ∫(x)dx = x^2/2
        }
    } else if (self.operation==OperationAdd||self.operation==OperationSubtract) {
        antiderivative = [self replacedAllOperandsWith:^id(id<MathExpressionProtocol> operand) {
            id <MathExpressionProtocol> replaced = [operand antiderivativeWithRespectTo:variable];
            return replaced;
        }];
    } else if (self.operation==OperationPower) {
        if ([self.operand isKindOfClass:[Expression class]]&&([(Expression *)self.operand operation]==OperationVariable)) {//operand is variable
            Expression *base = self.operand;
            if (self.additionalOperands.count==1) {//only one exponent
                id <MathExpressionProtocol> exponent = [self.additionalOperands lastObject];
                if ([exponent isConstant]) {//exponent is constant
                    id <MathExpressionProtocol> oneMoreThanExponent = [Expression expressionType:OperationAdd operand:exponent additionalOperands:@[[NSDecimalNumber one]]];
                    if ([exponent respondsToSelector:@selector(decimalNumberByAdding:)]) {
                        oneMoreThanExponent = [(NSDecimalNumber *)exponent decimalNumberByAdding:[NSDecimalNumber one]];
                    }
                    antiderivative = [Expression expressionType:OperationMultiply operand:[Expression expressionType:OperationPower operand:base additionalOperands:@[oneMoreThanExponent]] additionalOperands:@[[oneMoreThanExponent reciprocal]]];
                }
            }
        }
    } else if (self.operation==OperationMultiply) {
        NSArray *constants = [self filterOperands:^(id <MathExpressionProtocol> object){
            return [object isConstant];
        }];
        NSArray *notConstants = [self filterOperands:^(id <MathExpressionProtocol> object){
            return (BOOL)![object isConstant];
        }];
        if ([constants count]) {//no constants, uh oh
            if (notConstants.count>1) {//more than one not constant (uh oh)
                //id <MathExpressionProtocol> notConstantDerivative = [[Expression expressionType:OperationMultiply operand:[notConstants objectAtIndex:0] additionalOperands:[notConstants subarrayWithRange:NSMakeRange(1, notConstants.count-1)]] derivativeWithRespectTo:variable partial:partial];
                //derivative = [Expression expressionType:OperationMultiply operand:[constants objectAtIndex:0] additionalOperands:[[constants subarrayWithRange:NSMakeRange(1, constants.count-1)] arrayByAddingObject:notConstantDerivative]];
            } else {//good, simple, just factor out constants
                id <MathExpressionProtocol> notConstantDerivative = [[notConstants lastObject] antiderivativeWithRespectTo:variable];
                if (notConstantDerivative) {
                    antiderivative = [Expression expressionType:OperationMultiply operand:[constants objectAtIndex:0] additionalOperands:[[constants subarrayWithRange:NSMakeRange(1, constants.count-1)] arrayByAddingObject:notConstantDerivative]];
                }
                
            }
        }/* else {
            if (self.additionalOperands.count>1) {//need to operate on only 2 at a time
                //expressionsToCompile = self.operands.count-1;
                derivative = [[self dividedIntoOperationsOfTwoOperands] derivativeWithRespectTo:variable partial:partial];
            } else {//only two operands
                //derivative of fg is f'g+fg'
                id <MathExpressionProtocol> secondOperand = [self.additionalOperands lastObject];
                id <MathExpressionProtocol> firstValue = [Expression expressionType:OperationMultiply operand:[self.operand derivativeWithRespectTo:variable partial:partial] additionalOperands:@[secondOperand]];
                id <MathExpressionProtocol> secondValue = [Expression expressionType:OperationMultiply operand:self.operand additionalOperands:@[[secondOperand derivativeWithRespectTo:variable partial:partial]]];
                derivative = [Expression expressionType:OperationAdd operand:firstValue additionalOperands:@[secondValue]];
            }
        }*/
    } else if (self.operation==OperationNegative) {
        antiderivative = [Expression expressionType:OperationMultiply operand:[NSDecimalNumber number:-1] additionalOperands:@[[self.operand antiderivativeWithRespectTo:variable]]];
    }
    id <MathExpressionProtocol> simplified = [antiderivative simplified];
    NSLog(@"Antiderivative for %@ is %@", self, simplified);
    return simplified;
}

- (NSSet *)variables {//strings
    NSMutableSet *mutableVariables = [NSMutableSet set];
    if (self.variable) {
        [mutableVariables addObject:self.variable];
    }
    for (id <MathExpressionProtocol> operand in [self allOperands]) {
        if ([operand isKindOfClass:[self class]]) {//expression
            Expression *operandExpression = operand;
            NSSet *operandsVariables = [operandExpression variables];
            [mutableVariables unionSet:operandsVariables];
        }
    }
    return [mutableVariables copy];
}

- (NSString *)independentVariable {
    NSString *independent;
    for (NSString *variable in @[@"t", @"n", @"r", THETA, @"y", @"x"]) {
        if ([[self variables] containsObject:variable]) {
            independent=variable;
        }
    }
    if (!independent) {
        independent=[[self variables] anyObject];
    }
    if (!independent) {
        independent=@"x";
    }
    return independent;
}

- (NSString *)dependentVariable {
    NSString *dependent;
    NSMutableSet *allowedVariables = [[self variables] mutableCopy];
    if ([self independentVariable]) {
        [allowedVariables removeObject:[self independentVariable]];//can't be the same
    }
    for (NSString *variable in @[@"t", @"n", @"r", THETA, @"x", @"y"]) {
        if ([allowedVariables containsObject:variable]) {
            dependent=variable;
        }
    }
    if (!dependent) {
        dependent=[allowedVariables anyObject];
    }
    if (!dependent) {
        dependent=@"y";
    }
    return dependent;
}

- (id <MathExpressionProtocol>)partialDerivativeWithRespectTo:(NSString *)variable {
    id <MathExpressionProtocol> alreadyCalculated = [self.partialDerivatives objectForKey:variable];
    if (!alreadyCalculated) {
        id <MathExpressionProtocol> justCalculated = [self derivativeWithRespectTo:variable partial:YES];
        if ([self shouldStoreData]) {
            [self.partialDerivatives setObject:justCalculated forKey:variable];
        }
        
        alreadyCalculated=justCalculated;
    }
    return alreadyCalculated;
}

+ (Expression *)derivativeOf:(id <MathExpressionProtocol>)expression withVariable:(NSString *)variable {
    Expression *derivative = [self expressionType:OperationDerivative operand:expression additionalOperands:nil];
    derivative.variable=variable;
    return derivative;
}

- (RootImplicit)rootWithInput:(NSString *)inputVariable andGuess:(NSString *)guessVariable {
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
        Function2Inputs myFunction = [self functionWithVariables:guessVariable :inputVariable];//guess first, then input
        Function2Inputs mySlope = [self slopeWithIndependentVariable:guessVariable andOtherVariable:inputVariable];//actually derivative
        //Function mySlope = [self slopeWithRespectTo:guessVariable];
        RootImplicit root = ^ (double x, double guess, int precision) {//newton's method
            //x(n+1) = xn - f(xn)/f'(xn)
            for (int n=0; n<precision; n++) {
                double slope = mySlope(guess, x);
                double function = myFunction(guess, x);
                if (tooBigOrTooSmall(slope)) {
                    if (!(slope||function)) {//if slope and function are zero, root at inflectionpoint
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
            double checkAnswer = myFunction(guess,x);//should be 0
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
    return self.operation==OperationSine||self.operation==OperationCosine||self.operation==OperationTangent||self.operation==OperationCosecant||self.operation==OperationSecant||self.operation==OperationCotangent||self.operation==OperationCis;
}

- (id <MathExpressionProtocol>)multiplyBy:(id <MathExpressionProtocol>)other {
    if (self.isConstant) {
        return [Expression expressionType:OperationMultiply operand:self additionalOperands:@[other]];
    } else {
        if ([[self reciprocal] isEqualTo:other]) {
            return [NSDecimalNumber one];
        } else {
            return [Expression expressionForValue:[[self numberValue] multiplyBy:[other numberValue]]];
        }
    }
}

- (NumberValue *)numberValue {
    if (![self isConstant]) {//has variable, return equation
        return [NumberValue error:ERROR_INCONSTANT];
    }
    NumberValue *numberValue=[self.operand numberValue];
    if (self.operation==OperationAdd) {
        for (id <MathExpressionProtocol> toAdd in self.additionalOperands) {
            numberValue=[numberValue add:[toAdd numberValue]];
        }
    } else if (self.operation==OperationMultiply) {
        for (id <MathExpressionProtocol> toMultiply in self.additionalOperands) {
            numberValue=[numberValue multiplyBy:[toMultiply numberValue]];
        }
    } else if (self.operation==OperationSubtract) {
        for (id <MathExpressionProtocol> toSubtract in self.additionalOperands) {
            numberValue=[numberValue subtract:[toSubtract numberValue]];
        }
    } else if (self.operation==OperationDivide) {
        for (id <MathExpressionProtocol> toDivide in self.additionalOperands) {
            numberValue=[numberValue divideBy:[toDivide numberValue]];
        }
    } else if (self.operation==OperationPower) {
        for (id <MathExpressionProtocol> toPower in self.additionalOperands) {
            numberValue=[numberValue toPower:[toPower numberValue]];
        }
    } else if (self.operation==OperationPermutation) {
        numberValue=[numberValue permutation:[[self.additionalOperands lastObject] numberValue]];
    } else if (self.operation==OperationCombination) {
        numberValue=[numberValue combination:[[self.additionalOperands lastObject] numberValue]];
    } else if (self.operation==OperationVariable) {
        NSLog(@"Variables not supported");
        abort();
    } else if (self.operation==OperationFactorial) {
        numberValue=[numberValue factorial];
    } else {//unary operation
        id <MathExpressionProtocol> operand=self.operand;
        numberValue=[operand numberValue];
        if ([self operandIsAngle]) {
            NumberAngle *operandAngle = [[NumberAngle alloc] initWithNumberValue:numberValue];
            numberValue=(NumberValue *)operandAngle;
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
        } else if (self.operation==OperationCis) {
            numberValue=[(NumberAngle *)numberValue cis];
        } else if (self.operation==OperationLog) {
            numberValue=[numberValue logBase10];
        } else if (self.operation==OperationLn) {
            numberValue=[numberValue logNatural];
        } else if (self.operation==OperationInt) {
            numberValue=[numberValue integer];
        } else if (self.operation==OperationAbs) {
            numberValue=[numberValue absoluteValue];
        } else if (self.operation==OperationNegative) {
            numberValue = [[NumberValue value:-1] multiplyBy:numberValue];
        } else if (self.operation==OperationReciprocal) {
            numberValue = [[NumberValue value:1] divideBy:numberValue];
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
            expression.operation=OperationAdd;
            expression.operand = number.real;
            expression.additionalOperands = @[number.imaginary];
            return expression;
        } else {
            return number.imaginary;
        }
    } else {
        return number.real;
    }
}

+ (Expression *)expressionType:(Operation)operation operand:(id<MathExpressionProtocol>)operand additionalOperands:(NSArray *)additionalOperands {
    Expression *expression = [[Expression alloc] init];
    expression.operation=operation;
    expression.operand=operand;
    expression.additionalOperands=additionalOperands;
    return expression;
}

- (id <MathExpressionProtocol>)flattenMultiplicationAndAddition {
    Expression *simplified = [self copy];
    //flatten multiplication and addition (3*5)*2 -> 3*5*2
    if (simplified.operation==OperationMultiply||simplified.operation==OperationAdd) {
        if ([simplified.operand isKindOfClass:simplified.class]) {
            Expression *myOperand=simplified.operand;
            if (myOperand.operation==simplified.operation) {
                simplified.operand=myOperand.operand;
                simplified.additionalOperands=[myOperand.additionalOperands arrayByAddingObjectsFromArray:simplified.additionalOperands];
            }
        }
        NSMutableArray *distribute =[NSMutableArray array];
        NSMutableArray *remove = [NSMutableArray array];
        for (Expression *operand in simplified.additionalOperands) {//all operands
            if ([operand isKindOfClass:simplified.class]) {//operand is an expression
                if (operand.operation==simplified.operation) {
                    [remove addObject:operand];
                    [distribute addObject:operand.operand];
                    [distribute addObjectsFromArray:operand.additionalOperands];
                }
            }
        }
        NSMutableArray *mutableAdditional = [NSMutableArray arrayWithArray:simplified.additionalOperands];
        [mutableAdditional removeObjectsInArray:remove];
        [mutableAdditional addObjectsFromArray:distribute];
        simplified.additionalOperands=[mutableAdditional copy];
    }
    return simplified;
}

- (id <MathExpressionProtocol>)simplifyOperands {
    Expression *simplified = [self copy];
    
    //simplify operands
    NSMutableArray *simplifiedAdditionalOperands=[NSMutableArray arrayWithCapacity:simplified.additionalOperands.count];
    for (id <MathExpressionProtocol> operand in simplified.additionalOperands) {
        id <MathExpressionProtocol> simplifiedOperand = [operand simplified];
        [simplifiedAdditionalOperands addObject:simplifiedOperand];
    }
    simplified.additionalOperands=[simplifiedAdditionalOperands copy];
    simplified.operand = [simplified.operand simplified];
    
    return simplified;
}

- (id <MathExpressionProtocol>)combineOperands {
    Expression *simplified = [self copy];
    
    //combine operands
    BOOL simplifiedFirst = YES;
    if (simplified.additionalOperands.count && (simplified.operation!=OperationPower)) {//power too complicated
        NSMutableArray *mutatingOperands = [NSMutableArray array];
        Expression *replacement = [Expression expressionType:simplified.operation operand:[NSDecimalNumber zero] additionalOperands:mutatingOperands];
        //BOOL operandSet = NO;
        NSMutableArray *notNiceOperands = [NSMutableArray array];
        if ([(Expression *)simplified.operand niceNumber]) {
            replacement.operand = simplified.operand;
            simplifiedFirst=YES;
        } else {
            simplifiedFirst=NO;
            if (simplified.operation==OperationDivide||simplified.operation==OperationMultiply) {
                replacement.operand = [NSDecimalNumber one];
                //operandSet=YES;
            } else if (simplified.operation==OperationPower) {
                replacement.operand=[simplified.additionalOperands objectAtIndex:0];
                simplified.additionalOperands=[simplified.additionalOperands subarrayWithRange:NSMakeRange(1, simplified.additionalOperands.count-1)];
            }
            [notNiceOperands addObject:simplified.operand];
            [replacement hasChanged];
        }
        for (id <MathExpressionProtocol> operand in simplified.additionalOperands) {
            [mutatingOperands addObject:operand];
            if (![replacement niceNumber]) {
                [mutatingOperands removeLastObject];
                [notNiceOperands addObject:operand];
                [replacement hasChanged];
            }
        }
        if (replacement.additionalOperands.count) {
            NumberValue *replacementValue = [replacement numberValue];
            id <MathExpressionProtocol> niceValue = [Expression expressionForValue:replacementValue];
            if (simplifiedFirst) {
                simplified=[Expression expressionType:simplified.operation operand:niceValue additionalOperands:notNiceOperands];
            } else {
                simplified=[Expression expressionType:simplified.operation operand:[notNiceOperands objectAtIndex:0] additionalOperands:[[notNiceOperands subarrayWithRange:NSMakeRange(1, notNiceOperands.count-1)] arrayByAddingObject:niceValue]];
            }
        }
        if (!simplified.additionalOperands.count) {
            return [simplified operand];
        }
    }
    
    if (simplified.operation==OperationAdd) {
        [simplified arrangeOperandsByDegree];
        NSMutableArray *newOperands = [NSMutableArray arrayWithCapacity:simplified.additionalOperands.count];
        id <MathExpressionProtocol> operand = simplified.operand;
        BOOL simplifiedLastOperand=NO;
        for (int operandIndex=0; operandIndex<simplified.additionalOperands.count; operandIndex++) {
            id <MathExpressionProtocol> nextOperand = [simplified.additionalOperands objectAtIndex:operandIndex];
            
            if ([operand isLikeTermsWith:nextOperand]) {
                id <MathExpressionProtocol> added = [operand add:nextOperand];
                [newOperands addObject:added];
                NSLog(@"Combine %@ and %@ to make %@", [operand display], [nextOperand display], [added display]);
                operandIndex++;
            } else {
                if (![operand isEqualTo:[NSDecimalNumber zero]]) {
                    [newOperands addObject:operand];
                }
            }
            
            simplifiedLastOperand = operandIndex>=simplified.additionalOperands.count;
            if (!simplifiedLastOperand) operand = [simplified.additionalOperands objectAtIndex:operandIndex];
            
        }
        if (!simplifiedLastOperand) {
            if (![operand isEqualTo:[NSDecimalNumber zero]]) {
                [newOperands addObject:operand];
            }
        }
        if (newOperands.count<=1) {
            return [newOperands lastObject];
        }
        simplified.operand=[newOperands objectAtIndex:0];
        simplified.additionalOperands=[newOperands subarrayWithRange:NSMakeRange(1, newOperands.count-1)];
    }
    
    return simplified;
}

- (id <MathExpressionProtocol>)add:(id<MathExpressionProtocol>)other {
    if ([self isLikeTermsWith:other]) {
        id <MathExpressionProtocol> coefficient = [self monomialCoefficient];
        id <MathExpressionProtocol> otherCoefficient = [other monomialCoefficient];
        NSSet *variables = [self variables];
        NSMutableDictionary *variableDegrees = [NSMutableDictionary dictionaryWithCapacity:variables.count];
        for (NSString *variable in variables) {
            NSDecimalNumber *degree = [self monomialDegreeOfVariable:variable];
            [variableDegrees setObject:degree forKey:variable];
        }
        id <MathExpressionProtocol> addedCoefficients = [[Expression expressionType:OperationAdd operand:coefficient additionalOperands:@[otherCoefficient]] simplified];
        return [Expression monomialWithCoefficient:addedCoefficients andVariableDegrees:[variableDegrees copy]];
    } else {
        return nil;
    }
}

@synthesize simplified=_simplified;

- (void)simplifiedChanged {
    _simplified=nil;
}

- (BOOL)shouldStoreData {
    return [self.additionalOperands isMemberOfClass:[NSArray class]];
}

- (id <MathExpressionProtocol>)simplified {
    Expression * simplified = _simplified;
    if (!simplified) {
        if (self.variable) {
            return self;
        }
        simplified = [self copy];
        
        //check to see if overall value is an integer
        if ([simplified niceNumber]) {
            return [Expression expressionForValue:[simplified numberValue]];
        }
        
        @autoreleasepool {
            simplified = [simplified simplifyOperands];
        }
        
        simplified = [simplified monomialSimplify];
        
        simplified=[simplified flattenMultiplicationAndAddition];
        
        simplified = [simplified combineOperands];
        
        if (![simplified isKindOfClass:self.class]) {
            return simplified;
        }
        
        if (simplified.operation==OperationMultiply) {
            if ([[NSSet setWithArray:[simplified allOperands]] containsExpression:[NSDecimalNumber zero]]) {
                return [NSDecimalNumber zero];
            }
        }
        //check factors
        /*if ([simplified.factors containsExpression:[NSDecimalNumber zero]]) {//actually a huge drain on resources, finding factors is
         return [NSDecimalNumber zero];
         }*/
        
        //find factors which cancel and remove them
        if (simplified.operation==OperationMultiply) {//factors multiply to 1
#warning NOTE_NOTHING_CAN_CANCEL_ITSELF
            NSSet *factors = [simplified.factors copy];//find factors which cancel
            for (id <MathExpressionProtocol> factor in factors) {
                for (id <MathExpressionProtocol> checkFactor in factors) {
                    if (![factor isEqualTo:[NSDecimalNumber one]]&&![factor isEqualTo:[NSDecimalNumber decimalNumberWithMantissa:1 exponent:0 isNegative:YES]]) {
                        NumberValue *multiplied = [[factor multiplyBy:checkFactor] numberValue];
                        if (multiplied.value==1&&multiplied.imaginaryPart==0) {
                            if ([simplified.factors containsExpression:factor]&&[simplified.factors containsExpression:checkFactor]) {//check to see if already has been factored out
                                NSLog(@"Factor:%@ and Factor:%@ cancel, changing %@", factor, checkFactor, simplified);
                                id <MathExpressionProtocol> simplifiedWithOneFactored = [simplified factorOut:factor];
                                if ([simplifiedWithOneFactored.factors containsExpression:checkFactor]) {
                                    simplified=[simplifiedWithOneFactored factorOut:checkFactor];
                                }
                                NSLog(@"Into %@", simplified);
                                if (![simplified isKindOfClass:[self class]]) {
                                    return simplified;
                                }
                                if (simplified.operation!=self.operation) {
                                    return [simplified simplified];
                                }
                            }
                        }
                    }
                }
            }
            for (int index=0; index<simplified.additionalOperands.count; index++) {
                id <MathExpressionProtocol> additionalOperandMayBe1 = [simplified.additionalOperands objectAtIndex:index];
                if ([additionalOperandMayBe1 isEqualTo:[NSDecimalNumber one]]) {
                    NSMutableArray *mutating = [NSMutableArray arrayWithArray:simplified.additionalOperands];
                    [mutating removeObject:additionalOperandMayBe1];
                    simplified.additionalOperands=[mutating copy];
                }
            }
            if (!simplified.additionalOperands.count) {
                return simplified.operand;
            }
            if ([simplified.operand isEqualTo:[NSDecimalNumber one]]) {
                simplified.operand=[simplified.additionalOperands objectAtIndex:0];
                simplified.additionalOperands=[simplified.additionalOperands subarrayWithRange:NSMakeRange(1, simplified.additionalOperands.count-1)];
            }
            if (!simplified.additionalOperands.count) {
                return simplified.operand;
            }
        } else if (simplified.operation==OperationSquareRoot) {
            id <MathExpressionProtocol> operand = simplified.operand;
            NSMutableArray *takenOut = [NSMutableArray array];
            for (id <MathExpressionProtocol> operandFactor in operand.factors) {
                if ([operandFactor isKindOfClass:[NSDecimalNumber class]]) {
                    NSDecimalNumber *numberFactor = (NSDecimalNumber *)operandFactor;
                    if ([numberFactor doubleValue]<0) {
                        NSNumber *i = [NSDecimalNumber imaginaryNumber:1];
                        Expression *positiveSquareRoot = [Expression expressionType:OperationSquareRoot operand:[operand factorOut:[NSDecimalNumber decimalNumberWithString:@"-1"]] additionalOperands:nil];
                        simplified=[[Expression expressionType:OperationMultiply operand:positiveSquareRoot additionalOperands:@[i]] simplified];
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
                simplified=[[Expression expressionType:OperationMultiply operand:simplified additionalOperands:takenOut] simplified];
            }
        } else if (simplified.operation==OperationLog) {
            id <MathExpressionProtocol> operand = simplified.operand;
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
            if ([simplified.operand isEqualTo:[NSDecimalNumber one]]) {
                return (id <MathExpressionProtocol>)[NSDecimalNumber one];
            }
            NSMutableArray *newOperands = [simplified.additionalOperands mutableCopy];
            for (id <MathExpressionProtocol> operand in simplified.additionalOperands) {
                if ([operand isEqualTo:[NSDecimalNumber one]]) {
                    [newOperands removeObject:operand];
                }
            }
            if (newOperands.count) {
                simplified = [Expression expressionType:OperationPower operand:simplified.operand additionalOperands:[newOperands copy]];
            } else {
                return simplified.operand;
            }
        } else if (simplified.operation==OperationAdd) {//remove zeros in addition
            for (int index=0; index<simplified.additionalOperands.count; index++) {
                id <MathExpressionProtocol> operand = [simplified.additionalOperands objectAtIndex:index];
                if ((BOOL)(([operand numberValue].value==0)&&([operand numberValue].imaginaryPart==0))) {
                    NSMutableArray *mutableOperands = [simplified.additionalOperands mutableCopy];
                    [mutableOperands removeObject:operand];
                    simplified.additionalOperands = [mutableOperands copy];
                    if (!mutableOperands.count) {
                        return simplified.operand;
                    }
                }
            }
            if (!simplified.additionalOperands.count) {
                return simplified.operand;
            }
            if (([simplified.operand numberValue].value==0)&&([simplified.operand numberValue].imaginaryPart==0)) {
                id <MathExpressionProtocol> firstOperand = [simplified.additionalOperands objectAtIndex:0];
                simplified.operand = firstOperand;
                simplified.additionalOperands = [simplified.additionalOperands subarrayWithRange:NSMakeRange(1, simplified.additionalOperands.count-1)];
            }
        }
        if ([self shouldStoreData]) {
            _simplified=simplified;
        }
    
    }
    
    
    return simplified;
}

- (id <MathExpressionProtocol>)negative {
    Expression *negative = [[Expression alloc] init];
    negative.operand = [self copy];
    negative.operation=OperationNegative;
    return negative;
}

- (id <MathExpressionProtocol>)square {
    return [Expression expressionType:OperationPower operand:self additionalOperands:@[[NSDecimalNumber decimalNumberWithMantissa:2 exponent:0 isNegative:NO]]];
}

- (Expression *)copy {
    Expression *new = [[Expression alloc] init];
    new.additionalOperands=[self.additionalOperands copy];
    if (self.operation!=OperationVariable)new.operand=[self.operand copy];
    new.operation=self.operation;
    new.variable=self.variable;
    return new;
}

- (BOOL)isSquare {
    return NO;
}

- (id <MathExpressionProtocol>)squareRoot {
    return nil;
}

@synthesize additionalOperands=_additionalOperands;
@synthesize operand=_operand;
@synthesize operation=_operation;
@synthesize variable=_variable;

- (id <MathExpressionProtocol>)reciprocal {
    if (self.operation==OperationDivide&&[self.operand isEqualTo:[NSDecimalNumber one]]&&self.additionalOperands.count==1) {
        return [self.additionalOperands objectAtIndex:0];
    }
    if (self.operation==OperationReciprocal) {
        return self.operand;
    }
    return [Expression expressionType:OperationReciprocal operand:self additionalOperands:nil];
}

- (BOOL)isConstant {
    BOOL isConstantSoFar = self.operation!=OperationVariable;
    for (id <MathExpressionProtocol> operand in self.additionalOperands) {
        isConstantSoFar=isConstantSoFar&&[operand isConstant];
    }
    if (self.operand) {
        isConstantSoFar = isConstantSoFar&&[self.operand isConstant];
    }
    
    return isConstantSoFar;
}

- (id <MathExpressionProtocol>)dividedIntoOperationsOfTwoOperands {
    id <MathExpressionProtocol> firstTwoOperands = [Expression expressionType:self.operation operand:self.operand additionalOperands:@[[self.additionalOperands objectAtIndex:0]]];
    id <MathExpressionProtocol> compiledOperations = firstTwoOperands;
    for (int indexOfOperand = 1; indexOfOperand<self.additionalOperands.count; indexOfOperand++) {
        compiledOperations=[Expression expressionType:OperationMultiply operand:compiledOperations additionalOperands:@[[self.additionalOperands objectAtIndex:indexOfOperand]]];
    }
    return compiledOperations;
}

- (id <MathExpressionProtocol>)derivativeWithRespectTo:(NSString *)variable partial:(BOOL)partial {
    id <MathExpressionProtocol> derivative;
    
    id <MathExpressionProtocol> operand = self.operand;
    id <MathExpressionProtocol> operandDerivative = [operand derivativeWithRespectTo:variable partial:partial];
    if (self.operation==OperationVariable) {
        if ([self.variable equals:variable]) {
            return [NSDecimalNumber one];
        } else if (partial) {
            return [NSDecimalNumber zero];
        } else {
            Expression *derivativePlaceholder = [[Expression alloc] init];
            derivativePlaceholder.operation=OperationDerivative;
            derivativePlaceholder.variable=variable;
            derivativePlaceholder.operand=[self copy];
            return derivativePlaceholder;
        }
        
    } else if ([self isConstant]||([self isConstantWithRespectTo:variable, nil]&&partial)) {//if partial, only independent variable matters. If not partial, every variable matters. d/dx (lny) is not 0
        derivative = [NSDecimalNumber zero];
    } else if (self.operation==OperationMultiply) {
        NSArray *constants = [self filterOperands:^(id <MathExpressionProtocol> object){
            return [object isConstantWithRespectTo:variable, nil];
        }];
        NSArray *notConstants = [self filterOperands:^(id <MathExpressionProtocol> object){
            return (BOOL)![object isConstantWithRespectTo:variable, nil];
        }];
        if ([constants count]) {
            if (notConstants.count>1) {
                id <MathExpressionProtocol> notConstantDerivative = [[Expression expressionType:OperationMultiply operand:[notConstants objectAtIndex:0] additionalOperands:[notConstants subarrayWithRange:NSMakeRange(1, notConstants.count-1)]] derivativeWithRespectTo:variable partial:partial];
                derivative = [Expression expressionType:OperationMultiply operand:[constants objectAtIndex:0] additionalOperands:[[constants subarrayWithRange:NSMakeRange(1, constants.count-1)] arrayByAddingObject:notConstantDerivative]];
            } else {
                id <MathExpressionProtocol> notConstantDerivative = [[notConstants lastObject] derivativeWithRespectTo:variable partial:partial];
                derivative = [Expression expressionType:OperationMultiply operand:[constants objectAtIndex:0] additionalOperands:[[constants subarrayWithRange:NSMakeRange(1, constants.count-1)] arrayByAddingObject:notConstantDerivative]];
            }
        } else {
            if (self.additionalOperands.count>1) {//need to operate on only 2 at a time
                //expressionsToCompile = self.operands.count-1;
                derivative = [[self dividedIntoOperationsOfTwoOperands] derivativeWithRespectTo:variable partial:partial];
            } else {//only two operands
                //derivative of fg is f'g+fg'
                id <MathExpressionProtocol> secondOperand = [self.additionalOperands lastObject];
                id <MathExpressionProtocol> firstValue = [Expression expressionType:OperationMultiply operand:[self.operand derivativeWithRespectTo:variable partial:partial] additionalOperands:@[secondOperand]];
                id <MathExpressionProtocol> secondValue = [Expression expressionType:OperationMultiply operand:self.operand additionalOperands:@[[secondOperand derivativeWithRespectTo:variable partial:partial]]];
                derivative = [Expression expressionType:OperationAdd operand:firstValue additionalOperands:@[secondValue]];
            }
        }
    } else if (self.operation==OperationAdd||self.operation==OperationSubtract) {
        Expression *copy = [self replacedAllOperandsWith:^id(id <MathExpressionProtocol> object) {
            return [object derivativeWithRespectTo:variable partial:partial];
        }];
        derivative = copy;
    } else if (self.operation==OperationPower) {
        if (self.additionalOperands.count>1) {
            derivative = [[self dividedIntoOperationsOfTwoOperands] derivativeWithRespectTo:variable partial:partial];
        } else if ([[self.additionalOperands objectAtIndex:0] isConstant]) {//exponent constant
            NSObject  <MathExpressionProtocol> * base = self.operand;
            NumberValue *exponent = [[self.additionalOperands objectAtIndex:0] numberValue];
            id <MathExpressionProtocol> powerDecreased = [Expression expressionForValue:[exponent subtract:[NumberValue number:[NSDecimalNumber one]]]];
            id <MathExpressionProtocol> toTheDecreasedPower = [Expression expressionType:OperationPower operand:base additionalOperands:@[powerDecreased]];
            if ([powerDecreased isEqualTo:[NSDecimalNumber one]]) {
                toTheDecreasedPower=base;
            }
            id <MathExpressionProtocol> exponentExpression = [Expression expressionForValue:exponent];
            id <MathExpressionProtocol> baseDerivative = [base derivativeWithRespectTo:variable partial:partial];
            NSArray *operands = [NSArray arrayWithObjects:toTheDecreasedPower, baseDerivative, nil];
            if ([baseDerivative isEqualTo:[NSDecimalNumber one]]) {
                operands = @[toTheDecreasedPower];
            }
            derivative = [Expression expressionType:OperationMultiply operand:exponentExpression additionalOperands:operands];
        } else {//exponent not constant
            id  <MathExpressionProtocol> base = self.operand;
            id <MathExpressionProtocol> exponent = [self.additionalOperands objectAtIndex:0];
            if ([base isEqualTo:[NSDecimalNumber e]]&&[exponent isEqualTo:[Expression variable:variable]]) {//e^x!
                return [self copy];
            } else {
                derivative = [Expression expressionType:OperationMultiply operand:[self copy] additionalOperands:[NSArray arrayWithObjects:[Expression expressionType:OperationLn operand:base additionalOperands:nil], [exponent derivativeWithRespectTo:variable partial:partial], nil]];
            }
        }
    } else if (self.operation==OperationDivide) {
        
        
        NSArray *constants = [self.additionalOperands filter:^(id <MathExpressionProtocol> object){
            return [object isConstantWithRespectTo:variable, nil];
        }];
        if (NO/*[constants count]*/) {
            NSArray *notConstants = [self.additionalOperands filter:^(id <MathExpressionProtocol> object){
                return (BOOL)![object isConstantWithRespectTo:variable, nil];
            }];
            if (notConstants.count>1) {
                id <MathExpressionProtocol> notConstantDerivative = [[Expression expressionType:OperationDivide operand:[notConstants objectAtIndex:0] additionalOperands:[notConstants subarrayWithRange:NSMakeRange(1, notConstants.count-1)]] derivativeWithRespectTo:variable partial:partial];
                derivative = [Expression expressionType:OperationDivide operand:[constants objectAtIndex:0] additionalOperands:[[constants subarrayWithRange:NSMakeRange(1, constants.count-1)] arrayByAddingObject:notConstantDerivative]];
            } else {//onl
                id <MathExpressionProtocol> notConstantDerivative = [[notConstants lastObject] derivativeWithRespectTo:variable partial:partial];
                derivative = [Expression expressionType:OperationMultiply operand:[constants objectAtIndex:0] additionalOperands:[[constants subarrayWithRange:NSMakeRange(1, constants.count-1)] arrayByAddingObject:notConstantDerivative]];
            }
        } else {
            if (self.additionalOperands.count>1) {
                derivative=[[self dividedIntoOperationsOfTwoOperands] derivativeWithRespectTo:variable partial:partial];
            } else {
                NSObject <MathExpressionProtocol> * secondOperand = [self.additionalOperands lastObject];
                id <MathExpressionProtocol> firstValue = [Expression expressionType:OperationMultiply operand:[self.operand derivativeWithRespectTo:variable partial:partial] additionalOperands:@[secondOperand]];
                id <MathExpressionProtocol> secondValue = [Expression expressionType:OperationMultiply operand:self.operand additionalOperands:@[[secondOperand derivativeWithRespectTo:variable partial:partial]]];
                id numerator = [Expression expressionType:OperationAdd operand:firstValue additionalOperands:@[[secondValue negative]]];
                id denominator = [Expression expressionType:OperationMultiply operand:secondOperand additionalOperands:@[secondOperand]];//square
                derivative = [Expression expressionType:OperationMultiply operand:numerator additionalOperands:@[[denominator reciprocal]]];
            }
        }
        
        
    } else if (self.operation == OperationSquareRoot) {
        derivative = [[Expression expressionType:OperationPower operand:self.operand additionalOperands:@[[NSDecimalNumber decimalNumberWithString:@".5"]]] derivativeWithRespectTo:variable partial:partial];
    } else if (self.operation==OperationLog) {//log g -> g'/(ln10*g)
        NSDecimalNumber *naturalLogOfTen = [[NSDecimalNumber decimalNumberWithString:@"10"] naturalLog];
        Expression *denominator = [Expression expressionType:OperationMultiply operand:naturalLogOfTen additionalOperands:@[operand]];
        Expression *numerator = operandDerivative;
        derivative = [Expression expressionType:OperationMultiply operand:numerator additionalOperands:@[[denominator reciprocal]]];
    } else if (self.operation==OperationLn) {
        derivative = [Expression expressionType:OperationMultiply operand:operandDerivative additionalOperands:@[[operand reciprocal]]];
    }
    //trig
    else if (self.operation==OperationSine) {
        derivative = [Expression expressionType:OperationMultiply operand:operandDerivative additionalOperands:@[[Expression expressionType:OperationCosine operand:operand additionalOperands:nil]]];
    } else if (self.operation==OperationCosine) {
        derivative = [Expression expressionType:OperationMultiply operand:operandDerivative additionalOperands:[NSArray arrayWithObjects:[Expression expressionType:OperationSine operand:operand additionalOperands:nil], [NSDecimalNumber decimalNumberWithString:@"-1"], nil]];
    } else if (self.operation==OperationTangent) {
        Expression *secantSquared = [Expression expressionType:OperationPower operand:[Expression expressionType:OperationSecant operand:operand additionalOperands:nil] additionalOperands:@[[NSDecimalNumber decimalNumberWithMantissa:2 exponent:0 isNegative:NO]]];
        derivative = [Expression expressionType:OperationMultiply operand:operandDerivative additionalOperands:@[secantSquared]];
    } else if (self.operation==OperationCotangent) {
        derivative = [Expression expressionType:OperationMultiply operand:operandDerivative additionalOperands:[NSArray arrayWithObjects:[Expression expressionType:OperationSecant operand:operand additionalOperands:nil], [Expression expressionType:OperationTangent operand:operand additionalOperands:nil], nil]];
    } else if (self.operation==OperationCosecant) {
        derivative = [Expression expressionType:OperationMultiply operand:operandDerivative additionalOperands:[NSArray arrayWithObjects:[NSDecimalNumber decimalNumberWithMantissa:1 exponent:0 isNegative:YES], [Expression expressionType:OperationCosecant operand:operand additionalOperands:nil], [Expression expressionType:OperationCotangent operand:operand additionalOperands:nil], nil]];
    } else if (self.operation==OperationSecant) {
        derivative = [Expression expressionType:OperationMultiply operand:operandDerivative additionalOperands:[NSArray arrayWithObjects:[Expression expressionType:OperationSecant operand:operand additionalOperands:nil], [Expression expressionType:OperationTangent operand:operand additionalOperands:nil], nil]];
    } else if (self.operation==OperationArcSine) {//f'/sqrt(1-f^2)
        id <MathExpressionProtocol> operandSquared = [Expression expressionType:OperationPower operand:operand additionalOperands:@[[NSDecimalNumber decimalNumberWithMantissa:2 exponent:0 isNegative:NO]]];
        id <MathExpressionProtocol> inSqrt = [Expression expressionType:OperationAdd operand:[NSDecimalNumber one] additionalOperands:@[[operandSquared negative]]];
        id <MathExpressionProtocol> denominator = [Expression expressionType:OperationSquareRoot operand:inSqrt additionalOperands:nil];
        derivative = [Expression expressionType:OperationMultiply operand:operandDerivative additionalOperands:@[[denominator reciprocal]]];
    } else if (self.operation==OperationArcCosine) {//-f'/sqrt(1-f^2)
        id <MathExpressionProtocol> operandSquared = [Expression expressionType:OperationPower operand:operand additionalOperands:@[[NSDecimalNumber decimalNumberWithMantissa:2 exponent:0 isNegative:NO]]];
        id <MathExpressionProtocol> inSqrt = [Expression expressionType:OperationAdd operand:[NSDecimalNumber one] additionalOperands:@[[operandSquared negative]]];
        id <MathExpressionProtocol> denominator = [Expression expressionType:OperationSquareRoot operand:inSqrt additionalOperands:nil];
        id <MathExpressionProtocol> divided = [Expression expressionType:OperationMultiply operand:operandDerivative additionalOperands:@[[denominator reciprocal]]];
        derivative=[Expression expressionType:OperationMultiply operand:[NSDecimalNumber decimalNumberWithMantissa:1 exponent:0 isNegative:YES] additionalOperands:@[divided]];
    } else if (self.operation==OperationArcTangent) {//f'/(1+f^2)
        id <MathExpressionProtocol> operandSquared = [Expression expressionType:OperationPower operand:operand additionalOperands:@[[NSDecimalNumber decimalNumberWithMantissa:2 exponent:0 isNegative:NO]]];
        id <MathExpressionProtocol>onePlus = [Expression expressionType:OperationAdd operand:[NSDecimalNumber one] additionalOperands:@[operandSquared]];
        derivative=[Expression expressionType:OperationMultiply operand:operandDerivative additionalOperands:@[[onePlus reciprocal]]];
    } else if (self.operation==OperationArcCotangent) {//-f'/(1+f^2)
        id <MathExpressionProtocol> operandSquared = [Expression expressionType:OperationPower operand:operand additionalOperands:@[[NSDecimalNumber decimalNumberWithMantissa:2 exponent:0 isNegative:NO]]];
        id <MathExpressionProtocol>onePlus = [Expression expressionType:OperationAdd operand:[NSDecimalNumber one] additionalOperands:@[operandSquared]];
        id <MathExpressionProtocol> divided =[Expression expressionType:OperationMultiply operand:operandDerivative additionalOperands:@[[onePlus reciprocal]]];
        derivative=[Expression expressionType:OperationMultiply operand:[NSDecimalNumber decimalNumberWithMantissa:1 exponent:0 isNegative:YES] additionalOperands:@[divided]];
    } else if (self.operation==OperationArcSecant) {//f'/(|f|sqrt(f^2-1))
        id <MathExpressionProtocol> operandSquared = [Expression expressionType:OperationPower operand:operand additionalOperands:@[[NSDecimalNumber decimalNumberWithMantissa:2 exponent:0 isNegative:NO]]];
        id <MathExpressionProtocol> inSqrt = [Expression expressionType:OperationAdd operand:operandSquared additionalOperands:@[[NSDecimalNumber decimalNumberWithMantissa:1 exponent:0 isNegative:YES]]];
        id <MathExpressionProtocol> denominator = [Expression expressionType:OperationMultiply operand:[Expression expressionType:OperationAbs operand:operand additionalOperands:nil] additionalOperands:@[[Expression expressionType:OperationSquareRoot operand:inSqrt additionalOperands:nil]]];
        id <MathExpressionProtocol> divided = [Expression expressionType:OperationMultiply operand:operandDerivative additionalOperands:@[[denominator reciprocal]]];
        derivative=divided;
    } else if (self.operation==OperationArcCosecant) {//-f'/(|f|sqrt(f^2-1))
        id <MathExpressionProtocol> operandSquared = [Expression expressionType:OperationPower operand:operand additionalOperands:@[[NSDecimalNumber decimalNumberWithMantissa:2 exponent:0 isNegative:NO]]];
        id <MathExpressionProtocol> inSqrt = [Expression expressionType:OperationAdd operand:operandSquared additionalOperands:@[[NSDecimalNumber decimalNumberWithMantissa:1 exponent:0 isNegative:YES]]];
        id <MathExpressionProtocol> denominator = [Expression expressionType:OperationMultiply operand:[Expression expressionType:OperationAbs operand:operand additionalOperands:nil] additionalOperands:@[[Expression expressionType:OperationSquareRoot operand:inSqrt additionalOperands:nil]]];
        id <MathExpressionProtocol> divided = [Expression expressionType:OperationMultiply operand:operandDerivative additionalOperands:@[[denominator reciprocal]]];
        derivative=[Expression expressionType:OperationMultiply operand:[NSDecimalNumber decimalNumberWithMantissa:1 exponent:0 isNegative:YES] additionalOperands:@[divided]];
    }
    
    else if (self.operation==OperationReciprocal) {
        return [[Expression expressionType:OperationDivide operand:[NSDecimalNumber one] additionalOperands:@[self.operand]] derivativeWithRespectTo:variable partial:partial];
    } else if (self.operation==OperationNegative) {
        return [[Expression expressionType:OperationMultiply operand:[NSDecimalNumber decimalNumberWithString:@"-1"] additionalOperands:@[self.operand]] derivativeWithRespectTo:variable partial:partial];
    }
    
    else if (self.operation==OperationAbs) {//f = |g| = sqrt(g^2), f' = g'*(g/sqrt(g^2))
        Expression *sqrtSquared = [Expression expressionType:OperationSquareRoot operand:[Expression expressionType:OperationPower operand:self.operand additionalOperands:@[[NSDecimalNumber number:2]]] additionalOperands:nil];
        Expression *absDeriv = [Expression expressionType:OperationMultiply operand:operandDerivative additionalOperands:@[operand, [sqrtSquared reciprocal]]];
        derivative = absDeriv;
    } else {
        NSLog(@"Derivative not supported yet for this type %@", self);
        derivative=[Expression derivativeOf:[self copy] withVariable:variable];
    }
    id <MathExpressionProtocol> simplified = [derivative simplified];
    NSLog(@"Derivative %@", simplified);
    return simplified;
}

- (id <MathExpressionProtocol>)derivativeWithRespectTo:(NSString *)variable {
    id <MathExpressionProtocol> alreadyCalculated = [self.derivatives objectForKey:variable];
    if (!alreadyCalculated) {
        alreadyCalculated=[self derivativeWithRespectTo:variable partial:NO];
        if ([self shouldStoreData]) {
            [self.derivatives setObject:alreadyCalculated forKey:variable];
        }
        
    }
    return alreadyCalculated;;
}

- (BOOL)needParenthesisAroundSubOperation:(Operation)operation {
    Operation otherOperation = self.operation;
    if (otherOperation==OperationAdd) {
        return NO;
    } else if (otherOperation==OperationNegative) {
        return operation==OperationAdd||operation==OperationNegative;
    } else if (otherOperation==OperationMultiply) {
        return operation==OperationAdd||operation==OperationNegative;
    } else if (otherOperation==OperationReciprocal) {
        return operation==OperationAdd||operation==OperationNegative||operation==OperationMultiply||operation==OperationReciprocal;
    } else if (otherOperation==OperationPower) {
        return operation==OperationAdd||operation==OperationNegative||operation==OperationMultiply||operation==OperationReciprocal||operation==OperationPower;
    } else {
        NSLog(@"Unrecognized operation in check parenthesis");
        return NO;
    }
}

- (NSArray *)allOperands {
    if (self.operation==OperationVariable) {
        return nil;
    }
    return [@[self.operand] arrayByAddingObjectsFromArray:self.additionalOperands];
}

#define DEFINITE_INTEGRAL 10000

- (Function2Inputs)definiteIntegralWithRespectTo:(NSString *)variable {
    Function2Inputs definiteIntegral;
    id <MathExpressionProtocol> antiderivative = [self antiderivativeWithRespectTo:variable];
    if (antiderivative) {
        Function antidiff = [antiderivative functionWithVariable:variable];
        definiteIntegral = ^double (double start, double end) {
            return antidiff(end)-antidiff(start);
        };
    } else {
        Function myFunction = [self functionWithVariable:variable];
        definiteIntegral = ^double (double start, double end) {
            double increment = (end-start)/DEFINITE_INTEGRAL;
            double sum = 0;
            if (increment>0) {
                for (double n = start; n<end; n+=increment) {
                    double valueAtN = myFunction(n);
                    double area = valueAtN*increment;
                    sum+=area;
                }
            } else {
                for (double n = start; n>end; n+=increment) {
                    double valueAtN = myFunction(n);
                    double area = valueAtN*increment;
                    sum+=area;
                }
            }
            return sum;
        };
    }
    return definiteIntegral;
}

- (NSString *)superscriptOfString:(NSString *)digits {
    if ([[[[[[[[[[[digits deleteSubstring:@"0"] deleteSubstring:@"1"] deleteSubstring:@"2"] deleteSubstring:@"3"] deleteSubstring:@"4"] deleteSubstring:@"5"] deleteSubstring:@"6"] deleteSubstring:@"7"] deleteSubstring:@"8"] deleteSubstring:@"9"] equals:@""]) {
        return [[[[[[[[[[digits stringByReplacingOccurrencesOfString:@"0" withString:@"⁰"] stringByReplacingOccurrencesOfString:@"1" withString:@"¹"] stringByReplacingOccurrencesOfString:@"2" withString:@"²"] stringByReplacingOccurrencesOfString:@"3" withString:@"³"] stringByReplacingOccurrencesOfString:@"4" withString:@"⁴"] stringByReplacingOccurrencesOfString:@"5" withString:@"⁵"] stringByReplacingOccurrencesOfString:@"6" withString:@"⁶"] stringByReplacingOccurrencesOfString:@"7" withString:@"⁷"] stringByReplacingOccurrencesOfString:@"8" withString:@"⁸"] stringByReplacingOccurrencesOfString:@"9" withString:@"⁹"];
    } else {
        return nil;
    }
}

- (NSString *)operandsCombinedBy:(NSString *)combiner {
    if (self.operand) {
        BOOL first=YES;
        NSMutableString *string = [NSMutableString string];
        for (id <MathExpressionProtocol> operand in [self allOperands]) {
            NSString *operandDisplay = operand.display;
            
            void(^removeLastCombiner)(void) = ^(void) {
                [string deleteCharactersInRange:NSMakeRange(string.length-combiner.length, combiner.length)];
            };
            
            if (!first) {
                if ((self.operation==OperationAdd)&&[operand isKindOfClass:self.class]&&([(Expression *)operand operation]==OperationNegative)) {
                    removeLastCombiner();
                }
                if ((self.operation==OperationAdd)&&([operand respondsToSelector:@selector(doubleValue)])&&([(NSNumber *)operand doubleValue]<0)) {
                    removeLastCombiner();
                }
                if ((self.operation==OperationMultiply)&&[operand isKindOfClass:self.class]&&([(Expression *)operand operation]==OperationReciprocal)) {
                    removeLastCombiner();
                    operandDisplay = [operandDisplay deleteFirst:@"1"];
                }
            }
            
            
            BOOL shouldAddParenthesis=NO;
            BOOL multiplicationNeeded = YES;
            if ([operand isKindOfClass:[Expression class]]) {
                Expression *expressionOperand = (Expression *)operand;
                shouldAddParenthesis = [self needParenthesisAroundSubOperation:expressionOperand.operation];
                multiplicationNeeded = [expressionOperand multiplicationBefore];
            } else {
                if ([operandDisplay containsString:@"10^"]) {//multiplication
                    shouldAddParenthesis=[self needParenthesisAroundSubOperation:OperationMultiply];
                }
            }
            if (shouldAddParenthesis) {
                operandDisplay=[NSString stringWithFormat:@"(%@)", operandDisplay];
            }
            
            if ([@"*" equals:combiner]&&!first) {
                if (shouldAddParenthesis||(!multiplicationNeeded)) {
                    removeLastCombiner();
                }
            }
            
            if ([@"^" equals:combiner]&&!first) {//replace with squared or others
                if ([operandDisplay equals:@"2"]) {
                    removeLastCombiner();
                    operandDisplay=@"²";
                } else if ([operandDisplay equals:@"3"]) {
                    removeLastCombiner();
                    operandDisplay = @"³";
                } else if ([operandDisplay equals:@""]) {
                    removeLastCombiner();
                    operandDisplay = @"";
                }
            }
            
            
            [string appendString:operandDisplay];
            [string appendString:combiner];
            first=NO;
        }
        [string deleteCharactersInRange:NSMakeRange(string.length-combiner.length, combiner.length)];
        return [string copy];
    } else {
        return @"";
    }
    
}

- (NSString *)unaryOperationDisplay:(NSString *)unary {
    return [NSString stringWithFormat:@"%@(%@)", unary, self.operand.display];
}

- (NSString *)absDisplay {
    return [NSString stringWithFormat:@"|%@|", self.operand.display];
}

- (NSString *)operandSuffixedBy:(NSString *)suffix {
    return [[self.operand display] stringByAppendingString:suffix];
}

@synthesize display=_display;

- (void)displayChanged {
    _display=nil;
}

- (NSString *)display {
    NSString *display = _display;
    if (!display) {
        if (self.operation==OperationVariable) {
            display = self.variable;
        } else if (self.operation==OperationAdd) {
            display = [self operandsCombinedBy:@"+"];
        } else if (self.operation==OperationSubtract) {
            display = [self operandsCombinedBy:@"-"];
        } else if (self.operation==OperationMultiply) {
            display = [self operandsCombinedBy:@"*"];
        } else if (self.operation==OperationDivide) {
            display = [self operandsCombinedBy:@"/"];
        } else if (self.operation==OperationPermutation) {
            display = [self operandsCombinedBy:@"P"];
        } else if (self.operation==OperationCombination) {
            display = [self operandsCombinedBy:@"C"];
        } else if (self.operation==OperationFactorial) {
            display = [self operandSuffixedBy:@"!"];
        } else if (self.operation==OperationSquareRoot) {
            display = [self unaryOperationDisplay:@"√"];
        } else if (self.operation==OperationPower) {
            display = [self operandsCombinedBy:@"^"];
        } else if (self.operation==OperationLn) {
            display = [self unaryOperationDisplay:@"ln"];
        } else if (self.operation==OperationLog) {
            display = [self unaryOperationDisplay:@"log"];
        } else if (self.operation==OperationInt) {
            display = [self unaryOperationDisplay:@"int"];
        } else if (self.operation==OperationAbs) {
            display = [self absDisplay];
        } else if (self.operation==OperationNegative) {
            if ([self.operand respondsToSelector:@selector(additionalOperands)]&&[(Expression *)self.operand additionalOperands].count) {
                if ([self needParenthesisAroundSubOperation:[(Expression *)self.operand operation]]) {
                    display = [NSString stringWithFormat:@"-(%@)", self.operand];
                } else {
                    display = [NSString stringWithFormat:@"-%@", self.operand];
                }
            } else {
                display = [NSString stringWithFormat:@"-%@", self.operand];
            }
            
        } else if (self.operation==OperationReciprocal) {
            if ([self.operand respondsToSelector:@selector(additionalOperands)]&&[(Expression *)self.operand additionalOperands].count) {
                if ([self needParenthesisAroundSubOperation:[(Expression *)self.operand operation]]) {
                    return [NSString stringWithFormat:@"1/(%@)", self.operand];
                } else {
                    display = [NSString stringWithFormat:@"1/%@", self.operand];
                }
            } else {
                display=[NSString stringWithFormat:@"1/%@", self.operand];
            }
        }
        //now the trig
        else if (self.operation==OperationCosine) {
            display = [self unaryOperationDisplay:@"cos"];
        } else if (self.operation==OperationSine) {
            display = [self unaryOperationDisplay:@"sin"];
        } else if (self.operation==OperationTangent) {
            display = [self unaryOperationDisplay:@"tan"];
        } else if (self.operation==OperationCotangent) {
            display = [self unaryOperationDisplay:@"cot"];
        } else if (self.operation==OperationCosecant) {
            display = [self unaryOperationDisplay:@"csc"];
        } else if (self.operation==OperationSecant) {
            display = [self unaryOperationDisplay:@"sec"];
        }
        //now the inverse trig
        else if (self.operation==OperationArcCosine) {
            display = [self unaryOperationDisplay:@"acos"];
        } else if (self.operation==OperationArcSine) {
            display = [self unaryOperationDisplay:@"asin"];
        } else if (self.operation==OperationArcTangent) {
            display = [self unaryOperationDisplay:@"atan"];
        } else if (self.operation==OperationArcCotangent) {
            display = [self unaryOperationDisplay:@"acot"];
        } else if (self.operation==OperationArcCosecant) {
            display = [self unaryOperationDisplay:@"acsc"];
        } else if (self.operation==OperationArcSecant) {
            display = [self unaryOperationDisplay:@"asec"];
        }
        
        else if (self.operation==OperationCis) {
            display = [self unaryOperationDisplay:@"cis"];
        }
        
        else if (self.operation==OperationDerivative) {
            if ([self.operand isKindOfClass:self.class]) {
                Expression *toDerivative = self.operand;
                if (toDerivative.operation==OperationVariable) {
                    display = [NSString stringWithFormat:@"(d%@/d%@)", toDerivative, self.variable];
                } else {
                    display = [NSString stringWithFormat:@"(d/d%@(%@))", self.variable, self.operand.display];
                }
            } else {
                [NSString stringWithFormat:@"(d/d%@(%@))", self.variable, self.operand.display];
            }
        } else if (self.operation==OperationIntegral) {
            display = [NSString stringWithFormat:@"∫(%@)d%@", self.operand.display, self.variable];
        } else {
            NSLog(@"Display of operation %d not supported", self.operation);
        }
        if ([self shouldStoreData]) {
            _display=display;
        }
        
    }
    return display;
}

- (BOOL)multiplicationBefore {
    if (self.operation==OperationVariable) {
        return NO;
    } else if (self.operation==OperationAdd) {
        return YES;
    } else if (self.operation==OperationSubtract) {
        return YES;
    } else if (self.operation==OperationMultiply) {
        return YES;
    } else if (self.operation==OperationDivide) {
        return YES;
    } else if (self.operation==OperationPermutation) {
        return YES;
    } else if (self.operation==OperationCombination) {
        return YES;
    } else if (self.operation==OperationFactorial) {
        return YES;
    } else if (self.operation==OperationReciprocal) {
        return YES;
    } else if (self.operation==OperationNegative) {
        return YES;
    }
    //now the trig
    return NO;
}

- (void)setVariable:(NSString *)variable {
    _variable=variable;
    [self hasChanged];
}

- (void)setAdditionalOperands:(NSArray *)additionalOperands {
    if ([additionalOperands allObjectsConformToProtocol:@protocol(MathExpressionProtocol)]) {
        _additionalOperands=additionalOperands;
    } else if (!additionalOperands) {
        _additionalOperands=nil;
    } else {
        _additionalOperands=[additionalOperands filter:^(id object) {
            return [object conformsToProtocol:@protocol(MathExpressionProtocol)];
        }];
    }
    [self hasChanged];
}

- (BOOL)isEqualTo:(Expression *)expression {
    if ([expression isKindOfClass:[self class]]) {
        if (self.variable) {
            return [self.variable isEqualToString:expression.variable];
        }
        BOOL sameOperands = self.additionalOperands.count==expression.additionalOperands.count;
        if (!sameOperands) return NO;
        for (int n=0; n<self.additionalOperands.count; n++) {
            id <MathExpressionProtocol> myOperand=[self.additionalOperands objectAtIndex:n];
            id <MathExpressionProtocol> otherOperand=[expression.additionalOperands objectAtIndex:n];
            BOOL isSameOperand=[myOperand isEqualTo:otherOperand];
            sameOperands=sameOperands&&isSameOperand;
        }
        BOOL sameOperand = [self.operand isEqualTo:expression.operand];
        BOOL sameOperation=self.operation==expression.operation;
        BOOL sameVariable=[self.variable equals:expression.variable]||(!self.variable&&!expression.variable);
        return sameOperands&&sameOperation&&sameVariable&&sameOperand;
    }
    else {
        return NO;
    }
}

- (NSString *)description {
    return self.display;
}

- (void)hasChanged {
    [self simplifiedChanged];
    [self displayChanged];
    [self derivativesChanged];
    [self partialDerivativesChanged];
    [self resetFactors];
}

@synthesize factors=_factors;

- (void)resetFactors {
    _factors=nil;
}

- (NSSet *)factors {
    if (!_factors) {
        NSMutableSet *factors = [NSMutableSet set];
        
        @autoreleasepool {
            if (self.operation==OperationAdd) {//common factors of operands
                id <MathExpressionProtocol> oneOperand = self.operand;
                NSSet *factorsOfCompareOperand = oneOperand.factors;
                for (id <MathExpressionProtocol> compareFactor in factorsOfCompareOperand) {
                    BOOL isSharedByAllOperands = [self.additionalOperands allObjectsPass:^(id <MathExpressionProtocol> operand) {
                        NSSet *factorsOfOperand = operand.factors;
                        return [factorsOfOperand containsExpression:compareFactor];
                    }];
                    if (isSharedByAllOperands) {
                        [factors addObject:compareFactor];
                    }
                }
            } else if (self.operation==OperationNegative) {
                id <MathExpressionProtocol> operand = self.operand;
                [factors unionSet:[operand factors]];
                for (id <MathExpressionProtocol> factor in [operand factors]) {
                    id <MathExpressionProtocol> negative = [factor negative];
                    [factors addObject:negative];
                }
            } else if (self.operation==OperationMultiply) {//all factors of all operands
                for (id <MathExpressionProtocol> operand in self.additionalOperands) {
                    for (id <MathExpressionProtocol> factorOfOperand in operand.factors) {
                        [factors addObject:factorOfOperand];
                    }
                }
                for (id <MathExpressionProtocol> operandFactor in self.operand.factors) {
                    [factors addObject:operandFactor];
                }
            } else if (self.operation==OperationReciprocal) {
                for (id <MathExpressionProtocol> factorOfOperand in self.operand.factors) {
                    if ([factorOfOperand respondsToSelector:@selector(decimalNumberByMultiplyingBy:)]) {
                        NSDecimalNumber *reciprocal = [[NSDecimalNumber one] decimalNumberByDividingBy:(NSDecimalNumber *)factorOfOperand];
                        [factors addObject:reciprocal];
                    }
                }
            
            } else if (self.operation==OperationSquareRoot) {//only one operand
                id <MathExpressionProtocol> operand = self.operand;
                for (id <MathExpressionProtocol> factor in operand.factors) {
                    if ([factor isSquare]) {
                        [factors addObject:[factor squareRoot]];
                    }
                }
            }
            [factors addObject:[self copy]];
        }
        NSSet *factorCopy = [factors copy];
        if ([self shouldStoreData]) {
            _factors=factorCopy;
        }
        return factorCopy;
    }
    return _factors;
}

- (id <MathExpressionProtocol>)factorOut:(id <MathExpressionProtocol>)factor {
#warning FACTOR_OUT_NEGATIVE
    if (![self.factors containsExpression:factor]) {
        return self;
    }
    if ([self isEqualTo:factor]) {
        return [NSDecimalNumber one];
    }
    Expression * factored=[self copy];
    if (self.operation==OperationMultiply) {
        BOOL haveTakenOutFactor = NO;
        int index=0;//need index to keep track of which operand you're canceling
        
        NSSet *operandFactors = self.operand.factors;//find operand's factors
        BOOL operandFactorsHasFactor = [operandFactors containsExpression:factor];
        if (operandFactorsHasFactor) {
            haveTakenOutFactor=YES;
            id <MathExpressionProtocol> replacementOperand=[self.operand factorOut:factor];
            factored.operand=replacementOperand;
        }
        
        for (id <MathExpressionProtocol> operand in self.additionalOperands) {
            if (!haveTakenOutFactor) {
                NSSet *operandFactors = operand.factors;//find operand's factors
                BOOL operandFactorsHasFactor= [operandFactors containsExpression:factor];
                if (operandFactorsHasFactor) {
                    haveTakenOutFactor=YES;
                    id <MathExpressionProtocol> replacementOperand=[operand factorOut:factor];
                    Expression *oneExpression=[Expression expressionForString:@"1"];
                    BOOL replacementIsOne=[replacementOperand isEqualTo:oneExpression];
                    if (replacementIsOne) {//get rid of it
                        NSMutableArray *newOperands = [NSMutableArray arrayWithArray:[self.additionalOperands copy]];
                        [newOperands removeObjectAtIndex:index];
                        if (newOperands.count==0) {//only one additional operand
                            return self.operand;
                        } else {
                            factored.additionalOperands=[newOperands copy];
                        }
                    } else {//replacement isn't one
                        NSMutableArray *newOperands= [self.additionalOperands mutableCopy];
                        [newOperands replaceObjectAtIndex:index withObject:replacementOperand];
                        factored.additionalOperands=[newOperands copy];
                    }
                }
            }
            index++;
        }
        if (!haveTakenOutFactor) {
            NSLog(@"Factoring %@ from %@ Failed",factor,self);
        }
    } else if (self.operation==OperationAdd||self.operation==OperationSubtract) {
        NSArray *newOperands = [self.additionalOperands replaceObjectsWith:^(id <MathExpressionProtocol> operand) {
            return [operand factorOut:factor];
        }];
        factored.additionalOperands=newOperands;
        factored.operand = [self.operand factorOut:factor];
    } else if (self.operation==OperationSquareRoot) {
        id <MathExpressionProtocol> operand = self.operand;
        id <MathExpressionProtocol> squareFactor = [factor square];
        id <MathExpressionProtocol> replacementOfFactor = [operand factorOut:squareFactor];
        factored.operand=replacementOfFactor;
        Expression *oneExpression = [Expression expressionForString:@"1"];
        if ([replacementOfFactor isEqualTo:oneExpression]) {
            return oneExpression;
        }
    } else if (self.operation==OperationReciprocal) {
        if ([self isEqualTo:factor]) {
            return [NSDecimalNumber one];
        } else {
            if ([factor respondsToSelector:@selector(decimalNumberByDividingBy:)]) {
                NSDecimalNumber *one = [NSDecimalNumber one];
                NSDecimalNumber *(^reciprocalMaker)(NSDecimalNumber *) = ^(NSDecimalNumber *notReciprocal) {
                    return [one decimalNumberByDividingBy:notReciprocal];
                };
                NSDecimalNumber *reciprocalOfFactor = reciprocalMaker((NSDecimalNumber *)factor);
                id <MathExpressionProtocol> operandFactoredOut = [self.operand factorOut:reciprocalOfFactor];
                factored.operand=operandFactoredOut;
                if ([operandFactoredOut isEqualTo:[NSDecimalNumber one]]) {
                    factored=(Expression *)[NSDecimalNumber one];//reciprocal of 1 is 1
                }
            }
        }
    } else if (self.operation==OperationNegative) {
        if ([factor isKindOfClass:[NSDecimalNumber class]]&&([(NSDecimalNumber *)factor doubleValue]<0)) {
            
            factored.operand = [[factored.operand negative] factorOut:[factor negative]];
        }
        factored.operand=[factored.operand factorOut:factor];
    } else {
        NSLog(@"Operation factoring unsupported");
    }
    return factored;
}

+ (Expression *)expressionWithUnaryOperation:(NSString *)operation operand:(NSString *)operand {
    Expression *expressionForInParenthesis = [self expressionForString:operand];
    Expression *unaryOperationExpression = [[Expression alloc] init];
    unaryOperationExpression.operand=expressionForInParenthesis;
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
        unaryOperationExpression.operation=OperationArcCosecant;
    } else if ([operation equals:@"asec"]) {
        unaryOperationExpression.operation=OperationArcSecant;
    } else if ([operation equals:@"acot"]) {
        unaryOperationExpression.operation=OperationArcCotangent;
    } else if ([operation equals:@"tan"]) {
        unaryOperationExpression.operation=OperationTangent;
    } else if ([operation equals:@"sin"]) {
        unaryOperationExpression.operation=OperationSine;
    } else if ([operation equals:@"cis"]) {
        unaryOperationExpression.operation=OperationCis;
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
        unaryOperationExpression.operation=OperationNegative;
    } else {
        NSLog(@"Unrecognized operation");
        abort();
    }
    return unaryOperationExpression;
}

- (RootOneVariable)solveWhenEqualTo:(id<MathExpressionProtocol>)other {
    Expression *subtract = [Expression expressionType:OperationAdd operand:self additionalOperands:@[[other negative]]];
    return [subtract rootWithVariable:[subtract independentVariable]];
}

+ (id <MathExpressionProtocol>)expressionForString:(NSString *)expressionString {
    return [self expressionForString:[expressionString pad] withVariables:@[@"x", @"y"]];
}

+ (id <MathExpressionProtocol>)expressionForString:(NSString *)expressionString withVariables:(NSArray *)variables {
    if (!expressionString.length) {
        return [NSDecimalNumber zero];
    }
    if ([expressionString isEqualToString:@"()"]) {
        return [NSDecimalNumber zero];
    }
    NSString *functionString = expressionString;
    functionString = [functionString stringByReplacingOccurrencesOfString:@"tan(" withString:@"†å˜("];
    for (NSString *variable in variables) {
        if ([variable isKindOfClass:[NSString class]]) {
            functionString = [functionString stringByReplacingOccurrencesOfString:variable withString:[NSString stringWithFormat:@"(%@)", variable]];
        }
    }
    functionString=[functionString stringByReplacingOccurrencesOfString:@"†å˜(" withString:@"tan("];
    functionString = [functionString stringByReplacingOccurrencesOfString:@"√" withString:@"sqrt"];
    functionString = [functionString stringByReplacingOccurrencesOfString:@"×" withString:@"*"];
    functionString = [functionString stringByReplacingOccurrencesOfString:@"÷" withString:@"/"];
    functionString = [functionString stringByReplacingOccurrencesOfString:@"²" withString:@"^2"];
    functionString = [functionString stringByReplacingOccurrencesOfString:@"³" withString:@"^3"];
    functionString = [functionString insideParenthesis];//strips of parenthesis on both ends which are redundant
    functionString = [functionString stringByReplacingOccurrencesOfString:@"%" withString:@"/100"];
    Expression *expression = [[Expression alloc] init];
    expression.additionalOperands=[NSArray array];
    
    if ([functionString containsString:@"("]) {
        int farthestToGo=4;//farthest index to search
        if (functionString.length-3<farthestToGo) {
            farthestToGo=(int)functionString.length-3;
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
    
    BOOL first= YES;
    if ([functionString containsString:@"+"]) {
        expression.operation=OperationAdd;
        NSArray *stringsToAdd=[functionString componentsSeparatedByString:@"+"];
        for (NSString *toAdd in stringsToAdd) {
            Expression *subExpressionToAdd=[Expression expressionForString:toAdd withVariables:variables];
            if ([subExpressionToAdd respondsToSelector:@selector(operation)]&&(subExpressionToAdd.operation==expression.operation)) {//is multiplication
                if (first) {
                    first=NO;
                    expression.operand = subExpressionToAdd.operand;
                } else {
                    expression.additionalOperands=[expression.additionalOperands arrayByAddingObject:subExpressionToAdd.operand];
                }
                expression.additionalOperands=[expression.additionalOperands arrayByAddingObjectsFromArray:subExpressionToAdd.additionalOperands];
            } else {
                if (first) {
                    expression.operand = subExpressionToAdd;
                    first=NO;
                } else {
                    expression.additionalOperands=[expression.additionalOperands   arrayByAddingObject:subExpressionToAdd];
                }
            }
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
        expression.operation=OperationAdd;
        for (NSString *toSubtract in stringsToSubtract) {
            Expression *subExpressionToSubtract=[Expression expressionForString:toSubtract withVariables:variables];
            if (first) {
                expression.operand=subExpressionToSubtract;
                first=NO;
            } else {
                expression.additionalOperands=[expression.additionalOperands arrayByAddingObject:[subExpressionToSubtract negative]];
            }
        }
        if ([expression.operand isEqualTo:[NSDecimalNumber zero]]) {
            if (expression.additionalOperands.count==1) {//0-x is x
                expression = [expression.additionalOperands objectAtIndex:0];
            }
        }
        return expression;
    }
    
    if ([functionString containsString:@"*"]) {
        NSArray *stringsToMultiply = [functionString componentsSeparatedByString:@"*"];
        expression.operation=OperationMultiply;
        for (NSString *toMultiply in stringsToMultiply) {
            Expression *subExpressionToMultiply = [Expression expressionForString:toMultiply withVariables:variables];//might be a reciprocal
            if ([subExpressionToMultiply respondsToSelector:@selector(operation)]&&(subExpressionToMultiply.operation==expression.operation)) {//is multiplication
                if (first) {
                    first=NO;
                    expression.operand = subExpressionToMultiply.operand;
                } else {
                    expression.additionalOperands=[expression.additionalOperands arrayByAddingObject:subExpressionToMultiply.operand];
                }
                expression.additionalOperands=[expression.additionalOperands arrayByAddingObjectsFromArray:subExpressionToMultiply.additionalOperands];
            } else {
                if (first) {
                    first=NO;
                    expression.operand = subExpressionToMultiply;
                } else {
                    expression.additionalOperands=[expression.additionalOperands arrayByAddingObject:subExpressionToMultiply];
                }
            }
        }
        return expression;
    }
    
    if ([functionString containsString:@"/"]) {
        NSArray *stringsToDivide = [functionString componentsSeparatedByString:@"/"];
        expression.operation=OperationMultiply;
        for (NSString *toDivide in stringsToDivide) {
            Expression *subExpressionToDivide = [Expression expressionForString:toDivide withVariables:variables];
            if (first) {
                first=NO;
                expression.operand=subExpressionToDivide;
            } else {
                expression.additionalOperands=[expression.additionalOperands arrayByAddingObject:[subExpressionToDivide reciprocal]];
            }
        }
        if (stringsToDivide.count==2) {
            if ([expression.operand isEqualTo:[NSDecimalNumber one]]) {
                expression=[expression.additionalOperands lastObject];
            }
        }
        return expression;
    }
    
    if ([functionString containsString:@"^"]) {
        NSArray *stringsToExponent = [functionString componentsSeparatedByString:@"^"];
        expression.operation=OperationPower;
        for (NSString *toExponent in stringsToExponent) {
            Expression *subExpressionToExponent = [Expression expressionForString:toExponent withVariables:variables];
            if (first) {
                first=NO;
                expression.operand=subExpressionToExponent;
            } else {
                expression.additionalOperands=[expression.additionalOperands arrayByAddingObject:subExpressionToExponent];
            }
        }
        return expression;
    }
    
    if ([functionString containsString:@"P"]) {
        NSArray *stringsToPermut = [functionString componentsSeparatedByString:@"P"];
        expression.operation=OperationPermutation;
        expression.operand=[Expression expressionForString:[stringsToPermut objectAtIndex:0] withVariables:variables];
        expression.additionalOperands=@[[Expression expressionForString:[stringsToPermut objectAtIndex:1] withVariables:variables]];
        return expression;
    }
    if ([functionString containsString:@"C"]) {
        NSArray *stringsToCombo = [functionString componentsSeparatedByString:@"C"];
        expression.operation=OperationCombination;
        expression.operand=[Expression expressionForString:[stringsToCombo objectAtIndex:0]];
        expression.additionalOperands=@[[Expression expressionForString:[stringsToCombo objectAtIndex:1] withVariables:variables]];
        return expression;
    }
    
    if ([functionString hasSuffix:@"!"]) {
        expression.operation=OperationFactorial;
        expression.operand=[Expression expressionForString:[functionString deleteLastCharacter] withVariables:variables];
        return expression;
    }
    //check special cases
    for (NSString *variable in variables) {
        if ([variable isKindOfClass:[NSString class]]) {
            if ([variable equals:functionString]) {
                expression.operation=OperationVariable;
                expression.variable=variable;
                return expression;
            }
        }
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
        return [Expression expressionForString:[functionString preRenderForCalculation] withVariables:variables];
    }
    functionString=[functionString stringByReplacingOccurrencesOfString:NEGATIVE_FUNCTION withString:@"-"];
    functionString=[functionString stringByReplacingOccurrencesOfString:NEGATIVE withString:@"-"];
    NSDecimalNumber *doubleNumber = [NSDecimalNumber decimalNumberWithString:functionString];
    if ([[doubleNumber description] isEqualToString:[[NSDecimalNumber notANumber] description]]) {
        expression.operation=OperationVariable;
        expression.variable=functionString;
        return expression;
    }
    BOOL shouldBeImaginary = [functionString hasSuffix:@"i"];
    doubleNumber.imaginary=shouldBeImaginary;
    
    BOOL convertFromDegreesToRadians = [functionString hasSuffix:DEGREE];
    if (![Setting valueForSettingTitle:@"Radians"]) {
        convertFromDegreesToRadians=NO;
    }
    if (convertFromDegreesToRadians) doubleNumber=[doubleNumber convertFromDegreesToRadians];
    
    return doubleNumber;
}

- (void)reverseAllOperands {
    NSMutableArray *allOperands = [[self allOperands] mutableCopy];
    id firstOperand = [allOperands lastObject];
    if (firstOperand) [allOperands removeLastObject];
    self.additionalOperands=[allOperands reverseArray];
    self.operand=firstOperand;
}

@end
