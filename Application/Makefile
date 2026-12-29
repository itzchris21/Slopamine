.PHONY: all clean build_clean

BOOTSTRAP_1800 = Dopamine/Resources/bootstrap_1800.tar.zst
BOOTSTRAP_1900 = Dopamine/Resources/bootstrap_1900.tar.zst

all: Dopamine.ipa

$(BOOTSTRAP_1800):
	cd Dopamine/Resources && sh download_bootstraps.sh

$(BOOTSTRAP_1900): $(BOOTSTRAP_1800)

Dopamine.ipa: build/Build/Products/Debug-iphoneos/Dopamine.app
	@echo Ad-Hoc signing Dopamine
	xattr -rc build/Build/Products/Debug-iphoneos/Dopamine.app
	find build/Build/Products/Debug-iphoneos/Dopamine.app -type f -name '*.dylib' -exec codesign --force --sign - --timestamp=none {} \;
	find build/Build/Products/Debug-iphoneos/Dopamine.app -type d -name '*.framework' | sort -r | while IFS= read -r f; do codesign --force --sign - --timestamp=none "$$f"; done
	codesign --force --sign - --timestamp=none --entitlements Dopamine/Dopamine.entitlements build/Build/Products/Debug-iphoneos/Dopamine.app
	rm -rf Payload Dopamine.ipa
	mkdir Payload
	cp -r build/Build/Products/Debug-iphoneos/Dopamine.app Payload/Dopamine.app
	zip -Ar Dopamine.ipa Payload
	rm -rf Payload
	rm -rf Dopamine.tipa
	cp Dopamine.ipa Dopamine.tipa

ifeq ($(NIGHTLY), 1)
build/Build/Products/Debug-iphoneos/Dopamine.app: $(BOOTSTRAP_1800) $(BOOTSTRAP_1900) FORCE
	xcodebuild -scheme Dopamine -derivedDataPath build -destination 'generic/platform=iOS' CODE_SIGN_IDENTITY="" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO GCC_PREPROCESSOR_DEFINITIONS='NIGHTLY=1 COMMIT_HASH=\"$(COMMIT_HASH)\"'
else
build/Build/Products/Debug-iphoneos/Dopamine.app: $(BOOTSTRAP_1800) $(BOOTSTRAP_1900) FORCE
	xcodebuild -scheme Dopamine -derivedDataPath build -destination 'generic/platform=iOS' CODE_SIGN_IDENTITY="" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO
endif

clean:
	rm -rf build Payload Dopamine.ipa Dopamine.tipa

build_clean:
	rm -rf Payload build

FORCE: ;