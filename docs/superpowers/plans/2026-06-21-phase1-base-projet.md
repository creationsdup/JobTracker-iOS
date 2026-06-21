# Phase 1 — Base Projet JobTracker iOS Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Stand up the JobTracker iOS Xcode project — scaffold, design system, models, mock data, service/core stubs, and native TabView navigation with placeholder screens — so the project builds and runs in the simulator, ready for Phase 2 screen content.

**Architecture:** Single iOS app target (`JobTracker`) + one unit test target (`JobTrackerTests`), built with SwiftUI App lifecycle, MVVM. The `.xcodeproj` uses Xcode 16+ file-system-synchronized groups (`PBXFileSystemSynchronizedRootGroup`) pointed at `JobTracker-iOS/` and `JobTrackerTests/`, so every Swift file later added inside those folders is automatically part of the build — no further `.pbxproj` edits needed after Task 1.

**Tech Stack:** Swift 5, SwiftUI, XCTest, iOS 17+ SDK, no external dependencies.

## Global Constraints

- Bundle identifier: `com.maeldupin.jobtracker`
- App name: JobTracker
- Deployment target: iOS 17.0+
- No WebView anywhere in the app.
- No secrets/API keys hardcoded anywhere.
- Views stay thin; logic lives in ViewModels (MVVM).
- Tappable areas ≥ 44x44pt on any interactive component.
- Colors/typography/spacing must come from `DesignSystem/`, never inlined hex values in feature code.
- Spec reference: `docs/superpowers/specs/2026-06-21-phase1-base-projet-design.md`

---

## Task 1: Xcode project scaffold

**Files:**
- Create: `JobTracker.xcodeproj/project.pbxproj`
- Create: `JobTracker-iOS/App/JobTrackerApp.swift`
- Create: `JobTracker-iOS/Assets.xcassets/Contents.json`
- Create: `JobTracker-iOS/Assets.xcassets/AppIcon.appiconset/Contents.json`
- Create: `JobTracker-iOS/Assets.xcassets/AccentColor.colorset/Contents.json`
- Create: `JobTrackerTests/JobTrackerTests.swift`

**Interfaces:**
- Produces: an app target `JobTracker` and a test target `JobTrackerTests` that both build. `JobTrackerApp` (struct, `App` protocol, `@main`) is the entry point; it will instantiate `MainTabView` in Task 6. For now it shows a placeholder `Text("JobTracker")`.

- [ ] **Step 1: Create the folder layout**

```bash
mkdir -p "JobTracker-iOS/App"
mkdir -p "JobTracker-iOS/Assets.xcassets/AppIcon.appiconset"
mkdir -p "JobTracker-iOS/Assets.xcassets/AccentColor.colorset"
mkdir -p "JobTrackerTests"
```

- [ ] **Step 2: Write the Assets.xcassets manifests**

`JobTracker-iOS/Assets.xcassets/Contents.json`:
```json
{
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
```

`JobTracker-iOS/Assets.xcassets/AppIcon.appiconset/Contents.json`:
```json
{
  "images" : [
    {
      "idiom" : "universal",
      "platform" : "ios",
      "size" : "1024x1024"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
```

`JobTracker-iOS/Assets.xcassets/AccentColor.colorset/Contents.json`:
```json
{
  "colors" : [
    {
      "color" : {
        "color-space" : "srgb",
        "components" : {
          "alpha" : "1.000",
          "blue" : "0xB8",
          "green" : "0x8D",
          "red" : "0x00"
        }
      },
      "idiom" : "universal"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
```

- [ ] **Step 3: Write the app entry point**

`JobTracker-iOS/App/JobTrackerApp.swift`:
```swift
import SwiftUI

@main
struct JobTrackerApp: App {
    var body: some Scene {
        WindowGroup {
            Text("JobTracker")
        }
    }
}
```

- [ ] **Step 4: Write the placeholder test file**

`JobTrackerTests/JobTrackerTests.swift`:
```swift
import XCTest

final class JobTrackerTests: XCTestCase {
    func testPlaceholder() {
        XCTAssertTrue(true)
    }
}
```

- [ ] **Step 5: Write the project.pbxproj**

