//
//  ConstantsTableViewController.m
//  Calculator
//
//  Created by Lee Danilek on 10/7/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "ConstantsTableViewController.h"
#import "MultiCalcAppDelegate.h"

@implementation ConstantsTableViewController

/*#define TUTORIALDONE @"ConstantsTutorialDone"

- (UIView *)tutorialView
{
    UIView *tutorialView = nil;
    
    if (![[NSUserDefaults standardUserDefaults] valueForKey:TUTORIALDONE]) {
        
        CGRect rect = self.view.bounds;
        rect.origin.x+=10;
        rect.origin.y+=10;
        rect.size.width-=20;
        rect.size.height-=20;
        tutorialView = [[UIView alloc] initWithFrame:rect];
        rect.origin.x+=5;
        rect.origin.y+=5;
        rect.size.width-=10;
        rect.size.height-=10;
        
        UITextView *textView = [[UITextView alloc] initWithFrame:rect];
        textView.text = @"This is the menu. It is organized with generic calculators on top, organised by complexity, and specialized programs below, also organized by complexity. Tap to access a calculator.";
        tutorialView.backgroundColor = [UIColor colorWithWhite:1 alpha:.4];
        
        [tutorialView addSubview:textView];
        
    }
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:TUTORIALDONE];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    return tutorialView;
}*/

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

- (void)viewDidLoad
{
    if ([self.delegate isKindOfClass:[ConstantsTableViewController class]]) {
        self.title=@"Secrets";
    } else {
        self.title = @"Constants";
    }
    UIBarButtonItem *button = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self.delegate action:@selector(dismissModalViewControllerAnimated:)];
    self.navigationItem.leftBarButtonItem = button;
    //[button release];
    
    self.navigationController.navigationBar.barStyle=UIBarStyleBlack;
    
    [super viewDidLoad];

    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
 
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    // self.navigationItem.rightBarButtonItem = self.editButtonItem;
}

- (void)viewDidUnload
{
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
}

@synthesize constants;

- (void)viewDidDisappear:(BOOL)animated
{
    [super viewDidDisappear:animated];
}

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
                ConstantsTableViewController *hiddenConstantsvc = [[ConstantsTableViewController alloc] init];
                hiddenConstantsvc.constants = [[(MultiCalcAppDelegate *)[[UIApplication sharedApplication]delegate] mainMenu] hiddenConstants];
                hiddenConstantsvc.modalTransitionStyle=UIModalTransitionStyleCrossDissolve;
                hiddenConstantsvc.delegate=self;
                UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:hiddenConstantsvc];
                [self presentModalViewController:nav animated:YES];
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
        //int second = [[self.password objectAtIndex:1] intValue];
        //BOOL alreadyStarted = startedPasswordCorrectly;
        /*if (alreadyStarted) {
            if (second==tappedOn) {
                ConstantsTableViewController *hiddenConstantsvc = [[ConstantsTableViewController alloc] init];
                hiddenConstantsvc.constants = [[(CalculatorAppDelegate *)[[UIApplication sharedApplication]delegate] mainMenu] hiddenConstants];
                hiddenConstantsvc.modalTransitionStyle=UIModalTransitionStyleCrossDissolve;
                hiddenConstantsvc.delegate=self;
                UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:hiddenConstantsvc];
                [self presentModalViewController:[nav autorelease] animated:YES];
                startedPasswordCorrectly=NO;
            } else {
                startedPasswordCorrectly=NO;
            }
        } else {*/
            if (first==tappedOn) {
                ConstantsTableViewController *hiddenConstantsvc = [[ConstantsTableViewController alloc] init];
                hiddenConstantsvc.constants = [[(MultiCalcAppDelegate *)[[UIApplication sharedApplication]delegate] mainMenu] hiddenConstants];
                hiddenConstantsvc.modalTransitionStyle=UIModalTransitionStyleCrossDissolve;
                hiddenConstantsvc.delegate=self;
                UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:hiddenConstantsvc];
                [self presentModalViewController:nav animated:YES];
                //startedPasswordCorrectly=NO;
            }
        //}
    }
    
    // Navigation logic may go here. Create and push another view controller.
    /*
     <#DetailViewController#> *detailViewController = [[<#DetailViewController#> alloc] initWithNibName:@"<#Nib name#>" bundle:nil];
     // ...
     // Pass the selected object to the new view controller.
     [self.navigationController pushViewController:detailViewController animated:YES];
     [detailViewController release];
     */
}

@end
