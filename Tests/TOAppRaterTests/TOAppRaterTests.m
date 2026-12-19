//
//  TOAppRaterTests.m
//
//  Copyright 2014-2026 Timothy Oliver. All rights reserved.
//

#import <XCTest/XCTest.h>
@import TOAppRater;

// Private keys and methods exposed for testing.
extern NSString * const kTOAppRaterNumberOfRatingsSettingsKey;
extern NSString * const kTOAppRaterLastUpdatedSettingsKey;
extern NSString * const kTOAppRaterLastPromptedSettingsKey;

@interface TOAppRater (Testing)
+ (NSString *)appID;
+ (NSURL *)searchAPIURL;
+ (NSBundle *)bundle;
+ (void)updateRatingsCountWithAPIData:(NSData *)data;
+ (BOOL)timeIntervalHasPassedForKey:(NSString *)settingsKey timeInterval:(NSTimeInterval)timeInterval;
@end

@interface TOAppRaterTests : XCTestCase
@property (nonatomic, strong) NSUserDefaults *defaults;
@end

@implementation TOAppRaterTests

- (void)setUp
{
    [super setUp];
    self.defaults = [NSUserDefaults standardUserDefaults];
    [self resetDefaults];
    [TOAppRater setAppID:@"493845493"];
}

- (void)tearDown
{
    [self resetDefaults];
    [super tearDown];
}

- (void)resetDefaults
{
    [self.defaults removeObjectForKey:kTOAppRaterNumberOfRatingsSettingsKey];
    [self.defaults removeObjectForKey:kTOAppRaterLastUpdatedSettingsKey];
    [self.defaults removeObjectForKey:kTOAppRaterLastPromptedSettingsKey];
}

#pragma mark - Configuration

- (void)testAppID
{
    XCTAssertEqualObjects([TOAppRater appID], @"493845493");
}

#pragma mark - Localization

- (void)testLocalizedStringsAreBundled
{
    NSBundle *bundle = [TOAppRater bundle];
    XCTAssertNotNil(bundle);
    NSString *path = [bundle pathForResource:@"TOAppRaterLocalizable" ofType:@"strings"
                                 inDirectory:nil forLocalization:@"en"];
    XCTAssertNotNil(path);
}

@end