`JobTracker.xcodeproj/project.pbxproj`:
```text
// !$*UTF8*$!
{
	archiveVersion = 1;
	classes = {
	};
	objectVersion = 77;
	objects = {

/* Begin PBXContainerItemProxy section */
		066AF4B34F66A7F304323CE4 /* PBXContainerItemProxy */ = {
			isa = PBXContainerItemProxy;
			containerPortal = 5C585B240AD74BEE6A899313 /* Project object */;
			proxyType = 1;
			remoteGlobalIDString = C51528407F361EC673AB4126;
			remoteInfo = JobTracker;
		};
/* End PBXContainerItemProxy section */

/* Begin PBXFileReference section */
		DBDFED44364A6FFBC30A6C3B /* JobTracker.app */ = {isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = JobTracker.app; sourceTree = BUILT_PRODUCTS_DIR; };
		2B4818B691663D37DD9AE8FE /* JobTrackerTests.xctest */ = {isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = JobTrackerTests.xctest; sourceTree = BUILT_PRODUCTS_DIR; };
/* End PBXFileReference section */

/* Begin PBXFileSystemSynchronizedRootGroup section */
		8D3E70D28E04F19B975EEEAF /* JobTracker-iOS */ = {isa = PBXFileSystemSynchronizedRootGroup; path = "JobTracker-iOS"; sourceTree = "<group>"; };
		7BD1532A4B80B6BDC16BA525 /* JobTrackerTests */ = {isa = PBXFileSystemSynchronizedRootGroup; path = JobTrackerTests; sourceTree = "<group>"; };
/* End PBXFileSystemSynchronizedRootGroup section */

/* Begin PBXFrameworksBuildPhase section */
		CB031CD63A918B7F7077316D /* Frameworks */ = {
			isa = PBXFrameworksBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		};
		F9325B460E75E2B51B4D27A5 /* Frameworks */ = {
			isa = PBXFrameworksBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		};
/* End PBXFrameworksBuildPhase section */

/* Begin PBXGroup section */
		6C511BB2F27D493E2D3D5AC9 = {
			isa = PBXGroup;
			children = (
				8D3E70D28E04F19B975EEEAF /* JobTracker-iOS */,
				7BD1532A4B80B6BDC16BA525 /* JobTrackerTests */,
				FB81949075F446B41F6E9E5D /* Products */,
			);
			sourceTree = "<group>";
		};
		FB81949075F446B41F6E9E5D /* Products */ = {
			isa = PBXGroup;
			children = (
				DBDFED44364A6FFBC30A6C3B /* JobTracker.app */,
				2B4818B691663D37DD9AE8FE /* JobTrackerTests.xctest */,
			);
			name = Products;
			sourceTree = "<group>";
		};
/* End PBXGroup section */

/* Begin PBXNativeTarget section */
		C51528407F361EC673AB4126 /* JobTracker */ = {
			isa = PBXNativeTarget;
			buildConfigurationList = 3466B10CA2257D49729F00D7 /* Build configuration list for PBXNativeTarget "JobTracker" */;
			buildPhases = (
				0390E99F9ED05D01D0E8B0CC /* Sources */,
				CB031CD63A918B7F7077316D /* Frameworks */,
				0CE5E374231330AF85CFA66C /* Resources */,
			);
			buildRules = (
			);
			dependencies = (
			);
			fileSystemSynchronizedGroups = (
				8D3E70D28E04F19B975EEEAF /* JobTracker-iOS */,
			);
			name = JobTracker;
			productName = JobTracker;
			productReference = DBDFED44364A6FFBC30A6C3B /* JobTracker.app */;
			productType = "com.apple.product-type.application";
		};
		F13194F91AD98B1296D351B1 /* JobTrackerTests */ = {
			isa = PBXNativeTarget;
			buildConfigurationList = A91888AF71AE53F85C5BEF24 /* Build configuration list for PBXNativeTarget "JobTrackerTests" */;
			buildPhases = (
				EFC16BCED12D7ECE699146B8 /* Sources */,
				F9325B460E75E2B51B4D27A5 /* Frameworks */,
				5D07387FFB313DBCB762342A /* Resources */,
			);
			buildRules = (
			);
			dependencies = (
				3BE6BD20622ADBCFF390C637 /* PBXTargetDependency */,
			);
			fileSystemSynchronizedGroups = (
				7BD1532A4B80B6BDC16BA525 /* JobTrackerTests */,
			);
			name = JobTrackerTests;
			productName = JobTrackerTests;
			productReference = 2B4818B691663D37DD9AE8FE /* JobTrackerTests.xctest */;
			productType = "com.apple.product-type.bundle.unit-test";
		};
/* End PBXNativeTarget section */

/* Begin PBXProject section */
		5C585B240AD74BEE6A899313 /* Project object */ = {
			isa = PBXProject;
			attributes = {
				BuildIndependentTargetsInParallel = 1;
				LastSwiftUpdateCheck = 1620;
				LastUpgradeCheck = 1620;
				TargetAttributes = {
					C51528407F361EC673AB4126 = {
						CreatedOnToolsVersion = 16.2;
					};
					F13194F91AD98B1296D351B1 = {
						CreatedOnToolsVersion = 16.2;
						TestTargetID = C51528407F361EC673AB4126;
					};
				};
			};
			buildConfigurationList = 23D87AAE8D0632F5C450A040 /* Build configuration list for PBXProject "JobTracker" */;
			compatibilityVersion = "Xcode 14.0";
			developmentRegion = en;
			hasScannedForEncodings = 0;
			knownRegions = (
				en,
				Base,
			);
			mainGroup = 6C511BB2F27D493E2D3D5AC9;
			productRefGroup = FB81949075F446B41F6E9E5D /* Products */;
			projectDirPath = "";
			projectRoot = "";
			targets = (
				C51528407F361EC673AB4126 /* JobTracker */,
				F13194F91AD98B1296D351B1 /* JobTrackerTests */,
			);
		};
/* End PBXProject section */

/* Begin PBXResourcesBuildPhase section */
		0CE5E374231330AF85CFA66C /* Resources */ = {
			isa = PBXResourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		};
		5D07387FFB313DBCB762342A /* Resources */ = {
			isa = PBXResourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		};
/* End PBXResourcesBuildPhase section */

/* Begin PBXSourcesBuildPhase section */
		0390E99F9ED05D01D0E8B0CC /* Sources */ = {
			isa = PBXSourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		};
		EFC16BCED12D7ECE699146B8 /* Sources */ = {
			isa = PBXSourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		};
/* End PBXSourcesBuildPhase section */

/* Begin PBXTargetDependency section */
		3BE6BD20622ADBCFF390C637 /* PBXTargetDependency */ = {
			isa = PBXTargetDependency;
			target = C51528407F361EC673AB4126 /* JobTracker */;
			targetProxy = 066AF4B34F66A7F304323CE4 /* PBXContainerItemProxy */;
		};
/* End PBXTargetDependency section */

/* Begin XCBuildConfiguration section */
		E0DD36A48C6A66DB4C925062 /* Debug */ = {
			isa = XCBuildConfiguration;
			buildSettings = {
				ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;
				ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				GENERATE_INFOPLIST_FILE = YES;
				INFOPLIST_KEY_UILaunchScreen_Generation = YES;
				INFOPLIST_KEY_UISupportedInterfaceOrientations_iPad = "UIInterfaceOrientationPortrait UIInterfaceOrientationPortraitUpsideDown UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight";
				INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone = "UIInterfaceOrientationPortrait";
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				MARKETING_VERSION = 1.0;
				PRODUCT_BUNDLE_IDENTIFIER = com.maeldupin.jobtracker;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SDKROOT = iphoneos;
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
				TARGETED_DEVICE_FAMILY = "1,2";
			};
			name = Debug;
		};
		886551ED0533799B9FD5E1B1 /* Release */ = {
			isa = XCBuildConfiguration;
			buildSettings = {
				ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;
				ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				GENERATE_INFOPLIST_FILE = YES;
				INFOPLIST_KEY_UILaunchScreen_Generation = YES;
				INFOPLIST_KEY_UISupportedInterfaceOrientations_iPad = "UIInterfaceOrientationPortrait UIInterfaceOrientationPortraitUpsideDown UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight";
				INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone = "UIInterfaceOrientationPortrait";
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				MARKETING_VERSION = 1.0;
				PRODUCT_BUNDLE_IDENTIFIER = com.maeldupin.jobtracker;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SDKROOT = iphoneos;
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
				TARGETED_DEVICE_FAMILY = "1,2";
			};
			name = Release;
		};
		A90F902FE6AFDA56FE6A2F36 /* Debug */ = {
			isa = XCBuildConfiguration;
			buildSettings = {
				BUNDLE_LOADER = "$(TEST_HOST)";
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				GENERATE_INFOPLIST_FILE = YES;
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				MARKETING_VERSION = 1.0;
				PRODUCT_BUNDLE_IDENTIFIER = com.maeldupin.jobtracker.JobTrackerTests;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SDKROOT = iphoneos;
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
				TARGETED_DEVICE_FAMILY = "1,2";
				TEST_HOST = "$(BUILT_PRODUCTS_DIR)/JobTracker.app/JobTracker";
			};
			name = Debug;
		};
		D39D6D9ABF671ADE54E5D4BF /* Release */ = {
			isa = XCBuildConfiguration;
			buildSettings = {
				BUNDLE_LOADER = "$(TEST_HOST)";
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				GENERATE_INFOPLIST_FILE = YES;
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				MARKETING_VERSION = 1.0;
				PRODUCT_BUNDLE_IDENTIFIER = com.maeldupin.jobtracker.JobTrackerTests;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SDKROOT = iphoneos;
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
				TARGETED_DEVICE_FAMILY = "1,2";
				TEST_HOST = "$(BUILT_PRODUCTS_DIR)/JobTracker.app/JobTracker";
			};
			name = Release;
		};
		132E60D65CDE07B9F379C0A1 /* Debug */ = {
			isa = XCBuildConfiguration;
			buildSettings = {
				ALWAYS_SEARCH_USER_PATHS = NO;
				CLANG_ENABLE_MODULES = YES;
				CLANG_ENABLE_OBJC_ARC = YES;
				COPY_PHASE_STRIP = NO;
				DEBUG_INFORMATION_FORMAT = dwarf;
				ENABLE_TESTABILITY = YES;
				ENABLE_USER_SCRIPT_SANDBOXING = YES;
				GCC_C_LANGUAGE_STANDARD = gnu17;
				GCC_OPTIMIZATION_LEVEL = 0;
				GCC_PREPROCESSOR_DEFINITIONS = (
					"DEBUG=1",
					"$(inherited)",
				);
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				MTL_ENABLE_DEBUG_INFO = INCLUDE_SOURCE;
				ONLY_ACTIVE_ARCH = YES;
				SDKROOT = iphoneos;
				SWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG $(inherited)";
				SWIFT_OPTIMIZATION_LEVEL = "-Onone";
			};
			name = Debug;
		};
		065A10E32CC751397B476224 /* Release */ = {
			isa = XCBuildConfiguration;
			buildSettings = {
				ALWAYS_SEARCH_USER_PATHS = NO;
				CLANG_ENABLE_MODULES = YES;
				CLANG_ENABLE_OBJC_ARC = YES;
				COPY_PHASE_STRIP = NO;
				DEBUG_INFORMATION_FORMAT = "dwarf-with-dsym";
				ENABLE_NS_ASSERTIONS = NO;
				ENABLE_USER_SCRIPT_SANDBOXING = YES;
				GCC_C_LANGUAGE_STANDARD = gnu17;
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				MTL_ENABLE_DEBUG_INFO = NO;
				SDKROOT = iphoneos;
				SWIFT_COMPILATION_MODE = wholemodule;
				VALIDATE_PRODUCT = YES;
			};
			name = Release;
		};
/* End XCBuildConfiguration section */

/* Begin XCConfigurationList section */
		3466B10CA2257D49729F00D7 /* Build configuration list for PBXNativeTarget "JobTracker" */ = {
			isa = XCConfigurationList;
			buildConfigurations = (
				E0DD36A48C6A66DB4C925062 /* Debug */,
				886551ED0533799B9FD5E1B1 /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		};
		A91888AF71AE53F85C5BEF24 /* Build configuration list for PBXNativeTarget "JobTrackerTests" */ = {
			isa = XCConfigurationList;
			buildConfigurations = (
				A90F902FE6AFDA56FE6A2F36 /* Debug */,
				D39D6D9ABF671ADE54E5D4BF /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		};
		23D87AAE8D0632F5C450A040 /* Build configuration list for PBXProject "JobTracker" */ = {
			isa = XCConfigurationList;
			buildConfigurations = (
				132E60D65CDE07B9F379C0A1 /* Debug */,
				065A10E32CC751397B476224 /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		};
/* End XCConfigurationList section */
	};
	rootObject = 5C585B240AD74BEE6A899313 /* Project object */;
}
```

