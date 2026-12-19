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
+ (nullable UIWindowScene *)activeWindowScene;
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

#pragma mark - Search API

- (void)testSearchAPIURLContainsAppIDAndCountry
{
    NSURLComponents *components = [NSURLComponents componentsWithURL:[TOAppRater searchAPIURL] resolvingAgainstBaseURL:NO];
    XCTAssertEqualObjects(components.host, @"itunes.apple.com");
    XCTAssertEqualObjects(components.path, @"/lookup");

    NSMutableDictionary *query = [NSMutableDictionary dictionary];
    for (NSURLQueryItem *item in components.queryItems) { query[item.name] = item.value; }
    XCTAssertEqualObjects(query[@"id"], @"493845493");
    XCTAssertGreaterThan([query[@"country"] length], 0);
}

- (void)testAppIDIsCopied
{
    NSMutableString *appID = [NSMutableString stringWithString:@"12345"];
    [TOAppRater setAppID:appID];
    [appID appendString:@"678"];
    XCTAssertEqualObjects([TOAppRater appID], @"12345");
}

- (void)testCheckForUpdatesWithoutAppIDThrows
{
    [TOAppRater setAppID:(NSString * _Nonnull)nil];
    XCTAssertThrowsSpecificNamed([TOAppRater checkForUpdates], NSException, NSInternalInconsistencyException);
}

#pragma mark - Parsing

- (void)testValidResponseUpdatesRatingsCount
{
    [self updateWithJSON:@"{ \"results\": [{ \"userRatingCountForCurrentVersion\": 999 }] }"];
    XCTAssertEqual([self.defaults integerForKey:kTOAppRaterNumberOfRatingsSettingsKey], 999);
    XCTAssertNotNil([self.defaults objectForKey:kTOAppRaterLastUpdatedSettingsKey]);
}

- (void)testValidResponsePostsNotification
{
    [self expectationForNotification:TOAppRaterDidUpdateNotification object:nil handler:nil];
    NSString *json = @"{ \"results\": [{ \"userRatingCountForCurrentVersion\": 3 }] }";
    [TOAppRater updateRatingsCountWithAPIData:[json dataUsingEncoding:NSUTF8StringEncoding]];
    [self waitForExpectationsWithTimeout:1.0 handler:nil];
}

- (void)testEmptyResultsLeavesRatingsCountUnchanged
{
    [self.defaults setInteger:123 forKey:kTOAppRaterNumberOfRatingsSettingsKey];
    [self updateWithJSON:@"{ \"results\": [] }"];
    XCTAssertEqual([self.defaults integerForKey:kTOAppRaterNumberOfRatingsSettingsKey], 123);
}

- (void)testInvalidJSONLeavesRatingsCountUnchanged
{
    [self.defaults setInteger:123 forKey:kTOAppRaterNumberOfRatingsSettingsKey];
    [self updateWithJSON:@"<html>Not JSON</html>"];
    XCTAssertEqual([self.defaults integerForKey:kTOAppRaterNumberOfRatingsSettingsKey], 123);
}

- (void)testUnexpectedJSONStructureDoesNotCrash
{
    [self.defaults setInteger:123 forKey:kTOAppRaterNumberOfRatingsSettingsKey];
    NSArray<NSString *> *payloads = @[
        @"[]",                                   // Top level array
        @"{ \"results\": {} }",                   // Results isn't an array
        @"{ \"results\": [\"iComics\"] }",        // Result isn't a dictionary
        @"{ \"results\": [{ \"userRatingCountForCurrentVersion\": [] }] }", // Count isn't a number
    ];
    for (NSString *json in payloads) {
        XCTAssertNoThrow([self updateWithJSON:json], @"%@", json);
        XCTAssertEqual([self.defaults integerForKey:kTOAppRaterNumberOfRatingsSettingsKey], 123, @"%@", json);
    }
}

- (void)testNullRatingsCountDoesNotCrash
{
    [self.defaults setInteger:123 forKey:kTOAppRaterNumberOfRatingsSettingsKey];
    [self updateWithJSON:@"{ \"results\": [{ \"userRatingCountForCurrentVersion\": null }] }"];
    XCTAssertEqual([self.defaults integerForKey:kTOAppRaterNumberOfRatingsSettingsKey], 123);
}

#pragma mark - Localized String

- (void)testLocalizedStringIsNilBeforeFirstUpdate
{
    XCTAssertNil([TOAppRater localizedUsersRatedString]);
}

