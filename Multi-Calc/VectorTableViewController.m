//
//  VectorTableViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 10/13/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "VectorTableViewController.h"
#import "VectorBrain.h"
#import "VectorViewController.h"

@interface VectorTableViewController ()

@property (nonatomic, strong) VectorBrain *brain;

@end

@implementation VectorTableViewController

@synthesize pickingVector=_pickingVector;
@synthesize vectorIndexNotPickable=_vectorIndexNotPickable;
@synthesize delegate=_delegate;

- (VectorBrain *)brain {
    if (!_brain) {
        _brain=[[VectorBrain alloc] init];
    }
    return _brain;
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
    [self.tableView reloadData];
}

- (void)cancelPicking {
    [self.delegate cancelVectorPicker:self];
}

- (void)viewDidLoad
{
    [super viewDidLoad];

    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
 
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    if (self.pickingVector) {
        self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel target:self action:@selector(cancelPicking)];
    } else {
        self.navigationItem.rightBarButtonItem = self.editButtonItem;
    }
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [self.brain vectorCount]+1-2*self.pickingVector;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellIdentifier = @"Cell";
    UITableViewCell *cell;
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
    }
    
    if (indexPath.row==[self.brain vectorCount]) {
        cell.textLabel.text=@"New Vector";
    } else {
        unsigned int row = indexPath.row;
        if (self.pickingVector) {
            if (self.vectorIndexNotPickable<=row) {
                row++;
            }
        }
        cell.textLabel.text=[self.brain vectorDisplay:row];
    }
    cell.accessoryType=UITableViewCellAccessoryDisclosureIndicator;
    if (self.pickingVector) {
        cell.accessoryType=UITableViewCellAccessoryNone;
    }
    // Configure the cell...
    
    return cell;
}

// Override to support conditional editing of the table view.
- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath
{
    // Return NO if you do not want the specified item to be editable.
    return indexPath.row!=[self.brain vectorCount];
}

// Override to support editing the table view.
- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        // Delete the row from the data source
        [self.brain deleteVector:indexPath.row];
        [tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationFade];
        
    }   
    else if (editingStyle == UITableViewCellEditingStyleInsert) {
        // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
    }   
}

// Override to support rearranging the table view.
- (void)tableView:(UITableView *)tableView moveRowAtIndexPath:(NSIndexPath *)fromIndexPath toIndexPath:(NSIndexPath *)toIndexPath
{
    [self.brain moveVector:fromIndexPath.row toIndex:toIndexPath.row];
}

// Override to support conditional rearranging of the table view.
- (BOOL)tableView:(UITableView *)tableView canMoveRowAtIndexPath:(NSIndexPath *)indexPath
{
    // Return NO if you do not want the item to be re-orderable.
    return indexPath.row!=[self.brain vectorCount];
}


- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    VectorViewController *destination = segue.destinationViewController;
    destination.brain=self.brain;
    destination.vectorIndex=[sender row];
}

#pragma mark - Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.row==[self.brain vectorCount]) {
        [self.brain newVector];
    }
    if (self.pickingVector) {
        unsigned int row = indexPath.row;
        if (self.vectorIndexNotPickable<=row) {
            row++;
        }
        [self.delegate vectorPicker:self pickedVector:row];
    } else {
        [self performSegueWithIdentifier:@"Vector" sender:indexPath];
    }
    
    // Navigation logic may go here. Create and push another view controller.
    /*
     <#DetailViewController#> *detailViewController = [[<#DetailViewController#> alloc] initWithNibName:@"<#Nib name#>" bundle:nil];
     // ...
     // Pass the selected object to the new view controller.
     [self.navigationController pushViewController:detailViewController animated:YES];
     */
}

@end