- [ ] **Step 6: Verify the project parses**

Run: `xcodebuild -list -project JobTracker.xcodeproj`
Expected output includes:
```
Targets:
    JobTracker
    JobTrackerTests
```

- [ ] **Step 7: Build the app target on the simulator**

Run:
```bash
xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' build
```
Expected: `** BUILD SUCCEEDED **`. If `-scheme JobTracker` is not found, run `xcodebuild -list -project JobTracker.xcodeproj` first — schemes are auto-created from targets on first open; if missing, open the project once with `open JobTracker.xcodeproj`, let Xcode index it, close Xcode, and re-run the build command.

- [ ] **Step 8: Run the test target**

Run:
```bash
xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16' test
```
Expected: `** TEST SUCCEEDED **` with `testPlaceholder` passing.

- [ ] **Step 9: Commit**

```bash
git add JobTracker.xcodeproj JobTracker-iOS/App JobTracker-iOS/Assets.xcassets JobTrackerTests
git commit -m "Scaffold JobTracker Xcode project with synchronized groups"
```

---

## Task 2: DesignSystem foundation (colors, spacing, typography)

**Files:**
- Create: `JobTracker-iOS/DesignSystem/JTColors.swift`
- Create: `JobTracker-iOS/DesignSystem/JTSpacing.swift`
- Create: `JobTracker-iOS/DesignSystem/JTTypography.swift`
- Test: `JobTrackerTests/DesignSystem/JTColorsTests.swift`

**Interfaces:**
- Consumes: nothing (foundation layer).
- Produces: `JTColors` (enum with static `Color` properties: `navyDark`, `deepBlue`, `accentBlue`, `lightBlue`, `white`, `background`, `textPrimary`, `textSecondary`, `success`, `warning`, `danger`, `border`), `JTSpacing` (enum with static `CGFloat`: `xs = 4`, `s = 8`, `m = 16`, `l = 24`, `xl = 32`), `JTTypography` (enum with static `Font`: `largeTitle`, `sectionTitle`, `cardTitle`, `body`, `caption`).

- [ ] **Step 1: Write the failing test**

`JobTrackerTests/DesignSystem/JTColorsTests.swift`:
```swift
import XCTest
import SwiftUI
@testable import JobTracker

final class JTColorsTests: XCTestCase {
    func testAccentBlueMatchesSpecHex() {
        let expected = Color(red: 0x00 / 255, green: 0x8D / 255, blue: 0xB8 / 255)
        XCTAssertEqual(JTColors.accentBlue, expected)
    }

    func testAllSemanticColorsAreDistinct() {
        let colors: [Color] = [
            JTColors.navyDark, JTColors.deepBlue, JTColors.accentBlue, JTColors.lightBlue,
            JTColors.background, JTColors.textPrimary, JTColors.textSecondary,
            JTColors.success, JTColors.warning, JTColors.danger, JTColors.border,
        ]
        XCTAssertEqual(colors.count, Set(colors.map { $0.description }).count)
    }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16' test -only-testing:JobTrackerTests/JTColorsTests`
Expected: FAIL — `JTColors` not found in module `JobTracker`.

- [ ] **Step 3: Write JTColors**

`JobTracker-iOS/DesignSystem/JTColors.swift`:
```swift
import SwiftUI

enum JTColors {
    static let navyDark = Color(red: 0x00 / 255, green: 0x3D / 255, blue: 0x5B / 255)
    static let deepBlue = Color(red: 0x00 / 255, green: 0x4B / 255, blue: 0x6E / 255)
    static let accentBlue = Color(red: 0x00 / 255, green: 0x8D / 255, blue: 0xB8 / 255)
    static let lightBlue = Color(red: 0xEA / 255, green: 0xF7 / 255, blue: 0xFB / 255)
    static let white = Color(red: 0xFF / 255, green: 0xFF / 255, blue: 0xFF / 255)
    static let background = Color(red: 0xF6 / 255, green: 0xFA / 255, blue: 0xFC / 255)
    static let textPrimary = Color(red: 0x0F / 255, green: 0x17 / 255, blue: 0x2A / 255)
    static let textSecondary = Color(red: 0x64 / 255, green: 0x74 / 255, blue: 0x8B / 255)
    static let success = Color(red: 0x16 / 255, green: 0xA3 / 255, blue: 0x4A / 255)
    static let warning = Color(red: 0xF5 / 255, green: 0x9E / 255, blue: 0x0B / 255)
    static let danger = Color(red: 0xDC / 255, green: 0x26 / 255, blue: 0x26 / 255)
    static let border = Color(red: 0xE2 / 255, green: 0xE8 / 255, blue: 0xF0 / 255)
}
```

