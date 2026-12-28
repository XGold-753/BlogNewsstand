//
//  XMLAppTabViewController.m
//  bag.xml
//
//  Created by XML on 11/01/26.
//  Copyright (c) 2026 D, Mali Coemen. All rights reserved.
//

#import "XMLAppTabViewController.h"

@interface XMLAppTabViewController ()

@end

@implementation XMLAppTabViewController


- (void)viewWillAppear:(BOOL)animated {
    if (iOSVersion >= 6.0 && iOSVersion < 7.0) {
        NSDictionary *titleTextAttributes = @{
                                              UITextAttributeTextColor: [UIColor colorWithRed:200/255.0 green:200/255.0 blue:200/255.0 alpha:1.0],
                                              UITextAttributeTextShadowOffset: [NSValue valueWithUIOffset:UIOffsetMake(0, -1)],
                                              UITextAttributeTextShadowColor: [UIColor blackColor]
                                              };
        [self.navigationController.navigationBar setTitleTextAttributes:titleTextAttributes];
    }
    [self loadApps];
}

- (void)viewDidLoad {
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(loadApps) name:@"REFRESH" object:nil];
    NSLog(@"load post");
    //Visual
    [self loadApps];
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
    if (iOSVersion >= 6.0 && iOSVersion < 7.0) {
        self.tableView.contentInset = UIEdgeInsetsMake(-3.0f, 0, 0, 0);
    } else if(iOSVersion >= 7.0){
        self.tableView.contentInset = UIEdgeInsetsMake(-2.0f, 0, 0, 0);
    }
    
    [self.tableView reloadData];
}


- (void)loadApps {
    //responder
    NSLog(@"Responder???");
    //dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        XMLAppDelegate *appDelegate = (XMLAppDelegate *)[[UIApplication sharedApplication] delegate];
        NSManagedObjectContext *context = appDelegate.managedObjectContext;
        
        self.apps = [NSMutableArray array];
        
        NSFetchRequest *fetchRequest = [NSFetchRequest fetchRequestWithEntityName:@"App"];
        fetchRequest.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"date" ascending:NO]];
        NSArray *fetchedApps = [context executeFetchRequest:fetchRequest error:nil];
        for(XMLApp *app in fetchedApps) {
            XMLApp *newApp = XMLApp.new;
            
            newApp.appID = [[app valueForKey:@"appID"] intValue];
            newApp.authorID = [[app valueForKey:@"authorID"] intValue];
            
            newApp.appName = [app valueForKey:@"appName"];
            newApp.authorName = [app valueForKey:@"authorName"];
            newApp.date = [app valueForKey:@"date"];
            newApp.desc = [app valueForKey:@"desc"];
            
            float contentWidth = 273.0f;
            
            CGSize textSize = [newApp.desc sizeWithFont:[UIFont systemFontOfSize:16]
                                       constrainedToSize:CGSizeMake(contentWidth, CGFLOAT_MAX)
                                           lineBreakMode:NSLineBreakByWordWrapping];
            
            newApp.desclength = ceilf(textSize.height) + 75;
            
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                NSString *base64String = [[app valueForKey:@"icon"] stringByReplacingOccurrencesOfString:@"data:image/png;base64," withString:@""];
                NSData *imageData = [NSData dataWithBase64EncodedString:base64String];
                dispatch_async(dispatch_get_main_queue(), ^{
                    newApp.appIcon = [UIImage imageWithData:imageData];
                });
            });
            
            newApp.itmlLink = [app valueForKey:@"itmlLink"];
            newApp.publisher = [app valueForKey:@"publisher"];
            newApp.version = [app valueForKey:@"version"];
            
            newApp.minimumVersion = [app valueForKey:@"minimumOSVersion"];
            newApp.patchNotes = [app valueForKey:@"patchNotes"];
            
            newApp.apptype = [[app valueForKey:@"appOrTweak"] boolValue];
            newApp.isMobile = [[app valueForKey:@"isMobile"] boolValue];
            
            newApp.categoryID = [[app valueForKey:@"categoryID"] intValue];
            newApp.categoryName = [app valueForKey:@"categoryName"];
            NSLog(@"how many times?");
            [self.apps addObject:newApp];
        }
        
        dispatch_async(dispatch_get_main_queue(), ^{
            [self buildCategoriesFromApps];
            [self.tableView reloadData];

        });
    //});
    
}

