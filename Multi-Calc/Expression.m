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
#import "DecimalNumber.h"
#import "NSString+MathematicAnalyzation.h"
#import "Equation.h"
#import "MCCancel.h"

#import "PermutComboBrain.h"

@interface Expression ()

@property (nonatomic, readonly, strong) NSMutableDictionary *partialDerivatives;//key variable
@property (nonatomic, readonly, strong) NSMutableDictionary *derivatives;//key variable

@end

static ExpressionType expressionSine(ExpressionType operand) {
    return [Expression expressionType:OperationSine operand:operand additionalOperands:nil];
}
static ExpressionType expressionCosine(ExpressionType operand) {
    return [Expression expressionType:OperationCosine operand:operand additionalOperands:nil];
}
static ExpressionType expressionTangent(ExpressionType operand) {
    return [Expression expressionType:OperationTangent operand:operand additionalOperands:nil];
}
static ExpressionType expressionSqrt(ExpressionType operand) {
    return [Expression expressionType:OperationSquareRoot operand:operand additionalOperands:nil];
}
static ExpressionType expressionNegative(ExpressionType operand) {
    return [Expression expressionType:OperationNegative operand:operand additionalOperands:nil];
}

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

- (id)copyWithZone:(NSZone *)zone {
    return [Expression expressionType:self.operation operand:self.operand additionalOperands:self.additionalOperands];
}

