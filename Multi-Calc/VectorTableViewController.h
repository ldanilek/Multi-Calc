//
//  VectorTableViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 10/13/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol VectorPickerDelegate;

@protocol VectorPicker <NSObject>

@property (nonatomic) unsigned int vectorIndexNotPickable;
@property (nonatomic) BOOL pickingVector;
@property (nonatomic, weak) id <VectorPickerDelegate> delegate;

@end

@protocol VectorPickerDelegate <NSObject>

- (void)cancelVectorPicker:(id <VectorPicker>)picker;
- (void)vectorPicker:(id <VectorPicker>)picker pickedVector:(unsigned int)vectorIndex;

@end

@interface VectorTableViewController : UITableViewController <VectorPicker> //presents all vectors for browsing and can also be presented for picking a vector

@end
