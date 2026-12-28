//
//  XMLAppViewController.m
//  bag.xml
//
//  Created by XML on 10/01/26.
//  Copyright (c) 2026 D, Mali Coemen. All rights reserved.
//


/*FORGOT APP DOCUMENTATION
 THESE PARAMS EXIST
 
 @interface XMLApp : NSObject
 
 @property int appID;

 @property NSString *appName;

 @property NSString *date;

 @property NSString *icon;
 @property UIImage *appIcon;
 @property NSString *itmlLink;
 @property NSString *publisher;
 @property NSString *version;
 
 
 
 */


#import "XMLAppViewController.h"

@interface XMLAppViewController ()

@end

@implementation XMLAppViewController


- (void)viewDidLoad
{
    [super viewDidLoad];
    if (iOSVersion >= 6.0 && iOSVersion < 7.0) {
        [[UIBarButtonItem appearance] setTitleTextAttributes:@{UITextAttributeTextColor: [UIColor colorWithRed:200/255.0 green:200/255.0 blue:200/255.0 alpha:1.0]}
                                                    forState:UIControlStateNormal];
    }
    
    
    //infer selected paramaters to here
    self.nameLabel.text = self.selectedapp.appName;
    self.extraLabel.text = [NSString stringWithFormat:@"v%@ :: %@", self.selectedapp.version, self.selectedapp.authorName];
    self.appIcon.image = self.selectedapp.appIcon;
    
    if(self.selectedapp.isMobile == YES) {
        self.devices = @"iPhone & iPod Touch";
    } else {
        self.devices = @"iPad";
    }
    
    if(self.selectedapp.apptype == YES) {
        self.type = @"Installable Application";
        self.requirement = @"Requires AppSync Unified";
    } else {
        self.type = @"System Tweak";
        self.requirement = @"Check Requirements in Cydia";
    }
    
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
}

- (void)setSelectedApp:(XMLApp *)app {
    self.selectedapp = app;
    NSLog(@"loaded %@", _selectedapp.appName);
    [self.navigationItem setTitle:self.selectedapp.appName];
    //now i know why it doesnt work
    XMLAppDelegate *appDelegate = (XMLAppDelegate *)[[UIApplication sharedApplication] delegate];
    NSManagedObjectContext *context = appDelegate.managedObjectContext;
    
    NSFetchRequest *fetchRequest = [NSFetchRequest fetchRequestWithEntityName:@"User"];
    
    // Assuming userID is an NSNumber or integer attribute
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"userID == %d", self.selectedapp.authorID];
    [fetchRequest setPredicate:predicate];
    [fetchRequest setFetchLimit:1];
    NSArray *results = [context executeFetchRequest:fetchRequest error:nil];
    
    if (results.count > 0) {
        NSManagedObject *user = results[0];
        
        XMLUser *authorIndeed = [XMLUser new];
        authorIndeed.userID = [user valueForKey:@"userID"];
        authorIndeed.username = [user valueForKey:@"username"];
        authorIndeed.displayName = [user valueForKey:@"displayName"];
        authorIndeed.verified = [user valueForKey:@"verified"];
        
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            NSString *base64String = [[user valueForKey:@"avatar"] stringByReplacingOccurrencesOfString:@"data:image/png;base64," withString:@""];
            NSData *imageData = [NSData dataWithBase64EncodedString:base64String];
            dispatch_async(dispatch_get_main_queue(), ^{
                authorIndeed.avatar = [UIImage imageWithData:imageData];
                if (self.isViewLoaded) {
                    [self.tableView reloadData];
                }
            });
        });
        self.selecteduser = authorIndeed;
        
        
    } else {
        NSLog(@"UFetchError");
    }
    
    NSLog(@"se %i %@", self.selectedapp.authorID, self.selectedapp
          .authorName);
}

//the DL (not the down low)
- (IBAction)pressed:(id)sender {
    NSLog(@"dl button pressed");
    NSURL *actionLink = [NSURL URLWithString:self.selectedapp.itmlLink];
    NSLog(@"link he come to town %@", actionLink);
    [[UIApplication sharedApplication] openURL:actionLink];
}


