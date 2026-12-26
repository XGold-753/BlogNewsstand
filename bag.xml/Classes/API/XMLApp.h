//
//  XMLApp.h
//  bag.xml
//
//  Created by XML on 01/06/25.
//  Copyright (c) 2025 D, Mali Coemen. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface XMLApp : NSObject

@property int appID;
@property int authorID;
@property int *categoryID;

@property int desclength;

@property NSString *appName;
@property NSString *authorName;
@property NSString *categoryName;

@property NSString *date;
@property NSString *desc;
@property NSString *icon;

@property NSString *patchNotes;

@property UIImage *appIcon;

@property NSString *itmlLink;
@property NSString *publisher;
@property NSString *version;
@property NSString *minimumVersion;

@property bool apptype;
@property bool isMobile;

@end

/*
 new
 @property NSString *patchNotes;
 @property NSString *minimumVersion;
 
 @property bool apptype;
 @property bool isMobile;
 */