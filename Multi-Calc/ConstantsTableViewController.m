//
//  ConstantsTableViewController.m
//  Calculator
//
//  Created by Lee Danilek on 10/7/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "ConstantsTableViewController.h"
#import "Variables.h"
#import "NSString+MathematicAnalyzation.h"

@implementation ConstantsTableViewController

#pragma mark - View lifecycle

@synthesize constants;

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}

- (NSArray *)constantsOrdered
{
    NSArray *outOfOrder = [self.constants allKeys];
    NSArray *inOrder = [outOfOrder sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
    return inOrder;
}

#pragma mark - Table view data source

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    // Return the number of rows in the section.
    return [self.constants count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellIdentifier = @"Cell";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
    }
    
    NSArray *titles=[self constantsOrdered];
    NSMutableArray *values = [[NSMutableArray alloc] init];
    for (NSString *variable in titles) {
        NSNumber *numberValue = [self.constants objectForKey:variable];
        double value = [numberValue doubleValue];
        NSString *displayValue = [NSString displayOfDouble:value];
        [values addObject:displayValue];
    }
    cell.textLabel.text=[titles objectAtIndex:indexPath.row];
    cell.detailTextLabel.text=[values objectAtIndex:indexPath.row];
    if ([self regularConstants]) {
        UILabel *numberLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 20, 10)];
        numberLabel.text=[NSString stringWithFormat:@"%d", indexPath.row+1];
        numberLabel.font=[UIFont fontWithName:@"Courier" size:9];
        [cell.contentView addSubview:numberLabel];
    }
    
    return cell;
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier equals:@"Secrets"]) {
        ConstantsTableViewController *hiddenConstants = segue.destinationViewController;
        hiddenConstants.constants = [Variables hiddenConstants];
    }
}

- (BOOL)regularConstants {
    BOOL regularConstants = [[self.constants objectForKey:@"pi"] isKindOfClass:[NSNumber class]];
    return regularConstants;
}

#pragma mark - Table view delegate

@synthesize password;

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if ([self regularConstants]) {
        int tappedOn = indexPath.row;
        int first = [[self.password objectAtIndex:0] intValue];
        if (self.password.count==2) {
            int second = [[self.password objectAtIndex:1] intValue];
            BOOL alreadyStarted = startedPasswordCorrectly;
            if (alreadyStarted) {
                if (second==tappedOn) {
                    [self performSegueWithIdentifier:@"Secrets" sender:[tableView cellForRowAtIndexPath:indexPath]];
                    startedPasswordCorrectly=NO;
                } else {
                    startedPasswordCorrectly=NO;
                }
            } else {
                if (first==tappedOn) {
                    startedPasswordCorrectly=YES;
                }
            }
        } else if (self.password.count==1) {
            if (first==tappedOn) {
                [self performSegueWithIdentifier:@"Secrets" sender:[tableView cellForRowAtIndexPath:indexPath]];
            }
        }
    }
    UITableViewCell *cell = [tableView cellForRowAtIndexPath:indexPath];
    NSString *value = cell.detailTextLabel.text;
    [Variables setVariable:@"X" toValue:[value analyzeExpression]];
    UIPasteboard *pasteboard = [UIPasteboard pasteboardWithName:PASTEBOARD_NAME create:YES];
    pasteboard.string=cell.textLabel.text;
}

@end
