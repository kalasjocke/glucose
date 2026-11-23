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

.PHONY: run build kill clean install uninstall

# Kill the running app, rebuild, and launch the fresh build.
run: build kill
	@open $(APP)

# Xcode signs with the project's development team and creates the Apple
# Development certificate if it's missing. A team ID keeps the Keychain from
# asking for the Dexcom login after every rebuild.
build:
	@xcodebuild -scheme $(SCHEME) -configuration $(CONFIG) -derivedDataPath $(DERIVED) \
	  -allowProvisioningUpdates build

# Quit the running instance (it's a menu-bar app, so there's no window to close).
kill:
	@killall Glucose 2>/dev/null || true

clean:
	@rm -rf $(DERIVED)
	@xcodebuild -scheme $(SCHEME) -configuration $(CONFIG) clean >/dev/null 2>&1 || true

# Build a Release copy, swap it in for the installed one, and start or restart
# the agent. Any other running copy, such as one from make run, is quit first.
install:
	@$(MAKE) build CONFIG=Release
	mkdir -p $(APP_DIR) $(HOME)/Library/LaunchAgents $(HOME)/Library/Logs
	rm -rf $(INSTALLED).new
	ditto $(DERIVED)/Build/Products/Release/Glucose.app $(INSTALLED).new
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
