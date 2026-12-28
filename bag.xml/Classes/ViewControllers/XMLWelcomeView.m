//
//  XMLWelcomeView.m
//  bag.xml
//
//  Created by DFN-CRV3264 on 28/12/26.
//  Copyright (c) 2026 Defne Coemen. All rights reserved.
//

#import "XMLWelcomeView.h"

@interface XMLWelcomeView ()

@end

@implementation XMLWelcomeView


- (void)viewDidLoad
{
    [super viewDidLoad];
    
    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
    
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    // self.navigationItem.rightBarButtonItem = self.editButtonItem;
}



- (IBAction)oobeDismissalInitCall:(id)sender {
    [self endOOBE];
}


- (void)endOOBE {
    [self dismissModalViewControllerAnimated:YES];
}
@end