- (void)buildCategoriesFromApps {
    
    NSMutableDictionary *groups = [NSMutableDictionary dictionary];
    NSMutableDictionary *names  = [NSMutableDictionary dictionary];
    
    for (XMLApp *app in self.apps) {
        
        NSNumber *catID = [NSNumber numberWithInt:app.categoryID];
        
        if (![groups objectForKey:catID]) {
            [groups setObject:[NSMutableArray array] forKey:catID];
            [names setObject:app.categoryName forKey:catID];
        }
        
        [[groups objectForKey:catID] addObject:app];
    }
    
    // sort category IDs ascending
    self.sortedCategoryIDs = [[groups allKeys] sortedArrayUsingSelector:@selector(compare:)];
    
    self.appsByCategory = groups;
    self.categoryNames  = names;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 44;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    
    UIView *headerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, tableView.frame.size.width, 44)];
    UIImageView *backgroundImageView = [[UIImageView alloc] initWithFrame:headerView.bounds];
    backgroundImageView.contentMode = UIViewContentModeScaleToFill;
    if (iOSVersion >= 6.0 && iOSVersion < 7.0) {
        backgroundImageView.image = [UIImage imageNamed:@"Felt-Separator"];
        [headerView addSubview:backgroundImageView];
        UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(10, 0, tableView.frame.size.width - 20, 44)];
        label.textColor = [UIColor colorWithRed:67.0/255.0 green:67.0/255.0 blue:67.0/255.0 alpha:1.0];
        
        label.layer.shadowColor = [UIColor colorWithRed:1.0 green:1.0 blue:1.0 alpha:1.0].CGColor;
        label.layer.shadowOffset = CGSizeMake(0, 1);
        label.backgroundColor = [UIColor clearColor];
        label.font = [UIFont boldSystemFontOfSize:18.0];
        [headerView addSubview:backgroundImageView];
        NSNumber *catID = [self.sortedCategoryIDs objectAtIndex:section];
        label.text = [self.categoryNames objectForKey:catID];
        [headerView addSubview:label];
    } else if (iOSVersion >= 7.0) {
        backgroundImageView.image = [UIImage imageNamed:@"felt-separator-ios7"];
        [headerView addSubview:backgroundImageView];
        UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(25, 0, tableView.frame.size.width - 20, 44)];
        label.textColor = [UIColor colorWithRed:0.0/255.0 green:0.0/255.0 blue:9.0/255.0 alpha:1.0];
        

        label.backgroundColor = [UIColor clearColor];
        label.font = [UIFont systemFontOfSize:18.0];
        [headerView addSubview:backgroundImageView];
        NSNumber *catID = [self.sortedCategoryIDs objectAtIndex:section];
        label.text = [self.categoryNames objectForKey:catID];
        [headerView addSubview:label];
    }
    
    
    
    

    return headerView;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    
    return [self.sortedCategoryIDs count];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    
    NSNumber *catID = [self.sortedCategoryIDs objectAtIndex:section];
    NSArray *appsInCategory = (NSArray *)[self.appsByCategory objectForKey:catID];
    return [appsInCategory count];
}


- (UITableViewCell *)tableView:(UITableView *)tableView
         cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    NSNumber *catID = [self.sortedCategoryIDs objectAtIndex:indexPath.section];
    NSArray *appsInCategory = (NSArray *)[self.appsByCategory objectForKey:catID];
    XMLApp *currentApp = [appsInCategory objectAtIndex:indexPath.row];
    
    XMLAPPCELL *cell = [tableView dequeueReusableCellWithIdentifier:@"APP"];
    
    if (indexPath.row % 2 == 1) {
        cell.groundView.backgroundColor = [UIColor colorWithRed:250.0/255.0
                                                               green:250.0/255.0
                                                                blue:250.0/255.0
                                                               alpha:1.0];
    } else {
        cell.groundView.backgroundColor = [UIColor whiteColor];
    }
    
    cell.appIcon.image = currentApp.appIcon;
    cell.title.text = currentApp.appName;
    cell.count.text = [NSString stringWithFormat:@"%ld", (long)indexPath.row + 1];
    cell.spoiler.text =
    [NSString stringWithFormat:@"%@ :: by %@",
     currentApp.version,
     currentApp.authorName];
    
    BOOL isLastRow =
    indexPath.row == [appsInCategory count] - 1;
    cell.separator.hidden = isLastRow;
    
    return cell;
}


- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 81.0;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    NSNumber *catID = self.sortedCategoryIDs[indexPath.section];
    NSArray *appsInCategory = self.appsByCategory[catID];
    
    XMLApp *selectedApp = appsInCategory[indexPath.row];
    
    [self performSegueWithIdentifier:@"to appview" sender:selectedApp];
    
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"to appview"]) {
        
        XMLApp *selectedApp = (XMLApp *)sender;
        
        [((XMLAppViewController *)segue.destinationViewController) setSelectedApp:selectedApp];
    }
}

@end