- [ ] **Step 4: Write JTSpacing and JTTypography**

`JobTracker-iOS/DesignSystem/JTSpacing.swift`:
```swift
import CoreGraphics

enum JTSpacing {
    static let xs: CGFloat = 4
    static let s: CGFloat = 8
    static let m: CGFloat = 16
    static let l: CGFloat = 24
    static let xl: CGFloat = 32
}
```

`JobTracker-iOS/DesignSystem/JTTypography.swift`:
```swift
import SwiftUI

enum JTTypography {
    static let largeTitle = Font.system(size: 30, weight: .bold)
    static let sectionTitle = Font.system(size: 22, weight: .semibold)
    static let cardTitle = Font.system(size: 17, weight: .semibold)
    static let body = Font.system(size: 15, weight: .regular)
    static let caption = Font.system(size: 13, weight: .regular)
}
```

- [ ] **Step 5: Run test to verify it passes**

Run: `xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16' test -only-testing:JobTrackerTests/JTColorsTests`
Expected: `** TEST SUCCEEDED **`

- [ ] **Step 6: Commit**

```bash
git add JobTracker-iOS/DesignSystem JobTrackerTests/DesignSystem
git commit -m "Add JTColors, JTSpacing, JTTypography design tokens"
```

---

## Task 3: DesignSystem components (glass card, button, chip, empty state)

**Files:**
- Create: `JobTracker-iOS/DesignSystem/JTGlassCard.swift`
- Create: `JobTracker-iOS/DesignSystem/JTPrimaryButton.swift`
- Create: `JobTracker-iOS/DesignSystem/JTChip.swift`
- Create: `JobTracker-iOS/DesignSystem/JTEmptyState.swift`

**Interfaces:**
- Consumes: `JTColors`, `JTSpacing`, `JTTypography` from Task 2.
- Produces: `JTGlassCard<Content: View>` (a `View` wrapping `content: Content` with glass background — usage: `JTGlassCard { Text("hi") }`), `JTPrimaryButton` (`View` with `title: String`, `action: () -> Void`), `JTChip` (`View` with `title: String`, `isSelected: Bool`, `action: () -> Void`), `JTEmptyState` (`View` with `iconName: String`, `title: String`, `message: String`, `actionTitle: String?`, `action: (() -> Void)?`).

These are pure-SwiftUI presentational components with no business logic — the project's chosen verification method (per spec) is a successful build + visual check via SwiftUI preview, not unit tests.

- [ ] **Step 1: Write JTGlassCard**

`JobTracker-iOS/DesignSystem/JTGlassCard.swift`:
```swift
import SwiftUI

struct JTGlassCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(JTSpacing.m)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: JTColors.navyDark.opacity(0.08), radius: 12, x: 0, y: 4)
    }
}

#Preview {
    JTGlassCard {
        Text("Candidature SNCF Voyageurs")
            .font(JTTypography.cardTitle)
    }
    .padding()
    .background(JTColors.background)
}
```

- [ ] **Step 2: Write JTPrimaryButton**

`JobTracker-iOS/DesignSystem/JTPrimaryButton.swift`:
```swift
import SwiftUI

struct JTPrimaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(JTTypography.cardTitle)
                .foregroundStyle(JTColors.white)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .background(JTColors.accentBlue, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .buttonStyle(.plain)
    }
}

#Preview {
    JTPrimaryButton(title: "Ajouter une candidature") {}
        .padding()
}
```

- [ ] **Step 3: Write JTChip**

`JobTracker-iOS/DesignSystem/JTChip.swift`:
```swift
import SwiftUI

struct JTChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(JTTypography.caption)
                .foregroundStyle(isSelected ? JTColors.white : JTColors.textPrimary)
                .padding(.horizontal, JTSpacing.m)
                .frame(minHeight: 44)
        }
        .background(
            isSelected ? JTColors.accentBlue : JTColors.lightBlue,
            in: Capsule()
        )
        .buttonStyle(.plain)
    }
}

#Preview {
    HStack {
        JTChip(title: "Tout", isSelected: true) {}
        JTChip(title: "Entretien", isSelected: false) {}
    }
    .padding()
}
```

- [ ] **Step 4: Write JTEmptyState**

`JobTracker-iOS/DesignSystem/JTEmptyState.swift`:
```swift
import SwiftUI

struct JTEmptyState: View {
    let iconName: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: JTSpacing.m) {
            Image(systemName: iconName)
                .font(.system(size: 40))
                .foregroundStyle(JTColors.textSecondary)
            Text(title)
                .font(JTTypography.sectionTitle)
                .foregroundStyle(JTColors.textPrimary)
            Text(message)
                .font(JTTypography.body)
                .foregroundStyle(JTColors.textSecondary)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                JTPrimaryButton(title: actionTitle, action: action)
                    .padding(.horizontal, JTSpacing.xl)
            }
        }
        .padding(JTSpacing.xl)
    }
}

#Preview {
    JTEmptyState(
        iconName: "tray",
        title: "Aucune candidature pour le moment",
        message: "Ajoutez votre première candidature pour commencer votre suivi.",
        actionTitle: "Ajouter une candidature",
        action: {}
    )
}
```

- [ ] **Step 5: Build to verify everything compiles**

Run: `xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' build`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 6: Commit**

```bash
git add JobTracker-iOS/DesignSystem/JTGlassCard.swift JobTracker-iOS/DesignSystem/JTPrimaryButton.swift JobTracker-iOS/DesignSystem/JTChip.swift JobTracker-iOS/DesignSystem/JTEmptyState.swift
git commit -m "Add JTGlassCard, JTPrimaryButton, JTChip, JTEmptyState components"
```

---

## Task 4: Models

**Files:**
- Create: `JobTracker-iOS/Models/ApplicationStatus.swift`
- Create: `JobTracker-iOS/Models/ApplicationPriority.swift`
- Create: `JobTracker-iOS/Models/JobApplication.swift`
- Create: `JobTracker-iOS/Models/UserProfile.swift`
- Create: `JobTracker-iOS/Models/Goal.swift`
- Create: `JobTracker-iOS/Models/CVDocument.swift`
- Create: `JobTracker-iOS/Models/ATSAnalysis.swift`
- Create: `JobTracker-iOS/Models/LibraryItem.swift`
- Test: `JobTrackerTests/Models/JobApplicationTests.swift`
- Test: `JobTrackerTests/Models/LibraryItemTests.swift`

