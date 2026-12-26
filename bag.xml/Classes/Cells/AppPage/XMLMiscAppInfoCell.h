//
//  XMLMiscAppInfoCell.h
//  bag.xml
//
//  Created by DFN-CRV3264 on 26/12/26.
//  Copyright (c) 2026 Daphne Coemen. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface XMLMiscAppInfoCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *devicecompat;
@property (weak, nonatomic) IBOutlet UILabel *vercompat;

@property (weak, nonatomic) IBOutlet UILabel *typerequirements;
@property (weak, nonatomic) IBOutlet UILabel *tweakorapp;

@end
