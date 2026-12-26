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
    [[UIBarButtonItem appearance] setTitleTextAttributes:@{UITextAttributeTextColor: [UIColor colorWithRed:200/255.0 green:200/255.0 blue:200/255.0 alpha:1.0]}
                                                forState:UIControlStateNormal];
    
    //infer selected paramaters to here
    self.nameLabel.text = self.selectedapp.appName;
    self.extraLabel.text = [NSString stringWithFormat:@"v%@ :: %@", self.selectedapp.version, self.selectedapp.authorName];
    self.appIcon.image = self.selectedapp.appIcon;
    
    if(IS_IPHONE_5) {
        self.tableView.backgroundView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"A-TableViewBG@R4"]];
    } else if(IS_IPHONE_4) {
        self.tableView.backgroundView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"A-TableViewBG@2x"]];
    } else if(IS_IPHONE_3GS) {
        self.tableView.backgroundView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"A-TableViewBG"]];
    }
}

- (void)setSelectedApp:(XMLApp *)app {
    self.selectedapp = app;
    NSLog(@"loaded %@", _selectedapp.appName);
    [self.navigationItem setTitle:self.selectedapp.appName];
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
        cell.vercompat.text = [NSString stringWithFormat:@"Requires: %@", nil];
        cell.devicecompat.text = [NSString stringWithFormat:@"Works with %@", nil]; //unimplemented
        //space
        cell.tweakorapp.text = [NSString stringWithFormat:@"%@", nil];
        cell.typerequirements.text = [NSString stringWithFormat:@"%@", nil];
        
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
        
        cell.patchnoteTitle.text = [NSString stringWithFormat:@"Update Notes (v%@)", nil];
        cell.patchnoteContent.text = [NSString stringWithFormat:@"%@", nil];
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
    
    /*
    if(indexPath.row == 1) {
        [self performSegueWithIdentifier:@"to user" sender:self];
    }*/
}

-(void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender{
    
    //at last, the user...
    if ([segue.identifier isEqualToString:@"to user"]) {
        UINavigationController *navController = (UINavigationController *)segue.destinationViewController;
        XMLUserContentViewController *userVC = (XMLUserContentViewController *)navController.topViewController;
        [userVC setSelectedUser:self.selecteduser];
    }
}

@end
