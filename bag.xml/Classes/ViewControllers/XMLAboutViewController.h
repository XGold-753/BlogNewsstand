//
//  XMLAboutViewController.h
//  bag.xml
//
//  Created by XML on 17/05/25.
//  Copyright (c) 2025 D, Mali Coemen. All rights reserved.
//

#import <UIKit/UIKit.h>

#import "XMLAppDelegate.h"
#import "XMLUtility.h"

@interface XMLAboutViewController : UITableViewController

@property (weak, nonatomic) IBOutlet UILabel *versionLabel;
@property (weak, nonatomic) IBOutlet UIButton *updateButton;

@property (weak, nonatomic) IBOutlet UILabel *b;
@end
