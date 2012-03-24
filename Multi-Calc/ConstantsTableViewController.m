//
//  ConstantsTableViewController.m
//  Calculator
//
//  Created by Lee Danilek on 10/7/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "ConstantsTableViewController.h"

@implementation ConstantsTableViewController

- (id)initWithStyle:(UITableViewStyle)style
{
    self = [super initWithStyle:style];
    if (self) {
        [self setModalTransitionStyle:UIModalTransitionStyleFlipHorizontal];
        // Custom initialization
    }
    return self;
}

- (void)didReceiveMemoryWarning
{
    // Releases the view if it doesn't have a superview.
    [super didReceiveMemoryWarning];
    
    // Release any cached data, images, etc that aren't in use.
}

@synthesize delegate;

#pragma mark - View lifecycle

@synthesize constants;

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return YES;
}

- (NSArray *)constantsOrdered
{
    NSArray *outOfOrder = [self.constants allKeys];
    NSArray *inOrder = [outOfOrder sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
    return inOrder;
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    // Return the number of sections.
    return 1;
}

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
        [values addObject:[NSString stringWithFormat:@"%g", [[self.constants objectForKey:variable] doubleValue]]];
    }
    cell.textLabel.text=[titles objectAtIndex:indexPath.row];
    cell.detailTextLabel.text=[values objectAtIndex:indexPath.row];
    //[values release];
    // Configure the cell...
    /*UIFont *font = self.font;
    NSString *constant = [titles objectAtIndex:indexPath.row];
    CGRect movedFrame = CGRectMake(cell.textLabel.frame.origin.x+100, cell.textLabel.frame.origin.y, [constant sizeWithFont:font].width, [constant sizeWithFont:font].height);
    UILabel *movedLabel = [[UILabel alloc] initWithFrame:movedFrame];
    movedLabel.text=constant;
    movedLabel.font=font;
    [cell.contentView addSubview:movedLabel];
    */
    if (![self.delegate isKindOfClass:[ConstantsTableViewController class]]) {
        UILabel *numberLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 20, 10)];
        numberLabel.text=[NSString stringWithFormat:@"%d", indexPath.row+1];
        numberLabel.font=[UIFont fontWithName:@"Courier" size:9];
        [cell.contentView addSubview:numberLabel];
    }
    
    return cell;
}

//@synthesize font;

/*
// Override to support conditional editing of the table view.
- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath
{
    // Return NO if you do not want the specified item to be editable.
    return YES;
}
*/

/*
// Override to support editing the table view.
- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        // Delete the row from the data source
        [tableView deleteRowsAtIndexPaths:[NSArray arrayWithObject:indexPath] withRowAnimation:UITableViewRowAnimationFade];
    }   
    else if (editingStyle == UITableViewCellEditingStyleInsert) {
        // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
    }   
}
*/

/*
// Override to support rearranging the table view.
- (void)tableView:(UITableView *)tableView moveRowAtIndexPath:(NSIndexPath *)fromIndexPath toIndexPath:(NSIndexPath *)toIndexPath
{
}
*/

/*
// Override to support conditional rearranging of the table view.
- (BOOL)tableView:(UITableView *)tableView canMoveRowAtIndexPath:(NSIndexPath *)indexPath
{
    // Return NO if you do not want the item to be re-orderable.
    return YES;
}
*/

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier equals:@"Secrets"]) {
        ConstantsTableViewController *hiddenConstants = segue.destinationViewController;
        hiddenConstants.constants = [self.delegate.delegate hiddenConstants];
        hiddenConstants.delegate=self.delegate;
    } else if ([segue.identifier equals:@"Settings"]) {
        [[[segue.destinationViewController viewControllers] lastObject] setDelegate:self.delegate];
    }
}

#pragma mark - Table view delegate

@synthesize password;

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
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

@end
