//
//  XMLAppViewController.h
//  bag.xml
//
//  Created by XML on 10/01/26.
//  Copyright (c) 2026 D, Mali Coemen. All rights reserved.
//

#import <UIKit/UIKit.h>

#import "XMLPost.h"
#import "XMLUser.h"
#import "XMLApp.h"

#import "XMLUserTableViewCell.h"
#import "XMLPostContent.h"
#import "XMLAppViewController.h"
#import "XMLMiscAppInfoCell.h"
#import "XMLUpdateNewsTableViewCell.h"

#import "XMLAppDelegate.h"
#import "XMLUtility.h"

#import "XMLUserContentViewController.h"


@interface XMLAppViewController : UITableViewController

- (void)setSelectedApp:(XMLApp *)app;

@property XMLApp *selectedapp;
@property XMLUser *selecteduser;
@property (weak, nonatomic) IBOutlet UILabel *nameLabel;
@property (weak, nonatomic) IBOutlet UIImageView *appIcon;
@property (weak, nonatomic) IBOutlet UILabel *extraLabel;
@property (weak, nonatomic) IBOutlet UIButton *actionButton;

@property NSString *devices;
@property NSString *type;
@property NSString *requirement;
@end