**Interfaces:**
- Consumes: nothing.
- Produces:
  - `ApplicationStatus` (enum, `String, Codable, CaseIterable, Identifiable`, cases: `toApply, applied, interview, offer, rejected, archived`, raw values in French per spec).
  - `ApplicationPriority` (enum, `String, Codable, CaseIterable, Identifiable`, cases: `low, medium, high`, raw values in French per spec).
  - `JobApplication` (struct, `Identifiable, Codable, Hashable`, fields exactly as in spec).
  - `UserProfile` (struct, `Identifiable, Codable, Hashable`: `id: UUID`, `firstName: String`, `lastName: String`, `email: String`, `notificationsEnabled: Bool`).
  - `Goal` (struct, `Identifiable, Codable, Hashable`: `id: UUID`, `monthlyApplicationsTarget: Int`, `monthlyInterviewsTarget: Int`, `monthlyFollowUpsTarget: Int`, `currentApplications: Int`, `currentInterviews: Int`, `currentFollowUps: Int`, `periodStart: Date`).
  - `CVDocument` (struct, `Identifiable, Codable, Hashable`: `id: UUID`, `name: String`, `templateName: String`, `fileURL: URL?`, `createdAt: Date`, `updatedAt: Date`).
  - `ATSAnalysis` (struct, `Identifiable, Codable, Hashable`, fields exactly as in spec).
  - `LibraryItemType` (enum, `String, Codable, CaseIterable, Identifiable`, cases: `experience, education, skill, project, certification, interest`, raw values in French).
  - `LibraryItem` (struct, `Identifiable, Codable, Hashable`: `id: UUID`, `type: LibraryItemType`, `title: String`, `subtitle: String?`, `description: String?`, `startDate: Date?`, `endDate: Date?`).

- [ ] **Step 1: Write the failing tests**

`JobTrackerTests/Models/JobApplicationTests.swift`:
```swift
import XCTest
@testable import JobTracker

final class JobApplicationTests: XCTestCase {
    func testCodableRoundTrip() throws {
        let original = JobApplication(
            id: UUID(),
            companyName: "SNCF Voyageurs",
            jobTitle: "Chef de projet innovation",
            status: .interview,
            priority: .high,
            location: "Paris",
            contractType: "CDI",
            salary: "45k€",
            offerURL: "https://example.com/offer",
            appliedAt: Date(timeIntervalSince1970: 0),
            nextFollowUpAt: Date(timeIntervalSince1970: 1000),
            notes: "Relancer après entretien",
            createdAt: Date(timeIntervalSince1970: 0),
            updatedAt: Date(timeIntervalSince1970: 0)
        )

        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(JobApplication.self, from: data)

        XCTAssertEqual(decoded, original)
    }

    func testStatusRawValuesMatchSpec() {
        XCTAssertEqual(ApplicationStatus.toApply.rawValue, "À postuler")
        XCTAssertEqual(ApplicationStatus.applied.rawValue, "Postulée")
        XCTAssertEqual(ApplicationStatus.interview.rawValue, "Entretien")
        XCTAssertEqual(ApplicationStatus.offer.rawValue, "Offre")
        XCTAssertEqual(ApplicationStatus.rejected.rawValue, "Refusée")
        XCTAssertEqual(ApplicationStatus.archived.rawValue, "Archivée")
    }

    func testPriorityRawValuesMatchSpec() {
        XCTAssertEqual(ApplicationPriority.low.rawValue, "Faible")
        XCTAssertEqual(ApplicationPriority.medium.rawValue, "Moyenne")
        XCTAssertEqual(ApplicationPriority.high.rawValue, "Haute")
    }
}
```

`JobTrackerTests/Models/LibraryItemTests.swift`:
```swift
import XCTest
@testable import JobTracker

final class LibraryItemTests: XCTestCase {
    func testCodableRoundTrip() throws {
        let original = LibraryItem(
            id: UUID(),
            type: .experience,
            title: "Chargé de gouvernance de projets innovants",
            subtitle: "Airbus",
            description: "Pilotage de projets transverses",
            startDate: Date(timeIntervalSince1970: 0),
            endDate: nil
        )

        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(LibraryItem.self, from: data)

        XCTAssertEqual(decoded, original)
    }

    func testAllTypesAreCovered() {
        XCTAssertEqual(LibraryItemType.allCases.count, 6)
    }
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16' test -only-testing:JobTrackerTests/JobApplicationTests -only-testing:JobTrackerTests/LibraryItemTests`
Expected: FAIL — types not found in module `JobTracker`.

- [ ] **Step 3: Write ApplicationStatus and ApplicationPriority**

`JobTracker-iOS/Models/ApplicationStatus.swift`:
```swift
import Foundation

enum ApplicationStatus: String, Codable, CaseIterable, Identifiable {
    case toApply = "À postuler"
    case applied = "Postulée"
    case interview = "Entretien"
    case offer = "Offre"
    case rejected = "Refusée"
    case archived = "Archivée"

    var id: String { rawValue }
}
```

`JobTracker-iOS/Models/ApplicationPriority.swift`:
```swift
import Foundation

enum ApplicationPriority: String, Codable, CaseIterable, Identifiable {
    case low = "Faible"
    case medium = "Moyenne"
    case high = "Haute"

    var id: String { rawValue }
}
```

- [ ] **Step 4: Write JobApplication**

`JobTracker-iOS/Models/JobApplication.swift`:
```swift
import Foundation

struct JobApplication: Identifiable, Codable, Hashable {
    let id: UUID
    var companyName: String
    var jobTitle: String
    var status: ApplicationStatus
    var priority: ApplicationPriority
    var location: String?
    var contractType: String?
    var salary: String?
    var offerURL: String?
    var appliedAt: Date?
    var nextFollowUpAt: Date?
    var notes: String?
    var createdAt: Date
    var updatedAt: Date
}
```

- [ ] **Step 5: Write UserProfile, Goal, CVDocument**

`JobTracker-iOS/Models/UserProfile.swift`:
```swift
import Foundation

struct UserProfile: Identifiable, Codable, Hashable {
    let id: UUID
    var firstName: String
    var lastName: String
    var email: String
    var notificationsEnabled: Bool
}
```

`JobTracker-iOS/Models/Goal.swift`:
```swift
import Foundation

struct Goal: Identifiable, Codable, Hashable {
    let id: UUID
    var monthlyApplicationsTarget: Int
    var monthlyInterviewsTarget: Int
    var monthlyFollowUpsTarget: Int
    var currentApplications: Int
    var currentInterviews: Int
    var currentFollowUps: Int
    var periodStart: Date
}
```

`JobTracker-iOS/Models/CVDocument.swift`:
```swift
import Foundation

struct CVDocument: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var templateName: String
    var fileURL: URL?
    var createdAt: Date
    var updatedAt: Date
}
```

- [ ] **Step 6: Write ATSAnalysis**

`JobTracker-iOS/Models/ATSAnalysis.swift`:
```swift
import Foundation

struct ATSAnalysis: Identifiable, Codable, Hashable {
    let id: UUID
    var cvId: UUID
    var applicationId: UUID?
    var globalScore: Int
    var detectedKeywords: [String]
    var missingKeywords: [String]
    var strengths: [String]
    var suggestions: [String]
    var createdAt: Date
}
```

- [ ] **Step 7: Write LibraryItemType and LibraryItem**

`JobTracker-iOS/Models/LibraryItem.swift`:
```swift
import Foundation

enum LibraryItemType: String, Codable, CaseIterable, Identifiable {
    case experience = "Expérience professionnelle"
    case education = "Formation"
    case skill = "Compétence"
    case project = "Projet"
    case certification = "Certification"
    case interest = "Centre d'intérêt"

    var id: String { rawValue }
}

struct LibraryItem: Identifiable, Codable, Hashable {
    let id: UUID
    var type: LibraryItemType
    var title: String
    var subtitle: String?
    var description: String?
    var startDate: Date?
    var endDate: Date?
}
```

