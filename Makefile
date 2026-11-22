SCHEME := Glucose
CONFIG := Debug
DERIVED := build
APP := $(DERIVED)/Build/Products/$(CONFIG)/Glucose.app

# make install builds a Release copy into ~/Applications and starts it at login
# with a launchd agent.
APP_DIR ?= $(HOME)/Applications
INSTALLED := $(APP_DIR)/Glucose.app
EXE := $(INSTALLED)/Contents/MacOS/Glucose
LABEL := local.glucose
PLIST := $(HOME)/Library/LaunchAgents/$(LABEL).plist
DOMAIN := gui/$(shell id -u)

# A code signing identity in your keychain. A stable identity keeps access to
# the Dexcom login in the Keychain across rebuilds. make cert creates it.
SIGN_ID ?= glucose

.PHONY: run build kill clean cert install uninstall

# Kill the running app, rebuild, and launch the fresh build.
run: build kill
	@open $(APP)

build:
	@xcodebuild -scheme $(SCHEME) -configuration $(CONFIG) -derivedDataPath $(DERIVED) build

# Quit the running instance (it's a menu-bar app, so there's no window to close).
kill:
	@killall Glucose 2>/dev/null || true

clean:
	@rm -rf $(DERIVED)
	@xcodebuild -scheme $(SCHEME) -configuration $(CONFIG) clean >/dev/null 2>&1 || true

# Create the signing certificate unless the keychain already has it.
cert:
	@if security find-identity -p codesigning | grep -q '"$(SIGN_ID)"'; then \
	  echo "The code signing certificate $(SIGN_ID) exists"; \
	else \
	  scripts/create-cert.sh "$(SIGN_ID)"; \
	fi

# Build a Release copy, sign it with SIGN_ID, swap it in for the installed one,
# and start or restart the agent. Any other running copy, such as one from make
# run, is quit first. Xcode won't sign with a self-signed certificate, so this
# signs the copy again and keeps Xcode's entitlements and hardened runtime.
install:
	@$(MAKE) build CONFIG=Release
	mkdir -p $(APP_DIR) $(HOME)/Library/LaunchAgents $(HOME)/Library/Logs
	rm -rf $(INSTALLED).new
	ditto $(DERIVED)/Build/Products/Release/Glucose.app $(INSTALLED).new
	codesign --force --sign "$(SIGN_ID)" --preserve-metadata=entitlements,flags $(INSTALLED).new
	@launchctl bootout $(DOMAIN)/$(LABEL) 2>/dev/null || true
	@killall Glucose 2>/dev/null || true
	rm -rf $(INSTALLED)
	mv $(INSTALLED).new $(INSTALLED)
	sed -e "s|__EXE__|$(EXE)|g" -e "s|__HOME__|$(HOME)|g" $(LABEL).plist > $(PLIST)
	@for i in 1 2 3 4 5; do \
	  launchctl bootstrap $(DOMAIN) $(PLIST) 2>/dev/null && exit 0; sleep 1; \
	done; echo "launchctl bootstrap failed"; exit 1
	@echo "installed $(INSTALLED) and started $(LABEL)"

uninstall:
	@launchctl bootout $(DOMAIN)/$(LABEL) 2>/dev/null || true
	rm -rf $(PLIST) $(INSTALLED)
