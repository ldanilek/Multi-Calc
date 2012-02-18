//
//  ProgramList.m
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "ProgramList.h"


@implementation ProgramList

@synthesize basic=_basic;
@synthesize conversions=_conversions;
@synthesize programList=_programList;
@synthesize delegate;


- (NSArray *)programList{
    if (!_programList){
        if (_basic) {
            if (_conversions) {
                self.programList = [[NSArray alloc] initWithObjects:@"Temperature", @"Weight", @"Speed", @"Length", @"Pressure", @"Duration", @"Base", nil];
            } else {//basic
                self.programList = [[NSArray alloc] initWithObjects:@"Pythagorean Theorem", @"Quadratic Formula", @"Distance Formula", @"Common Factors", @"Random Number", @"System of Two Equations", @"Work / Rate", @"Permutation/Combination", nil];
            }
        } else {//advanced
            self.programList = [[NSArray alloc] initWithObjects:@"Solve Triangle", @"Gravity", @"Polygon Area",/*@"Code",*/ @"Logarithmic Base Change", @"Function Roots", @"Distance Formula", @"Set Analyze", @"System of Three Equations", @"Function from Roots", @"Plane", @"Vectors", nil];
        }
    }
    return _programList;
}

- (NSString *)description {
    NSString *setting = @"Advanced";
    if (_basic) {
        setting=@"Basic";
        if (_conversions) {
            setting=@"Convert";
        }
    }
    return [NSString stringWithFormat:@"%@ Program List: %@", setting, _programList];
}

- (id)initWithStyle:(UITableViewStyle)style
{
    self = [super initWithStyle:style];
    if (self) {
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

#pragma mark - View lifecycle


- (void)viewDidLoad
{
    UIBarButtonItem *menuButton = [[UIBarButtonItem alloc] initWithTitle:@"Menu" style:UIBarButtonItemStyleBordered target:self.delegate action:@selector(dismissModalViewControllerAnimated:)];
    self.navigationItem.leftBarButtonItem = menuButton;
    //[menuButton release];
    
    
    [super viewDidLoad];

    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
 
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    //self.navigationItem.rightBarButtonItem = self.editButtonItem;
}

- (void)viewDidUnload
{
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}

- (void)viewWillAppear:(BOOL)animated
{
    if (self.basic) {
        if (_conversions) {
            self.title = @"Convert";
        } else {
            self.title = @"Simple Programs";
        }
        self.tableView.backgroundColor = [UIColor colorWithRed:.529 green:.915 blue:1 alpha:1];
        self.tableView.separatorColor = [UIColor colorWithRed:0 green:0 blue:1 alpha:1];
    } else {
        self.title = @"Advanced Programs";
        self.tableView.backgroundColor = [UIColor colorWithRed:0 green:0 blue:.8 alpha:1];
        self.tableView.separatorColor = [UIColor colorWithRed:0 green:0 blue:1 alpha:1];
    }
    if (self.navigationController.navigationBar.barStyle == UIBarStyleDefault) {
        [UIApplication sharedApplication].statusBarStyle=UIStatusBarStyleDefault;
    }
    [self.delegate.delegate setCurrentViewController:(UIViewController <CalculatorViewControllerDelegate> *)self];
    [super viewWillAppear:animated];
}


- (void)viewWillDisappear:(BOOL)animated
{
    [UIApplication sharedApplication].statusBarStyle=UIStatusBarStyleBlackOpaque;
    if (!_conversions) {
        self.title = @"Programs";
    }
    [super viewWillDisappear:animated];
}

- (void)viewDidDisappear:(BOOL)animated
{
    
    [super viewDidDisappear:animated];
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return YES;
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
    return self.programList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellIdentifier = @"ProgramListCell";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
    }
    
    // Configure the cell...
    cell.textLabel.text = [self.programList objectAtIndex:indexPath.row];
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;

    if (_basic) {
        cell.textLabel.textColor = [UIColor colorWithRed:0 green:0 blue:.7 alpha:1];
    } else {
        cell.textLabel.textColor = [UIColor whiteColor];
    }
    
    return cell;
}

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


// Override to support rearranging the table view.
- (void)tableView:(UITableView *)tableView moveRowAtIndexPath:(NSIndexPath *)fromIndexPath toIndexPath:(NSIndexPath *)toIndexPath
{
}


/*
// Override to support conditional rearranging of the table view.
- (BOOL)tableView:(UITableView *)tableView canMoveRowAtIndexPath:(NSIndexPath *)indexPath
{
    // Return NO if you do not want the item to be re-orderable.
    return YES;
}
*/
/*
#define TUTORIALDONE @"ProgramListTutorialDone"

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

#pragma mark - Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSString *programName = [_programList objectAtIndex:indexPath.row];
    ProgramViewController *pvc = [[ProgramViewController alloc] initWithProgramName:programName delegate:(id <ProgramBrainDelegateProtocol, DurationConvertDelegateProtocol>)self.delegate];
    [self.delegate.delegate setCurrentViewController:(UIViewController <CalculatorViewControllerDelegate> *)pvc];
    pvc.supportsBlocks=[self.delegate supportsBlocks];
    BOOL basicstuff = self.basic;
    pvc.basic = basicstuff;
    BOOL convertStuff = self.conversions;
    pvc.convert=convertStuff;
    pvc.calculationDelegate=(id <ProgramBrainDelegateProtocol, DurationConvertDelegateProtocol>)self.delegate;
    [self.navigationController pushViewController:pvc animated:YES];
    //[pvc release];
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