- [ ] **Step 8: Run tests to verify they pass**

Run: `xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16' test -only-testing:JobTrackerTests/JobApplicationTests -only-testing:JobTrackerTests/LibraryItemTests`
Expected: `** TEST SUCCEEDED **`

- [ ] **Step 9: Commit**

```bash
git add JobTracker-iOS/Models JobTrackerTests/Models
git commit -m "Add JobApplication, UserProfile, Goal, CVDocument, ATSAnalysis, LibraryItem models"
```

---

## Task 5: Mock data

**Files:**
- Create: `JobTracker-iOS/Shared/MockData/MockJobApplications.swift`
- Create: `JobTracker-iOS/Shared/MockData/MockUserProfile.swift`
- Create: `JobTracker-iOS/Shared/MockData/MockGoals.swift`
- Test: `JobTrackerTests/Shared/MockJobApplicationsTests.swift`

**Interfaces:**
- Consumes: `JobApplication`, `ApplicationStatus`, `ApplicationPriority`, `UserProfile`, `Goal` from Task 4.
- Produces: `MockJobApplications.all: [JobApplication]`, `MockUserProfile.maël: UserProfile`, `MockGoals.currentMonth: [Goal]`.

- [ ] **Step 1: Write the failing test**

`JobTrackerTests/Shared/MockJobApplicationsTests.swift`:
```swift
import XCTest
@testable import JobTracker

final class MockJobApplicationsTests: XCTestCase {
    func testAllStatusesAreRepresented() {
        let statuses = Set(MockJobApplications.all.map(\.status))
        XCTAssertEqual(statuses, Set(ApplicationStatus.allCases.filter { $0 != .archived }))
    }

    func testNotEmpty() {
        XCTAssertFalse(MockJobApplications.all.isEmpty)
    }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16' test -only-testing:JobTrackerTests/MockJobApplicationsTests`
Expected: FAIL — `MockJobApplications` not found.

- [ ] **Step 3: Write MockJobApplications**

`JobTracker-iOS/Shared/MockData/MockJobApplications.swift`:
```swift
import Foundation

enum MockJobApplications {
    static let all: [JobApplication] = [
        JobApplication(
            id: UUID(),
            companyName: "SNCF Voyageurs",
            jobTitle: "Chargé de gouvernance de projets innovants",
            status: .toApply,
            priority: .high,
            location: "Paris",
            contractType: "CDI",
            salary: nil,
            offerURL: "https://www.sncf.com/carrieres/offre/1",
            appliedAt: nil,
            nextFollowUpAt: nil,
            notes: nil,
            createdAt: Date(),
            updatedAt: Date()
        ),
        JobApplication(
            id: UUID(),
            companyName: "EssilorLuxottica",
            jobTitle: "Chef de projet innovation",
            status: .applied,
            priority: .medium,
            location: "Charenton-le-Pont",
            contractType: "CDI",
            salary: "42k€ - 48k€",
            offerURL: "https://www.essilorluxottica.com/carrieres/offre/2",
            appliedAt: Date().addingTimeInterval(-86400 * 10),
            nextFollowUpAt: Date().addingTimeInterval(86400 * 4),
            notes: "Candidature envoyée via le site carrières",
            createdAt: Date().addingTimeInterval(-86400 * 10),
            updatedAt: Date().addingTimeInterval(-86400 * 10)
        ),
        JobApplication(
            id: UUID(),
            companyName: "Transdev",
            jobTitle: "PMO innovation",
            status: .interview,
            priority: .high,
            location: "Issy-les-Moulineaux",
            contractType: "CDI",
            salary: "45k€",
            offerURL: "https://www.transdev.com/carrieres/offre/3",
            appliedAt: Date().addingTimeInterval(-86400 * 20),
            nextFollowUpAt: Date().addingTimeInterval(86400 * 2),
            notes: "Entretien RH passé, second entretien technique à venir",
            createdAt: Date().addingTimeInterval(-86400 * 20),
            updatedAt: Date().addingTimeInterval(-86400 * 2)
        ),
        JobApplication(
            id: UUID(),
            companyName: "Keolis",
            jobTitle: "Chargé de mission transformation",
            status: .offer,
            priority: .high,
            location: "Lyon",
            contractType: "CDI",
            salary: "47k€",
            offerURL: "https://www.keolis.com/carrieres/offre/4",
            appliedAt: Date().addingTimeInterval(-86400 * 35),
            nextFollowUpAt: nil,
            notes: "Offre reçue, en attente de décision",
            createdAt: Date().addingTimeInterval(-86400 * 35),
            updatedAt: Date().addingTimeInterval(-86400 * 1)
        ),
        JobApplication(
            id: UUID(),
            companyName: "Airbus",
            jobTitle: "Graduate Program Exploitation",
            status: .rejected,
            priority: .medium,
            location: "Toulouse",
            contractType: "CDI",
            salary: nil,
            offerURL: "https://www.airbus.com/carrieres/offre/5",
            appliedAt: Date().addingTimeInterval(-86400 * 50),
            nextFollowUpAt: nil,
            notes: "Réponse négative après entretien final",
            createdAt: Date().addingTimeInterval(-86400 * 50),
            updatedAt: Date().addingTimeInterval(-86400 * 15)
        ),
        JobApplication(
            id: UUID(),
            companyName: "Safran",
            jobTitle: "Responsable amélioration continue",
            status: .toApply,
            priority: .low,
            location: "Vernon",
            contractType: "CDI",
            salary: nil,
            offerURL: "https://www.safran-group.com/carrieres/offre/6",
            appliedAt: nil,
            nextFollowUpAt: nil,
            notes: nil,
            createdAt: Date(),
            updatedAt: Date()
        ),
        JobApplication(
            id: UUID(),
            companyName: "Thales",
            jobTitle: "Chef de projet innovation",
            status: .applied,
            priority: .medium,
            location: "Bordeaux",
            contractType: "CDI",
            salary: "44k€",
            offerURL: "https://www.thalesgroup.com/carrieres/offre/7",
            appliedAt: Date().addingTimeInterval(-86400 * 5),
            nextFollowUpAt: Date().addingTimeInterval(86400 * 9),
            notes: nil,
            createdAt: Date().addingTimeInterval(-86400 * 5),
            updatedAt: Date().addingTimeInterval(-86400 * 5)
        ),
        JobApplication(
            id: UUID(),
            companyName: "LVMH",
            jobTitle: "PMO innovation",
            status: .interview,
            priority: .high,
            location: "Paris",
            contractType: "CDI",
            salary: "50k€",
            offerURL: "https://www.lvmh.com/carrieres/offre/8",
            appliedAt: Date().addingTimeInterval(-86400 * 18),
            nextFollowUpAt: Date().addingTimeInterval(86400 * 1),
            notes: "Premier entretien très positif",
            createdAt: Date().addingTimeInterval(-86400 * 18),
            updatedAt: Date().addingTimeInterval(-86400 * 3)
        ),
    ]
}
```

- [ ] **Step 4: Write MockUserProfile and MockGoals**

