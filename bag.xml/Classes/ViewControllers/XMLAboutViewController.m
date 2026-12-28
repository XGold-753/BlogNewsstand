//
//  XMLAboutViewController.m
//  bag.xml
//
//  Created by XML on 17/05/25.
//  Copyright (c) 2025 D, Mali Coemen. All rights reserved.
//

#import "XMLAboutViewController.h"

@interface XMLAboutViewController ()

@end

@implementation XMLAboutViewController

- (void)viewWillAppear:(BOOL)animated {
    if (iOSVersion >= 6.0 && iOSVersion < 7.0) {
        NSDictionary *titleTextAttributes = @{
                                              UITextAttributeTextColor: [UIColor colorWithRed:200/255.0 green:200/255.0 blue:200/255.0 alpha:1.0],
                                              UITextAttributeTextShadowOffset: [NSValue valueWithUIOffset:UIOffsetMake(0, -1)],
                                              UITextAttributeTextShadowColor: [UIColor blackColor]
                                              };
        [self.navigationController.navigationBar setTitleTextAttributes:titleTextAttributes];
    }
    
    if([XMLUtility isOutdated]) {
        self.updateButton.hidden = NO;
    } else {
        self.updateButton.hidden = YES;
    }
}
- (void)viewDidLoad
{
    [super viewDidLoad];
    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
    
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    // self.navigationItem.rightBarButtonItem = self.editButtonItem;
    if (IS_IPHONE_5) {
        if (iOSVersion >= 6.0 && iOSVersion < 7.0) {
            self.tableView.backgroundView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"A-TableViewBG@R4"]];
        } else if (iOSVersion >= 7.0) {
            self.tableView.backgroundView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"A-TableViewBG-iOS7@R4"]];
        }
        
    } else if (IS_IPHONE_4) {
        if (iOSVersion >= 6.0 && iOSVersion < 7.0) {
            self.tableView.backgroundView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"A-TableViewBG@2x"]];
        } else if (iOSVersion >= 7.0) {
            self.tableView.backgroundView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"A-TableViewBG-iOS7@2x"]];
        }
        
    } else if (IS_IPHONE_3GS) {
        if (iOSVersion >= 6.0 && iOSVersion < 7.0) {
            self.tableView.backgroundView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"A-TableViewBG"]];
        } else {
            // Other iOS versions
        }
    }
    self.versionLabel.text = [NSString stringWithFormat:@"Version %@", appVersion];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"yyyy"];
    
    self.b.text = [NSString stringWithFormat:@"bag.xml :: %@", [formatter stringFromDate:[NSDate date]]];
}

- (IBAction)update:(id)sender {
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"https://bag-xml.com/projects/MobileMali/"]];
}
- (IBAction)bagxml:(id)sender {
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"https://bag-xml.com/"]];
}
- (IBAction)discord:(id)sender {
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"https://discord.bag-xml.com"]];
}

@end
