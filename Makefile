APP := build/NormalScroll.app
DMG := build/NormalScroll.dmg
SWIFTFLAGS := -O -swift-version 6 -target arm64-apple-macos13

.PHONY: all dmg run clean

all: $(APP)

$(APP): main.swift Info.plist AppIcon.icns NormalScroll.entitlements
	rm -rf $@
	mkdir -p $@/Contents/MacOS $@/Contents/Resources
	cp Info.plist $@/Contents/
	cp AppIcon.icns $@/Contents/Resources/
	swiftc $(SWIFTFLAGS) main.swift -o $@/Contents/MacOS/NormalScroll
	codesign --force --sign - --options runtime --entitlements NormalScroll.entitlements $@

dmg: $(APP)
	rm -rf build/dmg $(DMG)
	mkdir build/dmg
	ditto $(APP) build/dmg/NormalScroll.app
	ln -s /Applications build/dmg/Applications
	hdiutil create -quiet -volname NormalScroll -srcfolder build/dmg -format ULMO $(DMG)
	rm -rf build/dmg

run: $(APP)
	open $(APP)

clean:
	rm -rf build