`JobTracker-iOS/Shared/MockData/MockUserProfile.swift`:
```swift
import Foundation

enum MockUserProfile {
    static let maël = UserProfile(
        id: UUID(),
        firstName: "Maël",
        lastName: "Dupin",
        email: "dupin.mael@gmail.com",
        notificationsEnabled: true
    )
}
```

`JobTracker-iOS/Shared/MockData/MockGoals.swift`:
```swift
import Foundation

enum MockGoals {
    static let currentMonth: [Goal] = [
        Goal(
            id: UUID(),
            monthlyApplicationsTarget: 20,
            monthlyInterviewsTarget: 5,
            monthlyFollowUpsTarget: 10,
            currentApplications: 8,
            currentInterviews: 2,
            currentFollowUps: 4,
            periodStart: Date()
        )
    ]
}
```

- [ ] **Step 5: Run test to verify it passes**

Run: `xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16' test -only-testing:JobTrackerTests/MockJobApplicationsTests`
Expected: `** TEST SUCCEEDED **`

- [ ] **Step 6: Commit**

```bash
git add JobTracker-iOS/Shared/MockData JobTrackerTests/Shared
git commit -m "Add mock data for job applications, user profile, and goals"
```

---

## Task 6: Core and Services stubs

**Files:**
- Create: `JobTracker-iOS/Core/API/APIError.swift`
- Create: `JobTracker-iOS/Core/API/APIEndpoint.swift`
- Create: `JobTracker-iOS/Core/API/APIClient.swift`
- Create: `JobTracker-iOS/Core/Auth/SessionManager.swift`
- Create: `JobTracker-iOS/Core/Auth/AuthManager.swift`
- Create: `JobTracker-iOS/Core/Storage/SecureStorage.swift`
- Create: `JobTracker-iOS/Services/ApplicationService.swift`
- Create: `JobTracker-iOS/Services/GoalService.swift`
- Create: `JobTracker-iOS/Services/LibraryService.swift`
- Create: `JobTracker-iOS/Services/CVService.swift`
- Create: `JobTracker-iOS/Services/ATSService.swift`

**Interfaces:**
- Consumes: `JobApplication`, `Goal`, `LibraryItem`, `CVDocument`, `ATSAnalysis` from Task 4; `MockJobApplications`, `MockGoals` from Task 5.
- Produces: `APIClient.shared.request<T: Decodable>(_: APIEndpoint) async throws -> T` (signature only, `fatalError` body — real implementation is Phase 4); `ApplicationService.shared.fetchAll() async throws -> [JobApplication]` (returns `MockJobApplications.all` for now); equivalent `.shared.fetchAll()`-style methods on `GoalService`, `LibraryService`, `CVService` returning mock/empty data; `ATSService.shared.analyze(cvId: UUID) async throws -> ATSAnalysis` stub throwing `APIError.notImplemented`.

This task has no business logic to unit test yet (everything either returns mocks or throws "not implemented") — verification is a successful build, matching the spec's note that Core/Services are stubs until Phase 4.

- [ ] **Step 1: Write API layer stubs**

`JobTracker-iOS/Core/API/APIError.swift`:
```swift
import Foundation

enum APIError: Error {
    case notImplemented
    case invalidResponse
    case decodingFailed
    case network(Error)
}
```

`JobTracker-iOS/Core/API/APIEndpoint.swift`:
```swift
import Foundation

struct APIEndpoint {
    let path: String
    let method: String

    static func applications() -> APIEndpoint {
        APIEndpoint(path: "/applications", method: "GET")
    }
}
```

`JobTracker-iOS/Core/API/APIClient.swift`:
```swift
import Foundation

final class APIClient {
    static let shared = APIClient()

    private init() {}

    func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        throw APIError.notImplemented
    }
}
```

- [ ] **Step 2: Write Auth and Storage stubs**

`JobTracker-iOS/Core/Auth/SessionManager.swift`:
```swift
import Foundation

final class SessionManager {
    static let shared = SessionManager()

    private(set) var isAuthenticated = false

    private init() {}
}
```

`JobTracker-iOS/Core/Auth/AuthManager.swift`:
```swift
import Foundation

final class AuthManager {
    static let shared = AuthManager()

    private init() {}

    func login(email: String, password: String) async throws {
        throw APIError.notImplemented
    }

    func logout() {
        // Phase 4: clear session via SessionManager + SecureStorage.
    }
}
```

`JobTracker-iOS/Core/Storage/SecureStorage.swift`:
```swift
import Foundation

final class SecureStorage {
    static let shared = SecureStorage()

    private init() {}

    func save(_ value: String, for key: String) {
        // Phase 4: persist via Keychain, never UserDefaults for secrets.
    }

    func read(for key: String) -> String? {
        nil
    }
}
```

- [ ] **Step 3: Write Service stubs**

`JobTracker-iOS/Services/ApplicationService.swift`:
```swift
import Foundation

final class ApplicationService {
    static let shared = ApplicationService()

    private init() {}

    func fetchAll() async throws -> [JobApplication] {
        MockJobApplications.all
    }
}
```

`JobTracker-iOS/Services/GoalService.swift`:
```swift
import Foundation

final class GoalService {
    static let shared = GoalService()

    private init() {}

    func fetchCurrentMonth() async throws -> [Goal] {
        MockGoals.currentMonth
    }
}
```

`JobTracker-iOS/Services/LibraryService.swift`:
```swift
import Foundation

final class LibraryService {
    static let shared = LibraryService()

    private init() {}

    func fetchAll() async throws -> [LibraryItem] {
        []
    }
}
```

`JobTracker-iOS/Services/CVService.swift`:
```swift
import Foundation

final class CVService {
    static let shared = CVService()

    private init() {}

    func fetchAll() async throws -> [CVDocument] {
        []
    }
}
```

`JobTracker-iOS/Services/ATSService.swift`:
```swift
import Foundation

final class ATSService {
    static let shared = ATSService()

    private init() {}

    func analyze(cvId: UUID) async throws -> ATSAnalysis {
        throw APIError.notImplemented
    }
}
```

- [ ] **Step 4: Build to verify everything compiles**

Run: `xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' build`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 5: Commit**

```bash
git add JobTracker-iOS/Core JobTracker-iOS/Services
git commit -m "Add API/Auth/Storage core stubs and service layer returning mock data"
```

---

## Task 7: Main TabView and screen stubs

**Files:**
- Create: `JobTracker-iOS/Features/Dashboard/DashboardView.swift`
- Create: `JobTracker-iOS/Features/Dashboard/DashboardViewModel.swift`
- Create: `JobTracker-iOS/Features/Applications/ApplicationsListView.swift`
- Create: `JobTracker-iOS/Features/Applications/ApplicationsViewModel.swift`
- Create: `JobTracker-iOS/Features/Applications/NewApplicationView.swift`
- Create: `JobTracker-iOS/Features/Library/LibraryView.swift`
- Create: `JobTracker-iOS/Features/Library/LibraryViewModel.swift`
- Create: `JobTracker-iOS/Features/Profile/ProfileView.swift`
- Create: `JobTracker-iOS/Features/Profile/ProfileViewModel.swift`
- Create: `JobTracker-iOS/Features/Main/MainTabView.swift`
- Modify: `JobTracker-iOS/App/JobTrackerApp.swift`