- (void)testLocalizedStringsForEachRange
{
    NSDictionary<NSString *, NSNumber *> *expectations = @{
        @"No one has rated this version yet": @0,
        @"Only 1 person has rated this version": @1,
        @"Only 49 people have rated this version": @49,
        @"50 people have rated this version": @50,
    };
    [expectations enumerateKeysAndObjectsUsingBlock:^(NSString *expected, NSNumber *count, BOOL *stop) {
        NSString *json = [NSString stringWithFormat:@"{ \"results\": [{ \"userRatingCountForCurrentVersion\": %@ }] }", count];
        [self updateWithJSON:json];
        XCTAssertEqualObjects([TOAppRater localizedUsersRatedString], expected);
    }];
}

#pragma mark - Time Intervals

- (void)testTimeIntervalPassing
{
    NSTimeInterval oneDay = 24.0 * 60.0 * 60.0;
    NSTimeInterval now = [[NSDate date] timeIntervalSince1970];

    XCTAssertTrue([TOAppRater timeIntervalHasPassedForKey:kTOAppRaterLastUpdatedSettingsKey timeInterval:oneDay]);

    [self.defaults setDouble:now - (oneDay * 2.0) forKey:kTOAppRaterLastUpdatedSettingsKey];
    XCTAssertTrue([TOAppRater timeIntervalHasPassedForKey:kTOAppRaterLastUpdatedSettingsKey timeInterval:oneDay]);

    [self.defaults setDouble:now - (oneDay * 0.5) forKey:kTOAppRaterLastUpdatedSettingsKey];
    XCTAssertFalse([TOAppRater timeIntervalHasPassedForKey:kTOAppRaterLastUpdatedSettingsKey timeInterval:oneDay]);
}

- (void)testTimeIntervalCheckKeepsFullTimestampPrecision
{
    // At current Unix timestamps, 32-bit floats can only represent every 128th second.
    // Pick a stored time 60 seconds below one of those steps, so a float rounds it up by 60 seconds.
    NSTimeInterval now = [[NSDate date] timeIntervalSince1970];
    NSTimeInterval storedTime = ((floor(now / 128.0) - 100.0) * 128.0) - 60.0;
    [self.defaults setDouble:storedTime forKey:kTOAppRaterLastUpdatedSettingsKey];

    // The interval elapsed five seconds ago.
    NSTimeInterval interval = (now - storedTime) - 5.0;
    XCTAssertTrue([TOAppRater timeIntervalHasPassedForKey:kTOAppRaterLastUpdatedSettingsKey timeInterval:interval]);
}

- (void)testTimestampsStoredAsFloatsByOlderVersionsAreStillRead
{
    NSTimeInterval oneDay = 24.0 * 60.0 * 60.0;
    NSTimeInterval now = [[NSDate date] timeIntervalSince1970];

    [self.defaults setFloat:now - (oneDay * 2.0) forKey:kTOAppRaterLastUpdatedSettingsKey];
    XCTAssertTrue([TOAppRater timeIntervalHasPassedForKey:kTOAppRaterLastUpdatedSettingsKey timeInterval:oneDay]);

    [self.defaults setFloat:now forKey:kTOAppRaterLastUpdatedSettingsKey];
    XCTAssertFalse([TOAppRater timeIntervalHasPassedForKey:kTOAppRaterLastUpdatedSettingsKey timeInterval:oneDay]);
}

- (void)testRecordedUpdateTimeIsPrecise
{
    NSTimeInterval before = [[NSDate date] timeIntervalSince1970];
    [self updateWithJSON:@"{ \"results\": [{ \"userRatingCountForCurrentVersion\": 5 }] }"];
    NSTimeInterval after = [[NSDate date] timeIntervalSince1970];

    NSTimeInterval recorded = [self.defaults doubleForKey:kTOAppRaterLastUpdatedSettingsKey];
    XCTAssertGreaterThanOrEqual(recorded, floor(before));
    XCTAssertLessThanOrEqual(recorded, ceil(after));
}

#pragma mark - Review Prompt

- (void)testPromptWithoutActiveSceneDoesNotRecordAttempt
{
    // Test bundles run without a UIApplication, so there is no scene to present in.
    XCTAssertNil([TOAppRater activeWindowScene]);
    XCTAssertNoThrow([TOAppRater promptForRating]);
    XCTAssertNil([self.defaults objectForKey:kTOAppRaterLastPromptedSettingsKey]);
}

#pragma mark - Helpers

/// Feeds a JSON string to the parser, then waits for the main queue update it schedules.
- (void)updateWithJSON:(NSString *)json
{
    [TOAppRater updateRatingsCountWithAPIData:[json dataUsingEncoding:NSUTF8StringEncoding]];
    XCTestExpectation *expectation = [self expectationWithDescription:@"Main queue drained"];
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{ [expectation fulfill]; }];
    [self waitForExpectationsWithTimeout:1.0 handler:nil];
}

@end
