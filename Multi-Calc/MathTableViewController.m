//
//  MathTableViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/5/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "MathTableViewController.h"

@implementation MathTableViewController

- (NSDictionary *)mathGroups {
    return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Functions", @"Systems", @"Matrices", nil], @"Algebra", [NSArray arrayWithObjects:@"Vectors", @"Proofs", @"Relationships", @"Area", nil], @"Geometry", [NSArray arrayWithObjects:@"Ratios", @"Identities", @"Formulas", nil], @"Trigonometry", nil];
}

- (NSArray *)mathGroupsOrdered {
    return [[[self mathGroups] allKeys] sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
}

- (id)initWithStyle:(UITableViewStyle)style
{
    self = [super initWithStyle:UITableViewStyleGrouped];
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
    self.title=@"Math Reference";
    self.navigationController.toolbarHidden=YES;
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated
{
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
    NSArray *array = [[self mathGroups] allKeys];
    // Return the number of sections.
    return array.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    NSArray *array = [self mathGroupsOrdered];
    NSString *sectionname = [array objectAtIndex:section];
    NSArray *subarray = [[self mathGroups] objectForKey:sectionname];
    // Return the number of rows in the section.
    return subarray.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return [[self mathGroupsOrdered] objectAtIndex:section];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellIdentifier = @"MathGroupCell";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
    }
    NSArray *array = [self mathGroupsOrdered];
    NSString *sectionname = [array objectAtIndex:indexPath.section];
    NSArray *subarray = [[self mathGroups] objectForKey:sectionname];
    NSString *name = [subarray objectAtIndex:indexPath.row];
    
    cell.textLabel.text = name;
    cell.accessoryType=UITableViewCellAccessoryDisclosureIndicator;
    
    // Configure the cell...
    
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

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSString *title = [tableView cellForRowAtIndexPath:indexPath].textLabel.text;
    NSString *sourceTitle = [title stringByAppendingString:@"Reference.html"];
    NSString *path = [[NSBundle mainBundle] pathForResource:sourceTitle ofType:nil];
    NSURL *url = [NSURL fileURLWithPath:path];
    NSString *basePath = [[NSBundle mainBundle] bundlePath];
    NSURL *baseURL = [NSURL fileURLWithPath:basePath];
    NSString *htmlString = [NSString stringWithContentsOfURL:url encoding:NSUTF8StringEncoding error:NULL];
    CGRect screen = [[UIScreen mainScreen] bounds];
    if (self.interfaceOrientation==UIInterfaceOrientationLandscapeLeft||self.interfaceOrientation==UIInterfaceOrientationLandscapeRight) {
        int width = screen.size.height;
        screen.size.height=screen.size.width;
        screen.size.width=width;
    }
    int sizeOfNavBar = self.navigationController.navigationBar.bounds.size.height;
    CGRect webViewFrame = CGRectMake(screen.origin.x, sizeOfNavBar, screen.size.width, screen.size.height-sizeOfNavBar-10);
    UIWebView *webView = [[UIWebView alloc] initWithFrame:webViewFrame];
    webView.contentMode=UIViewContentModeRedraw;
    webView.autoresizingMask=UIViewAutoresizingFlexibleHeight|UIViewAutoresizingFlexibleWidth;
    webView.backgroundColor=[UIColor blackColor];
    [webView loadHTMLString:htmlString baseURL:baseURL];
    
    RotatableViewController *viewController = [[RotatableViewController alloc] init];
    viewController.view.backgroundColor=[UIColor blackColor];
    viewController.title=title;
    [viewController.view addSubview:webView];
    
    [self.navigationController pushViewController:viewController animated:YES];
    
    // Navigation logic may go here. Create and push another view controller.
    /*
      *detailViewController = [[ alloc] initWithNibName:@"." bundle:nil];
     // ...
     // Pass the selected object to the new view controller.
     [self.navigationController pushViewController:detailViewController animated:YES];
     */
}

@end
