//
//  XMLPostsViewController.m
//  bag.xml
//
//  Created by XML on 14/05/25.
//  Copyright (c) 2025 D, Mali Coemen. All rights reserved.
//

#import "XMLPostsViewController.h"

@interface XMLPostsViewController ()

@end

@implementation XMLPostsViewController

- (void)viewWillAppear:(BOOL)animated {
    if (iOSVersion >= 6.0 && iOSVersion < 7.0) {
        NSDictionary *titleTextAttributes = @{
                                              UITextAttributeTextColor: [UIColor colorWithRed:200/255.0 green:200/255.0 blue:200/255.0 alpha:1.0],
                                              UITextAttributeTextShadowOffset: [NSValue valueWithUIOffset:UIOffsetMake(0, -1)],
                                              UITextAttributeTextShadowColor: [UIColor blackColor]
                                              };
        [self.navigationController.navigationBar setTitleTextAttributes:titleTextAttributes];
    }
    [self loadPosts];
}

- (void)viewDidLoad {
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(loadPosts) name:@"REFRESH" object:nil];
    NSLog(@"load post");
    //Visual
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
    if(VERSION_MIN(@"6.0")) {
        self.tableView.contentInset = UIEdgeInsetsMake(-3.0f, 0, 0, 0);
    } else if(VERSION_MIN(@"7.0")){self.tableView.contentInset = UIEdgeInsetsMake(-2.0f, 0, 0, 0);}
    
    [self.tableView reloadData];
}

- (void)loadPosts {
    NSLog(@"load post");
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        XMLAppDelegate *appDelegate = (XMLAppDelegate *)[[UIApplication sharedApplication] delegate];
        NSManagedObjectContext *context = appDelegate.managedObjectContext;
        
        NSMutableArray *loadedPosts = [NSMutableArray array];
        
        NSFetchRequest *fetchRequest = [NSFetchRequest fetchRequestWithEntityName:@"Post"];
        fetchRequest.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"date" ascending:NO]];
        
        NSArray *fetchedPosts = [context executeFetchRequest:fetchRequest error:nil];
        
        for (NSManagedObject *post in fetchedPosts) {
            if ([[post valueForKey:@"isFeatured"] boolValue] == YES) {
                continue;
            }

            XMLPost *newPost = XMLPost.new;
            
            newPost.title = [post valueForKey:@"title"];
            newPost.date = [post valueForKey:@"date"];
            newPost.text = [post valueForKey:@"text"];
            newPost.summary = [post valueForKey:@"summary"];
            newPost.authorName = [post valueForKey:@"authorName"];
            
            newPost.isFeatured = [[post valueForKey:@"isFeatured"] boolValue];
            newPost.isNew = [[post valueForKey:@"isNew"] boolValue];
            newPost.justShowOff = [[post valueForKey:@"justShowOff"] boolValue];

            
            newPost.type = [[post valueForKey:@"type"] intValue];
            newPost.postID = [[post valueForKey:@"postID"] intValue];
            newPost.authorID = [[post valueForKey:@"author"] intValue];
            
            newPost.categoryID = [[post valueForKey:@"categoryID"] intValue];
            newPost.categoryName = [post valueForKey:@"categoryName"];
            
            float contentWidth = 273.0f;
            
            CGSize textSize = [newPost.text sizeWithFont:[UIFont systemFontOfSize:16]
                                       constrainedToSize:CGSizeMake(contentWidth, CGFLOAT_MAX)
                                           lineBreakMode:NSLineBreakByWordWrapping];
            
            newPost.tCH = ceilf(textSize.height) + 75;
            
            [loadedPosts addObject:newPost];
        }
        
        dispatch_async(dispatch_get_main_queue(), ^{
            self.posts = loadedPosts;
            [self buildCategoriesFromPosts];
            [self.tableView reloadData];
        });
    });
}
//lets say we also want to create an XMLUser property. we do have newPost.authorID, and in the keychain under the User entity you can fetch the user with the id. Well, go ahead and implement that.


- (void)buildCategoriesFromPosts {
    
    NSMutableDictionary *groups = [NSMutableDictionary dictionary];
    NSMutableDictionary *names  = [NSMutableDictionary dictionary];
    
    for (XMLPost *post in self.posts) {
        
        NSNumber *catID = [NSNumber numberWithInt:post.categoryID];
        
        if (![groups objectForKey:catID]) {
            [groups setObject:[NSMutableArray array] forKey:catID];
            [names setObject:post.categoryName forKey:catID];
        }
        
        [[groups objectForKey:catID] addObject:post];
    }
    
    // sort category IDs ascending
    self.sortedCategoryIDs = [[groups allKeys] sortedArrayUsingSelector:@selector(compare:)];
    
    self.postsByCategory = groups;
    self.categoryNames  = names;
}

/*- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    XMLPost *currentPost = self.posts[indexPath.row];
    if(currentPost.justShowOff == NO) {
        //prepare for segue to post view.
        [self performSegueWithIdentifier:@"to postview" sender:self];
        [self.tableView deselectRowAtIndexPath:indexPath animated:YES];
    }
}*/


- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSNumber *catID = self.sortedCategoryIDs[indexPath.section];
    NSArray *postsInCategory = self.postsByCategory[catID];
    
    XMLPost *currentPost = postsInCategory[indexPath.row];
    if (currentPost.justShowOff == NO) {
        [self performSegueWithIdentifier:@"to postview" sender:currentPost]; //wtf?!?!?!!??!!?!?!?!?!?!?!!? why why check for justshowoff if we already disabled it fuck this im leaving this in nonetheless...
        [tableView deselectRowAtIndexPath:indexPath animated:YES];
    }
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
    NSArray *postsInCategory = (NSArray *)[self.postsByCategory objectForKey:catID];
    return [postsInCategory count];
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIdentifier = @"Cell";
    XMLPostCell *godahCell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    
    godahCell.backgroundColor = [UIColor clearColor];
    if (indexPath.row < self.posts.count) {
        
        if (indexPath.row % 2 == 1) {
            godahCell.groundView.backgroundColor = [UIColor colorWithRed:250.0/255.0
                                                                   green:250.0/255.0
                                                                    blue:250.0/255.0
                                                                   alpha:1.0];
        } else {
            godahCell.groundView.backgroundColor = [UIColor whiteColor];
        }
        
        NSNumber *catID = [self.sortedCategoryIDs objectAtIndex:indexPath.section];
        NSArray *postsInCategory = (NSArray *)[self.postsByCategory objectForKey:catID];
        XMLPost *currentPost = [postsInCategory objectAtIndex:indexPath.row];
        
        godahCell.heading.text = currentPost.title;
        godahCell.spoiler.text = [NSString stringWithFormat:@"by %@ :: %@", currentPost.authorName, currentPost.date];
        godahCell.count.text = [NSString stringWithFormat:@"%d", indexPath.row + 1];
        
        BOOL isLastRow =
        indexPath.row == [postsInCategory count] - 1;
        godahCell.separato.hidden = isLastRow;
    } else {
        godahCell.textLabel.text = @"Loading...";
        godahCell.detailTextLabel.text = @"Please wait";
        godahCell.count.text = [NSString stringWithFormat:@"%d", indexPath.row + 1];
    }
    
    return godahCell;//by bag.xml - - 2014-01-26
}


- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"to postview"]) {
        XMLPost *selectedPost = (XMLPost *)sender;
        [((XMLDetailController *)segue.destinationViewController) setSelectedPost:selectedPost];
    }
}
@end
