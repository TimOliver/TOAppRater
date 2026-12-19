# TOAppRater

<p align="center"><img src="https://raw.github.com/TimOliver/TOAppRater/main/screenshot.jpg" alt="TOAppRater" width="800" style="margin:0 auto" /></p>

[![CI](https://github.com/TimOliver/TOAppRater/workflows/CI/badge.svg)](https://github.com/TimOliver/TOAppRater/actions?query=workflow%3ACI)
[![GitHub license](https://img.shields.io/badge/license-MIT-blue.svg)](https://raw.githubusercontent.com/TimOliver/TOAppRater/main/LICENSE)
[![PayPal](https://img.shields.io/badge/paypal-donate-blue.svg)](https://www.paypal.com/cgi-bin/webscr?cmd=_s-xclick&hosted_button_id=M4RKULAVKV7K8)
[![Twitch](https://img.shields.io/badge/twitch-timXD-6441a5.svg)](http://twitch.tv/timXD)

I've been a huge fan of [Appirater](https://github.com/arashpayan/appirater) for many years, and it's netted many of my apps excellent reviews. But like [John Gruber wrote in 2013 on requesting reviews](http://daringfireball.net/linked/2013/12/05/eff-your-review), harassing users for reviews can be incredibly annoying. While I don't agree that users should reply with a 1-star review (that's a bit much), I definitely agree developers need to be much more diplomatic when it comes to asking for reviews.

[Marco Arment also discussed this in 2014 on how he decided to do it in Overcast](http://www.marco.org/2014/12/05/how-overcast-asks-for-reviews). I definitely think Marco has done it in the best way possible. It's a simple, non-obtrusive button in the settings page, and even has contextual information on how much that review would help.

Following on from that, this library is my own implementation following the same pattern on how Marco asks for reviews. It tries to go about asking app reviews in a more subtle, classy way of 'suggesting' the user rate the app by simply presenting a label, dynamically updated with the current number of ratings the app has, enticing them to help contribute.

## Features
* Asynchronously checks the iTunes Search API every 24 hours for review updates.
* Uses `NSLocale` to determine which App Store region to pull the number of ratings from.
* A single convenience method call to quickly move the user to the App Store page for your app.
* Optionally, also wraps the system review prompt for asking users for reviews the official way.

## Installation

### Swift Package Manager
In Xcode, choose **File > Add Package Dependencies…** and enter:

```
https://github.com/TimOliver/TOAppRater.git
```

Or add it to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/TimOliver/TOAppRater.git", branch: "main")
]
```

To pin a version instead, use `from:` with the latest release.

Then import it with `import TOAppRater` in Swift, or `@import TOAppRater;` in Objective-C.

### Manually
Copy the `TOAppRater` folder into your project, including the localizations in `TOAppRater/Resources`.

## Usage

Set your App Store ID when the app launches, and check for updated ratings whenever it returns to the foreground. A check is only made once every 24 hours.

```objc
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
    [TOAppRater setAppID:@"493845493"];
    [TOAppRater checkForUpdates];
    return YES;
}

- (void)applicationWillEnterForeground:(UIApplication *)application
{
    [TOAppRater checkForUpdates];
}
```

Show the localized ratings message somewhere suitable, such as your settings screen, and refresh it when `TOAppRaterDidUpdateNotification` is posted.

```objc
cell.detailTextLabel.text = [TOAppRater localizedUsersRatedString];
```

When the user taps it, send them to the App Store to write a review, or present the App Store page inside your app.

```objc
[TOAppRater rateApp];

// Or
[self presentViewController:[TOAppRater productViewController] animated:YES completion:nil];
```

To ask with the system review prompt, call `promptForRating` at a natural break in your app. It is shown in the active window scene, and no more than once every 24 hours.

```objc
[TOAppRater promptForRating];
```

In Swift, the class is named `AppRater`:

```swift
AppRater.setAppID("493845493")
AppRater.checkForUpdates()
```

## Technical Requirements
iOS 15.0 or above.

## License
TOAppRater is licensed under the MIT License, please see the LICENSE file.