**Interfaces:**
- Consumes: `JTEmptyState`, `JTColors` from Task 3; `ApplicationService`, `GoalService` from Task 6.
- Produces: `MainTabView` (`View`, no params) — the new root view, replacing the placeholder `Text("JobTracker")` in `JobTrackerApp`.

Each `*ViewModel` is a minimal `@Observable` class with an empty `load()` async method for now — real data wiring is Phase 2. Verification for this task is a successful build plus the manual simulator check described in Step 6 (matches the spec's "Tests / vérification" section: no automated UI tests planned for stub screens).

- [ ] **Step 1: Write Dashboard stub**

`JobTracker-iOS/Features/Dashboard/DashboardViewModel.swift`:
```swift
import Foundation

@Observable
final class DashboardViewModel {
    func load() async {}
}
```

`JobTracker-iOS/Features/Dashboard/DashboardView.swift`:
```swift
import SwiftUI

struct DashboardView: View {
    @State private var viewModel = DashboardViewModel()

    var body: some View {
        NavigationStack {
            JTEmptyState(
                iconName: "house",
                title: "Bonjour Maël 👋",
                message: "Ton tableau de bord arrive bientôt."
            )
            .navigationTitle("Accueil")
            .task { await viewModel.load() }
        }
    }
}

#Preview {
    DashboardView()
}
```

- [ ] **Step 2: Write Applications stub + NewApplicationView sheet stub**

`JobTracker-iOS/Features/Applications/ApplicationsViewModel.swift`:
```swift
import Foundation

@Observable
final class ApplicationsViewModel {
    func load() async {}
}
```

`JobTracker-iOS/Features/Applications/ApplicationsListView.swift`:
```swift
import SwiftUI

struct ApplicationsListView: View {
    @State private var viewModel = ApplicationsViewModel()

    var body: some View {
        NavigationStack {
            JTEmptyState(
                iconName: "tray",
                title: "Aucune candidature pour le moment",
                message: "Ajoutez votre première candidature pour commencer votre suivi."
            )
            .navigationTitle("Candidatures")
            .task { await viewModel.load() }
        }
    }
}

#Preview {
    ApplicationsListView()
}
```

`JobTracker-iOS/Features/Applications/NewApplicationView.swift`:
```swift
import SwiftUI

struct NewApplicationView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            JTEmptyState(
                iconName: "plus.circle",
                title: "Nouvelle candidature",
                message: "Le formulaire d'ajout arrive bientôt."
            )
            .navigationTitle("Nouvelle candidature")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    NewApplicationView()
}
```

- [ ] **Step 3: Write Library stub**

`JobTracker-iOS/Features/Library/LibraryViewModel.swift`:
```swift
import Foundation

@Observable
final class LibraryViewModel {
    func load() async {}
}
```

`JobTracker-iOS/Features/Library/LibraryView.swift`:
```swift
import SwiftUI

struct LibraryView: View {
    @State private var viewModel = LibraryViewModel()

    var body: some View {
        NavigationStack {
            JTEmptyState(
                iconName: "books.vertical",
                title: "Bibliothèque vide",
                message: "Importe ton CV ou ajoute une entrée pour commencer."
            )
            .navigationTitle("Bibliothèque")
            .task { await viewModel.load() }
        }
    }
}

#Preview {
    LibraryView()
}
```

- [ ] **Step 4: Write Profile stub**

`JobTracker-iOS/Features/Profile/ProfileViewModel.swift`:
```swift
import Foundation

@Observable
final class ProfileViewModel {
    func load() async {}
}
```

`JobTracker-iOS/Features/Profile/ProfileView.swift`:
```swift
import SwiftUI

struct ProfileView: View {
    @State private var viewModel = ProfileViewModel()

    var body: some View {
        NavigationStack {
            JTEmptyState(
                iconName: "person.crop.circle",
                title: "Profil",
                message: "Tes informations de compte arrivent bientôt."
            )
            .navigationTitle("Profil")
            .task { await viewModel.load() }
        }
    }
}

#Preview {
    ProfileView()
}
```

- [ ] **Step 5: Write MainTabView and wire it into JobTrackerApp**

`JobTracker-iOS/Features/Main/MainTabView.swift`:
```swift
import SwiftUI

struct MainTabView: View {
    @State private var isShowingNewApplication = false

    var body: some View {
        TabView {
            Tab("Accueil", systemImage: "house") {
                DashboardView()
            }
            Tab("Candidatures", systemImage: "list.bullet.rectangle") {
                ApplicationsListView()
            }
            Tab("Ajouter", systemImage: "plus.circle.fill") {
                Color.clear
                    .onAppear { isShowingNewApplication = true }
            }
            Tab("Bibliothèque", systemImage: "books.vertical") {
                LibraryView()
            }
            Tab("Profil", systemImage: "person.crop.circle") {
                ProfileView()
            }
        }
        .tabViewStyle(.sidebarAdaptable)
        .sheet(isPresented: $isShowingNewApplication) {
            NewApplicationView()
        }
    }
}

#Preview {
    MainTabView()
}
```

Modify `JobTracker-iOS/App/JobTrackerApp.swift`:
```swift
import SwiftUI

@main
struct JobTrackerApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
    }
}
```

- [ ] **Step 6: Build and manually verify in the simulator**

Run:
```bash
xcodebuild -project JobTracker.xcodeproj -scheme JobTracker -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' build
```
Expected: `** BUILD SUCCEEDED **`

Then boot a simulator and launch the app (`open JobTracker.xcodeproj`, press Run with an iPhone 16 simulator selected) and confirm manually:
- 5 tabs are visible: Accueil, Candidatures, Ajouter, Bibliothèque, Profil.
- Accueil/Candidatures/Bibliothèque/Profil each show their `JTEmptyState` with the correct title.
- Tapping "Ajouter" opens a sheet titled "Nouvelle candidature" with a working "Fermer" button.

- [ ] **Step 7: Commit**

```bash
git add JobTracker-iOS/Features JobTracker-iOS/App/JobTrackerApp.swift
git commit -m "Add MainTabView navigation with stub screens for Phase 2"
```

---

## Self-Review Notes

- **Spec coverage:** Sections 1 (scaffold/config) → Task 1; 2 (DesignSystem) → Tasks 2–3; 3 (Models) → Task 4; 4 (Mock Data) → Task 5; 5 (Core/Services stubs, implied by folder structure) → Task 6; 6 (Navigation native) → Task 7. "Hors scope" items (Pipeline, Goals, CV Builder, ATS screens, real APIClient) are deliberately not tasked here — they belong to Phases 2–4.
- **Placeholder scan:** no TBD/TODO; stub methods either return mock data or throw `APIError.notImplemented` with a comment explaining why (Phase 4 work), which is accurate scoping, not a placeholder.
- **Type consistency:** `JobApplication`, `ApplicationStatus`, `ApplicationPriority` signatures match between Task 4 (definition) and Task 5 (mock data usage) and Task 6 (`ApplicationService.fetchAll() -> [JobApplication]`). `JTEmptyState` constructor params match between Task 3 (definition) and Task 7 (usage in every stub screen).