- (NSUInteger)numberHash {
    return [self.additionalOperands hash]^self.operation^[self.operand hash];
}
- (NSUInteger)hash {
    return [self numberHash];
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

- (BOOL)isConstantWithRespectTo:(NSArray *)variables {
    if (self.operation==OperationVariable) {
        
        BOOL amVariableInInput = NO;
        for (NSString *variable in variables) {//for every input
            //notice it!
            BOOL isVariable = [self.variable isEqualToString:variable];//if variable (self) is in input, not constant
            if (isVariable) {
                amVariableInInput=YES;
            }
        }
        return !amVariableInInput;
    }
    
    BOOL isConstantSoFar = YES;
    for (ExpressionType operand in self.additionalOperands) {
        isConstantSoFar=isConstantSoFar&&[operand isConstantWithRespectTo:variables];
    }
    if (self.operand) {
        isConstantSoFar = isConstantSoFar&&[self.operand isConstantWithRespectTo:variables];
    }
    if (self.variable) {
        isConstantSoFar = isConstantSoFar&&[[Expression variable:self.variable] isConstantWithRespectTo:variables];
    }
    
    return isConstantSoFar;
}

- (Equation *)equationColored:(id)color {
    Equation *equation;
    if ([self.independentVariable isEqualToString:THETA]) { //if it's theta, it should probably be polar
        equation = [[PolarEquation alloc] initWithExpression:self];
    //} else if ([self.independentVariable isEqualToString:@"t"]) {//if it's t, it might still be a function
    //    equation = [[ParametricEquation alloc] initWithExpression:self];
    } else {
        equation = [[FunctionEquation alloc] initWithExpression:self];
    }
    equation.color=color;
    return equation;
}

- (ExpressionType)polynomialEstimateAtX:(double)x maxDegree:(unsigned int)degree withVariable:(NSString *)variableString {
    Expression *polynomial;
    NSMutableArray *additionalOperands = [NSMutableArray arrayWithCapacity:degree];
    polynomial=[Expression expressionType:OperationAdd operand:[[Expression alloc] init] additionalOperands:additionalOperands];
    ExpressionType currentDerivative = self;
    Expression *variableMinusX = [[Expression alloc] init];
    if (x) {
        variableMinusX.operand=[Expression variable:variableString];
        variableMinusX.operation=OperationAdd;
        DecimalNumber *xNumber = [[DecimalNumber alloc] initWithDouble:(-1.0*x)];//negative for subtraction
        variableMinusX.additionalOperands=@[xNumber];
    } else {
        variableMinusX=[Expression variable:variableString];
    }
    for (int power=0; power<=degree; power++) {
        Function derivativeFunction = [currentDerivative functionWithVariable:variableString];
        double derivativeAtX = derivativeFunction(x);
        DecimalNumber *coefficient = [[DecimalNumber alloc] initWithDouble:derivativeAtX];
        if (derivativeAtX && power) {//don't do it if 0
            Expression *variableToPower;
            if (power==1) {
                variableToPower = variableMinusX;
            } else {
                DecimalNumber *exponent = [[DecimalNumber alloc] initWithInt:power];
                DecimalNumber *divide = [exponent factorial];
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
        NSArray *newOperands = [[self allOperands] sortedArrayUsingComparator:^NSComparisonResult(ExpressionType obj1, ExpressionType obj2) {
            DecimalNumber *degreeOfFirst = [obj1 monomialDegreeOfVariable:variable];
            DecimalNumber *degreeOfSecond = [obj2 monomialDegreeOfVariable:variable];
            return [degreeOfSecond compare:degreeOfFirst];
        }];
        self.operand=[newOperands objectAtIndex:0];
        self.additionalOperands=[newOperands subarrayWithRange:NSMakeRange(1, newOperands.count-1)];
    }
}

- (ExpressionType)monomialCoefficient {
    return [self monomialCoefficient:nil];
}

- (ExpressionType)monomialCoefficient:(MCCancel *)cancel {
    if ([self isMonomial]) {
        if ([self isConstant]) {
            return [self copy];
        } else if (self.operation==OperationMultiply) {
            NSArray *additional = [[self replacedAllOperandsWith:^id(id<MathExpressionProtocol> operand) {
                return [operand monomialCoefficient:cancel];
            }] additionalOperands];
            Expression *coefficient = [Expression expressionType:OperationMultiply operand:[self.operand monomialCoefficient:cancel] additionalOperands:additional];
            return [coefficient simplified:cancel];
        } else if (self.operation==OperationPower) {
            NSArray *additional = [[self replacedAllOperandsWith:^id(id<MathExpressionProtocol> operand) {
                return [operand monomialCoefficient:cancel];
            }] additionalOperands];
            Expression *coefficient = [Expression expressionType:OperationPower operand:[self.operand monomialCoefficient:cancel] additionalOperands:additional];
            return [coefficient simplified:cancel];
        } else if (self.operation==OperationVariable) {//coefficient of x is 1
            return [DecimalNumber one];
        } else {
            abort();//huh?
        }
    } else {//shouldn't be here
        return [DecimalNumber zero];
    }
}

- (DecimalNumber *)monomialDegreeOfVariable:(NSString *)variable {
    if ([self isMonomial]) {
        if ([self isConstant]) {
            return [DecimalNumber zero];
        } else if (self.operation==OperationMultiply) {
            DecimalNumber *sum = [DecimalNumber zero];
            for (ExpressionType operand in [self allOperands]) {
                DecimalNumber *operandDegree = [operand monomialDegreeOfVariable:variable];
                sum = [sum decimalNumberByAdding:operandDegree];
            }
            return sum;
        } else if (self.operation==OperationPower) {
            DecimalNumber *degree = [self.operand monomialDegreeOfVariable:variable];//for base x*x, start at 2 and multiply from there
            for (ExpressionType operand in self.additionalOperands) {
                //operand is constant
                DecimalNumber *power = [operand numberValue].real;//only real (complex exponents are messy!)
                degree = [degree decimalNumberByMultiplyingBy:power];
            }
            return degree;
        } else if (self.operation==OperationVariable) {//degree of x is 1
            if ([self.variable isEqualToString:variable]) {
                return [DecimalNumber one];
            } else {
                return [DecimalNumber zero];
            }
        } else {
            abort();
        }
    } else {//shouldn't be here
        return [DecimalNumber zero];
    }
}

- (ExpressionType)monomialSimplify:(MCCancel *)cancel  {
    if ([self isMonomial]) {
        NSSet *variables = [self variables];
        NSMutableDictionary *variableDegrees = [NSMutableDictionary dictionaryWithCapacity:variables.count];
        for (NSString *variable in variables) {
            DecimalNumber *degree = [self monomialDegreeOfVariable:variable];
            [variableDegrees setObject:degree forKey:variable];
        }
        ExpressionType coefficent = [self monomialCoefficient:cancel];
        return [Expression monomialWithCoefficient:coefficent andVariableDegrees:[variableDegrees copy]];
    } else {
        return self;
    }
}

+ (ExpressionType)monomialWithCoefficient:(ExpressionType)coefficient andVariableDegrees:(NSDictionary *)variableDegrees {
    
    NSMutableArray *variablesToPowers = [NSMutableArray arrayWithCapacity:variableDegrees.count];
    for (NSString *variable in variableDegrees) {
        DecimalNumber *degree = [variableDegrees objectForKey:variable];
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
    ExpressionType coefficientExpression = [Expression expressionType:OperationMultiply operand:coefficient additionalOperands:[variablesToPowers copy]];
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
        DecimalNumber *myDegree = [self monomialDegreeOfVariable:variable];
        DecimalNumber *otherDegree = [other monomialDegreeOfVariable:variable];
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
        if ([self.additionalOperands allObjectsPass:^BOOL(ExpressionType operand) {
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
    for (ExpressionType operand in [self allOperands]) {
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

+ (ExpressionType)objectForArchive:(id)archive {
    if ([archive respondsToSelector:@selector(objectForKey:)]) {//is modern
        
        if ([archive objectForKey:@"Operands"]) {//expression
            Expression *expression = [[Expression alloc] init];
            NSMutableArray *operands = [NSMutableArray array];
            for (id operandArchive in [archive objectForKey:@"Operands"]) {
                ExpressionType operand = [self objectForArchive:operandArchive];
                [operands addObject:operand];
            }
            if (operands.count)expression.operand=[operands objectAtIndex:0];
            if (operands.count)expression.additionalOperands=[operands subarrayWithRange:NSMakeRange(1, operands.count-1)];
            expression.operation=[(NSNumber *)[archive objectForKey:@"Operation"] intValue];
            expression.variable=[archive objectForKey:@"Variable"];
            return expression;
        } else {
            return [DecimalNumber objectForArchive:archive];
        }
        
    } else {
        return [DecimalNumber nsDecimalNumber:archive];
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
    if (![operand conformsToProtocol:@protocol(MathExpressionProtocol)]) {
        NSLog(@"Setting operand to not mathexpressionprotocol");
    }
}

- (Expression *)replacedAllOperandsWith:(id(^)(ExpressionType))replacement {
    Expression * copy = [self copy];
    copy.operand = replacement(self.operand);
    copy.additionalOperands = [self.additionalOperands replaceObjectsWith:replacement];
    return copy;
}

- (NSArray *)filterOperands:(BOOL(^)(ExpressionType))filter {
    NSMutableArray *mutableOperands = [[self.additionalOperands filter:filter] mutableCopy];
    if (filter(self.operand)) [mutableOperands insertObject:self.operand atIndex:0];
    return [mutableOperands copy];
}

- (Root)rootWithVariable:(NSString *)variable {
    ImplicitValue implicitRoot = [self implicitValueWithInput:nil andGuess:variable];
    Root root = ^double(double guess, Precision precision) {
        return implicitRoot(0,guess,precision);
    };
    return root;
}

- (double)value {
    //calculate real value quickly
    double op = self.operand.value;
    switch (self.operation) {
        case OperationTangent:
            return tan(op);
            break;
            
            case OperationAbs:
        {
            double val = op;
            return val<0 ? -val : val;
        }
            break;
            
        case OperationAdd:{
            double sum = op;
            for (ExpressionType operand in self.additionalOperands) {
                sum += operand.value;
            }
            return sum;
        }
        case OperationSubtract:{
            double diff = op;
            for (ExpressionType operand in self.additionalOperands) {
                diff -= operand.value;
            }
            return diff;
        }
        case OperationArcCosecant: {
            return asin(1/op);
        }
        case OperationArcCosine: {
            return acos(op);
        }
        case OperationArcCotangent:{
            return atan(1/op);
        }
        case OperationArcSecant:{
            return acos(1/op);
        }
        case OperationArcSine:{
            return asin(op);
        }
        case OperationMultiply:{
            double prod = op;
            for (ExpressionType fac in self.additionalOperands) {
                prod *= fac.value;
            }
            return prod;
        }
        case OperationArcTangent:{
            return atan(op);
        }
        case OperationCis:{
            return cos(op);
        }
        case OperationCosecant: {
            return 1/sin(op);
        }
        case OperationCosine:{
            return cos(op);
        }
        case OperationCotangent:{
            return 1/tan(op);
        }
        case OperationDivide: {
            double div = op;
            for (ExpressionType f in self.additionalOperands) {
                div /= f.value;
            }
            return div;
        }
        case OperationFactorial:{
            double prod = 1;
            double val = op;
            for (int i=2; i<=val; i++) {
                prod *= i;
            }
            return prod;
        }
        case OperationHyperbolicArcCosecant:{
            return log(sqrt(1+1/(op*op))+1/op);
        }
        case OperationHyperbolicArcCosine:{
            return acosh(op);
        }
        case OperationHyperbolicArcCotangent:{
            return log((op+1)/(op-1))/2;
        }
        case OperationHyperbolicArcSecant:{
            return log(sqrt(1/op-1)*sqrt(1/op+1)+1/op);
        }
        case OperationHyperbolicArcSine:{
            return asinh(op);
        }
        case OperationHyperbolicArcTangent:{
            return atanh(op);
        }
        case OperationHyperbolicCosecant:{
            return 1/sinh(op);
        }
        case OperationHyperbolicCosine:{
            return cosh(op);
        }
        case OperationHyperbolicCotangent:{
            return 1/tanh(op);
        }
        case OperationHyperbolicSecant:{
            return 1/cosh(op);
        }
        case OperationHyperbolicSine:{
            return sinh(op);
        }
        case OperationHyperbolicTangent:{
            return tanh(op);
        }
        case OperationInt:{
            return floor(op);
        }
        case OperationLn:{
            return log(op);
        }
        case OperationLog:{
            return log10(op);
        }
        case OperationNegative:{
            return -op;
        }
        case OperationPower:{
            double p = op;
            for (ExpressionType operand in self.additionalOperands) {
                p = pow(p, operand.value);
            }
            return p;
        }
        case OperationReciprocal:{
            return 1/op;
        }
        case OperationSecant:{
            return 1/cos(op);
        }
        case OperationSine:{
            return sin(op);
        }
        case OperationSquareRoot:{
            return sqrt(op);
        }
    
        default:
            return 0;
            break;
    }
    NumberValue *number = [self numberValue];
    if ([number.error isEqualToString:ERROR_INCONSTANT]) {
        return 0;
    }
    return number.value;
}

- (Function2Inputs)functionWithVariables:(NSString *)var1 :(NSString *)var2 {
    Function3Inputs func = [self functionWithVariables:var1 :var2 :nil];
    return ^(double x, double y) {
        return func(x, y, 0);
    };
}

- (Function3Inputs)functionWithVariables:(NSString *)var1 :(NSString *)var2 :(NSString *)var3 {
    //takes x, y
    NSMutableArray *vars = [NSMutableArray array];
    if (var1) [vars addObject:var1];
    if (var2) [vars addObject:var2];
    if (var3) [vars addObject:var3];
    BOOL constant = [self isConstantWithRespectTo:vars];
    if (constant) {
        double real = self.value;
        return ^(double x, double y, double z) {
            return real;
        };
    } else {
        Operation myOperation = self.operation;
        ExpressionType firstOperand = self.operand;
        //BOOL firstOperandIsConstant = [firstOperand isConstantWithRespectTo:var1, var2, nil];
        //double firstOperandValue = firstOperand.value;
        Function3Inputs myFunction = [firstOperand functionWithVariables:var1 :var2 :var3];
        if (myOperation==OperationAdd) {
            for (ExpressionType operand in self.additionalOperands) {
                
                Function3Inputs operandsFunction = [operand functionWithVariables:(NSString *)var1 :(NSString *)var2 :var3];
                
                Function3Inputs previousFunction = [myFunction copy];
                
                myFunction = ^(double x, double y, double z) {
                    return previousFunction(x,y,z)+operandsFunction(x,y,z);
                };
            }
        } else if (myOperation==OperationSubtract) {
            for (ExpressionType operand in self.additionalOperands) {
                Function3Inputs operandsFunction = [operand functionWithVariables:(NSString *)var1 :(NSString *)var2 :var3];
                Function3Inputs previousFunction = myFunction;
                myFunction = ^(double x,double y, double z) {
                    return previousFunction(x,y,z)-operandsFunction(x,y,z);
                };
            }
        } else if (myOperation==OperationMultiply) {
            for (ExpressionType operand in self.additionalOperands) {
                Function3Inputs operandsFunction = [operand functionWithVariables:(NSString *)var1 :(NSString *)var2 :var3];
                Function3Inputs previousFunction = myFunction;
                myFunction = ^(double x, double y, double z) {
                    return previousFunction(x,y,z)*operandsFunction(x,y,z);
                };
            }
        } else if (myOperation==OperationDivide) {
            for (ExpressionType operand in self.additionalOperands) {
                Function3Inputs operandsFunction = [operand functionWithVariables:(NSString *)var1 :(NSString *)var2 :var3];
                Function3Inputs previousFunction = myFunction;
                myFunction = ^(double x,double y, double z) {
                    return previousFunction(x,y,z) / operandsFunction(x,y,z);
                };
            }
        } else if (myOperation==OperationPower) {
            for (ExpressionType operand in self.additionalOperands) {
                Function3Inputs operandFunction = [operand functionWithVariables:(NSString *)var1 :(NSString *)var2 :var3];
                Function3Inputs previousFunction = myFunction;
                myFunction = ^(double x,double y,double z) {
                    double base = previousFunction(x,y,z);
                    double power = operandFunction(x,y,z);
                    return pow(base,power);
                };
            }
        } else if (myOperation==OperationPermutation) {
            Function3Inputs secondOperandFunction = [[self.additionalOperands lastObject] functionWithVariables:var1 :var2 :var3];
            Function3Inputs previousFunction = myFunction;
            myFunction=^double(double x, double y, double z) {
                double first = previousFunction(x,y,z);
                double second = secondOperandFunction(x,y,z);
                return permutation(first, second);
            };
        } else if (myOperation==OperationCombination) {
            Function3Inputs secondOperandFunction = [[self.additionalOperands lastObject] functionWithVariables:var1 :var2 :var3];
            Function3Inputs previousFunction = myFunction;
            myFunction=^double(double x, double y, double z) {
                double first = previousFunction(x,y,z);
                double second = secondOperandFunction(x,y,z);
                return combination(first, second);
            };
        } else if (myOperation==OperationVariable) {
            NSString *myVariable = [self variable];
            if ([var1 equals:myVariable]) {
                myFunction=^(double x,double y, double z) {
                    return x;
                };
            } else if ([var2 equals:myVariable]) {
                myFunction=^(double x,double y, double z) {
                    return y;
                };
            } else if ([var3 equals:myVariable]) {
                myFunction=^(double x,double y, double z) {
                    return z;
                };
            } else {
                myFunction=^(double x, double y, double z) {
                    return 0.0;
                };
            }
        } else {
            Function3Inputs operandFunction = myFunction;
            if (myOperation==OperationAbs) {
                myFunction=^(double x, double y, double z) {
                    return ABS(operandFunction(x,y,z));//built in abs function is cool
                };
            } else if (myOperation==OperationLog) {
                myFunction=^(double x,double y,double z) {
                    return log10(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationLn) {
                myFunction=^(double x,double y,double z) {
                    return log(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationSquareRoot) {
                myFunction=^(double x,double y, double z) {
                    return sqrt(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationReciprocal) {
                myFunction=^(double x, double y, double z) {
                    return 1.0/operandFunction(x,y,z);
                };
            } else if (myOperation==OperationNegative) {
                myFunction = ^(double x, double y, double z) {
                    return -1.0*operandFunction(x,y,z);
                };
            }
            else if (myOperation==OperationFactorial) {
                myFunction=^(double x,double y, double z) {
                    return factorial(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationInt) {
                myFunction=^(double x,double y,double z) {
                    return floor(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationCis) { //real part of cis is cos
                myFunction=^(double x, double y, double z) {
                    return cos(operandFunction(x,y,z));
                };
            }
            
            //trig
            else if (myOperation==OperationSine) {
                myFunction=^(double x,double y,double z) {
                    return sin(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationCosine) {
                myFunction=^(double x,double y, double z) {
                    return cos(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationTangent) {
                myFunction=^(double x,double y,double z) {
                    return tan(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationSecant) {
                myFunction=^(double x,double y, double z) {
                    return 1/cos(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationCosecant) {
                myFunction=^(double x,double y,double z) {
                    return 1/sin(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationCotangent) {
                myFunction=^(double x,double y,double z) {
                    return 1/tan(operandFunction(x,y,z));
                };
            }
            //inverse trig
            else if (myOperation==OperationArcSine) {
                myFunction=^(double x,double y,double z) {
                    return asin(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationArcCosine) {
                myFunction=^(double x,double y, double z) {
                    return acos(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationArcTangent) {
                myFunction=^(double x,double y,double z) {
                    return atan(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationArcCosecant) {
                myFunction=^(double x,double y,double z) {
                    return asin(1/operandFunction(x,y,z));
                };
            } else if (myOperation==OperationArcSecant) {
                myFunction=^(double x,double y,double z) {
                    return acos(1/operandFunction(x,y,z));
                };
            } else if (myOperation==OperationArcCotangent) {
                myFunction=^(double x,double y, double z) {
                    return atan(1/operandFunction(x,y,z));
                };
            }
            
            //hyperbolictrig
            else if (myOperation==OperationHyperbolicSine) {
                myFunction=^(double x,double y, double z) {
                    return sinh(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationHyperbolicCosine) {
                myFunction=^(double x,double y,double z) {
                    return cosh(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationHyperbolicTangent) {
                myFunction=^(double x,double y,double z) {
                    return tanh(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationHyperbolicSecant) {
                myFunction=^(double x,double y,double z) {
                    return 1/cosh(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationHyperbolicCosecant) {
                myFunction=^(double x,double y,double z) {
                    return 1/sinh(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationHyperbolicCotangent) {
                myFunction=^(double x,double y,double z) {
                    return 1/tanh(operandFunction(x,y,z));
                };
            }
            //inverse hyperbolic trig
            else if (myOperation==OperationHyperbolicArcSine) {
                myFunction=^(double x,double y, double z) {
                    return asinh(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationHyperbolicArcCosine) {
                myFunction=^(double x,double y,double z) {
                    return acosh(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationHyperbolicArcTangent) {
                myFunction=^(double x,double y,double z) {
                    return atanh(operandFunction(x,y,z));
                };
            } else if (myOperation==OperationHyperbolicArcCosecant) {
                myFunction=^(double x,double y, double z) {
                    return asinh(1/operandFunction(x,y,z));
                };
            } else if (myOperation==OperationHyperbolicArcSecant) {
                myFunction=^(double x,double y,double z) {
                    return acosh(1/operandFunction(x,y,z));
                };
            } else if (myOperation==OperationHyperbolicArcCotangent) {
                myFunction=^(double x,double y,double z) {
                    return atanh(1/operandFunction(x,y,z));
                };
            } else {
                [NSException raise:@"Invalid Operation Exception" format:@"Operation:%d cannot be used as a function", myOperation];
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


- (Function)concavityWithRespectTo:(NSString *)variable {
    return [[self secondDerivativeWithRespectTo:variable] functionWithVariable:variable];
}

- (Function3Inputs)slopeWithIndependentVariable:(NSString *)var1 andOtherVariables:(NSString *)var2 :(NSString *)var3 {
    ExpressionType derivative = [self partialDerivativeWithRespectTo:var1];
    return [derivative functionWithVariables:var1 :var2 :var3];
}

- (Function2Inputs)slopeWithIndependentVariable:(NSString *)var1 andOtherVariable:(NSString *)var2 {
    Function3Inputs func = [self slopeWithIndependentVariable:var1 andOtherVariables:var2 :nil];
    return ^(double x, double y) {
        return func(x, y, 0);
    };
}

- (Root)maximaAndMinimaWithIndependentVariable:(NSString *)variable {
    ExpressionType derivative = [self derivativeWithRespectTo:variable];
    Root rootsOfDerivative = [derivative rootWithVariable:variable];
    return rootsOfDerivative;
}

- (ExpressionType)secondDerivativeWithRespectTo:(NSString *)variable {
    return [[self derivativeWithRespectTo:variable] derivativeWithRespectTo:variable];
}

- (MaxMinType)typeOfPoint:(double)x forVariable:(NSString *)variable {
    ExpressionType secondDerivative = [self secondDerivativeWithRespectTo:variable];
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

+ (ExpressionType)multipliedOperands:(NSArray *)operands {
    if (operands.count==1) {
        return [operands lastObject];
    }
    return [self expressionType:OperationMultiply allOperands:operands];
}

- (BOOL)containsSubexpression:(ExpressionType)subexpression {
    if ([self isEqualTo:subexpression]) {
        return YES;
    }
    for (ExpressionType expression in [self allOperands]) {
        if ([expression containsSubexpression:subexpression]) {
            return YES;
        }
    }
    return NO;
}

- (ExpressionType)substituteSubexpression:(ExpressionType)expressionToSubstitute forSubexpression:(ExpressionType)expressionToReplace {
    if ([self isEqualTo:expressionToReplace]) {
        return [expressionToSubstitute copy];
    }
    if (self.operation==OperationVariable) {
        return [self copy];
    }
    return [self replacedAllOperandsWith:^id(ExpressionType toReplace) {
        ExpressionType substituted = [toReplace substituteSubexpression:expressionToSubstitute forSubexpression:expressionToReplace];
        return substituted;
    }];
}

- (ExpressionType)antiderivativeWithRespectTo:(NSString *)variable {
    ExpressionType antiderivative;
    Expression *variableExpression = [Expression variable:variable];//ok to use without copying, unless used twice
    if ([self isConstant]) {
        antiderivative=[Expression expressionType:OperationMultiply operand:[self copy] additionalOperands:@[variableExpression]];
    } else if (self.operation==OperationVariable) {
        if ([self.variable equals:variable]) {
            antiderivative=[Expression expressionType:OperationMultiply operand:[self square] additionalOperands:@[[[DecimalNumber two] reciprocal]]];//f'(x^2/2)=x; ∫(x)dx = x^2/2
        }
    } else if (self.operation==OperationAdd||self.operation==OperationSubtract) {
        antiderivative = [self replacedAllOperandsWith:^id(id<MathExpressionProtocol> operand) {
            ExpressionType replaced = [operand antiderivativeWithRespectTo:variable];
            return replaced;
        }];
    } else if (self.operation==OperationPower) {
        Expression *base = self.operand;
        NSArray *exponents = self.additionalOperands;
        
        while ([base respondsToSelector:@selector(operation)]&&[base operation]==OperationPower) {//operand is power like (x^2)^-1
            exponents = [exponents arrayByAddingObjectsFromArray:base.additionalOperands];//append to exponents
            base = [base operand];//like x
        }
        ExpressionType exponent = [Expression multipliedOperands:exponents];
        
        if ([base isEqualTo:variableExpression]) {//operand is the variable x^u
            if ([exponent isConstant]) {//exponent is constant, x^n
                if ([exponent isEqualTo:[DecimalNumber negativeOne]]) {
                    //1/x -> ln|x|
                    antiderivative = [Expression expressionType:OperationLn singleOperand:[Expression expressionType:OperationAbs singleOperand:base]];
                } else { // not direct reciprocal, x^n
                    ExpressionType oneMoreThanExponent = [Expression expressionType:OperationAdd operand:exponent additionalOperands:@[[DecimalNumber one]]];//n+1
                    if ([exponent respondsToSelector:@selector(decimalNumberByAdding:)]) {
                        oneMoreThanExponent = [(DecimalNumber *)exponent decimalNumberByAdding:[DecimalNumber one]];
                    }
                    antiderivative = [Expression expressionType:OperationMultiply operand:[Expression expressionType:OperationPower operand:base additionalOperands:@[oneMoreThanExponent]] additionalOperands:@[[oneMoreThanExponent reciprocal]]];
                }
                
            }
        } else if ([self.operand isEqualTo:[DecimalNumber e]]) {//e^f(x)
            ExpressionType u = [Expression multipliedOperands:self.additionalOperands];
            
            if ([u isEqualTo:variableExpression]) {
                return [self copy];
            }
            //exponent is not constant
            //∫e^f(x)dx
            //like ∫e^(sqrt(x))dx
            //u=f(x)
            //like u=sqrt(x)
            //like x=u^2
            
            //du/dx=f'(x)
            //dx/du
            //like du/dx=1/(2sqrt(x))
            //like du/dx = 1/(2u)
            //like dx/du=2u
            //dx = du/f'(x)
            //like dx=du*(2u)
            //∫e^u*dx/du*du
            //like ∫e^u*2u*du
            //e^u*dx/du - ∫e^u*d/du(dx/du)*du ?
            //like e^u*2u - ∫e^u*2 du
            ExpressionType duOverDx = [u derivativeWithRespectTo:variable];
            NSString *substitutedVariable = @"u";
            if ([substitutedVariable isEqualToString:variable]) {
                substitutedVariable=@"v";
            }
            ExpressionType duOverDxInTermsOfU = [duOverDx substituteSubexpression:[Expression variable:substitutedVariable] forSubexpression:u];
            ExpressionType eToTheU = [Expression expressionType:OperationPower operand:[DecimalNumber e] additionalOperands:@[[Expression variable:substitutedVariable]]];
            ExpressionType dxOverDu = [duOverDxInTermsOfU reciprocal];
            ExpressionType dOverDuOfDxOverDu = [dxOverDu derivativeWithRespectTo:substitutedVariable];
            ExpressionType insideIntegral = [Expression expressionType:OperationMultiply operand:[eToTheU copy] additionalOperands:@[dOverDuOfDxOverDu]];
            ExpressionType integral = [insideIntegral antiderivativeWithRespectTo:substitutedVariable];
            ExpressionType firstPart = [Expression expressionType:OperationMultiply operand:[eToTheU copy] additionalOperands:@[dxOverDu]];
            ExpressionType negativeIntegral = [Expression expressionType:OperationNegative singleOperand:integral];
            ExpressionType added = [Expression expressionType:OperationAdd allOperands:@[firstPart, negativeIntegral]];
            ExpressionType substituteBack = [added substituteSubexpression:u forSubexpression:[Expression variable:substitutedVariable]];
            antiderivative=substituteBack;
            NSLog(@"Substitute");
        }
    } else if (self.operation==OperationMultiply) {
        NSArray *constants = [self filterOperands:^(ExpressionType object){
            return [object isConstant];
        }];
        NSArray *notConstants = [self filterOperands:^(ExpressionType object){
            return (BOOL)![object isConstant];
        }];
        if ([constants count]) {
            if (notConstants.count>1) {//more than one not constant (uh oh)
                ExpressionType notConstantDerivative = [[Expression expressionType:OperationMultiply allOperands:notConstants] antiderivativeWithRespectTo:variable];
                antiderivative = [Expression expressionType:OperationMultiply allOperands:[constants arrayByAddingObject:notConstantDerivative]];
            } else {//good, simple, just factor out constants
                ExpressionType notConstantIntegral = [[notConstants lastObject] antiderivativeWithRespectTo:variable];
                if (notConstantIntegral) {
                    antiderivative = [Expression expressionType:OperationMultiply allOperands:[constants arrayByAddingObject:notConstantIntegral]];
                }
                
            }
        } else {//no constants, uh oh
            if (self.additionalOperands.count>1) {//need to operate on only 2 at a time
                //expressionsToCompile = self.operands.count-1;
                antiderivative = [[self dividedIntoOperationsOfTwoOperands] antiderivativeWithRespectTo:variable];
            } else {//only two operands
                //derivative of fg is f'g+fg'
                //by parts
                //∫ f(x)*g'(x) dx = f(x)*g(x) - (∫ f'(x)g(x) dx)
                
                ExpressionType f = self.operand;
                ExpressionType gPrime = [self.additionalOperands lastObject];
                
                ExpressionType g = [gPrime antiderivativeWithRespectTo:variable];//might not work
                //if f is not in terms of variable, this doesn't work well
                if (![f isConstantWithRespectTo:@[variable]]||[f isConstant]) {
                    ExpressionType fPrime = [f derivativeWithRespectTo:variable];
                    
                    ExpressionType product = [Expression expressionType:OperationMultiply operand:f additionalOperands:@[g]];
                    ExpressionType inIntegral = [Expression expressionType:OperationMultiply operand:fPrime additionalOperands:@[g]];
                    ExpressionType integral = [inIntegral antiderivativeWithRespectTo:variable];
                    
                    antiderivative = [Expression expressionType:OperationAdd operand:product additionalOperands:@[[integral makeNegative]]];
                }
            }
        }
    } else if (self.operation==OperationNegative) {
        antiderivative = [Expression expressionType:OperationMultiply operand:[DecimalNumber number:-1] additionalOperands:@[[self.operand antiderivativeWithRespectTo:variable]]];
    } else {//unary operation
        if (self.additionalOperands.count) {
            NSLog(@"Should be unary");
            abort();
        }
        
        if ([self.operand isEqualTo:variableExpression]) {//f(x)
            ExpressionType operand = self.operand;
            
            switch (self.operation) {
                case OperationCosine://sine
                    antiderivative = [Expression expressionType:OperationSine singleOperand:operand];
                    break;
                    
                case OperationSine://-cos
                    antiderivative = [Expression expressionType:OperationNegative singleOperand:[Expression expressionType:OperationCosine singleOperand:operand]];
                    break;
                    
                case OperationAbs://antiderivative of x * derivative of abs(x) = x^3/(2|x|)
                {
                    ExpressionType denominator = [Expression expressionType:OperationMultiply operand:[DecimalNumber two] additionalOperands:@[[self copy]]];
                    antiderivative = [Expression expressionType:OperationMultiply operand:[Expression expressionType:OperationPower operand:operand additionalOperands:@[[DecimalNumber integer:3]]] additionalOperands:@[[denominator reciprocal]]];
                }
                    break;
                    
                case OperationReciprocal:
                {
                    //1/x -> ln|x|
                    antiderivative = [Expression expressionType:OperationLn singleOperand:[Expression expressionType:OperationAbs singleOperand:operand]];
                }
                    break;
                    
                case OperationSquareRoot:
                    //sqrt(x) -> 2/3*x^(3/2)
                    antiderivative = [Expression expressionType:OperationMultiply allOperands:@[[DecimalNumber integer:2], [[DecimalNumber integer:3] reciprocal], [Expression expressionType:OperationPower operand:operand additionalOperands:@[[Expression expressionType:OperationMultiply allOperands:@[[DecimalNumber integer:3], [[DecimalNumber integer:2] reciprocal]]]]]]];
                    break;
                    
                case OperationLog:
                    antiderivative = [Expression expressionType:OperationMultiply allOperands:@[operand, [DecimalNumber number:1/log(10)], [Expression expressionType:OperationAdd allOperands:@[[Expression expressionType:OperationLn singleOperand:operand], [DecimalNumber integer:-1]]]]];
                    break;
                    /*
                case <#constant#>:
                    <#statements#>
                    break;
                    
                case <#constant#>:
                    <#statements#>
                    break;
                    
                case <#constant#>:
                    <#statements#>
                    break;
                    */
                default:
                    NSLog(@"Unidentified operation for antidifferentiating: %d", self.operation);
                    return nil;
            }
        } else {
            
            //f(u)
            
            NSString *substitutedVariable = @"u";
            if ([substitutedVariable isEqualToString:variable]) {
                substitutedVariable=@"v";
            }
            
            ExpressionType u = self.operand;
            ExpressionType fOfU = [self substituteSubexpression:[Expression variable:substitutedVariable] forSubexpression:u];;
            
            //substitute u(x)
            //∫f(u)dx
            //find dx/du (in terms of u)
            ExpressionType duDx = [u derivativeWithRespectTo:variable];
            ExpressionType duDxInTermsOfU = [duDx substituteSubexpression:[Expression variable:substitutedVariable] forSubexpression:u];
            ExpressionType dxDu = [duDxInTermsOfU reciprocal];
            if ([duDxInTermsOfU isConstantWithRespectTo:@[variable, substitutedVariable]]) {
                dxDu = [[DecimalNumber one] decimalNumberByDividingBy:[duDxInTermsOfU numberValue].real];
            }
            ExpressionType inIntegral = fOfU;
            if (![dxDu isEqualTo:[DecimalNumber one]]) {
                inIntegral = [Expression expressionType:OperationMultiply operand:dxDu additionalOperands:@[fOfU]];
            }
            
            //∫f(u) (dx/du) du
            
            ExpressionType evaluatedIntegral = [inIntegral antiderivativeWithRespectTo:substitutedVariable];
            
            ExpressionType substituteBack = [evaluatedIntegral substituteSubexpression:u forSubexpression:[Expression variable:substitutedVariable]];
            
            //if answer doesn't have a u, it's good.
            if ([substituteBack isConstantWithRespectTo:@[substitutedVariable]]) {
                antiderivative = substituteBack;
            }
        }
    }
    
    if (!antiderivative) {
        antiderivative=[Expression expressionType:OperationIntegral singleOperand:[self copy]];
        [(Expression *)antiderivative setVariable:variable];
    }
    
    ExpressionType simplified = [antiderivative simplified];
    NSLog(@"Antiderivative for %@ is %@", self, simplified);
    
    return simplified;
}

- (NSSet *)variables {//strings
    NSMutableSet *mutableVariables = [NSMutableSet set];
    if (self.variable) {
        [mutableVariables addObject:self.variable];
    }
    for (ExpressionType operand in [self allOperands]) {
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

- (ExpressionType)partialDerivativeWithRespectTo:(NSString *)variable {
    ExpressionType alreadyCalculated = [self.partialDerivatives objectForKey:variable];
    if (!alreadyCalculated) {
        ExpressionType justCalculated = [self.class storedDerivativeOfExpression:self withRespectTo:variable partial:YES];
        if ([self shouldStoreData]) {
            [self.partialDerivatives setObject:justCalculated forKey:variable];
        }
        
        alreadyCalculated=justCalculated;
    }
    return alreadyCalculated;
}

+ (Expression *)derivativeOf:(ExpressionType)expression withVariable:(NSString *)variable {
    Expression *derivative = [self expressionType:OperationDerivative operand:expression additionalOperands:nil];
    derivative.variable=variable;
    return derivative;
}

//return value takes input "guess", and guess at "otherguess"
//receiver is something like x^3+y^3-9xy
//second example: y-x^2+4
//receiver is equal to zero. Find its extrema, where d(otherguess)/d(guess)=0
- (ImplicitValue)implicitExtremaWithGuesses:(NSString *)independent :(NSString *)dependent {
    static NSMutableDictionary *storedExtrema;
    if (!storedExtrema) {
        storedExtrema=[NSMutableDictionary dictionary];
    }
    NSArray *myKey = @[[self display], independent, dependent];
    id objectForKey = [storedExtrema objectForKey:myKey];
    if (objectForKey) {
        return objectForKey;
    }
    //find zeros of derivative
    //derivative must be 0, in other words, partial derivative
    ExpressionType deriv = [self derivativeWithRespectTo:independent partial:YES];
    //example: deriv is 3x^2-9y
    //2nd example: deriv is -2x
    if (![deriv containsSubexpression:[Expression variable:dependent]]) {//no y in deriv
        //return roots of deriv
        Root root = [deriv rootWithVariable:independent];
        ImplicitValue value = ^double(double input, double guess, Precision precision) {
            return root(guess, precision);
        };
        [storedExtrema setObject:value forKey:myKey];
        return value;
    }
    //now I need to solve the system of equations, substituted and self are both equal to zero
    //use substitution: solve for x
    
    //I swapped self and derivative in the value/system, because newton's method was consistently failing (value was creating a value which made the slope 0)
    ImplicitValue yInTermsOfX = [self implicitValueWithInput:independent andGuess:dependent];//this is y in terms of x
    //example: y is (numerically) equal to x^2/3
    //I want to plug it back into self, like x^2+(x^2/3)^3-9x(x^2/3), and solve for x
    //to do this I need to solve for x in terms of y, in self
    ImplicitSystem xInTermsOfY = [deriv systemWithVariable:independent input:dependent];
    ImplicitValue root = ^double(double y, double guessX, Precision precision) {
        return xInTermsOfY(yInTermsOfX, y, guessX, precision);
    };
    [storedExtrema setObject:root forKey:myKey];
    return root;
}

#warning Inflections
- (ImplicitValue)implicitInflectionsWithGuesses:(NSString *)guess :(NSString *)otherGuess {
    return ^(double x, double y, Precision precision) {
        return nan("all done");
    };
    //find zeros of second derivative
    //ExpressionType secondDeriv = [self secondDerivativeWithRespectTo:guess];
    //return [secondDeriv implicitRootWithGuesses:guess :otherGuess];
}

//if receiver is 2x+2y*dy/dx=25, independent is x and dependent is y,
//root takes input of x and y and returns dy/dx
- (ImplicitValue2)solvedForDerivativeOf:(NSString *)independent withRespectTo:(NSString *)dependent {
    NSMutableArray *possibleSubs = [@[@"x", @"y", @"z"] mutableCopy]; [possibleSubs removeObject:independent]; [possibleSubs removeObject:dependent];
    NSString *substitutedVariable = [possibleSubs lastObject];
    ExpressionType derivative = [Expression derivativeOf:[Expression variable:dependent] withVariable:independent];
    ExpressionType substituted = [self substituteSubexpression:[Expression variable:substitutedVariable] forSubexpression:derivative];
    //substituted is like 2x+2y*z=25
    //I want to solve for z given x and y
    return [substituted rootWithVariable:substitutedVariable constants:independent :dependent];
}

- (ImplicitValue)implicitValueWithInput:(NSString *)inputVariable andGuess:(NSString *)guessVariable {
    ImplicitValue2 value = [self rootWithVariable:guessVariable constants:inputVariable :nil];
    return ^(double x, double guess, Precision precision) {
        return value(x, 0, guess, precision);
    };
}

//finds the slope of an implicit equation: dy/dx where y is otherGuess and x is guess
- (ImplicitValue2)implicitSlopeWithGuesses:(NSString *)guess :(NSString *)otherGuess {
    id myKey = @[[self display], guess, otherGuess];
    static NSMutableDictionary *storedSlopes;
    if (!storedSlopes) storedSlopes=[NSMutableDictionary dictionary];
    id object = [storedSlopes objectForKey:myKey];
    if (object) return object;
    ExpressionType derivative = [self derivativeWithRespectTo:guess partial:NO];
    //solve for dy/dx
    ImplicitValue2 solved = [derivative solvedForDerivativeOf:guess withRespectTo:otherGuess];
    [storedSlopes setObject:solved forKey:myKey];
    return solved;
}

+ (Root)rootsOfFunction:(Function)function {
    return [self rootWithSlope:[self derivativeOfFunction:function] value:function];
}

//numerical derivative
+ (Function)derivativeOfFunction:(Function)f {
#define h .0000001
    return ^double(double x) {
        return (f(x+h)-f(x))/h;
    };
}

+ (Root)rootWithSlope:(Function)slopes value:(Function)values {
    double reallyBig = pow(10, 15);
    double reallyLow = -1*reallyBig;
    double reallySmall = 1/reallyBig;
    double reallySmallNegative = -1*reallySmall;
    BOOL(^tooBig)(double value) = ^(double value) {
        BOOL toReturn=NO;
        if (value>reallyBig) {
            toReturn=YES;
        } else if (value<reallyLow) {
            toReturn=YES;
        }
        return toReturn;
    };
    BOOL(^tooSmall)(double) = ^(double value) {
        return (BOOL)((value<reallySmall)&&(value>reallySmallNegative));
    };
    BOOL(^tooBigOrTooSmall)(double value) = ^(double value) {
        return (BOOL)(tooBig(value)||tooSmall(value));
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
    
    Root root = ^double(double guessX, Precision precision) {
        double guessY = values(guessX);//find y for x
        //newton's method
        for (int n=0; n<precision; n++) {
            double value = guessY;
            if (value==0) {//all done
                break;
            }
            double slopeValue = slopes(guessX);
            if (tooBigOrTooSmall(slopeValue)) {
                BOOL atRoot = tooSmall(value);//no slope at root
                if (!atRoot) guessX = nan("no root");
                break;
            } else if (tooBig(value)) {//function is too big, like inf or -inf
                break;//use previous guess, don't want to make guess nan
            }
            
            guessX = guessX - value/slopeValue;
            //imply where guessY is
            guessY=values(guessX);
        }
        
        //at this point domain restrictions may mean that guess is not actually a root
        //check here
        double checkAnswer = guessY;//should be 0
        if (notCloseToZero(checkAnswer)) {
            guessX=nan("no root");
        }
        return guessX;
    };
    
    return root;
}

//finds the root of an implicit equation like x+y-5. set y to 0
- (Root)implicitRootWithGuess:(NSString *)guess toBeZero:(NSString *)toBeZero {
    //function in terms of x, and y. set y to 0
    ExpressionType substituted = [self substituteSubexpression:[DecimalNumber zero] forSubexpression:[Expression variable:toBeZero]];
    return [substituted rootWithVariable:guess];
}

- (ImplicitValue2)rootWithVariable:(NSString *)variable constants:(NSString *)const1 :(NSString *)const2 {
    ImplicitSystem2 system = [self systemWithVariable:variable inputs:const1 :const2];
    return ^double(double input1, double input2, double guess, Precision precision) {
        return system(^(double x, double guessvar, Precision precision){return guessvar;}, input1, ^(double x, double guessvar, Precision precision){return guessvar;}, input2, guess, precision);
    };
}

- (ImplicitSystem)systemWithVariable:(NSString *)variable input:(NSString *)input {
    ImplicitSystem2 system = [self systemWithVariable:variable inputs:input :nil];
    return ^double(ImplicitValue values, double input, double guess, Precision precision) {
        return system(values, input, ^(double x, double guessvar, Precision precision){return guessvar;}, 0, guess, precision);
    };
}

- (ImplicitSystem2)systemWithVariable:(NSString *)guessVariable inputs:(NSString *)input1 :(NSString *)input2 {
    double reallyBig = pow(10, 15);
    double reallyLow = -1*reallyBig;
    double reallySmall = 1/reallyBig;
    double reallySmallNegative = -1*reallySmall;
    BOOL(^tooBig)(double value) = ^(double value) {
        BOOL toReturn=NO;
        if (value>reallyBig) {
            toReturn=YES;
        } else if (value<reallyLow) {
            toReturn=YES;
        }
        return toReturn;
    };
    BOOL(^tooSmall)(double) = ^(double value) {
        return (BOOL)((value<reallySmall)&&(value>reallySmallNegative));
    };
    BOOL(^tooBigOrTooSmall)(double value) = ^(double value) {
        return (BOOL)(tooBig(value)||tooSmall(value));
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
    
    
    Function3Inputs myFunction = [self functionWithVariables:guessVariable :input1 :input2];//guess first, then input
    Function3Inputs mySlope = [self slopeWithIndependentVariable:guessVariable andOtherVariables:input1 :input2];//actually derivative
    //Function mySlope = [self slopeWithRespectTo:guessVariable];
    ImplicitSystem2 root = ^ (ImplicitValue xValues, double x, ImplicitValue yValues, double y, double guess, Precision precision) {//newton's method
        //x(n+1) = xn - f(xn)/f'(xn)
        for (int n=0; n<precision; n++) {
            double slope = mySlope(guess, x, y);
            double function = myFunction(guess, x, y);
            if (tooBigOrTooSmall(slope)) {//slope is too big or too small
                BOOL rootAtInflectionPoint = tooSmall(function); //there is a root at inflection point
                if (!rootAtInflectionPoint) {
                    guess=nan("no root");//don't do this if slope and function are zero, because then you are at a root
                }
                break;
            } else if (tooBig(function)) {//function is too big, like inf or -inf
                break;//use previous guess, don't want to make guess nan
            }
            
            guess= guess - function/slope;
            
            //guess has changed inputs might need to have different values.
            x = xValues(guess, x, precision);
            y = yValues(guess, y, precision);
        }
        //at this point domain restrictions (like in x-y^2=0) may mean that guess is not actually a root
        //check here
        double rootApprox = guess;
        double checkAnswer = myFunction(guess,x,y);//should be 0
        if (notCloseToZero(checkAnswer)) {
            rootApprox=nan("no root");
        }
        return rootApprox;
    };
    return root;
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
    return self.operation==OperationSine||self.operation==OperationCosine||self.operation==OperationTangent||self.operation==OperationCosecant||self.operation==OperationSecant||self.operation==OperationCotangent||self.operation==OperationHyperbolicSine||self.operation==OperationHyperbolicCosine||self.operation==OperationHyperbolicTangent||self.operation==OperationHyperbolicCosecant||self.operation==OperationHyperbolicSecant||self.operation==OperationHyperbolicCotangent||self.operation==OperationCis;
}

- (ExpressionType)multiplyBy:(ExpressionType)other {
    if (self.isConstant) {
        return [Expression expressionType:OperationMultiply operand:self additionalOperands:@[other]];
    } else {
        if ([[self reciprocal] isEqualTo:other]) {
            return [DecimalNumber one];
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
        for (ExpressionType toAdd in self.additionalOperands) {
            numberValue=[numberValue add:[toAdd numberValue]];
        }
    } else if (self.operation==OperationMultiply) {
        for (ExpressionType toMultiply in self.additionalOperands) {
            numberValue=[numberValue multiplyBy:[toMultiply numberValue]];
        }
    } else if (self.operation==OperationSubtract) {
        for (ExpressionType toSubtract in self.additionalOperands) {
            numberValue=[numberValue subtract:[toSubtract numberValue]];
        }
    } else if (self.operation==OperationDivide) {
        for (ExpressionType toDivide in self.additionalOperands) {
            numberValue=[numberValue divideBy:[toDivide numberValue]];
        }
    } else if (self.operation==OperationPower) {
        for (ExpressionType toPower in self.additionalOperands) {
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
        ExpressionType operand=self.operand;
        numberValue=[operand numberValue];
        if ([self operandIsAngle]) {
            NumberAngle *operandAngle = [[NumberAngle alloc] initWithNumberValue:numberValue];
            numberValue=(NumberValue *)operandAngle;
        }
        if (self.operation==OperationSquareRoot) {
            numberValue=[numberValue squareRoot];
        }
        
        
        else if (self.operation==OperationSine) {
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
        }
        
        else if (self.operation==OperationHyperbolicSine) {
            numberValue=[(NumberAngle *)numberValue hyperbolicSine];
        } else if (self.operation==OperationHyperbolicCosine) {
            numberValue=[(NumberAngle *)numberValue hyperbolicCosine];
        } else if (self.operation==OperationHyperbolicTangent) {
            numberValue=[(NumberAngle *)numberValue hyperbolicTangent];
        } else if (self.operation==OperationHyperbolicCosecant) {
            numberValue=[(NumberAngle *)numberValue hyperbolicCosecant];
        } else if (self.operation==OperationHyperbolicSecant) {
            numberValue=[(NumberAngle *)numberValue hyperbolicSecant];
        } else if (self.operation==OperationHyperbolicCotangent) {
            numberValue=[(NumberAngle *)numberValue hyperbolicCotangent];
        } else if (self.operation==OperationHyperbolicArcSine) {
            numberValue=(NumberValue *)[numberValue hyperbolicArcsine];
        } else if (self.operation==OperationHyperbolicArcCosine) {
            numberValue=(NumberValue *)[numberValue hyperbolicArccosine];
        } else if (self.operation==OperationHyperbolicArcTangent) {
            numberValue=(NumberValue *)[numberValue hyperbolicArctangent];
        } else if (self.operation==OperationHyperbolicArcCosecant) {
            numberValue=(NumberValue *)[numberValue hyperbolicArccosecant];
        } else if (self.operation==OperationHyperbolicArcSecant) {
            numberValue=(NumberValue *)[numberValue hyperbolicArcsecant];
        } else if (self.operation==OperationHyperbolicArcCotangent) {
            numberValue=(NumberValue *)[numberValue hyperbolicArccotangent];
        }
        
        
        else if (self.operation==OperationCis) {
            numberValue=[(NumberAngle *)numberValue cis];
        } else if (self.operation==OperationLog) {
            numberValue=[numberValue logBase10];
        } else if (self.operation==OperationLn) {
            numberValue=[numberValue ln];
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

+ (ExpressionType)expressionForValue:(NumberValue *)number {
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

+ (Expression *)expressionType:(Operation)operation allOperands:(NSArray *)allOperands {
    return [self expressionType:operation operand:[allOperands objectAtIndex:0] additionalOperands:[allOperands subarrayWithRange:NSMakeRange(1, allOperands.count-1)]];
}

+ (Expression *)expressionType:(Operation)operation singleOperand:(ExpressionType)operand {
    return [self expressionType:operation operand:operand additionalOperands:nil];
}

- (ExpressionType)flattenMultiplicationAndAddition {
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

- (ExpressionType)simplifyOperands:(MCCancel *)cancel {
    Expression *simplified = [self copy];
    
    //simplify operands
    NSMutableArray *simplifiedAdditionalOperands=[NSMutableArray arrayWithCapacity:simplified.additionalOperands.count];
    for (ExpressionType operand in simplified.additionalOperands) {
        ExpressionType simplifiedOperand = [operand simplified:cancel];
        [simplifiedAdditionalOperands addObject:simplifiedOperand];
    }
    simplified.additionalOperands=[simplifiedAdditionalOperands copy];
    simplified.operand = [simplified.operand simplified:cancel];
    
    return simplified;
}

- (ExpressionType)combineOperands:(MCCancel *)cancel  {
    Expression *simplified = [self copy];
    
    //combine operands
    BOOL simplifiedFirst = YES;
    if (simplified.additionalOperands.count && (simplified.operation!=OperationPower)) {//power too complicated
        NSMutableArray *mutatingOperands = [NSMutableArray array];
        Expression *replacement = [Expression expressionType:simplified.operation operand:[DecimalNumber zero] additionalOperands:mutatingOperands];
        //BOOL operandSet = NO;
        NSMutableArray *notNiceOperands = [NSMutableArray array];
        if ([(Expression *)simplified.operand niceNumber]) {
            replacement.operand = simplified.operand;
            simplifiedFirst=YES;
        } else {
            simplifiedFirst=NO;
            if (simplified.operation==OperationDivide||simplified.operation==OperationMultiply) {
                replacement.operand = [DecimalNumber one];
                //operandSet=YES;
            } else if (simplified.operation==OperationPower) {
                replacement.operand=[simplified.additionalOperands objectAtIndex:0];
                simplified.additionalOperands=[simplified.additionalOperands subarrayWithRange:NSMakeRange(1, simplified.additionalOperands.count-1)];
            }
            [notNiceOperands addObject:simplified.operand];
            [replacement hasChanged];
        }
        for (ExpressionType operand in simplified.additionalOperands) {
            [mutatingOperands addObject:operand];
            if (![replacement niceNumber]) {
                [mutatingOperands removeLastObject];
                [notNiceOperands addObject:operand];
                [replacement hasChanged];
            }
        }
        if (replacement.additionalOperands.count) {
            NumberValue *replacementValue = [replacement numberValue];
            ExpressionType niceValue = [Expression expressionForValue:replacementValue];
            if (simplifiedFirst) {
                simplified=[Expression expressionType:simplified.operation operand:niceValue additionalOperands:notNiceOperands];
            } else {
                simplified=[Expression expressionType:simplified.operation allOperands:[notNiceOperands arrayByAddingObject:niceValue]];
            }
        }
        if (!simplified.additionalOperands.count) {
            return [simplified operand];
        }
    }
    
    if (simplified.operation==OperationAdd) {
        [simplified arrangeOperandsByDegree];
        NSMutableArray *newOperands = [NSMutableArray arrayWithCapacity:simplified.additionalOperands.count];
        ExpressionType operand = simplified.operand;
        BOOL simplifiedLastOperand=NO;
        for (int operandIndex=0; operandIndex<simplified.additionalOperands.count; operandIndex++) {
            ExpressionType nextOperand = [simplified.additionalOperands objectAtIndex:operandIndex];
            
            if ([operand isLikeTermsWith:nextOperand]) {
                ExpressionType added = [operand add:nextOperand cancel:cancel];
                [newOperands addObject:added];
                NSLog(@"Combine %@ and %@ to make %@", [operand display], [nextOperand display], [added display]);
                operandIndex++;
            } else {
                if (![operand isEqualTo:[DecimalNumber zero]]) {
                    [newOperands addObject:operand];
                }
            }
            
            simplifiedLastOperand = operandIndex>=simplified.additionalOperands.count;
            if (!simplifiedLastOperand) operand = [simplified.additionalOperands objectAtIndex:operandIndex];
            
        }
        if (!simplifiedLastOperand) {
            if (![operand isEqualTo:[DecimalNumber zero]]) {
                [newOperands addObject:operand];
            }
        }
        if (newOperands.count<=1) {
            return [newOperands lastObject];
        }
        simplified.operand=[newOperands objectAtIndex:0];
        simplified.additionalOperands=[newOperands subarrayWithRange:NSMakeRange(1, newOperands.count-1)];
    }
    simplified.additionalOperands=[simplified.additionalOperands copy];//make sure it's not mutable
    
    return simplified;
}

- (ExpressionType)add:(id<MathExpressionProtocol>)other cancel:(MCCancel *)cancel {
    if ([self isLikeTermsWith:other]) {
        ExpressionType coefficient = [self monomialCoefficient:cancel];
        ExpressionType otherCoefficient = [other monomialCoefficient:cancel];
        NSSet *variables = [self variables];
        NSMutableDictionary *variableDegrees = [NSMutableDictionary dictionaryWithCapacity:variables.count];
        for (NSString *variable in variables) {
            DecimalNumber *degree = [self monomialDegreeOfVariable:variable];
            [variableDegrees setObject:degree forKey:variable];
        }
        BOOL simplify = YES;//prevent infinite recusion
        if ([coefficient isEqualTo:self]&&[other isEqualTo:otherCoefficient]) {
            simplify=NO;
        }
        ExpressionType addedCoefficients = [Expression expressionType:OperationAdd operand:coefficient additionalOperands:@[otherCoefficient]];
        if (simplify) {
            addedCoefficients = [addedCoefficients simplified];
        }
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
    return ![self.additionalOperands isKindOfClass:[NSMutableArray class]];
}

- (ExpressionType)simplified {
    return [self simplified:nil];
}

- (ExpressionType)simplified:(MCCancel *)cancel {
    Expression * simplified = _simplified;
    if (!simplified) {
        if (self.variable) {
            return self;
        }
        simplified = [self copy];
        
        //check to see if overall value is an integer
        //maybe don't do this.
        if ([simplified niceNumber]) {
            return [Expression expressionForValue:[simplified numberValue]];
        }
        if (cancel.cancelled) return simplified;
        @autoreleasepool {
            simplified = [simplified simplifyOperands:cancel];
        }
        if (cancel.cancelled) return simplified;
        simplified = [simplified monomialSimplify:cancel];
        
        if (![simplified isMemberOfClass:self.class]) {
            return simplified;
        }
        
        if (cancel.cancelled) return simplified;
        if (simplified.operation==OperationAdd||simplified.operation==OperationMultiply) {
            simplified=[simplified flattenMultiplicationAndAddition];
        }
        
        if (cancel.cancelled) return simplified;
        simplified = [simplified combineOperands:cancel];
        
        if (![simplified isKindOfClass:self.class]) {
            return simplified;
        }
        
        if (simplified.operation==OperationMultiply) {
            if ([[NSSet setWithArray:[simplified allOperands]] containsExpression:[DecimalNumber zero]]) {
                return [DecimalNumber zero];
            }
        }
        
        if (cancel.cancelled)return simplified;
        //find factors which cancel and remove them
        if (simplified.operation==OperationMultiply) {//factors multiply to 1
            
            //cancel ones
            NSArray *operands = [[simplified allOperands] filter:^BOOL(ExpressionType singleOperand) {
                return ![singleOperand isEqualTo:[DecimalNumber one]];
            }];
            if (!operands.count) {
                return [DecimalNumber one];
            } else if (operands.count==1) {
                return [operands lastObject];
            } else {
                simplified.operand=[operands objectAtIndex:0];
                simplified.additionalOperands=[operands subarrayWithRange:NSMakeRange(1, operands.count-1)];
            }
            
            //go through each operand, cancelling factors with all other operands.
            for (ExpressionType operand in [simplified allOperands]) {
                NSSet *factorsOfFirst = [operand factors:cancel];
                for (ExpressionType otherOperand in [simplified allOperands]) {
                    if (operand!=otherOperand) {//make sure they're different
                        if (cancel.cancelled) return simplified;
                        
                        NSSet *factorsOfOther = [otherOperand factors:cancel];
                        
                        //cancel factors
                        for (ExpressionType factor in factorsOfFirst) {
                            for (ExpressionType otherFactor in factorsOfOther) {
                                //if they are the same they cannot cancel
                                if ([factor isEqualTo:otherFactor]) break;
                                if (cancel.cancelled) return simplified;
                                
                                NumberValue *multiplied = [[factor multiplyBy:otherFactor] numberValue];
                                if (ABS([[multiplied real] doubleValue]-1)<.00000001 && [[multiplied imaginary] isZero]) {
                                    
                                    NSLog(@"Factor:%@ and Factor:%@ cancel, changing %@", factor, otherFactor, simplified);
                                        
                                    ExpressionType simplifiedWithOneFactored = [simplified factorOut:factor];
                                    
                                    if (![simplifiedWithOneFactored isEqualTo:simplified]) {
                                        if ([[simplifiedWithOneFactored factors:cancel] containsExpression:otherFactor]) {
                                            simplified=[simplifiedWithOneFactored factorOut:otherFactor];
                                            if ([simplified respondsToSelector:@selector(simplifyOperands:)]) {
                                                simplified = [simplified simplifyOperands:cancel];//if some factor cancels to 1*x, now cancel the 1
                                            }
                                        }
                                        NSLog(@"Into %@", simplified);
                                        return [simplified simplified:cancel];
                                    }
                                }
                            }
                        }
                    }
                }
            }
            
            BOOL(^isOne)(ExpressionType) = ^BOOL(ExpressionType expression) {
                return [expression isEqualTo:[DecimalNumber one]]||[[expression display] isEqualToString:@"1"];//rounds something like .9999999999999
            };
            for (int index=0; index<simplified.additionalOperands.count; index++) {
                ExpressionType additionalOperandMayBe1 = [simplified.additionalOperands objectAtIndex:index];
                if (isOne(additionalOperandMayBe1)) {
                    NSMutableArray *mutating = [NSMutableArray arrayWithArray:simplified.additionalOperands];
                    [mutating removeObject:additionalOperandMayBe1];
                    simplified.additionalOperands=[mutating copy];
                }
            }
            if (!simplified.additionalOperands.count) {
                return simplified.operand;
            }
            if (isOne(simplified.operand)) {
                simplified=[Expression expressionType:simplified.operation allOperands:simplified.additionalOperands];
            }
            if (!simplified.additionalOperands.count) {
                return simplified.operand;
            }
        } else if (simplified.operation==OperationSquareRoot) {
            if (cancel.cancelled) return simplified;
            NSMutableArray *takenOut = [NSMutableArray array];
            
            
            for (ExpressionType operandFactor in [simplified.operand factors:cancel]) {
                if (cancel.cancelled) return simplified;
                if ([operandFactor isKindOfClass:[DecimalNumber class]]) {
                    DecimalNumber *numberFactor = (DecimalNumber *)operandFactor;
                    if ([numberFactor doubleValue]<0) { // sqrt(-a)
                        DecimalNumber *i = [DecimalNumber imaginaryNumber:1];
                        Expression *positiveSquareRoot = [Expression expressionType:OperationSquareRoot operand:[simplified.operand factorOut:[DecimalNumber decimalNumberWithString:@"-1"]] additionalOperands:nil];
                        simplified=[[Expression expressionType:OperationMultiply operand:positiveSquareRoot additionalOperands:@[i]] simplified];
                    }
                }
                
                if ([operandFactor isSquare]) {
                    ExpressionType squareRoot = [operandFactor squareRoot];
                    Expression *simplifiedSquareRoot = [simplified factorOut:squareRoot];//√27 becomes √3
                    BOOL factorOutSucceeded = ![simplifiedSquareRoot isEqualTo:simplified];
                    if (factorOutSucceeded) {
                        ExpressionType factoredOutNumber = squareRoot;
                        [takenOut addObject:factoredOutNumber];
                        simplified=simplifiedSquareRoot;
                    }
                }
            }
            if (takenOut.count) {
                simplified=[[Expression expressionType:OperationMultiply allOperands:[takenOut arrayByAddingObject:simplified]] simplified];
            }
        } else if (simplified.operation==OperationLog) {
            if (cancel.cancelled) return simplified;
            ExpressionType operand = simplified.operand;
            if ([operand isPowerOf10]) {
                DecimalNumber *log10 = [(DecimalNumber *)operand logBase10];
                simplified=(ExpressionType) log10;
            } else {
                for (ExpressionType factor in operand.factors) {
                    if ([factor isPowerOf10]) {
                        ;
                    }
                }
            }
            
        } else if (simplified.operation==OperationPower) {
            if (cancel.cancelled) return simplified;
            if ([simplified.operand isEqualTo:[DecimalNumber one]]) {
                return (ExpressionType)[DecimalNumber one];
            }
            NSMutableArray *newOperands = [simplified.additionalOperands mutableCopy];
            for (ExpressionType operand in simplified.additionalOperands) {
                if ([operand isEqualTo:[DecimalNumber one]]) {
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
                if (cancel.cancelled) return simplified;
                ExpressionType operand = [simplified.additionalOperands objectAtIndex:index];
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
                ExpressionType firstOperand = [simplified.additionalOperands objectAtIndex:0];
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

- (ExpressionType)makeNegative {
    if (self.operation==OperationNegative) {//negative of negative is positive
        return [self.operand copy];
    }
    Expression *negative = [[Expression alloc] init];
    negative.operand = [self copy];
    negative.operation=OperationNegative;
    return negative;
}

- (ExpressionType)square {
    return [Expression expressionType:OperationPower operand:self additionalOperands:@[[DecimalNumber two]]];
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

- (ExpressionType)squareRoot {
    return nil;
}

@synthesize additionalOperands=_additionalOperands;
@synthesize operand=_operand;
@synthesize operation=_operation;
@synthesize variable=_variable;

- (ExpressionType)reciprocal {
    if (self.operation==OperationDivide&&[self.operand isEqualTo:[DecimalNumber one]]&&self.additionalOperands.count==1) {
        return [self.additionalOperands objectAtIndex:0];
    }
    if (self.operation==OperationReciprocal) {
        return self.operand;
    }
    return [Expression expressionType:OperationReciprocal operand:self additionalOperands:nil];
}

- (BOOL)isConstant {
    BOOL isConstantSoFar = self.operation!=OperationVariable;
    for (ExpressionType operand in self.additionalOperands) {
        isConstantSoFar=isConstantSoFar&&[operand isConstant];
    }
    if (self.operand) {
        isConstantSoFar = isConstantSoFar&&[self.operand isConstant];
    }
    
    return isConstantSoFar;
}

- (ExpressionType)dividedIntoOperationsOfTwoOperands {
    ExpressionType firstTwoOperands = [Expression expressionType:self.operation operand:self.operand additionalOperands:@[[self.additionalOperands objectAtIndex:0]]];
    ExpressionType compiledOperations = firstTwoOperands;
    for (int indexOfOperand = 1; indexOfOperand<self.additionalOperands.count; indexOfOperand++) {
        compiledOperations=[Expression expressionType:OperationMultiply operand:compiledOperations additionalOperands:@[[self.additionalOperands objectAtIndex:indexOfOperand]]];
    }
    return compiledOperations;
}

+ (ExpressionType)storedDerivativeOfExpression:(ExpressionType)expression withRespectTo:(NSString *)variable partial:(BOOL)partial { //retrieves, creates, and stores derivatives in a non-permanent way
    if (!expression) {
        return nil;
    }
    
    static NSMutableDictionary *stored;
    if (!stored) {
        stored = [NSMutableDictionary dictionary];
    }
    NSArray *key = @[[expression display], variable, [NSNumber numberWithBool:partial]];
    ExpressionType storedValue = [stored objectForKey:key];
    if (!storedValue) {
        storedValue = [expression derivativeWithRespectTo:variable partial:partial];
        [stored setObject:storedValue forKey:key];
    }
    return storedValue;
}

- (ExpressionType)derivativeWithRespectTo:(NSString *)variable partial:(BOOL)partial {
    ExpressionType derivative;
    
    ExpressionType operand = [self.operand copy];
    ExpressionType operandDerivative = [self.class storedDerivativeOfExpression:operand withRespectTo:variable partial:partial];
    
    ExpressionType(^differentiateSubexpression)(ExpressionType) = ^(ExpressionType subexpression) {
        return [Expression storedDerivativeOfExpression:subexpression withRespectTo:variable partial:partial];
    };
    
    BOOL(^constant)(ExpressionType) = ^(ExpressionType expression) {
        BOOL isConstant;
        if (partial) {
            isConstant = [expression isConstantWithRespectTo:@[variable]];
        } else {
            isConstant = [expression isConstant];
        }
        return isConstant;
    };
    
    if (self.operation==OperationVariable) {
        if ([self.variable equals:variable]) {
            return [DecimalNumber one];
        } else if (partial) {
            return [DecimalNumber zero];
        } else {
            Expression *derivativePlaceholder = [[Expression alloc] init];
            derivativePlaceholder.operation=OperationDerivative;
            derivativePlaceholder.variable=variable;
            derivativePlaceholder.operand=[self copy];
            return derivativePlaceholder;
        }
        
    } else if (constant(self)) {//if partial, only independent variable matters. If not partial, every variable matters. d/dx (lny) is not 0
        derivative = [DecimalNumber zero];
    } else if (self.operation==OperationMultiply) {
        NSArray *constants = [self filterOperands:^(ExpressionType object){
            return constant(object);
        }];
        NSArray *notConstants = [self filterOperands:^(ExpressionType object){
            return (BOOL)!constant(object);
        }];
        if ([constants count]) {
            if (notConstants.count>1) {
                ExpressionType notConstantDerivative = differentiateSubexpression([Expression expressionType:OperationMultiply allOperands:notConstants]);
                derivative = [Expression expressionType:OperationMultiply allOperands:[constants arrayByAddingObject:notConstantDerivative]];
            } else {
                ExpressionType notConstantDerivative = differentiateSubexpression([notConstants lastObject]);
                derivative = [Expression expressionType:OperationMultiply allOperands:[constants arrayByAddingObject:notConstantDerivative]];
            }
        } else {
            if (self.additionalOperands.count>1) {//need to operate on only 2 at a time
                //expressionsToCompile = self.operands.count-1;
                derivative = differentiateSubexpression([self dividedIntoOperationsOfTwoOperands]);
            } else {//only two operands
                //derivative of fg is f'g+fg'
                ExpressionType secondOperand = [self.additionalOperands lastObject];
                ExpressionType firstValue = [Expression expressionType:OperationMultiply operand:operandDerivative additionalOperands:@[secondOperand]];
                ExpressionType secondValue = [Expression expressionType:OperationMultiply operand:operand additionalOperands:@[differentiateSubexpression(secondOperand)]];
                derivative = [Expression expressionType:OperationAdd operand:firstValue additionalOperands:@[secondValue]];
            }
        }
    } else if (self.operation==OperationAdd||self.operation==OperationSubtract) {
        Expression *copy = [self replacedAllOperandsWith:^id(ExpressionType object) {
            return differentiateSubexpression(object);
        }];
        derivative = copy;
    } else if (self.operation==OperationPower) {
        if (self.additionalOperands.count>1) {//cut down
            derivative = differentiateSubexpression([self dividedIntoOperationsOfTwoOperands]);//recurse
        }//now only one additional operand
        else if (constant([self.additionalOperands lastObject])) {//exponent constant
            NumberValue *exponent = [[self.additionalOperands lastObject] numberValue];
            ExpressionType powerDecreased = [Expression expressionForValue:[exponent subtract:[NumberValue one]]];
            ExpressionType toTheDecreasedPower = [Expression expressionType:OperationPower operand:operand additionalOperands:@[powerDecreased]];
            if ([powerDecreased isEqualTo:[DecimalNumber one]]) {
                toTheDecreasedPower=operand;
            }
            ExpressionType exponentExpression = [Expression expressionForValue:exponent];
            ExpressionType baseDerivative = operandDerivative;//chain rule
            NSArray *operands = @[toTheDecreasedPower, baseDerivative];
            if ([baseDerivative isEqualTo:[DecimalNumber one]]) {
                operands = @[toTheDecreasedPower];
            }
            derivative = [Expression expressionType:OperationMultiply operand:exponentExpression additionalOperands:operands];
        } else if (constant(operand)) {//exponent not constant, base constant
            id  <MathExpressionProtocol> base = operand;
            ExpressionType exponent = [self.class multipliedOperands:self.additionalOperands];
            
            ExpressionType exponentPrime = differentiateSubexpression(exponent);
            
            ExpressionType selfCopy = [self copy]; // a^u or e^u
            
            if ([base isEqualTo:[DecimalNumber e]]) {
                derivative = [Expression expressionType:OperationMultiply operand:selfCopy additionalOperands:@[exponentPrime]];
            } else {
                derivative = [Expression expressionType:OperationMultiply operand:selfCopy additionalOperands:@[[Expression expressionType:OperationLn singleOperand:base], exponentPrime]];
            }
        } else {//exponent and base not constant
            //z = t^y, find dz/dx
            //ln(z) = y*ln(t)
            //1/z*dz/dx = dy/dx*ln(t) + 1/t*dt/dx*y
            //dz/dx = t^y * (dy/dx*ln(t) + 1/t*dt/dx*y)
            //in special case z=x^x, dz/dx = x^x * (1*ln(x) + 1/x*1*x)
            ExpressionType base = operand;//t
            ExpressionType exponent = [Expression multipliedOperands:self.additionalOperands];//y
            ExpressionType exponentDeriv = differentiateSubexpression(exponent); //dy/dx
            ExpressionType baseDeriv = differentiateSubexpression(base);//dt/dx
            
            ExpressionType firstProduct = [Expression expressionType:OperationMultiply operand:exponentDeriv additionalOperands:@[[Expression expressionType:OperationLn singleOperand:base]]];//dy/dx * ln(t)
            ExpressionType secondProduct = [Expression expressionType:OperationMultiply operand:[base reciprocal] additionalOperands:@[baseDeriv, exponent]];//1/t*dt/dx*y
            ExpressionType productRule = [Expression expressionType:OperationAdd operand:firstProduct additionalOperands:@[secondProduct]];
            derivative = [Expression expressionType:OperationMultiply operand:[self copy] additionalOperands:@[productRule]];
        }
    } else if (self.operation==OperationDivide) {
        
        if (self.additionalOperands.count>1) {
            derivative=[[self dividedIntoOperationsOfTwoOperands] derivativeWithRespectTo:variable partial:partial];
        } else {
            NSObject <MathExpressionProtocol> * secondOperand = [self.additionalOperands lastObject];
            ExpressionType firstValue = [Expression expressionType:OperationMultiply operand:[self.operand derivativeWithRespectTo:variable partial:partial] additionalOperands:@[secondOperand]];
            ExpressionType secondValue = [Expression expressionType:OperationMultiply operand:self.operand additionalOperands:@[[secondOperand derivativeWithRespectTo:variable partial:partial]]];
            id numerator = [Expression expressionType:OperationAdd operand:firstValue additionalOperands:@[[secondValue makeNegative]]];
            id denominator = [Expression expressionType:OperationMultiply operand:secondOperand additionalOperands:@[secondOperand]];//square
            derivative = [Expression expressionType:OperationMultiply operand:numerator additionalOperands:@[[denominator reciprocal]]];
        }
    } else {
        
        
        //begin unary operations
        ExpressionType derivativeOfOutside;
        
        if (self.operation == OperationSquareRoot) {
            ExpressionType twoSqrtX = [Expression expressionType:OperationMultiply operand:[DecimalNumber two] additionalOperands:@[[self copy]]];
            derivativeOfOutside = [twoSqrtX reciprocal];
        } else if (self.operation==OperationLog) {//log g -> 1/(ln10*g)
            DecimalNumber *naturalLogOfTen = [[DecimalNumber decimalNumberWithString:@"10"] naturalLog];
            Expression *denominator = [Expression expressionType:OperationMultiply operand:naturalLogOfTen additionalOperands:@[operand]];
            derivativeOfOutside = [denominator reciprocal];
        } else if (self.operation==OperationLn) {
            derivativeOfOutside = [operand reciprocal];
        }
        
        //trig
        else if (self.operation==OperationSine) {//cos
            derivativeOfOutside = [Expression expressionType:OperationCosine singleOperand:operand];
        } else if (self.operation==OperationCosine) {//-sin
            derivativeOfOutside = [Expression expressionType:OperationNegative singleOperand:[Expression expressionType:OperationSine singleOperand:operand]];
        } else if (self.operation==OperationTangent) {//sec^2
            derivativeOfOutside = [Expression expressionType:OperationPower operand:[Expression expressionType:OperationSecant singleOperand:operand] additionalOperands:@[[DecimalNumber two]]];
        } else if (self.operation==OperationCotangent) {//-csc^2
            derivativeOfOutside = expressionNegative([Expression expressionType:OperationPower operand:[Expression expressionType:OperationCosecant singleOperand:operand] additionalOperands:@[[DecimalNumber two]]]);
        } else if (self.operation==OperationCosecant) {//-csc cot
            derivativeOfOutside = [Expression expressionType:OperationNegative singleOperand:[Expression expressionType:OperationMultiply allOperands:@[[Expression expressionType:OperationCosecant singleOperand:operand], [Expression expressionType:OperationCotangent singleOperand:operand]]]];
        } else if (self.operation==OperationSecant) {//sec tan
            derivativeOfOutside = [Expression expressionType:OperationMultiply allOperands:@[[Expression expressionType:OperationSecant singleOperand:operand], expressionTangent(operand)]];
        }
        //inverse trig
        else if (self.operation==OperationArcSine) {//1/sqrt(1-f^2)
            ExpressionType operandSquared = [Expression expressionType:OperationPower operand:operand additionalOperands:@[[DecimalNumber two]]];
            ExpressionType inSqrt = [Expression expressionType:OperationAdd operand:[DecimalNumber one] additionalOperands:@[[operandSquared makeNegative]]];
            ExpressionType denominator = expressionSqrt(inSqrt);
            derivativeOfOutside = [denominator reciprocal];
        } else if (self.operation==OperationArcCosine) {//-1/sqrt(1-f^2)
            ExpressionType operandSquared = [Expression expressionType:OperationPower operand:operand additionalOperands:@[[DecimalNumber two]]];
            ExpressionType inSqrt = [Expression expressionType:OperationAdd operand:[DecimalNumber one] additionalOperands:@[[operandSquared makeNegative]]];
            ExpressionType denominator = [Expression expressionType:OperationSquareRoot singleOperand:inSqrt];
            ExpressionType divided = [denominator reciprocal];
            derivativeOfOutside=[Expression expressionType:OperationNegative singleOperand:divided];
            
        } else if (self.operation==OperationArcTangent) {//1/(1+f^2)
            ExpressionType operandSquared = [Expression expressionType:OperationPower operand:operand additionalOperands:@[[DecimalNumber two]]];
            ExpressionType onePlus = [Expression expressionType:OperationAdd operand:[DecimalNumber one] additionalOperands:@[operandSquared]];
            derivativeOfOutside=[onePlus reciprocal];
        } else if (self.operation==OperationArcCotangent) {//-1/(1+f^2)
            ExpressionType operandSquared = [Expression expressionType:OperationPower operand:operand additionalOperands:@[[DecimalNumber two]]];
            ExpressionType onePlus = [Expression expressionType:OperationAdd operand:[DecimalNumber one] additionalOperands:@[operandSquared]];
            ExpressionType divided = [onePlus reciprocal];
            derivativeOfOutside=[Expression expressionType:OperationNegative singleOperand:divided];
        } else if (self.operation==OperationArcSecant) {//1/(|f|sqrt(f^2-1))
            ExpressionType operandSquared = [Expression expressionType:OperationPower operand:operand additionalOperands:@[[DecimalNumber two]]];
            ExpressionType inSqrt = [Expression expressionType:OperationAdd operand:operandSquared additionalOperands:@[[DecimalNumber negativeOne]]];
            ExpressionType denominator = [Expression expressionType:OperationMultiply operand:[Expression expressionType:OperationAbs singleOperand:operand] additionalOperands:@[[Expression expressionType:OperationSquareRoot singleOperand:inSqrt]]];
            ExpressionType divided = [denominator reciprocal];
            derivativeOfOutside=divided;
        } else if (self.operation==OperationArcCosecant) {//-1/(|f|sqrt(f^2-1))
            ExpressionType operandSquared = [Expression expressionType:OperationPower operand:operand additionalOperands:@[[DecimalNumber two]]];
            ExpressionType inSqrt = [Expression expressionType:OperationAdd operand:operandSquared additionalOperands:@[[DecimalNumber negativeOne]]];
            ExpressionType denominator = [Expression expressionType:OperationMultiply operand:[Expression expressionType:OperationAbs operand:operand additionalOperands:nil] additionalOperands:@[[Expression expressionType:OperationSquareRoot operand:inSqrt additionalOperands:nil]]];
            ExpressionType divided = [denominator reciprocal];
            derivativeOfOutside=[Expression expressionType:OperationNegative singleOperand:divided];
        }
        
        //hyperbolic trig
        else if (self.operation==OperationHyperbolicSine) {//cosh
            derivativeOfOutside = [Expression expressionType:OperationHyperbolicCosine singleOperand:operand];
        } else if (self.operation==OperationHyperbolicCosine) {//sinh
            derivativeOfOutside = [Expression expressionType:OperationHyperbolicSine singleOperand:operand];
        } else if (self.operation==OperationHyperbolicTangent) {//1-tanh^2, sech^2
            derivativeOfOutside = [Expression expressionType:OperationPower operand:[Expression expressionType:OperationHyperbolicSecant singleOperand:operand] additionalOperands:@[[DecimalNumber two]]];
        } else if (self.operation==OperationHyperbolicCotangent) {//1-coth^2, -csch^2
            derivativeOfOutside = expressionNegative([Expression expressionType:OperationPower operand:[Expression expressionType:OperationHyperbolicCosecant singleOperand:operand] additionalOperands:@[[DecimalNumber two]]]);
        } else if (self.operation==OperationHyperbolicCosecant) {//-csch coth
            derivativeOfOutside = [Expression expressionType:OperationNegative singleOperand:[Expression expressionType:OperationMultiply allOperands:@[[Expression expressionType:OperationHyperbolicCosecant singleOperand:operand], [Expression expressionType:OperationHyperbolicCotangent singleOperand:operand]]]];
        } else if (self.operation==OperationHyperbolicSecant) {//-sech tanh
            derivativeOfOutside = expressionNegative([Expression expressionType:OperationMultiply allOperands:@[[Expression expressionType:OperationHyperbolicSecant singleOperand:operand], [Expression expressionType:OperationHyperbolicTangent singleOperand:operand]]]);
        }
        //inverse hyperbolic trig
        else if (self.operation==OperationHyperbolicArcSine) {//1/sqrt(1+f^2)
            ExpressionType operandSquared = [Expression expressionType:OperationPower operand:operand additionalOperands:@[[DecimalNumber two]]];
            ExpressionType inSqrt = [Expression expressionType:OperationAdd operand:[DecimalNumber one] additionalOperands:@[operandSquared]];
            ExpressionType denominator = expressionSqrt(inSqrt);
            derivativeOfOutside = [denominator reciprocal];
        } else if (self.operation==OperationHyperbolicArcCosine) {//1/sqrt(f^2-1)
            ExpressionType operandSquared = [Expression expressionType:OperationPower operand:operand additionalOperands:@[[DecimalNumber two]]];
            ExpressionType inSqrt = [Expression expressionType:OperationAdd operand:operandSquared additionalOperands:@[[DecimalNumber negativeOne]]];
            ExpressionType denominator = [Expression expressionType:OperationSquareRoot singleOperand:inSqrt];
            ExpressionType divided = [denominator reciprocal];
            derivativeOfOutside=[Expression expressionType:OperationNegative singleOperand:divided];
            
        } else if (self.operation==OperationHyperbolicArcTangent||self.operation==OperationHyperbolicArcCotangent) {//1/(1-f^2) Same for both tangent and cotangent
            ExpressionType operandSquared = [Expression expressionType:OperationPower operand:operand additionalOperands:@[[DecimalNumber two]]];
            ExpressionType onePlus = [Expression expressionType:OperationAdd operand:[DecimalNumber one] additionalOperands:@[[operandSquared makeNegative]]];
            derivativeOfOutside=[onePlus reciprocal];
        }
        else if (self.operation==OperationHyperbolicArcSecant) {//-1/(|f|sqrt(f^2+1))
            ExpressionType operandSquared = [Expression expressionType:OperationPower operand:operand additionalOperands:@[[DecimalNumber two]]];
            ExpressionType inSqrt = [Expression expressionType:OperationAdd operand:operandSquared additionalOperands:@[[DecimalNumber one]]];
            ExpressionType denominator = [Expression expressionType:OperationMultiply operand:[Expression expressionType:OperationAbs singleOperand:operand] additionalOperands:@[[Expression expressionType:OperationSquareRoot singleOperand:inSqrt]]];
            ExpressionType divided = [[denominator reciprocal] makeNegative];
            derivativeOfOutside=divided;
        } else if (self.operation==OperationHyperbolicArcCosecant) {//-1/(f*sqrt(1-f^2))
            ExpressionType operandSquared = [Expression expressionType:OperationPower operand:operand additionalOperands:@[[DecimalNumber two]]];
            ExpressionType inSqrt = [Expression expressionType:OperationAdd operand:[DecimalNumber one] additionalOperands:@[[operandSquared makeNegative]]];
            ExpressionType denominator = [Expression expressionType:OperationMultiply operand:operand additionalOperands:@[[Expression expressionType:OperationSquareRoot singleOperand:inSqrt]]];
            ExpressionType divided = [denominator reciprocal];
            derivativeOfOutside=[Expression expressionType:OperationNegative singleOperand:divided];
        }
        
        else if (self.operation==OperationCis) {//f'(icos(f)-sin(f))
            ExpressionType negativeSine = expressionNegative(expressionSine(operand));
            ExpressionType icos = [Expression expressionType:OperationMultiply operand:[DecimalNumber i] additionalOperands:@[expressionCosine(operand)]];
            ExpressionType deriv = [Expression expressionType:OperationAdd allOperands:@[icos, negativeSine]];
            derivativeOfOutside = deriv;
        }
        
        else if (self.operation==OperationReciprocal) {
            //d/dx(x^-1) = -1*x^-2 = -(1/x^2)
            ExpressionType operandSquared = [Expression expressionType:OperationPower operand:operand additionalOperands:@[[DecimalNumber two]]];
            derivativeOfOutside = expressionNegative([operandSquared reciprocal]);
        } else if (self.operation==OperationNegative) {
            return expressionNegative(operandDerivative);
        }
        
        else if (self.operation==OperationAbs) {//f = |g| = sqrt(g^2), f' = g/|g|
            Expression *sqrtSquared = [self copy];
            Expression *absDeriv = [Expression expressionType:OperationMultiply allOperands:@[operand, [sqrtSquared reciprocal]]];
            derivativeOfOutside = absDeriv;
        } else {
            NSLog(@"Derivative not supported yet for this type %@", self);
            derivative=[Expression derivativeOf:[self copy] withVariable:variable];
        }
        
        //chain rule
        if (derivativeOfOutside) {
            derivative = [Expression expressionType:OperationMultiply operand:operandDerivative additionalOperands:@[derivativeOfOutside]];
        }
        
        
        //end of unary operations
    }
    
    
    ExpressionType simplified = [derivative simplified];
    NSLog(@"Derivative %@", simplified);
    return simplified;
}

- (ExpressionType)derivativeWithRespectTo:(NSString *)variable {
    ExpressionType alreadyCalculated = [self.derivatives objectForKey:variable];
    if (!alreadyCalculated) {
        alreadyCalculated=[self derivativeWithRespectTo:variable partial:NO];
        if ([self shouldStoreData]) {
            [self.derivatives setObject:alreadyCalculated forKey:variable];
        }
        
    }
    return alreadyCalculated;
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

- (Function2Inputs)numericalDefiniteIntegralWithRespectTo:(NSString *)variable {
    Function myFunction = [self functionWithVariable:variable];
    return ^double (double start, double end) {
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

- (Function2Inputs)definiteIntegralWithRespectTo:(NSString *)variable {
    Function2Inputs definiteIntegral;
    ExpressionType antiderivative = [self antiderivativeWithRespectTo:variable];
    if (!([antiderivative respondsToSelector:@selector(operation)] && [(Expression *)antiderivative operation]==OperationIntegral)) {//not an integral
        Function antidiff = [antiderivative functionWithVariable:variable];
        definiteIntegral = ^double (double start, double end) {
            return antidiff(end)-antidiff(start);
        };
    } else {
        definiteIntegral = [self numericalDefiniteIntegralWithRespectTo:variable];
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
        for (ExpressionType operand in [self allOperands]) {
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
    //uncomment this to make ln|x| look good, but ln|x| cannot be computed
    //if ([self.operand respondsToSelector:@selector(operation)] && [(Expression *)self.operand operation]==OperationAbs) {
    //    return [unary stringByAppendingString:self.operand.display];//%@|%@|, like ln|x|
    //}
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
            display = [[self operandsCombinedBy:@"+"] stringByReplacingOccurrencesOfString:@"+-" withString:@"-"];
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
        //now the hyperbolic trig
        else if (self.operation==OperationHyperbolicCosine) {
            display = [self unaryOperationDisplay:@"cosh"];
        } else if (self.operation==OperationHyperbolicSine) {
            display = [self unaryOperationDisplay:@"sinh"];
        } else if (self.operation==OperationHyperbolicTangent) {
            display = [self unaryOperationDisplay:@"tanh"];
        } else if (self.operation==OperationHyperbolicCotangent) {
            display = [self unaryOperationDisplay:@"coth"];
        } else if (self.operation==OperationHyperbolicCosecant) {
            display = [self unaryOperationDisplay:@"csch"];
        } else if (self.operation==OperationHyperbolicSecant) {
            display = [self unaryOperationDisplay:@"sech"];
        }
        //now the inverse hyperbolic trig
        else if (self.operation==OperationHyperbolicArcCosine) {
            display = [self unaryOperationDisplay:@"acosh"];
        } else if (self.operation==OperationHyperbolicArcSine) {
            display = [self unaryOperationDisplay:@"asinh"];
        } else if (self.operation==OperationHyperbolicArcTangent) {
            display = [self unaryOperationDisplay:@"atanh"];
        } else if (self.operation==OperationHyperbolicArcCotangent) {
            display = [self unaryOperationDisplay:@"acoth"];
        } else if (self.operation==OperationHyperbolicArcCosecant) {
            display = [self unaryOperationDisplay:@"acsch"];
        } else if (self.operation==OperationHyperbolicArcSecant) {
            display = [self unaryOperationDisplay:@"asech"];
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
    } else if (self.operation==OperationPower) {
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
    
    BOOL mutableAndEmpty = [additionalOperands respondsToSelector:@selector(addObject:)]&&(!additionalOperands.count);
    BOOL shouldFilter = ![additionalOperands allObjectsConformToProtocol:@protocol(MathExpressionProtocol)];
    if (mutableAndEmpty) shouldFilter = NO;
    
    if (shouldFilter) {//this might make a copy, so pointers might not work
        additionalOperands = [additionalOperands filter:^(id object) { //filter additional operands to only add the ones which conform to the protocol
            return [object conformsToProtocol:@protocol(MathExpressionProtocol)];
        }];//also, setting to nil still works
    }
    
    _additionalOperands = additionalOperands;
    
    [self hasChanged];
}

- (BOOL)isEqualTo:(Expression *)expression {
    if ([expression isKindOfClass:[self class]]) {
        if (self.operation==OperationVariable && expression.operation==OperationVariable) {
            return [self.variable isEqualToString:expression.variable];
        }
        BOOL sameOperands = self.additionalOperands.count==expression.additionalOperands.count;
        if (!sameOperands) return NO;
        for (int n=0; n<self.additionalOperands.count; n++) {
            ExpressionType myOperand=[self.additionalOperands objectAtIndex:n];
            ExpressionType otherOperand=[expression.additionalOperands objectAtIndex:n];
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
    return [self factors:nil];
}

- (NSMutableSet *)calculateFactors:(MCCancel *)cancel {
    NSMutableSet *factors = [NSMutableSet set];
    if (self.operation==OperationAdd) {//common factors of operands
        ExpressionType oneOperand = self.operand;
        NSSet *factorsOfCompareOperand = [oneOperand factors:cancel];
        for (ExpressionType compareFactor in factorsOfCompareOperand) {
            
            if (cancel.cancelled) return factors;
            BOOL isSharedByAllOperands = [self.additionalOperands allObjectsPass:^(ExpressionType operand) {
                NSSet *factorsOfOperand = [operand factors:cancel];
                return [factorsOfOperand containsExpression:compareFactor];
            }];
            if (isSharedByAllOperands) {
                [factors addObject:compareFactor];
            }
        }
    } else if (self.operation==OperationNegative) {
        ExpressionType operand = self.operand;
        NSSet *thefactors = [operand factors:cancel];
        [factors unionSet:thefactors];
        for (ExpressionType factor in thefactors) {
            ExpressionType negative = [factor makeNegative];
            [factors addObject:negative];
        }
    } else if (self.operation==OperationMultiply) {//all factors of all operands
        for (ExpressionType operand in self.additionalOperands) {
            if (cancel.cancelled) return factors;
            for (ExpressionType factorOfOperand in [operand factors:cancel]) {
                [factors addObject:factorOfOperand];
            }
        }
        for (ExpressionType operandFactor in [self.operand factors:cancel]) {
            [factors addObject:operandFactor];
        }
    } else if (self.operation==OperationReciprocal) {
        for (ExpressionType factorOfOperand in [self.operand factors:cancel]) {
            if (cancel.cancelled) return factors;
            if ([factorOfOperand respondsToSelector:@selector(decimalNumberByDividingBy:)]) {
                DecimalNumber *reciprocal = [[DecimalNumber one] decimalNumberByDividingBy:(DecimalNumber *)factorOfOperand];
                [factors addObject:reciprocal];
            }
        }
        
    } else if (self.operation==OperationSquareRoot) {//only one operand
        ExpressionType operand = self.operand;
        for (ExpressionType factor in [operand factors:cancel]) {
            if (cancel.cancelled) return factors;
            if ([factor isSquare]) {
                [factors addObject:[factor squareRoot]];
            }
        }
    } else if (self.operation==OperationFactorial) {
        ExpressionType operand = self.operand;
        ExpressionType factor = [DecimalNumber two];
        ExpressionType one = [DecimalNumber one];
        while ([operand value]-0.1>[factor value]) {
            [factors addObject:factor];
            factor = [factor add:one cancel:nil];
        }
    }
    [factors addObject:[self copy]];
    return factors;
}

- (NSSet *)factors:(MCCancel *)cancel {
    if (!_factors) {
        
        NSSet *factors;
        @autoreleasepool {
            factors = [self calculateFactors:cancel];
        }
        if ([self shouldStoreData]) {
            _factors=factors;
        }
    }
    return _factors;
}

- (ExpressionType)factorOut:(ExpressionType)factor {
#warning FACTOR_OUT_NEGATIVE
    if (![self.factors containsExpression:factor]) {
        return self;
    }
    if ([self isEqualTo:factor]) {
        return [DecimalNumber one];
    }
    Expression * factored=[self copy];
    if (self.operation==OperationMultiply) {
        BOOL haveTakenOutFactor = NO;
        int index=0;//need index to keep track of which operand you're canceling
        
        NSSet *operandFactors = self.operand.factors;//find operand's factors
        BOOL operandFactorsHasFactor = [operandFactors containsExpression:factor];
        if (operandFactorsHasFactor) {
            haveTakenOutFactor=YES;
            ExpressionType replacementOperand=[self.operand factorOut:factor];
            factored.operand=replacementOperand;
        }
        
        for (ExpressionType operand in self.additionalOperands) {
            if (!haveTakenOutFactor) {
                NSSet *operandFactors = operand.factors;//find operand's factors
                BOOL operandFactorsHasFactor= [operandFactors containsExpression:factor];
                if (operandFactorsHasFactor) {
                    haveTakenOutFactor=YES;
                    ExpressionType replacementOperand=[operand factorOut:factor];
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
        NSArray *newOperands = [self.additionalOperands replaceObjectsWith:^(ExpressionType operand) {
            return [operand factorOut:factor];
        }];
        factored.additionalOperands=newOperands;
        factored.operand = [self.operand factorOut:factor];
    } else if (self.operation==OperationSquareRoot) {
        ExpressionType operand = self.operand;
        ExpressionType squareFactor = [factor square];
        ExpressionType replacementOfFactor = [operand factorOut:squareFactor];
        factored.operand=replacementOfFactor;
        Expression *oneExpression = [Expression expressionForString:@"1"];
        if ([replacementOfFactor isEqualTo:oneExpression]) {
            return oneExpression;
        }
    } else if (self.operation==OperationReciprocal) {
        if ([self isEqualTo:factor]) {
            return [DecimalNumber one];
        } else {
            if ([factor respondsToSelector:@selector(decimalNumberByDividingBy:)]) {
                DecimalNumber *one = [DecimalNumber one];
                DecimalNumber *(^reciprocalMaker)(DecimalNumber *) = ^(DecimalNumber *notReciprocal) {
                    return [one decimalNumberByDividingBy:notReciprocal];
                };
                DecimalNumber *reciprocalOfFactor = reciprocalMaker((DecimalNumber *)factor);
                ExpressionType operandFactoredOut = [self.operand factorOut:reciprocalOfFactor];
                factored.operand=operandFactoredOut;
                if ([operandFactoredOut isEqualTo:[DecimalNumber one]]) {
                    factored=(Expression *)[DecimalNumber one];//reciprocal of 1 is 1
                }
            }
        }
    } else if (self.operation==OperationNegative) {
        if ([factor isKindOfClass:[DecimalNumber class]]&&([(DecimalNumber *)factor doubleValue]<0)) {
            
            factored.operand = [[factored.operand makeNegative] factorOut:[factor makeNegative]];
        } else {
            factored.operand=[factored.operand factorOut:factor];
        }
        
    } else if (self.operation==OperationFactorial) {
        if ([factor isKindOfClass:[Expression class]] && [(Expression *)factor operation]==OperationFactorial) {
            ;
        }
        if ([factor isKindOfClass:[DecimalNumber class]]&&([(DecimalNumber *)factor doubleValue]<[self.operand numberValue].value)) {
            NSMutableArray *factors = [@[] mutableCopy];
            ExpressionType operand = self.operand;
            ExpressionType subfactor = [DecimalNumber two];
            ExpressionType one = [DecimalNumber one];
            while ([operand value]-0.1>[subfactor value]) {
                if (![subfactor isEqualTo:factor]) {
                    [factors addObject:subfactor];
                }
                subfactor = [subfactor add:one cancel:nil];
            }
            [factors addObject:subfactor];
            factored = [Expression expressionType:OperationMultiply allOperands:[factors copy]];
        }
    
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
    } else if ([operation equals:@"cos"]) {
        unaryOperationExpression.operation=OperationCosine;
    } else if ([operation equals:@"cis"]) {
        unaryOperationExpression.operation=OperationCis;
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
    }
    
    //hyperbolic functions
    else if ([operation equals:@"acosh"]) {
        unaryOperationExpression.operation=OperationHyperbolicArcCosine;
    } else if ([operation equals:@"atanh"]) {
        unaryOperationExpression.operation=OperationHyperbolicArcTangent;
    } else if ([operation equals:@"asinh"]) {
        unaryOperationExpression.operation=OperationHyperbolicArcSine;
    } else if ([operation equals:@"csch"]) {
        unaryOperationExpression.operation=OperationHyperbolicCosecant;
    } else if ([operation equals:@"sech"]) {
        unaryOperationExpression.operation=OperationHyperbolicSecant;
    } else if ([operation equals:@"coth"]) {
        unaryOperationExpression.operation=OperationHyperbolicCotangent;
    } else if ([operation equals:@"acsch"]) {
        unaryOperationExpression.operation=OperationHyperbolicArcCosecant;
    } else if ([operation equals:@"asech"]) {
        unaryOperationExpression.operation=OperationHyperbolicArcSecant;
    } else if ([operation equals:@"acoth"]) {
        unaryOperationExpression.operation=OperationHyperbolicArcCotangent;
    } else if ([operation equals:@"tanh"]) {
        unaryOperationExpression.operation=OperationHyperbolicTangent;
    } else if ([operation equals:@"sinh"]) {
        unaryOperationExpression.operation=OperationHyperbolicSine;
    } else if ([operation equals:@"cosh"]) {
        unaryOperationExpression.operation=OperationHyperbolicCosine;
    }
    
    else {
        NSLog(@"Unrecognized operation");
        abort();
    }
    return unaryOperationExpression;
}

- (Root)solveWhenEqualTo:(id<MathExpressionProtocol>)other {
    Expression *subtract = [Expression expressionType:OperationAdd operand:self additionalOperands:@[[other makeNegative]]];
    return [subtract rootWithVariable:[subtract independentVariable]];
}

+ (ExpressionType)expressionForString:(NSString *)expressionString {
    return [self expressionForString:[expressionString pad] withVariables:@[@"x", @"y"]];
}

+ (ExpressionType)expressionForString:(NSString *)expressionString withVariables:(NSArray *)variables {
    if (!expressionString.length) {
        return [DecimalNumber zero];
    }
    if ([expressionString isEqualToString:@"()"]) {
        return [DecimalNumber zero];
    }
    NSString *functionString = expressionString;
    functionString = [functionString stringByReplacingOccurrencesOfString:@"tan(" withString:@"†å˜("];//don't want to accidentally say that tan has variable t (or a)
    functionString = [functionString deleteSubstring:@" "];//spaces get in the way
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
        int farthestToGo=5;//farthest index to search. greatest length of a prefix is 5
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
                return [DecimalNumber decimalNumberWithString:functionString];
            }
        }
        functionString=[@"0" stringByAppendingString:functionString];
    }
    if ([functionString containsString:@"-"] && [functionString occurancesOfString:@"-"]>[functionString occurancesOfString:@"e-"]) {
        
        NSArray *stringsToSubtract = [functionString componentsSeparatedByString:@"-"];
        expression.operation=OperationAdd;
        for (NSString *toSubtract in stringsToSubtract) {
            Expression *subExpressionToSubtract=[Expression expressionForString:toSubtract withVariables:variables];
            if (first) {
                expression.operand=subExpressionToSubtract;
                first=NO;
            } else {
                expression.additionalOperands=[expression.additionalOperands arrayByAddingObject:[subExpressionToSubtract makeNegative]];
            }
        }
        if ([expression.operand isEqualTo:[DecimalNumber zero]]) {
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
            if ([expression.operand isEqualTo:[DecimalNumber one]]) {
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
        DecimalNumber *number = [DecimalNumber i];
        return number;
    } else if ([functionString equals:@"-i"]) {
        DecimalNumber *number = [DecimalNumber negativeI];
        return number;
    } else if ([functionString equals:@"e"]) {
        return [Expression expressionForString:[functionString preRenderForCalculation] withVariables:variables];
    } else if ([functionString containsString:@"e-"]) {
        return [DecimalNumber decimalNumberWithString:functionString];
    }
    functionString=[functionString stringByReplacingOccurrencesOfString:NEGATIVE_FUNCTION withString:@"-"];
    functionString=[functionString stringByReplacingOccurrencesOfString:NEGATIVE withString:@"-"];
    DecimalNumber *doubleNumber = [DecimalNumber decimalNumberWithString:functionString];
    if ([doubleNumber isNotANumber]) {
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

- (Root)inflectionPointWithVariable:(NSString *)variable {
    ExpressionType secondDeriv = [self secondDerivativeWithRespectTo:variable];
    ExpressionType thirdDeriv = [secondDeriv derivativeWithRespectTo:variable];
    Function thirdDerivFunciton = [thirdDeriv functionWithVariable:variable];
    BOOL(^isInflectionPoint)(double) = ^(double x) {//called to check whenever 2nd deriv = 0; checks to make sure 3rd deriv is not zero
        double thirdDerivitaveNumber = thirdDerivFunciton(x);
        BOOL thirdDerivIsNotZero = thirdDerivitaveNumber!=0;
        return thirdDerivIsNotZero;
    };
    Root secondDerivRoots = [secondDeriv rootWithVariable:variable];
    return ^double(double x, Precision precision) {
        double secondDerivZero = secondDerivRoots(x, precision);
        double inflectionPoint = nan("no inflection point");
        BOOL thirdDerivNotZero = isInflectionPoint(secondDerivZero);
        if (!isnan(secondDerivZero) && thirdDerivNotZero) {
            inflectionPoint=secondDerivZero;
        }
        return inflectionPoint;
    };
}

- (void)reverseAllOperands {
    NSMutableArray *allOperands = [[self allOperands] mutableCopy];
    id firstOperand = [allOperands lastObject];
    if (firstOperand) [allOperands removeLastObject];
    self.additionalOperands=[allOperands reverseArray];
    self.operand=firstOperand;
}

@end