//Sections need to be re-done

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 4;
}//static nonsectioned


//test

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row == 0) {
        return self.selectedapp.desclength;
    } else if (indexPath.row == 1) {
        return 141.0;
    } else if(indexPath.row == 2) {
        return 128.0;
    } else if(indexPath.row == 3) {
        return 71.0;
    }
    return 71.0;
}



#pragma mark usercells

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row == 0) {
        [tableView registerNib:[UINib nibWithNibName:@"XMLTextContentCell" bundle:nil] forCellReuseIdentifier:@"Content"];
        XMLPostContent* cell = [tableView dequeueReusableCellWithIdentifier:@"Content"];
        [cell.textContent setText:self.selectedapp.desc];
        
        CGRect frame = cell.textContent.frame;
        frame.size.height = cell.contentView.bounds.size.height - frame.origin.y;
        cell.textContent.frame = frame;
        
        cell.textContent.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        cell.textContent.scrollEnabled = NO;
        return cell;
    } else if (indexPath.row == 1) {
        static NSString *cellIdentifier = @"detail";
        XMLMiscAppInfoCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
        /*
         types
         @property (weak, nonatomic) IBOutlet UILabel *devicecompat;
         @property (weak, nonatomic) IBOutlet UILabel *vercompat;
         
         @property (weak, nonatomic) IBOutlet UILabel *typerequirements;
         @property (weak, nonatomic) IBOutlet UILabel *tweakorapp;
         */
        //iPhone and iPod Touch = mobile
        //compat missing
        //app type missing
        
        
        //Device type 1 = mobile, app type 1 Not to mistake with other types means application and no substrate tweak
        
        //backend ill add these keys: mobile / ipad, bool.  app type bool between tweak and app. compat js what it R E Q U I R E S! ! ! ! ! ! ! !  ! ! !  ! ! ! !  alr
        cell.vercompat.text = [NSString stringWithFormat:@"Requires: iOS %@", self.selectedapp.minimumVersion];
        cell.devicecompat.text = [NSString stringWithFormat:@"Works with %@", self.devices]; //unimplemented
        //space
        cell.tweakorapp.text = [NSString stringWithFormat:@"%@", self.type];
        cell.typerequirements.text = [NSString stringWithFormat:@"%@", self.requirement];
        
        return cell;

        /*
         
         Im done ofmg
         
         new
         @property NSString *patchNotes;
         @property NSString *minimumVersion;
         
         @property bool apptype;
         @property bool isMobile;
         */
    } else if (indexPath.row == 2) {
        static NSString *cellIdentifier = @"newfeatures";
        XMLUpdateNewsTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
        
        cell.patchnoteTitle.text = [NSString stringWithFormat:@"Update Notes (v%@)", self.selectedapp.version];
        cell.patchnoteContent.text = [NSString stringWithFormat:@"%@", self.selectedapp.patchNotes];
        return cell;
        
        
    } else if (indexPath.row == 3) {
        static NSString *cellIdentifier = @"Userinfo";
        XMLUserTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
        
        
        //author infer
        cell.thicklabel.text = self.selecteduser.displayName;
        cell.a.image = self.selecteduser.avatar;
        cell.t.text = [NSString stringWithFormat:@"by %@ :: %@", self.selecteduser.username, self.selectedapp.date];
        //xthinlabel thicklabel und avatar
        return cell;
    }
    
    return nil;
}



//row will be changed, row.1 is not the user row forever
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    if(indexPath.row == 3) {
        [self performSegueWithIdentifier:@"to-user" sender:self];
    }
}

-(void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender{
    
    //at last, the user...
    if ([segue.identifier isEqualToString:@"to-user"]) {
        UINavigationController *navController = (UINavigationController *)segue.destinationViewController;
        XMLUserContentViewController *userVC = (XMLUserContentViewController *)navController.topViewController;
        [userVC setSelectedUser:self.selecteduser];
    }
}

@end
