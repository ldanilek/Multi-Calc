//
//  MatricesTableViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 8/22/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "MatricesTableViewController.h"
#import "MatrixViewController.h"
#import "MatrixBrain.h"

@interface MatricesTableViewController () <MatrixPicker>

@end

@implementation MatricesTableViewController

@synthesize dataSource=_dataSource;

- (MatrixBrain *)brain {
    if (!_brain) {
        _brain=[[MatrixBrain alloc] init];
    }
    return _brain;
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"Matrix"]) {
        MatrixViewController *vc = segue.destinationViewController;
        vc.brain=self.brain;
        vc.matrixIndex = [(NSIndexPath *)sender row];
    }
}

- (id)initWithStyle:(UITableViewStyle)style
{
    self = [super initWithStyle:style];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.tableView reloadData];
}

- (void)scrollToBottom {
    if (self.brain.matrixCount>5) {
        [self.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:[self.brain matrixCount]-2 inSection:0] atScrollPosition:UITableViewScrollPositionBottom animated:YES];
    }

}

- (void)viewDidLoad
{
    [super viewDidLoad];

    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
 
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    self.navigationItem.rightBarButtonItem = self.editButtonItem;
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}
- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

- (BOOL)shouldAutorotate {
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
    if (self.dataSource) {
        return [self.dataSource matrixCount];
    }
    return [self.brain matrixCount]+1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellIdentifier = @"Cell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
    }
    
    if (self.dataSource) {
        cell.textLabel.text = [self.dataSource nameOfMatrixAtIndex:indexPath.row];
    } else {
        if (indexPath.row==[self.brain matrixCount]) {
            cell.textLabel.text=@"New Matrix";
        }
        // Configure the cell...
        else {
            cell.textLabel.text=[self.brain matrixDisplayAtIndex:indexPath.row];
        }
        cell.accessoryType=UITableViewCellAccessoryDisclosureIndicator;
    }
    
    
    
    return cell;
}


// Override to support conditional editing of the table view.
- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath
{
    // Return NO if you do not want the specified item to be editable.
    return indexPath.row!=[self.brain matrixCount];
}

// Override to support editing the table view.
- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        // Delete the row from the data source
        [self.brain removeMatrixAtIndex:indexPath.row];
        [tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationFade];
    }   
    else if (editingStyle == UITableViewCellEditingStyleInsert) {
        // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
    }   
}


// Override to support rearranging the table view.
- (void)tableView:(UITableView *)tableView moveRowAtIndexPath:(NSIndexPath *)fromIndexPath toIndexPath:(NSIndexPath *)toIndexPath
{
    [self.brain moveMatrixAtIndex:fromIndexPath.row toIndex:toIndexPath.row];
}

// Override to support conditional rearranging of the table view.
- (BOOL)tableView:(UITableView *)tableView canMoveRowAtIndexPath:(NSIndexPath *)indexPath
{
    return indexPath.row!=[self.brain matrixCount];
}


#pragma mark - Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (self.dataSource) {
        [self.dataSource matrixPicker:self pickedMatrixAtIndex:indexPath.row];
    } else {
        if ([[tableView cellForRowAtIndexPath:indexPath].textLabel.text isEqualToString:@"New Matrix"]) {
            [self.brain newMatrix];
        }
        [self performSegueWithIdentifier:@"Matrix" sender:indexPath];
    }
    
}

@end
